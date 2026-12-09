#!/usr/bin/env python3
"""Stage fixed bar counters for capture runs and restore them afterwards."""

from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import time
from pathlib import Path

from shotlib import RUNTIME, SHOT_TMP, run, run_main

UPDATES_DIR = RUNTIME / "waybar-updates"
UPDATES_FILES = ("updates.json", "updates.due")
DRIFT_DIR = Path.home() / ".local/state/chezmoi-drift"
DRIFT_STATE = DRIFT_DIR / "state.json"
BACKUP = SHOT_TMP / "bar-stage"
TIMER = "chezmoi-drift.timer"


def timer_active() -> bool:
    """Return whether the drift timer is active."""
    result = subprocess.run(
        ["systemctl", "--user", "is-active", "--quiet", TIMER],
        check=False,
    )
    return result.returncode == 0


def wait_for_check() -> None:
    """Wait for a running drift check to finish before staging its state."""
    deadline = time.monotonic() + 30
    while time.monotonic() < deadline:
        result = subprocess.run(
            ["systemctl", "--user", "is-active", "--quiet", "chezmoi-drift.service"],
            check=False,
        )
        if result.returncode != 0:
            return
        time.sleep(0.5)


def reload_bar() -> None:
    """Reload Waybar so its modules read the staged state."""
    if shutil.which("waybar") is None:
        return
    if (
        subprocess.run(
            ["pgrep", "-x", "waybar"],
            check=False,
            stdout=subprocess.DEVNULL,
        ).returncode
        != 0
    ):
        return
    run(["pkill", "-USR2", "-x", "waybar"], check=False)
    time.sleep(1)


def stage(updates: int, drift: int) -> None:
    """Replace the bar counters with fixed values."""
    if BACKUP.exists():
        raise SystemExit("shots: a staged bar is already active, restore it first")
    BACKUP.mkdir(parents=True)
    active = timer_active()
    if active:
        run(["systemctl", "--user", "stop", TIMER])
        wait_for_check()
        (BACKUP / "timer-active").write_text("1\n")
    for name in UPDATES_FILES:
        source = UPDATES_DIR / name
        if source.exists():
            shutil.copy2(source, BACKUP / name)
    if DRIFT_STATE.exists():
        shutil.copy2(DRIFT_STATE, BACKUP / "drift-state.json")

    UPDATES_DIR.mkdir(parents=True, exist_ok=True)
    line = json.dumps(
        {
            "text": f"󰚰 {updates}",
            "tooltip": f"{updates} update(s) available - click to run topgrade",
            "class": "has-updates",
            "alt": "has-updates",
        },
        ensure_ascii=False,
    )
    (UPDATES_DIR / "updates.json").write_text(line + "\n")
    (UPDATES_DIR / "updates.due").write_text(f"{int(time.time()) + 7200}\n")

    items = [
        {
            "code": "",
            "kind": "unmanaged",
            "path": str(Path.home() / ".local/bin" / f"staged-tool-{index}"),
        }
        for index in range(1, drift + 1)
    ]
    DRIFT_DIR.mkdir(parents=True, exist_ok=True)
    DRIFT_STATE.write_text(
        json.dumps(
            {"checked": int(time.time()), "hash": "staged", "items": items},
            indent=2,
            sort_keys=True,
        )
        + "\n"
    )
    reload_bar()


def restore() -> None:
    """Put the real bar counters back."""
    if not BACKUP.exists():
        return
    for name in UPDATES_FILES:
        source = BACKUP / name
        destination = UPDATES_DIR / name
        if source.exists():
            shutil.copy2(source, destination)
        else:
            destination.unlink(missing_ok=True)
    drift = BACKUP / "drift-state.json"
    if drift.exists():
        shutil.copy2(drift, DRIFT_STATE)
    else:
        DRIFT_STATE.unlink(missing_ok=True)
    if (BACKUP / "timer-active").exists():
        run(["systemctl", "--user", "start", TIMER])
    shutil.rmtree(BACKUP)
    reload_bar()


def main() -> None:
    """Run the requested action."""
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    staging = commands.add_parser("stage", help="show fixed bar counters")
    staging.add_argument("--updates", type=int, required=True)
    staging.add_argument("--drift", type=int, required=True)
    commands.add_parser("restore", help="put the real counters back")
    args = parser.parse_args()
    if args.command == "stage":
        stage(args.updates, args.drift)
    else:
        restore()


if __name__ == "__main__":
    run_main(main)
