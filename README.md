# SaveYourWorld (Build 42)

Made this mod after losing a bunch of progress to random crashes and power outages. Normally Zomboid only saves properly when you quit back to the main menu, so if the game freezes or crashes mid-session you can lose hours of looting and base building.

SaveYourWorld automatically saves your world on a real-time timer and gives you a manual Save button and Quick Save hotkey so you don't have to quit to menu just to save.

## What it does
- **Auto-save timer:** Saves every 30 real-time minutes by default (you can change it from 1 to 240 min in Sandbox Options). The timer pauses whenever your game is paused.
- **Doesn't freeze you mid-fight:** Because saving causes a short stutter, the mod waits if zombies are chasing or right next to you, if you're attacking, climbing a fence/window, on fire, or driving faster than 3 km/h. If danger shows up during the 3-second warning, it cancels and waits until you're safe.
- **Pause menu SAVE button:** Adds a `SAVE` button right under `RESUME` in the ESC menu. Once you've saved, it shows `SAVE (8 minutes ago)` etc., and hovering over it tells you how long until the next auto-save and your Quick Save key.
- **Quick Save hotkey:** Press `F7` in-game to save right away without opening any menus. You can rebind or clear it in Mod Options (it won't trigger while typing in chat or search boxes).
- **Animated SD card indicator:** Plays a 3-second animated stopwatch SD card before an auto-save and a 1-second checkmark when it finishes. Scales automatically to your screen resolution. You can tweak opacity, size (Small/Medium/Large/Custom), pick a corner, or drag-and-drop it anywhere on screen.
- **Optional save sound:** Off by default. You can turn on the built-in sound, a vanilla UI click, or use your own audio file from your PC (just click **Open Sound Folder** in Mod Options and replace `custom_save.ogg`, then restart the game). There's also a **Test Indicator & Sound** button to preview everything live.
- **Singleplayer & Co-op / Admin:** Works in Solo (`save(true)`) and for Co-op Hosts / Server Admins (`/save`, syncing the 3-second warning icon to other players). Regular non-admin clients won't see the Save button.

## Notes
- Safe to add or remove on existing saves at any time.
- This saves your current world slot to disk (just like quitting to the main menu). It does **not** create separate rollback backup folders, so it's for crash protection rather than undoing character death.
- Tested on Build 42 (42.15+, including 42.20.4, 42.22, and 42.23).

## Links
- Steam Workshop: https://steamcommunity.com/sharedfiles/filedetails/?id=3851015267
