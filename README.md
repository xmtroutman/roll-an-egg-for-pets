# Roll an Egg for Pets! — Update 1.5

A static browser game. No build tools, npm install, or downloads are needed to run the game itself.

## Run locally

Open `index.html` in a modern browser. The game saves progress in that browser's local storage. Music is loaded from `assets/roll-an-egg-theme.mp3`.

## Publish with GitHub Pages

1. Create a new GitHub repository.
2. Upload the contents of this folder (make sure `index.html` is at the repository root, not nested inside another folder).
3. Open the repository's **Settings → Pages**.
4. Under **Build and deployment**, set the source to **GitHub Actions**.
5. Push the files to the `main` branch (or manually run the workflow from the **Actions** tab).
6. Open the Pages URL GitHub displays. It will use HTTPS.

The included `.nojekyll` file helps GitHub Pages serve static files directly. The included GitHub Actions workflow deploys the site automatically whenever you push to `main`.

## Multiplayer notes

The room leaderboard and player-to-player trade use PeerJS from a public CDN and browser peer connections. Players need internet access. The room host must keep their game tab open. Local saves are stored separately in each player's browser; this starter version does not include a central account database or permanent cloud save service. For a public competitive game, add a trusted server that validates trades and stores accounts.

## Included features

- 15 themed worlds, 45 eggs, and 360 egg pets (plus the seasonal Gingerbread Buddy)
- Unique boss per world and rotating live events
- Click-to-crack manual hatching and automatic hatching
- Higher rarity pulls need more cracks and have slower, more dramatic reveals
- Pull screen shows only the exact odds for the pet you received
- Persistent pet showcase on the main screen
- Collection Index quests with Super Lucky Hatch rewards (guaranteed Exotic or better)
- Shop, Rewards, daily tasks, wheel, New Year calendar, and player trading/leaderboard

## Audio

The soundtrack file is included under `assets/`. Only publish/distribute that soundtrack if you have the rights to do so; otherwise replace it with audio you are allowed to use and update the `<audio>` source in `index.html`.
