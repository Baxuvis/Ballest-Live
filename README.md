# Ballest Live

## Experimental Pre-Release Builds (May have bugs) https://github.com/Baxuvis/Ballest-Live-Experimental

A Ballest plugin that opens a Steam code lobby, lets the host pick a track, and pulls everyone in the lobby into that same track. Players currently on the same track appear as coloured glowing balls with their name tag and a short trail, in real time — like a live version of The Tower's friend balls, on any official or workshop track.

The lobby is **code-only**: anyone with the `FGL1:...` code can join, whether or not you are Steam friends. Steam friends can also join through the Steam invite or from **Find Friends' Lobbies**.

No game files are modified. Everything lives in this plugin folder and can be removed at any time.

## Requirements

- **Ballest of Them All** on Steam.
- The **Ballest Plugin Manager** (the plugin host, `version.dll` in the game's `Ballest\Binaries\Win64` folder). Download/install from:
  https://github.com/AnythingGoes-ballest/ballest-plugin-manager
- **Everyone in the lobby needs this Ballest Live plugin installed** (host and everyone joining) and should use the same plugin version. You do **not** need to be Steam friends if you have the invite code.
- Host must be running host **0.40.2 or newer**.

## Installation

1. Make sure the game and the Ballest Plugin Manager are closed.
2. Copy the whole `ballest-live` folder into:

   `Ballest of Them All\Ballest\Binaries\Win64\plugins\`

   The result should look like:

   `...\Ballest\Binaries\Win64\plugins\ballest-live\info.toml`

3. Start the game.
4. Open the plugin with **F7**, the main-menu **ballest live** entry, or the in-game footer **ballest live** button.

## Playing with friends

1. One player clicks **Host Lobby** — this creates a code-only Steam lobby.
2. Click **Copy Invite Code** and send the `FGL1:...` code to anyone you want to join (Steam friends or not). **Invite Friend** also requests Steam's invite dialog and copies the code as a fallback.
3. Each player opens Ballest Live and either:
   - pastes the `FGL1:...` code into the invite box and clicks **Join Lobby** (works for non-friends too), or
   - if you are Steam friends: accepts the Steam invite, or clicks **Find Friends' Lobbies** and picks your lobby from the list.
4. When both are in the lobby, the host picks a track:
   - **Next Official Track** cycles through the game's own tracks.
   - **Installed Workshop Maps** opens a scrollable list of workshop maps installed on this PC (see below).
   - You can also paste a workshop ID or workshop link into the workshop box and click **Select Workshop**.
5. The host clicks **Start - Pull Everyone In**.
6. Everyone in the lobby is moved to the selected track. Workshop maps are downloaded automatically by Steam if a player doesn't have them yet — they do **not** need to subscribe beforehand. They do need to be online on Steam.
7. On the track's start screen, press **Play** as usual.
8. Any friend who is on the same track appears as a glowing coloured ball with their name tag and trail. Every player in the lobby gets a **unique colour** (up to 16 players, assigned in a stable order so everyone sees the same colour for the same friend). If they are on a different track or leave, their ball disappears after a couple of seconds.

The host can pick another track and press Start again at any time to pull everyone into a new map. **Return to Lobby** puts the lobby back into the waiting state without moving anyone.

## Updating the installed workshop map list

The **Installed Workshop Maps** picker reads `workshop_installed.txt` from this plugin folder.  If you are setting this up on your own PC for the first time and plan on hosting, generate your own list once:

1. Double-click **`refresh_workshop_list.cmd`** in this folder. It finds your Steam library automatically (C: drive, A: drive, other drives, and Steam library folders) and rewrites `workshop_installed.txt`.
2. In the Ballest Live workshop picker, click **Refresh** (or close and reopen the picker).

Run that `.cmd` again whenever you install new workshop maps. The picker lists each map by its in-map title, falling back to the name after `&` in the `.ballmap` file if the title inside the map is missing or just says `Title`.

> If you are only **joining** someone else's lobby, you do not need to run this at all — the host picks the map and your game downloads it automatically if needed.

## Files in this folder

| File | Purpose |
|---|---|
| `info.toml` | Plugin manifest (name, version, script entry point). |
| `main.as` | AngelScript plugin: lobby, map selection, teleport into the map, live ball drawing. |
| `refresh_workshop_list.cmd` | Double-click helper that runs the PowerShell scanner. |
| `refresh_workshop_list.ps1` | Scans Steam workshop folders for app 3339810 and writes `workshop_installed.txt`. |
| `workshop_installed.txt` | Optional pre-generated installed workshop map list (`id<TAB>title`). Delete it to regenerate for your own PC. |

## Troubleshooting

- **Nothing happens when the host clicks Start** — make sure every player has the plugin and is in the lobby. If a friend is still downloading a workshop map, the host can click **Continue Without Waiting**; the friend will still appear once loaded.
- **A friend is in the lobby but I don't see their ball** — both of you must be in the same track/map, and the friend must have the plugin running (their name appears in the lobby roster). Their ball appears when they are on the track.
- **Find Friends' Lobbies shows nothing** — make sure the host created a lobby, you are Steam friends, and your Steam status allows invites; otherwise use **Invite Friend** or the `FGL1:...` code.
- **Invite Friend doesn't open a Steam window** — that button asks Steam to open its overlay invite dialog, which needs the Steam in-game overlay (Shift+Tab) to be working for Ballest. If the overlay doesn't show in this game, Ballest Live also copies the `FGL1:...` invite code to your clipboard when you click Invite Friend; send that code to your friend, or use Steam's own Friends list > Invite to Game. Friends can also join from **Find Friends' Lobbies**.
- **Workshop picker says 0 maps** — run `refresh_workshop_list.cmd` in this folder, then press **Refresh** in the picker.
- **After editing the plugin files by hand**, restart the game; folders edited outside the in-game manager are loaded at game start.

## Removal

Close the game, delete the `ballest-live` folder from `Ballest\Binaries\Win64\plugins\`, and start the game. Nothing else is changed.
