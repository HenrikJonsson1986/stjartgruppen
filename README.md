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

## Install (Windows)
1. Download the installer: https://github.com/HenrikJonsson1986/stjartgruppen/releases/latest/download/Stjartgruppen-Installer.zip
2. Right-click the zip, choose "Extract All...", and open the extracted folder.
3. Double-click **Install Stjartgruppen.bat**. If Windows says "Windows protected your PC", click "More info" and "Run anyway". It finds your game folder and copies the addon in.
4. Restart the game, make sure Stjartgruppen is ticked under AddOns at character select, and type `/sg`.

**Updating:** download from the same link and run the installer again. Your settings are kept.

**By hand:** copy the `Stjartgruppen` folder from inside `files` into `World of Warcraft/_forever_/Interface/AddOns/`.

## Want your own messages?
Open `Stjartgruppen/Messages.lua` in a text editor and add lines.

## Credits
The addon code is MIT. Raid marker icons are the game's own; the Battle Marks icons were made for Stjartgruppen.

Made for WoW: Forever (Interface 16001).

---

# Developer notes

Source lives here in `_dev/projects/Stjartgruppen/`; the addon folder is `Stjartgruppen/`.

## Everyday workflow
1. Edit files in `Stjartgruppen/`.
2. Lint (from this folder): `& "C:\Program Files (x86)\World of Warcraft\_dev\tools\luacheck\luacheck.exe" --config .luacheckrc Stjartgruppen`
3. Test in game: `python -I build.py --install`, then `/reload` (a brand-new addon or texture file needs a full game restart).

## Battle Marks icons
The Battle Marks icons (`Stjartgruppen/Media/mark-*.tga`) are painted with ComfyUI on the worker PC and converted with rembg: scripts in `art-bible/marks/`, rules and steps in `art-bible/MARKS.md`.

## Releasing a new version (the update flow)
1. `python -I build.py --bump patch --notes "What changed"` (use `minor` for new features). This raises the version in the .toc, adds a CHANGELOG entry, and writes to `dist/`:
   - `Stjartgruppen-<version>.zip` (the plain addon zip, also attached to the GitHub release)
   - `Stjartgruppen-Installer.zip` (for friends: addon + double-click Windows installer)
   - `release-notes.md` (the GitHub release text)
2. Commit, then tag and push: `git tag v<version>` and `git push origin main --tags`.
   The GitHub Actions workflow (`.github/workflows/release.yml`) checks the tag matches the .toc version, builds both zips and publishes a GitHub release. The friends' link then serves the new installer:
   https://github.com/HenrikJonsson1986/stjartgruppen/releases/latest/download/Stjartgruppen-Installer.zip

## The friends installer (`installer/`)
In the friends' zip only `Install Stjartgruppen.bat` and `README.txt` sit at the top; `install.ps1` and the addon folder go into `files/` (see `INSTALLER_TOP` in `build.py`) so it's obvious what to double-click. `Install Stjartgruppen.bat` runs `files\install.ps1` with Windows PowerShell. It finds the game folder (registry, then common folders on every drive, then a folder picker), copies `Stjartgruppen/` into `_forever_\Interface\AddOns` (replacing an older copy) and leaves the WTF settings alone. If the game folder needs admin rights it asks for them. Test it without touching the game, from an extracted copy of `dist/Stjartgruppen-Installer.zip` (the .bat expects the `files/` layout): `& ".\Install Stjartgruppen.bat" -DryRun -NoPause`, or `-WowPath "<some folder>"` to install somewhere else.

## What your friends do
See `FRIENDS_INSTALL.md` (a short message you can paste in your group chat).

Releases go out on GitHub only (no CurseForge since 2026-12-13).
