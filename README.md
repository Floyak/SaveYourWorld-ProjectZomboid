# SaveYourWorld (Build 42)

Made this mod after losing a bunch of progress to random crashes and power outages. Normally Zomboid only saves properly when you quit back to the main menu, so if the game freezes or crashes mid-session you can lose hours of looting and base building.

SaveYourWorld saves your world automatically on a real-time timer, adds a manual Save button + Quick Save hotkey, and now also works with an optional open-source **Backup Companion** if you want real `.zip` rollback backups too.

## Repository Structure

```text
SaveYourWorld-ProjectZomboid/
├── SaveYourWorld/            # The Project Zomboid Build 42 mod
└── backup-companion/         # Optional Python 3 tool for automatic .zip backups
```

## What the mod does
- **Auto-save timer:** Saves every 30 real-time minutes by default (adjustable from 1 to 240 min in Sandbox Options). The timer pauses whenever your game is paused.
- **Doesn't freeze you mid-fight:** Because saving causes a short stutter, the mod waits if zombies are chasing or right next to you, if you're attacking, climbing a fence/window, on fire, or driving faster than 3 km/h. If danger shows up during the 3-second warning, it cancels and waits until you're safe.
- **Pause menu SAVE button:** Adds a `SAVE` button right under `RESUME` in the ESC menu. Shows how long ago you saved (e.g. `SAVE (8 minutes ago)`), and hovering over it tells you how long until the next auto-save and your Quick Save key.
- **Quick Save hotkey & combos:** Press `F7` in-game to save right away without opening menus. Rebindable or clearable in Mod Options, with optional `Ctrl` / `Shift` / `Alt` modifier support (so you can use combos like `Ctrl+S` or `Shift+F7` cleanly across restarts; ignored while typing in chat or search boxes).
- **Animated SD card indicator (or your own custom PNGs):** Plays a 3-second animated stopwatch SD card before an auto-save and a 1-second checkmark after. Scales automatically to your screen resolution. Tweak opacity, size (Small/Medium/Large/Custom), corner, or drag-and-drop it anywhere on screen. Want your own icon? Switch **Indicator Icon** to **Custom**, click **Open Icon Folder**, and drop in `custom_countdown.png` (or numbered frames `custom_countdown_01.png`...), `custom_complete.png`, or `custom_idle.png` (anything you leave out falls back to the default SD card).
- **Optional save sound:** Off by default. Pick the built-in sound, a vanilla UI click, or your own audio file from your PC (click **Open Sound Folder** in Mod Options, replace `custom_save.ogg`, and restart the game). Includes a **Test Indicator & Sound** button to preview everything live.
- **Optional automatic `.zip` backups:** Because Zomboid's Lua sandbox doesn't let mods copy save folders directly, the mod writes a tiny trigger file (`Zomboid/Lua/SaveYourWorld_backup_trigger.txt`) after each Singleplayer save. Run the lightweight open-source script in [`backup-companion/`](backup-companion/) alongside the game and it automatically creates rolling `.zip` backups (10 newest per world by default) in `Zomboid/SaveYourWorld_Backups/`.
- **Singleplayer & Co-op / Admin:** Works in Solo (`save(true)`) and for Co-op Hosts / Server Admins (`/save`, syncing the 3-second warning icon to other players). Regular non-admin clients won't see the Save button.

## Installation
- **Steam Workshop (easiest):** https://steamcommunity.com/sharedfiles/filedetails/?id=3851015267
- **Manual:** Copy `SaveYourWorld/` into your `Zomboid/mods/` folder and enable **SaveYourWorld** in-game.
- **Automatic `.zip` backups (optional):** See [`backup-companion/README.md`](backup-companion/README.md).

## Notes
- Safe to add or remove on existing saves at any time.
- On its own, the mod flushes your active save slot to disk (just like quitting to the main menu). For full `.zip` rollback backups against file corruption (like the Jan 1st bug), run the optional [`backup-companion`](backup-companion/) tool.
- Tested on Build 42 (42.15+, including 42.20.4, 42.22, and 42.23).
