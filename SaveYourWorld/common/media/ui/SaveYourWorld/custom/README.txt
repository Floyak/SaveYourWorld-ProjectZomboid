SaveYourWorld Custom Save Icons
===============================

To use your own PNG icons:
1. Drop any of the optional PNG files below into this folder (transparent 8-bit RGBA PNG works best):
   - custom_countdown.png          : Static icon shown during the 3-second auto-save countdown.
   - custom_countdown_01.png, ...  : Optional animated sequence (01, 02, 03... up to 60 frames)
                                     played evenly over the 3-second countdown. Takes priority
                                     over custom_countdown.png if present.
   - custom_complete.png           : Icon shown for 1 second after saving finishes.
   - custom_idle.png               : Preview icon shown when dragging custom HUD position.

2. Any file you don't add automatically falls back to the default SD card icon.
3. In Project Zomboid, go to Options -> Mods -> SaveYourWorld and set "Indicator Icon" to "Custom".
4. Restart the game if Project Zomboid was already running when you added new PNG files.
