# SaveYourWorld Backup Companion

Optional lightweight helper script that creates automatic `.zip` backups of your Singleplayer save folder whenever **SaveYourWorld** saves your game (auto-save, `ESC -> SAVE`, or `F7` Quick Save).

Because Project Zomboid's Lua sandbox doesn't allow mods to copy save folders on their own, this small open-source Python script watches the tiny trigger file the mod writes to `Zomboid/Lua/SaveYourWorld_backup_trigger.txt`, waits 2 seconds for chunks to finish writing, and creates a rolling `.zip` backup.

## Requirements
- **Python 3** (no extra packages needed, uses only the Python standard library).
- **SaveYourWorld v1.3.0+** installed and enabled in Project Zomboid.

## How to use
- **Windows:** Double-click `start_backup_companion.bat` before starting Project Zomboid.
- **Linux / macOS:** Run `./start_backup_companion.sh` (or `python3 saveyourworld_backup.py`).

Leave the window open in the background while you play. Backups are saved to:
- **Windows:** `C:\Users\<Username>\Zomboid\SaveYourWorld_Backups\<GameMode>\<WorldName>\`
- **Linux / macOS:** `~/Zomboid/SaveYourWorld_Backups/<GameMode>/<WorldName>/`

By default, it keeps the **10 newest `.zip` backups** per world and automatically deletes older ones.

## Optional arguments
```bash
python3 saveyourworld_backup.py --max-backups 15 --delay 2.5
```
- `--max-backups N` — how many `.zip` backups to keep per world (default: `10`)
- `--delay SEC` — seconds to wait after a save before zipping so chunks finish flushing (default: `2.0`)
- `--zomboid-dir PATH` — custom `Zomboid` user folder path
- `--backup-dir PATH` — custom folder where `.zip` backups are stored

## How to restore a backup
1. Close Project Zomboid.
2. Open your `Zomboid/Saves/<GameMode>/` folder and move or rename the corrupted world folder.
3. Extract the `.zip` backup from `Zomboid/SaveYourWorld_Backups/<GameMode>/<WorldName>/` into `Zomboid/Saves/<GameMode>/`.
4. Launch Project Zomboid and load your save normally.
