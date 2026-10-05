#!/usr/bin/env python3
"""Expose Steam's VR-marked non-Steam shortcuts to WiVRn's app launcher."""

import os
from pathlib import Path
import re
import struct
import sys


def read_shortcuts(path: Path) -> dict:
    data = path.read_bytes()
    offset = 0

    def read_string() -> str:
        nonlocal offset
        end = data.index(0, offset)
        value = data[offset:end].decode("utf-8", errors="replace")
        offset = end + 1
        return value

    def read_object() -> dict:
        nonlocal offset
        result = {}
        while offset < len(data):
            kind = data[offset]
            offset += 1
            if kind == 8:
                return result
            key = read_string()
            if kind == 0:
                value = read_object()
            elif kind == 1:
                value = read_string()
            elif kind == 2:
                value = struct.unpack_from("<i", data, offset)[0]
                offset += 4
            elif kind == 7:
                value = struct.unpack_from("<Q", data, offset)[0]
                offset += 8
            else:
                raise ValueError(f"unsupported VDF type {kind} for {key}")
            result[key] = value
        raise ValueError("truncated binary VDF")

    result = read_object()
    if offset != len(data):
        raise ValueError("trailing data in binary VDF")
    return result.get("shortcuts", {})


def desktop_text(record: dict, appid: int) -> str:
    # Steam's rungameid URI uses a 64-bit Big Picture shortcut ID.
    game_id = (appid << 32) | 0x02000000
    name = str(record["AppName"]).replace("\\", "\\\\").replace("\n", "\\n").replace("\r", "")
    icon = str(record.get("icon", ""))
    if not (os.path.isabs(icon) and Path(icon).is_file()):
        icon = "steam"
    return (
        "[Desktop Entry]\n"
        "Type=Application\n"
        f"Name={name}\n"
        f"Exec=steam steam://rungameid/{game_id}\n"
        f"Icon={icon}\n"
        "Categories=Game;X-WiVRn-VR;\n"
        "Terminal=false\n"
    )


def main() -> int:
    home = Path.home()
    steam_data = home / ".local/share/Steam/userdata"
    app_dir = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share") / "applications"
    desired = {}
    try:
        for path in sorted(steam_data.glob("*/config/shortcuts.vdf")):
            for record in read_shortcuts(path).values():
                if record.get("OpenVR") != 1 or not record.get("AppName"):
                    continue
                appid = record.get("appid")
                if not isinstance(appid, int):
                    continue
                appid &= 0xFFFFFFFF
                desired[f"wivrn-steam-{appid}.desktop"] = desktop_text(record, appid)
    except (OSError, ValueError, struct.error) as exc:
        # Steam can briefly replace shortcuts.vdf while saving. Retry on next run.
        print(f"Steam shortcut sync skipped: {exc}", file=sys.stderr)
        return 1

    app_dir.mkdir(parents=True, exist_ok=True)
    for name, content in desired.items():
        target = app_dir / name
        if target.exists() and target.read_text(encoding="utf-8") == content:
            continue
        temporary = app_dir / f".{name}.tmp"
        temporary.write_text(content, encoding="utf-8")
        temporary.replace(target)

    for path in app_dir.iterdir():
        if re.fullmatch(r"wivrn-steam-\d+\.desktop", path.name) and path.name not in desired:
            path.unlink()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
