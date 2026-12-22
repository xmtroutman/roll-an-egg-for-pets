# Roll an Egg for Pets! — Update 1.5.1

Static browser game. No build step or package installation is required.

## Publish / update on GitHub Pages

1. Extract this ZIP.
2. Upload the **contents** of `roll-an-egg-update-1.5.1/` to the root of your GitHub repository (not the outer folder).
3. Replace the existing `index.html` and keep the `assets/` and `.github/` folders.
4. Open **Settings → Pages** and set the source to **GitHub Actions**.
5. Check the **Actions** tab and confirm `Deploy static game to GitHub Pages` finishes successfully.
6. Reload the published game (a hard refresh may be needed to clear cached HTML).

## Multiplayer setup

1. Both players open the same published HTTPS game URL.
2. One player opens **Leaderboard → Create Room**.
3. Wait for the room-created message, then click **Copy Invite Link**.
4. Send the full invite link to the other player. They open it, or paste it into **Join Room**.
5. The host must keep that exact game tab open. If it is closed or refreshed, that room stops existing; create a new room and share a new invite.

The room uses PeerJS Cloud for signaling and WebRTC for direct browser-to-browser data. Both players need internet access. Some restrictive networks, VPNs, or firewalls may prevent WebRTC connections; this build does not include a TURN relay or a permanent account/server database.

## Fix details

- Connects explicitly over HTTPS to `0.peerjs.com`.
- Waits until the host peer is ready before showing an invite.
- Leaves the host's URL clean to prevent refresh from auto-joining an expired room.
- Accepts full invite URLs, `#room=...` links, and plain room codes.
- Retries a brief peer-unavailable race once.
- Removes an expired invite fragment after a failed auto-join so the player can create a fresh room.
- Shows clearer errors for expired/offline rooms, signaling errors, and WebRTC/network blocks.
- Cleans up failed attempts so players can retry without reloading.

## Saves and audio

Progress is saved locally in each player's browser, not in a permanent cloud account. The soundtrack is stored in `assets/roll-an-egg-theme.mp3`; only distribute it if you have rights to do so.

## World travel (Update 1.5.1)

- Use **BACK** and **NEXT** above the egg to move between unlocked worlds without opening the world map.
- Open **WORLD MAP** to jump directly to any world you have unlocked.
- Unlocks are permanent. Returning to an earlier world does not reduce your level or reset pets, coins, egg collection, or that world's boss wins/HP.
- The next world stays locked until you reach its level requirement.
