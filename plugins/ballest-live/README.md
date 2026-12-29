# Ballest Live

A Ballest plugin that opens a Steam code lobby, lets the host pick tracks and a game mode, and pulls everyone in the lobby into the same track. Players on the same track appear as the game's **real skinned player balls** - each in their own equipped ball skin and hat - with a coloured name tag and a coloured trail, in real time, on any official or workshop track.

The lobby is **code-only**: anyone with the `FGL1:...` code can join, whether or not you are Steam friends. Steam friends can also join through the Steam invite or from **Find Friends' Lobbies**.

No game files are modified. Everything lives in this plugin folder and can be removed at any time.

## Requirements

- **Ballest of Them All** on Steam.
- The **Ballest Plugin Manager** host, `version.dll` in the game's `Ballest\Binaries\Win64` folder. Ballest Live 0.5.5 needs the **0.42.5-live** host - the official 0.40.6 host plus the live-ball functions (`Ghosts::MyLook`, `Ghosts::LiveBall`, `Ghosts::MoveLiveBall`), the synchronized-start functions (`Race::Phase`, `Race::IsCountingDown`, `Race::RequestStart`, `Race::HoldStart`, `Race::Restart`) and the forced free camera (`Race::ForceFreeCam`) - and the release package includes that `version.dll`. The official host is from:
  https://github.com/AnythingGoes-ballest/ballest-plugin-manager
- **Everyone in the lobby needs the same host 0.42.5-live and Ballest Live 0.5.5** (host and everyone joining). You do **not** need to be Steam friends if you have the invite code.
- On the official host (or an older fork) the plugin shows **"needs host 0.42.5-live"** instead of loading.

## Installation

1. Make sure the game is closed.
2. Replace `version.dll` in `Ballest of Them All\Ballest\Binaries\Win64\` with the `version.dll` from this package (the 0.42.5-live host; keep a copy of the old one if you want to go back to the official host).
3. Copy the whole `ballest-live` folder into:

   `Ballest of Them All\Ballest\Binaries\Win64\plugins\`

   The result should look like:

   `...\Ballest\Binaries\Win64\plugins\ballest-live\info.toml`

4. Start the game. The plugin log should say `Ballest Live 0.5.5 ready (host 0.42.5-live)`.
5. Open the plugin with **F7**, the main-menu **ballest live** entry, or the in-game footer **ballest live** button.

## Playing with friends

1. One player clicks **Host Lobby** - this creates a code-only Steam lobby.
2. Click **Copy Invite Code** and send the `FGL1:...` code to anyone you want to join (Steam friends or not). **Invite Friend** also requests Steam's invite dialog and copies the code as a fallback.
3. Each player opens Ballest Live and either:
   - pastes the `FGL1:...` code into the invite box and clicks **Join Lobby** (works for non-friends too), or
   - if you are Steam friends: accepts the Steam invite, or clicks **Find Friends' Lobbies** and picks your lobby from the list.
4. The host picks a **mode** (see below) and a **track**:
   - **Next Official Track** cycles through the game's own tracks.
   - **Random Track** picks a random map from the official tracks plus your subscribed workshop maps fetched from Steam (first click loads the workshop pool for a moment; later clicks pick instantly).
   - **Installed Workshop Maps** opens a scrollable list of your workshop maps fetched from Steam (subscribed, then played, then favorited); hover a row to preview its picture (see below).
   - You can also paste a workshop ID or workshop link into the workshop box and click **Select Workshop**.
5. The host clicks **Start - Pull Everyone In**.
6. Everyone in the lobby is moved to the selected track. Workshop maps are downloaded automatically by Steam if a player doesn't have them yet - they do **not** need to subscribe beforehand. They do need to be online on Steam.
7. In **Casual**, press **Play** as usual on the track's start screen. In **Competitive** and **Elimination** the plugin's **Ready Up** panel replaces the Play menu and starts the race for everyone together (see below).

Any friend on the same track appears as the game's real player ball in their own equipped look (ball skin, special skin, hat and basic-ball prefs), rolling as they roll, with a coloured trail and a coloured name tag. Name tags size their dark background to the player's name. Every player in the lobby gets a **unique colour** (16-colour palette, up to 16 players, assigned in a stable order so everyone sees the same colour for the same friend) for their trail and name tag. While a friend's look is still on its way the ball is shown as a plain coloured sphere of the standard size. If they are on a different track or leave, their ball disappears after a couple of seconds.

The host can pick another track and press Start again to pull everyone into a new map. **Return to Lobby** puts the lobby back into the waiting state without moving anyone.

## Trails toggle

The **F7** window has a **Trails: On / Off** button for every player (host and clients). It shows or hides the coloured trails behind friend balls for your own view only; the choice is saved between sessions. With trails off, friend balls and name tags still show.

## Moving the windows

Ballest Live's windows - the main panel, workshop picker, vote and results screens, and the in-game HUD - can be dragged anywhere on screen while the mouse cursor is shown: press **F7** (or open a modal) to show the cursor, then drag a window by its background/title area. Positions are saved between sessions. To put every window back where it started, open the **Ballest Live** page in the plugin manager and press **reset** next to **window position**.

## Game modes

The host picks the mode with the **Casual / Competitive / Elimination** buttons in the lobby. Everyone in the lobby sees the active mode and rules. A compact HUD in the top-left of the screen shows the timer or round status while a match is on.

### Casual (default)

Everyone resets, finishes and roams freely on the chosen map. Live balls show friends on the same track. There is no timer and no elimination.

### Competitive

The host picks a **time limit**: `3m`, `5m`, `10m`, `15m`, or type a custom number of minutes (1-60) and press **Set**.

1. The host presses **Start - Pull Everyone In** and everyone loads the map.
2. On the start screen the game's own Play menu is hidden and a **Ready Up** panel appears for everyone; nobody can start the race early. Each player clicks **Ready** (the mouse cursor is shown while the panel is up).
3. When everyone is ready, a 3-second countdown runs (**"Starting in 3s"**, in the panel and the HUD). At zero the plugin presses the game's own **Play** for every player at the same moment, the game's own countdown plays, and the race starts together with controls back. The shared timer starts when the race goes live and is the same for everyone.
   - The host can click **Start Now** on the panel to begin with whoever is ready (players still loading get Play pressed when they arrive, for up to 20 seconds).
   - Playing alone in a lobby: click **Ready** (or **Start Now**) and your own race starts after the 3-second countdown.
4. Within the time window, everyone races to set their **best finish time**. Finishing, resetting and trying again is allowed; your best time counts.
5. When the timer runs out (or the host presses **End Match** from the F7 window), **Competitive Results** ranks everyone by best time. Players who did not finish before time was up show as DNF - once the timer ends, runs still in progress do not count.
6. The host can press **Watch Best Runs**: finished players' best runs are shared through the lobby and replayed together with their real ball skins. The preview ends automatically and returns to the results.
7. From the results the host can **Vote Next Map** (if a playlist has 2+ maps) or go **Back to Lobby** for another round on the same or a new map.

### Elimination

The host picks the number of rounds: `3`, `5` (default) or `7`.

- Each round is one life, one attempt. Like Competitive, every round starts with the **Ready Up** panel for the racers still in the match: click **Ready**, and when every racer is ready (or the host clicks **Start Now**) a 3-second countdown runs and the plugin presses Play for all racers at the same moment; race, and **finish** to record your time and advance to the next round.
- Falling into a kill zone, restarting (Backspace / R before the first checkpoint) or using R to respawn at a checkpoint eliminates you for the rest of the match.
- Eliminated players are **forced to spectate for the rest of the match**. The moment they are OUT their own ball is hidden and stopped from coming back, and they are put into the game's own **free camera** (the inspect camera, normally toggled with T) and kept there for every remaining round. They can no longer Ready up or get Play: the game's Play menu stays hidden (no Ready Up panel, no auto-Play) and each new round loads with their ball hidden and the free camera active. Pressing T does not return them to a ball - they stay in the free camera to fly around and watch the racers' live balls and the HUD standings with "You are OUT (spectating)". Only the racers who are still in the match use the Ready Up panel (`Ready x/y` counts racers); a host who is OUT keeps the panel and its **Start Now** button to run the next round.
- Players who finish a round early (but are not eliminated) watch the leader through an automatic **leader follow-cam** for the rest of that round, chasing the leading racer from behind (with wall avoidance) and showing "watching Name" in the HUD; when the round ends the game's normal camera comes back.
- A round ends when everyone has finished or is out (the host can also press **End Round** from the F7 window).
- The **Elimination Results** screen shows each player's finish time or OUT. The host presses **Next Round** (same map) or **Vote Next Map** (if a playlist has 2+ maps) to continue; eliminated players stay out.
- The match ends after the last round, or earlier when only one survivor remains. With a single player in the lobby all rounds are played.

## Playlist and map voting

- **Add to Playlist** adds the currently selected track to the host's playlist (duplicates are ignored). The playlist shows as `Playlist: N map(s)`; **Clear** empties it.
- With 2 or more maps in the playlist, **Vote Next Map** opens a vote for everyone in the lobby. Up to 3 candidates are shown with thumbnails and live vote counts.
- Each player clicks one map; the host's **End Vote** button closes it early. Voting also ends automatically after 15 seconds or when everyone has voted.
- The most-voted map wins (a tie leans to the host's vote), is removed from the playlist, and is started immediately. Voting is available from the lobby and from the Competitive / Elimination results screens.

## Workshop picker

- **Installed Workshop Maps** opens a picker that fetches your workshop maps straight from Steam: your **subscribed** maps first, then **played**, then **favorited** (whichever list has maps), 50 per page with **Prev / Next**.
- Hovering a row shows its map title and preview picture at the top of the picker (pictures are fetched from Steam and cached once loaded).
- **Refresh** reloads the list, for example after subscribing to a new map on Steam.
- Picking a row selects it for the lobby; the selected track's picture is also shown on the main panel.
- If you are only **joining** someone else's lobby, the host picks the map and your game downloads it automatically if needed.
- Optional local list: if a `workshop_installed.txt` file (`id<TAB>title` per line) is placed in the plugin folder, the picker shows that list instead and turns on the **search** box to filter it by name. No such file is shipped.

## Files in this folder

| File | Purpose |
|---|---|
| `info.toml` | Plugin manifest (name, version, script entry point). |
| `main.as` | AngelScript plugin: lobby, modes, voting, replays, map selection, Steam workshop picker, live real-ball friends. |
| `README.md` | This file. |
| `LICENSE` | Plugin license. |

## Notes and limits

- Live friend balls are the game's own player ball (`BP_NonPlayerRollingBall`) spawned and driven through the 0.42.5-live host: each player's equipped look is read from their profile (the same public look the game uses for its own ghosts - ball skin, special skin, hat, basic-ball prefs) and sent to the other players in the lobby, who dress a real ball with it and roll it to match its speed. Cosmetics that are local-only (the plugin manager's Customize local tab, plugin custom cosmetics) are not part of that public look and are not sent. Our own coloured trail and name tag are kept; the real ball's built-in name tag is hidden.
- The 0.42.5-live host is a fork of the official plugin manager 0.40.6 (MIT) with the live-ball API (in `src/host/ghosts.cpp`), the synchronized-start API (`Race::Phase`, `Race::IsCountingDown`, `Race::RequestStart`, `Race::HoldStart`, `Race::Restart`) and the forced free camera (`Race::ForceFreeCam`) in `src/host/race.cpp`, registered in `api.cpp`; everything else in the host is unchanged. Runs on the official host manager UI, plugin list and registry.
- Synchronized start: the Ready Up panel holds the pre-race Play menu hidden on every client (`Race::HoldStart`), and at the end of the 3-second countdown each client triggers the game's own Play (`Race::RequestStart`) within Steam message latency (typically ~50-150 ms). The game's own countdown then runs locally and each player's run is timed by their own game clock; the Competitive clock is authoritative on the host and ends for everyone when the host's time is up. The host can also close Competitive results early with **End Match** from the F7 window.
- Competitive replays are shared over Steam lobby chat and are capped at about 1.5 MB per run; if a run is too large it is skipped in the preview.
- No Tower-specific handling is included; official season maps and workshop maps are supported.

## Troubleshooting

- **Nothing happens when the host clicks Start** - make sure every player has the plugin and is in the lobby. If a friend is still downloading a workshop map, the host can click **Continue Without Waiting**; the friend will still appear once loaded.
- **The timer or round does not start** - click **Ready** on the Ready Up panel (everyone has to click it, or the host clicks **Start Now**). If the panel says "Could not start automatically", press Play in the game yourself.
- **A friend is in the lobby but I don't see their ball** - both of you must be in the same track/map, and the friend must have the plugin running (their name appears in the lobby roster). Their ball appears when they are on the track.
- **The plugin shows "needs host 0.42.5-live"** - the official host (or an older fork) is installed. Replace `version.dll` in `Ballest\Binaries\Win64\` with the one from this package (see Installation).
- **A friend shows as a plain coloured sphere instead of their real ball** - their look token hasn't arrived yet (it is sent when they join and refreshed every few seconds; a moment later the real ball appears), or one of you is not on Ballest Live 0.5.5 / host 0.42.5-live.
- **My friend's ball looks different from my own** - the real ball uses the **public** look from your game profile (what the game shows other players in ghosts and multiplayer). Local-only cosmetics from the plugin manager's Customize local tab are private and are not shared.
- **Find Friends' Lobbies shows nothing** - make sure the host created a lobby, you are Steam friends, and your Steam status allows invites; otherwise use **Invite Friend** or the `FGL1:...` code.
- **Invite Friend doesn't open a Steam window** - that button asks Steam to open its overlay invite dialog, which needs the Steam in-game overlay (Shift+Tab) to be working for Ballest. If the overlay doesn't show in this game, Ballest Live also copies the `FGL1:...` invite code to your clipboard when you click Invite Friend; send that code to your friend, or use Steam's own Friends list > Invite to Game. Friends can also join from **Find Friends' Lobbies**.
- **Workshop picker says 0 maps or keeps loading** - make sure Steam is online and you are subscribed to some workshop maps, then press **Refresh**. The lists are fetched from Steam, so a slow connection can take a moment.
- **Workshop previews stay empty** - preview pictures are downloaded from Steam and cached; the first hover of a map can take a moment. Previews need Steam to be running.
- **A player was eliminated unexpectedly in Elimination** - falling, Backspace/R before the first checkpoint and R respawns at a checkpoint all count as losing your life for the match. Checkpoints themselves are safe to touch.
- **After editing the plugin files by hand**, restart the game; folders edited outside the in-game manager are loaded at game start.

## Removal

Close the game, delete the `ballest-live` folder from `Ballest\Binaries\Win64\plugins\`, and (if you want the official plugin manager back) put the original `version.dll` of the official plugin manager into `Ballest\Binaries\Win64\` again. Start the game. Nothing else is changed.
