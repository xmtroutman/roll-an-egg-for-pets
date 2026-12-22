# Roll an Egg for Pets! — Update 2.0 WINTER UPDATE

This package contains the browser game, looping theme music, and the Supabase SQL needed for separate player accounts and cloud saves.

## What's included in this build

- A winter-themed Update 2.0 intro/login screen.
- Email + password account creation and login through Supabase Auth.
- Separate game saves for each account (pets, coins, level, worlds, settings, and collection progress).
- Cloud save/load using the signed-in Supabase user ID and row-level security.
- Local account-specific save fallback if the cloud table has not been configured yet.
- Existing 15-world game, pet showcase, click/auto hatching, Index, bosses, rewards, and music from the previous build.
- Display-name profanity check.

## One-time Supabase setup

1. Open your Supabase project dashboard.
2. Open **SQL Editor** and create a new query.
3. Open `supabase-setup.sql`, copy all of it, paste it into the SQL Editor, and run it.
4. In **Authentication → Providers**, make sure **Email** is enabled.
5. In **Authentication → URL Configuration**, add your published game URL to the allowed site/redirect URLs if Supabase requests it.
6. Publish the contents of this folder to the root of your GitHub Pages repository. Keep `index.html`, `supabase-setup.sql`, `README.md`, and the `assets` folder together.

New accounts may need to confirm their email, depending on the Email provider's confirmation setting. After confirmation, return to the game and log in. The game uses the Supabase project URL and publishable key already supplied for this project. A service-role/secret key must never be placed in browser code.

## Important multiplayer note

This build's room discovery/trading interface is still the earlier browser-peer room system. The account login and cloud-save system are separate from that. This package does **not** claim that global matchmaking, a permanent global leaderboard, or server-validated trading have been completed. Those require their own backend tables and server-side trade validation.

## GitHub Pages

- Put `index.html` directly in the repository root.
- Keep the `assets` folder beside it.
- In GitHub: **Settings → Pages → Deploy from a branch → main → /(root)**.
- Wait for the Pages deployment, then open the published HTTPS URL.

## Security

The browser contains only the Supabase publishable key. The `player_saves` table is protected by row-level security so a signed-in user can access only the row whose `user_id` matches their authenticated account. Never add a Supabase service-role key or database password to this folder.
