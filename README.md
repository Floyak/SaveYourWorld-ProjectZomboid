# SaveYourWorld

**Build 42** | **Singleplayer & Co-op Host / Admin** | **Safe to add or remove mid-save**

Ever lost hours of base-building, looting, or driving because Project Zomboid crashed, froze, or the power went out? By default, Zomboid only flushes your active save safely when you quit to the main menu.

**SaveYourWorld** fixes that. It periodically saves your world in the background on a real-time timer, gives you a configurable **Quick Save hotkey** (`F7` by default), adds a native **SAVE (8 minutes ago)** button right inside the `ESC` pause menu, and warns you with a resolution-scaled pixel-art SD card indicator — while making sure an autosave **never** stutters your game in the middle of a fight or a car crash.

---

## Features

- **Real-Time Auto-Save (Pauses When You Pause)**
  Automatically saves your world every **30 real-time minutes** by default (configurable from `1` to `240` minutes in **Sandbox Options**). If you pause the game or open the `ESC` menu, the timer pauses too.
- **Smart Microfreeze Protection**
  Saving in Zomboid causes a brief micro-stutter. If your timer hits zero while zombies are chasing you, right next to you, while you're swinging a weapon, climbing a fence/window, on fire, or driving faster than `3 km/h`, **SaveYourWorld** holds off — and even cancels an active 3-second countdown if danger suddenly appears — waiting until things calm down.
- **Configurable Quick Save Hotkey (`F7`)**
  Save on the spot without opening any menus! Bound to **`F7`** by default (unused in vanilla Build 42 so it never conflicts with `F2–F6` time controls), and freely rebindable or disableable in **`Options -> Mods -> SaveYourWorld`**. Automatically ignored while typing in chat or UI search boxes.
- **Pause Menu `SAVE (X minutes ago)` Button**
  Adds a clean **SAVE** button directly below **RESUME** in the `ESC` menu (mouse & controller friendly) that dynamically shows how long ago your world was last saved — e.g. `SAVE (just now)` or `SAVE (8 minutes ago)` (can be toggled on/off in Mod Options).
- **Solo & Co-op / Server Support**
  - **Singleplayer:** Flushes world and character progress directly to disk (`save(true)`) without leaving your session.
  - **Co-op Host / Admin:** Uses `/save` and syncs the 3-second save warning icon to connected players. Hidden for regular non-admin players.
- **Resolution-Adaptive SD Card HUD Indicator**
  - Shows a **3-second** countdown icon (`time_save`) before an autosave and a **1-second** checkmark (`complite_save`) once saved.
  - Automatically scales proportionally to your screen or window resolution (`1080p` reference, so it keeps the exact same screen proportion on `720p`, windowed mode, `1440p`, `4K`, or ultrawide).
  - Configure everything live in **`Options -> Mods -> SaveYourWorld`**:
    - Toggle the indicator or `SAVE (...)` timestamp **On / Off**
    - Pick a size: **Small (`128x128`)**, **Medium (`256x256`)**, **Large (`512x512`)**, or **Custom (`16–512 px`)**
    - Pick a corner (**Bottom Left**, **Bottom Right**, **Top Left**, **Top Right**) or **Custom** — with X/Y sliders and a live **Drag & Drop** mode right on your HUD.

---

## FAQ

**Is this safe to add or remove mid-save?**
Yes. **SaveYourWorld** does not add items, traits, or map changes — you can enable or disable it on an existing save at any time without breaking anything.

**Does this let me reload after my character dies?**
No. It flushes your *current* save slot to disk (just like quitting to the main menu and loading back in), protecting you from crashes, mod errors, and power outages — it does not create separate rollback backup folders.

**Where do I change the settings?**
- **Auto-save timer & combat protection:** `Sandbox Options -> SaveYourWorld`
- **Quick Save hotkey, `SAVE (...)` label timer, icon visibility, size & screen position:** `Options -> Mods -> SaveYourWorld`

---

## Compatibility

- **Project Zomboid Build 42** (`42.15+`, tested/compatible with `42.20.4`, `42.22.x`, and `42.23`).
- Does **not** use `loadstring` / `loadstream` and follows the Build 42 `common/` + `42/` mod layout and UTF-8 `.json` translations.

---

## Installation

- **Steam Workshop:** [SaveYourWorld on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3851015267)
- **Manual:** Download or clone this repository into your Project Zomboid `mods/` folder:
  - **Windows:** `C:\Users\<Username>\Zomboid\mods\SaveYourWorld`
  - **Linux:** `~/Zomboid/mods/SaveYourWorld`
  Then enable **SaveYourWorld** in the in-game **Mods** menu.
