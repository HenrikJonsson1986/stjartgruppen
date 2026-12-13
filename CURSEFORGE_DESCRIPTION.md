# Stjartgruppen

Silly little extras for a group of friends in WoW: Forever.

## What it does
- A Message of the day window at login with a random kind word about you (turn it off with `/sg motd off`).
- Marker wheel: target a mob, hold Ctrl and the middle mouse button, move the mouse toward a marker on the wheel that appears, and let go. It marks your target (hovering over a mob doesn't count). Skull is straight up, and the red X (straight down) removes the marker, letting go in the middle cancels. Works in combat. In a battleground it shows Battle Marks instead (see below).
- Ping wheel: hold Alt and the middle mouse button and pick Attack, On My Way, Warning or Assist the same way. It pings the mob under your mouse, using the game's own ping system.
- **Battle Marks** for battlegrounds, where only the leader and assistants may set raid markers: Kill, Protect, Healer, Flag carrier, Danger and Watch, with their own painted icons. Anyone can set them, and everyone in your group who runs Stjartgruppen sees them next to the player's nameplate, on the target frame and on the raid frames. Use the marker wheel, `/mark kill` (also in macros), or key bindings. Only players can be marked; marks clear when you leave the battleground.
- If a friend in your party or guild has a newer version, you get a one-line reminder to update.

The marker keys can be changed in Options > Keybindings > AddOns > Stjartgruppen. Ctrl + middle mouse (markers) and Alt + middle mouse (pings) are the defaults.

## Commands
- `/sg motd` - show the message of the day again (`/sg motd off` or `on` to change the login window)
- `/sg options` - open the options (wheel transparency and more), also in Options > AddOns > Stjartgruppen
- `/sg mark` - your marker and ping keys and how to change them (`/sg mark wheel off` or `on` for the default keys)
- `/sg version` - show your version
- `/mark kill` (or `protect`, `healer`, `flag`, `danger`, `watch`) - put a Battle Mark on your target; the same again removes it. `/mark clear`, `/mark reset`, `/mark list`

## Privacy
Over the hidden addon channel, Stjartgruppen only sends tiny messages: its version number to your party and guild (for example `V:0.6.0`), so it can tell you when a friend has a newer version, and the Battle Marks you set (a mark number and the marked player's name) to your group. Players without the addon never see it. It sends no visible chat, collects nothing and talks to no websites.

## Install
Install through the CurseForge app with the World of Warcraft Forever instance selected, or unzip the `Stjartgruppen` folder into `World of Warcraft/_forever_/Interface/AddOns/`.

## Want your own messages?
Open `Stjartgruppen/Messages.lua` in a text editor and add lines.

## Credits
The addon code is MIT. Raid marker icons are the game's own; the Battle Marks icons were made for Stjartgruppen.

Made for WoW: Forever (Interface 16001).
