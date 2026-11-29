#!/usr/bin/env python3

import subprocess
import json
import sys

def player(*args):
    try:
        return subprocess.check_output(
            ["playerctl", "--player=Feishin", *args],
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=2
        ).strip()
    except (subprocess.SubprocessError, OSError):
        return ""

if len(sys.argv) > 1:
    action = sys.argv[1]
    if action in ("previous", "play-pause", "next"):
        player(action)
    sys.exit(0)

status = player("status")

if status not in ("Playing", "Paused"):
    print(json.dumps({"available": False}))
    sys.exit(0)

metadata = player(
    "metadata", "--format",
    "{{title}}\x1f{{artist}}\x1f{{album}}\x1f"
    "{{mpris:artUrl}}\x1f{{mpris:length}}"
).split("\x1f")

if len(metadata) != 5:
    print(json.dumps({"available": False}))
    sys.exit(0)

def number(value):
    try:
        return float(value)
    except ValueError:
        return 0

print(json.dumps({
    "available": True,
    "status": status,
    "title": metadata[0],
    "artist": metadata[1],
    "album": metadata[2],
    "art": metadata[3],
    "duration": number(metadata[4]) / 1000000,
    "position": number(player("position"))
}))
