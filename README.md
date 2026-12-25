# Ballest Live

A Ballest plugin that opens a Steam code lobby, lets the host pick tracks and a game mode, and pulls everyone in the lobby into the same track. Players on the same track appear as coloured glowing balls with their name tag and a short trail in real time, on any official or workshop track.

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

1. One player clicks **Host Lobby** - this creates a code-only Steam lobby.
2. Click **Copy Invite Code** and send the `FGL1:...` code to anyone you want to join (Steam friends or not). **Invite Friend** also requests Steam's invite dialog and copies the code as a fallback.
3. Each player opens Ballest Live and either:
   - pastes the `FGL1:...` code into the invite box and clicks **Join Lobby** (works for non-friends too), or
   - if you are Steam friends: accepts the Steam invite, or clicks **Find Friends' Lobbies** and picks your lobby from the list.
4. The host picks a **mode** (see below) and a **track**:
   - **Next Official Track** cycles through the game's own tracks.
   - **Installed Workshop Maps** opens a scrollable, searchable list of workshop maps installed on this PC; hover a row to preview its picture (see below).
   - You can also paste a workshop ID or workshop link into the workshop box and click **Select Workshop**.
5. The host clicks **Start - Pull Everyone In**.
6. Everyone in the lobby is moved to the selected track. Workshop maps are downloaded automatically by Steam if a player doesn't have them yet - they do **not** need to subscribe beforehand. They do need to be online on Steam.
7. On the track's start screen, press **Play** as usual. The game's own countdown is used; Ballest Live adds no extra countdown.

Any friend on the same track appears as a glowing coloured ball with their name tag and trail. Every player in the lobby gets a **unique colour** (16-colour palette, up to 16 players, assigned in a stable order so everyone sees the same colour for the same friend). If they are on a different track or leave, their ball disappears after a couple of seconds.

The host can pick another track and press Start again to pull everyone into a new map. **Return to Lobby** puts the lobby back into the waiting state without moving anyone.

## Game modes

The host picks the mode with the **Casual / Competitive / Elimination** buttons in the lobby. Everyone in the lobby sees the active mode and rules. A compact HUD in the top-left of the screen shows the timer or round status while a match is on.

### Casual (default)

Everyone resets, finishes and roams freely on the chosen map. Live balls show friends on the same track. There is no timer and no elimination.

### Competitive

The host picks a **time limit**: `3m`, `5m`, `10m`, `15m`, or type a custom number of minutes (1-60) and press **Set**.

1. The host presses **Start - Pull Everyone In** and everyone loads the map.
2. On the start screen the HUD says the host starts the clock. When the **host presses Play** and the race is active, the HUD shows **"starting in 3s"** for three seconds so everyone else can press **Play** on their own start screen. Then the shared timer starts for everyone at once.
   - Pressing Play **well before** the host starts is a **false start**: that run does not count (the HUD says so). Press Backspace to restart once the timer is running.
   - The clock is shared by all players; sitting on the Press Play screen does not save time or give extra attempts.
3. Within the time window, everyone races to set their **best finish time**. Finishing, resetting and trying again is allowed; your best time counts.
4. When the timer runs out (or the host presses **End Match** from the F7 window), **Competitive Results** ranks everyone by best time. Players who did not finish show as DNF.
   - If you are **already mid-run** when time runs out, keep going: finishing that run while the Results screen is open still counts. Your time appears in the results for everyone and its replay is shared automatically. Starting a fresh run after time-up does not count, and the host closes the window for the in-progress finish by pressing **Watch Best Runs**, **Vote Next Map** or **Back to Lobby**.
5. The host can press **Watch Best Runs**: finished players' best runs are shared through the lobby and replayed together with their real ball skins. The preview ends automatically and returns to the results.
6. From the results the host can **Vote Next Map** (if a playlist has 2+ maps) or go **Back to Lobby** for another round on the same or a new map.

### Elimination

The host picks the number of rounds: `3`, `5` (default) or `7`.

- Each round is one life, one attempt: press **Play**, race, and **finish** to record your time and advance to the next round.
- Falling into a kill zone, restarting (Backspace / R before the first checkpoint) or using R to respawn at a checkpoint eliminates you for the rest of the match.
- Eliminated players stay on the same track and spectate the remaining rounds: they see the other racers' live balls and the HUD standings, with "You are OUT (spectating)".
- A round ends when everyone has finished or is out (the host can also press **End Round** from the F7 window).
- The **Elimination Results** screen shows each player's finish time or OUT. The host presses **Next Round** (same map) or **Vote Next Map** (if a playlist has 2+ maps) to continue; eliminated players stay out.
- The match ends after the last round, or earlier when only one survivor remains. With a single player in the lobby all rounds are played.

## Playlist and map voting

- **Add to Playlist** adds the currently selected track to the host's playlist (duplicates are ignored). The playlist shows as `Playlist: N map(s)`; **Clear** empties it.
- With 2 or more maps in the playlist, **Vote Next Map** opens a vote for everyone in the lobby. Up to 3 candidates are shown with thumbnails and live vote counts.
- Each player clicks one map; the host's **End Vote** button closes it early. Voting also ends automatically after 15 seconds or when everyone has voted.
- The most-voted map wins (a tie leans to the host's vote), is removed from the playlist, and is started immediately. Voting is available from the lobby and from the Competitive / Elimination results screens.

## Workshop picker

- **Installed Workshop Maps** lists the maps from `workshop_installed.txt` in pages of 50, with a **search** box that filters by map name.
- Hovering a row shows its map title and preview picture at the top of the picker (pictures are cached once loaded).
- If no installed list is present, the picker falls back to Steam's own lists: your **subscribed** maps, then **played**, then **favorited** (paginated). Search is available for the installed list.
- Picking a row selects it for the lobby; the selected track's picture is also shown on the main panel.

## Updating the installed workshop map list

The **Installed Workshop Maps** picker reads `workshop_installed.txt` from this plugin folder. That file is not shipped with the plugin; generate it once for your own PC:

1. Double-click **`refresh_workshop_list.cmd`** in this folder. It finds your Steam library automatically (C: drive, A: drive, other drives, and Steam library folders) and rewrites `workshop_installed.txt`.
2. In the Ballest Live workshop picker, click **Refresh** (or close and reopen the picker).

Run that `.cmd` again whenever you install new workshop maps. The picker lists each map by its in-map title, falling back to the name after `&` in the `.ballmap` file if the title inside the map is missing or just says `Title`.

> If you are only **joining** someone else's lobby, you do not need to run this at all - the host picks the map and your game downloads it automatically if needed.

## Files in this folder

| File | Purpose |
|---|---|
| `info.toml` | Plugin manifest (name, version, script entry point). |
| `main.as` | AngelScript plugin: lobby, modes, voting, replays, map selection, live ball drawing. |
| `refresh_workshop_list.cmd` | Double-click helper that runs the PowerShell scanner. |
| `refresh_workshop_list.ps1` | Scans Steam workshop folders for app 3339810 and writes `workshop_installed.txt`. |
| `workshop_installed.txt` | Not shipped. Created by `refresh_workshop_list.cmd` on your PC: your installed workshop map list (`id<TAB>title`). |
| `LICENSE` | Plugin license. |

## Notes and limits

- Live friend balls are glowing spheres with name tags and trails drawn by the plugin. The full skinned ghost ball (with skins and hats) is used in the **Watch Best Runs** preview, where the game's replay balls are available.
- The Competitive match starts when the **host's** race becomes active (the host presses Play); the shared timer starts 3 seconds later. The plugin cannot press Play for other players on official or workshop maps, so each player presses Play on their own start screen during those 3 seconds. The Elimination round starts when the host's race becomes active. The host can also close Competitive results early with **End Match** from the F7 window.
- Competitive replays are shared over Steam lobby chat and are capped at about 1.5 MB per run; if a run is too large it is skipped in the preview.
- No Tower-specific handling is included; official season maps and workshop maps are supported.

## Troubleshooting

- **Nothing happens when the host clicks Start** - make sure every player has the plugin and is in the lobby. If a friend is still downloading a workshop map, the host can click **Continue Without Waiting**; the friend will still appear once loaded.
- **The timer or round does not start** - the host must press **Play** in the game on the start screen. The HUD shows "You press Play to start the clock" (Competitive) or "You press Play to start" (Elimination) until then.
- **A friend is in the lobby but I don't see their ball** - both of you must be in the same track/map, and the friend must have the plugin running (their name appears in the lobby roster). Their ball appears when they are on the track.
- **Find Friends' Lobbies shows nothing** - make sure the host created a lobby, you are Steam friends, and your Steam status allows invites; otherwise use **Invite Friend** or the `FGL1:...` code.
- **Invite Friend doesn't open a Steam window** - that button asks Steam to open its overlay invite dialog, which needs the Steam in-game overlay (Shift+Tab) to be working for Ballest. If the overlay doesn't show in this game, Ballest Live also copies the `FGL1:...` invite code to your clipboard when you click Invite Friend; send that code to your friend, or use Steam's own Friends list > Invite to Game. Friends can also join from **Find Friends' Lobbies**.
- **Workshop picker says 0 maps** - run `refresh_workshop_list.cmd` in this folder, then press **Refresh** in the picker. With no installed list it tries your Steam workshop lists instead.
- **Workshop previews stay empty** - preview pictures are downloaded from Steam and cached; the first hover of a map can take a moment. Installed maps need Steam to be running.
- **A player was eliminated unexpectedly in Elimination** - falling, Backspace/R before the first checkpoint and R respawns at a checkpoint all count as losing your life for the match. Checkpoints themselves are safe to touch.
- **After editing the plugin files by hand**, restart the game; folders edited outside the in-game manager are loaded at game start.

## Removal

Close the game, delete the `ballest-live` folder from `Ballest\Binaries\Win64\plugins\`, and start the game. Nothing else is changed.
