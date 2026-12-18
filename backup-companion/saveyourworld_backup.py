#!/usr/bin/env python3
"""
SaveYourWorld Backup Companion (Windows / Linux / macOS)
Zero-dependency Python 3 utility that watches for saves triggered by the
SaveYourWorld Build 42 mod and creates rolling .zip backups of your save folder.
"""

import argparse
import datetime
import os
import sys
import time
import zipfile
from pathlib import Path

TRIGGER_FILENAME = "SaveYourWorld_backup_trigger.txt"


def default_zomboid_dir() -> Path:
    return Path.home() / "Zomboid"


def parse_trigger(trigger_path: Path) -> dict:
    data = {}
    try:
        text = trigger_path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return data
    for line in text.splitlines():
        if "=" in line:
            k, v = line.split("=", 1)
            data[k.strip()] = v.strip()
    return data


def sanitize_name(name: str) -> str:
    cleaned = "".join(c if c.isalnum() or c in ("-", "_", ".", " ") else "_" for c in name)
    return cleaned.strip(" .") or "unknown"


def resolve_save_dir(zomboid_dir: Path, trigger: dict) -> Path | None:
    saves_root = (zomboid_dir / "Saves").resolve()
    world = trigger.get("world", "").strip()
    mode = trigger.get("mode", "").strip()
    explicit = trigger.get("save_dir", "").strip()

    candidates = []
    if explicit:
        candidates.append(Path(explicit))
    if mode and world:
        candidates.append(saves_root / mode / world)

    # Check direct candidates first, ensuring they stay inside Zomboid/Saves
    for cand in candidates:
        try:
            resolved = cand.resolve()
            resolved.relative_to(saves_root)
            if resolved.is_dir():
                return resolved
        except (OSError, ValueError):
            continue

    # Fallback: search Saves/*/<world> in case mode casing/name differs
    if world and saves_root.is_dir():
        for mode_dir in saves_root.iterdir():
            if mode_dir.is_dir():
                cand = mode_dir / world
                if cand.is_dir():
                    return cand.resolve()

    return None


def create_zip_backup(save_dir: Path, backup_root: Path, mode_label: str, world_label: str, reason: str, max_backups: int) -> Path:
    safe_mode = sanitize_name(mode_label or save_dir.parent.name)
    safe_world = sanitize_name(world_label or save_dir.name)
    safe_reason = sanitize_name(reason or "save")

    dest_dir = backup_root / safe_mode / safe_world
    dest_dir.mkdir(parents=True, exist_ok=True)

    stamp = datetime.datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    final_zip = dest_dir / f"{safe_world}_{stamp}_{safe_reason}.zip"
    tmp_zip = dest_dir / f".{final_zip.name}.tmp"

    file_count = 0
    with zipfile.ZipFile(tmp_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for root, _dirs, files in os.walk(save_dir):
            for fname in files:
                if fname.endswith(".tmp") or fname.endswith(".lock"):
                    continue
                fpath = Path(root) / fname
                rel = fpath.relative_to(save_dir.parent)
                try:
                    zf.write(fpath, arcname=str(rel))
                    file_count += 1
                except OSError:
                    # Skip transient files that vanished mid-stream
                    continue

    tmp_zip.replace(final_zip)

    # Rotate old backups, keeping newest max_backups
    if max_backups > 0:
        existing = sorted(
            [p for p in dest_dir.glob("*.zip") if p.is_file()],
            key=lambda p: p.stat().st_mtime,
            reverse=True,
        )
        for old in existing[max_backups:]:
            try:
                old.unlink()
            except OSError:
                pass

    size_mb = final_zip.stat().st_size / (1024 * 1024)
    print(f"[Backup] Created {final_zip.name} ({file_count} files, {size_mb:.2f} MB)")
    return final_zip


def get_trigger_paths(zomboid_dir: Path) -> list[Path]:
    return [
        zomboid_dir / "mod_storage" / "saveyourworld" / TRIGGER_FILENAME,
        zomboid_dir / "Lua" / TRIGGER_FILENAME,
    ]


def read_latest_trigger(trigger_paths: list[Path]) -> dict:
    best_data = {}
    best_ts = -1
    for path in trigger_paths:
        if not path.is_file():
            continue
        data = parse_trigger(path)
        ts_raw = data.get("timestamp", "")
        try:
            ts_num = int(ts_raw)
        except ValueError:
            ts_num = int(path.stat().st_mtime * 1000)
        if ts_raw and ts_num > best_ts:
            best_ts = ts_num
            best_data = data
    return best_data


def run_watcher(zomboid_dir: Path, backup_dir: Path, max_backups: int, delay_sec: float, poll_sec: float, once: bool) -> int:
    trigger_paths = get_trigger_paths(zomboid_dir)
    print("============================================================")
    print(" SaveYourWorld Backup Companion (v1.3.1)")
    print("============================================================")
    print(f" Zomboid folder : {zomboid_dir}")
    for tp in trigger_paths:
        print(f" Watching file  : {tp}")
    print(f" Backup folder  : {backup_dir}")
    print(f" Max backups    : {max_backups} per world | Flush delay: {delay_sec:.1f}s")
    print(" Press Ctrl+C to stop.")
    print("------------------------------------------------------------")

    last_seen_ts = None
    if not once:
        # Remember existing trigger on startup so we don't re-zip an old session immediately
        init_data = read_latest_trigger(trigger_paths)
        last_seen_ts = init_data.get("timestamp")

    while True:
        data = read_latest_trigger(trigger_paths)
        ts = data.get("timestamp")
        if ts and ts != last_seen_ts:
            last_seen_ts = ts
            world = data.get("world", "")
            mode = data.get("mode", "")
            reason = data.get("reason", "save")
            print(f"[Trigger] Save detected ({reason}) for '{world}'. Waiting {delay_sec:.1f}s for chunks to flush...")
            if delay_sec > 0:
                time.sleep(delay_sec)

            save_dir = resolve_save_dir(zomboid_dir, data)
            if not save_dir:
                print(f"[Warn] Could not locate save folder for world='{world}' mode='{mode}'.")
            else:
                try:
                    create_zip_backup(save_dir, backup_dir, mode, world, reason, max_backups)
                except Exception as exc:
                    print(f"[Error] Backup failed: {exc}")

            if once:
                return 0

        if once:
            return 0
        time.sleep(poll_sec)


def main() -> int:
    parser = argparse.ArgumentParser(description="Automatic .zip backup companion for the SaveYourWorld Project Zomboid mod.")
    parser.add_argument("--zomboid-dir", type=Path, default=default_zomboid_dir(), help="Path to your Zomboid user directory (default: ~/Zomboid)")
    parser.add_argument("--backup-dir", type=Path, default=None, help="Where to store .zip backups (default: <Zomboid>/SaveYourWorld_Backups)")
    parser.add_argument("--max-backups", type=int, default=10, help="Maximum .zip backups to keep per world (default: 10)")
    parser.add_argument("--delay", type=float, default=2.0, help="Seconds to wait after save signal before zipping (default: 2.0)")
    parser.add_argument("--poll", type=float, default=0.5, help="Trigger file polling interval in seconds (default: 0.5)")
    parser.add_argument("--once", action="store_true", help="Process current trigger once and exit")
    args = parser.parse_args()

    zomboid_dir = args.zomboid_dir.expanduser()
    backup_dir = (args.backup_dir.expanduser() if args.backup_dir else zomboid_dir / "SaveYourWorld_Backups")

    try:
        return run_watcher(zomboid_dir, backup_dir, args.max_backups, args.delay, args.poll, args.once)
    except KeyboardInterrupt:
        print("\n[Backup] Stopped.")
        return 0


if __name__ == "__main__":
    sys.exit(main())
