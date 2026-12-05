# SaveYourWorld (Project Zomboid — Build 42)

**SaveYourWorld** is a lightweight, native Lua mod for **Project Zomboid (Build 42)** that protects your world progress from crashes and power outages using configurable real-time auto-saves, smart microfreeze protection, a pause-menu **SAVE** button, and a customizable pixel-art SD card HUD indicator.

---

## Features

- **Configurable Real-Time Auto-Save:** Automatically saves your active world every `30` real-time minutes by default (`1–240` minutes configurable in **Sandbox Options**). The timer pauses automatically whenever the game is paused.
- **Smart Microfreeze Protection:** Delays (and aborts) scheduled auto-saves if zombies are chasing or in close range, during melee swings/climbing/fire, or while driving a moving vehicle (`> 3 km/h`). Once threats clear, waits briefly for calm before starting the save countdown.
- **Pause Menu `SAVE` Button:** Injects a native **SAVE** button directly below **RESUME** in the `ESC` pause menu (`MainScreen`), compatible with gamepads and other pause-menu mods.
- **Singleplayer & Co-op Host / Admin Support:**
  - **Solo:** Uses engine `save(true)` to flush world chunks and character state without exiting to the main menu.
  - **Co-op Host / Server Admin:** Uses `/save` and broadcasts the 3-second countdown indicator to connected players. Hidden for non-admin clients.
- **Customizable SD Card Indicator (`Options -> Mods -> SaveYourWorld`):**
  - Displays `time_save` for **3 seconds** prior to auto-saving and `complite_save` for **1 second** once saving finishes.
  - Toggle visibility on/off (`Show Save Indicator`).
  - Choose icon size: **Small (`128x128`)**, **Medium (`256x256`)**, **Large (`512x512`)**, or **Custom (`16–512 px`)**.
  - Choose between **Bottom Left**, **Bottom Right**, **Top Left**, **Top Right**, or **Custom** (with both X/Y sliders and live in-game mouse **Drag & Drop** placement).

---

## Compatibility

- **Project Zomboid Build 42 (`42.15+`, including `42.20.4` and `42.22.x`):** Fully compatible. Uses the Build 42 `common/` + `42/` directory layout, native `PZAPI.ModOptions`, UTF-8 `.json` translations, and zero `loadstring`/`loadstream` calls.

---

## Installation (Manual)

Copy or symlink the `SaveYourWorld` folder into your Project Zomboid mods directory:

- **Linux:** `~/Zomboid/mods/SaveYourWorld`
- **Windows:** `C:\Users\<Username>\Zomboid\mods\SaveYourWorld`

Then enable **SaveYourWorld** in the **Mods** menu.

---

## Project Structure

```text
SaveYourWorld/
├── common/
│   ├── mod.info
│   ├── icon.png
│   ├── poster.png
│   └── media/ui/SaveYourWorld/
│       ├── idle_save.png
│       ├── time_save.png
│       └── complite_save.png
└── 42/
    ├── mod.info
    ├── icon.png
    ├── poster.png
    └── media/
        ├── sandbox-options.txt
        └── lua/
            ├── client/
            │   ├── SaveYourWorld_Client.lua
            │   ├── SaveYourWorld_IndicatorUI.lua
            │   ├── SaveYourWorld_MainScreen.lua
            │   └── SaveYourWorld_ModOptions.lua
            ├── server/
            │   └── SaveYourWorld_Server.lua
            └── shared/
                ├── SaveYourWorld_Shared.lua
                └── Translate/EN/
                    ├── Sandbox.json
                    └── UI.json
```
