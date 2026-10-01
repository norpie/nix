"""Skip SteamVR's interactive capability setup inside NixOS's Steam container."""

import pathlib
import shutil
import sys


startup = pathlib.Path(sys.argv[1])
if not startup.is_file():
    sys.exit(0)  # SteamVR may not be installed yet.

original = startup.read_bytes()
call = b'"$VRBINDIR/vrsetup.sh"\n'
replacement = (
    b'# NixOS: skip interactive setcap setup; capabilities are unavailable in the Steam container.\n'
)
lines = original.splitlines(keepends=True)
if replacement in lines:
    sys.exit(0)
if lines.count(call) != 1:
    sys.exit("SteamVR startup layout changed; leaving it untouched. Review the setup workaround.")

# Preserve the original script for this version, including its executable mode.
shutil.copy2(startup, startup.with_name(startup.name + ".before-nixos-skip-setup"))
startup.write_bytes(b"".join(replacement if line == call else line for line in lines))
print(f"Disabled interactive SteamVR capability setup in {startup}")
