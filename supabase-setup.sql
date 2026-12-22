-- Run this whole file in Supabase: SQL Editor > New query > Run
create table if not exists public.player_saves(
  user_id uuid primary key references auth.users on delete cascade,
  state jsonb not null, updated_at timestamptz default now());
create table if not exists public.player_profiles(
  user_id uuid primary key references auth.users on delete cascade,
  display_name text, level int, world_index int, discovered int, total_pets int,
  power double precision, hatches bigint, pets jsonb, updated_at timestamptz default now());
create table if not exists public.game_rooms(
  room_code text primary key, host_user uuid not null references auth.users on delete cascade,
  host_name text, is_open boolean default true, last_seen timestamptz default now());
create table if not exists public.trade_offers(
  id uuid primary key default gen_random_uuid(),
  from_user uuid not null references auth.users on delete cascade,
  to_user uuid not null references auth.users on delete cascade,
  from_name text, offered_pet text not null, requested_pet text not null,
  status text not null default 'pending', created_at timestamptz default now());

alter table public.player_saves enable row level security;
alter table public.player_profiles enable row level security;
alter table public.game_rooms enable row level security;
alter table public.trade_offers enable row level security;
grant select,insert,update on public.player_saves,public.player_profiles,public.game_rooms to authenticated;
grant select on public.trade_offers to authenticated;

drop policy if exists own_save on public.player_saves;
create policy own_save on public.player_saves for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists read_profiles on public.player_profiles;
create policy read_profiles on public.player_profiles for select to authenticated using(true);
drop policy if exists own_profile on public.player_profiles;
create policy own_profile on public.player_profiles for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists read_rooms on public.game_rooms;
create policy read_rooms on public.game_rooms for select to authenticated using(true);
drop policy if exists own_room on public.game_rooms;
create policy own_room on public.game_rooms for all to authenticated using(host_user=auth.uid()) with check(host_user=auth.uid());
drop policy if exists my_trades on public.trade_offers;
create policy my_trades on public.trade_offers for select to authenticated using(auth.uid() in (from_user,to_user));

-- stops an old browser save from undoing a trade
create or replace function public.block_stale_save() returns trigger language plpgsql as $$
begin
  if coalesce((new.state->>'tradeVersion')::int,0) < coalesce((old.state->>'tradeVersion')::int,0) then
    raise exception 'stale_save';
  end if;
  return new;
end $$;
drop trigger if exists block_stale_save on public.player_saves;
create trigger block_stale_save before update on public.player_saves for each row execute function public.block_stale_save();

create or replace function public.create_pet_trade(p_to_user uuid,p_offered_pet text,p_requested_pet text)
returns uuid language plpgsql security definer set search_path=public as $$
declare new_id uuid;
begin
  if auth.uid() is null or p_to_user=auth.uid() then raise exception 'Invalid trade'; end if;
  if coalesce((select (state->'inv'->>p_offered_pet)::int from player_saves where user_id=auth.uid()),0)<1 then
    raise exception 'You do not own that pet'; end if;
  insert into trade_offers(from_user,to_user,from_name,offered_pet,requested_pet)
  values(auth.uid(),p_to_user,(select display_name from player_profiles where user_id=auth.uid()),p_offered_pet,p_requested_pet)
  returning id into new_id;
  return new_id;
end $$;

create or replace function public.move_pet(s jsonb,pet text,delta int)
returns jsonb language plpgsql as $$
declare n int := coalesce((s->'inv'->>pet)::int,0)+delta;
begin
  if n<0 then raise exception 'A pet in this trade is no longer available'; end if;
  if n=0 then
    s := jsonb_set(s,'{inv}',(s->'inv')-pet);
    s := jsonb_set(s,'{equipped}',coalesce(s->'equipped','[]'::jsonb)-pet);
  else
    s := jsonb_set(s,array['inv',pet],to_jsonb(n));
  end if;
  return s;
end $$;

create or replace function public.complete_pet_trade(p_trade_id uuid)
returns void language plpgsql security definer set search_path=public as $$
declare t trade_offers; a jsonb; b jsonb;
begin
  select * into t from trade_offers where id=p_trade_id and to_user=auth.uid() and status='pending' for update;
  if not found then raise exception 'Trade not available'; end if;
  perform 1 from player_saves where user_id in (t.from_user,t.to_user) order by user_id for update;
  select state into a from player_saves where user_id=t.from_user;
  select state into b from player_saves where user_id=t.to_user;
  a := move_pet(move_pet(a,t.offered_pet,-1),t.requested_pet,1);
  b := move_pet(move_pet(b,t.requested_pet,-1),t.offered_pet,1);
  a := jsonb_set(a,'{tradeVersion}',to_jsonb(coalesce((a->>'tradeVersion')::int,0)+1));
  b := jsonb_set(b,'{tradeVersion}',to_jsonb(coalesce((b->>'tradeVersion')::int,0)+1));
  update player_saves set state=a,updated_at=now() where user_id=t.from_user;
  update player_saves set state=b,updated_at=now() where user_id=t.to_user;
  update trade_offers set status='accepted' where id=p_trade_id;
end $$;

create or replace function public.decline_pet_trade(p_trade_id uuid)
returns void language sql security definer set search_path=public as $$
  update trade_offers set status='declined' where id=p_trade_id and status='pending' and auth.uid() in (from_user,to_user);
$$;

revoke execute on function public.create_pet_trade(uuid,text,text),public.complete_pet_trade(uuid),public.decline_pet_trade(uuid) from public,anon;
grant execute on function public.create_pet_trade(uuid,text,text),public.complete_pet_trade(uuid),public.decline_pet_trade(uuid) to authenticated;

-- live global leaderboard
do $$ begin
  alter publication supabase_realtime add table public.player_profiles;
exception when duplicate_object then null; end $$;
notify pgrst,'reload schema';
