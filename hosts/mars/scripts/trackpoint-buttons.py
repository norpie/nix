#!/usr/bin/env python3
"""Expose the Elan TrackPoint buttons without its faulty pointer motion."""

import fcntl
import glob
import os
import select
import signal
import struct


EV_SYN, EV_KEY, EV_REL = 0, 1, 2
SYN_REPORT = 0
REL_X, REL_Y = 0, 1
BUTTONS = (0x110, 0x111, 0x112)  # BTN_LEFT, BTN_RIGHT, BTN_MIDDLE
EVENT = struct.Struct("llHHi")

EVIOCGRAB = 0x40044590
UI_SET_EVBIT = 0x40045564
UI_SET_KEYBIT = 0x40045565
UI_SET_RELBIT = 0x40045566
UI_DEV_SETUP = 0x405C5503
UI_DEV_CREATE = 0x5501
UI_DEV_DESTROY = 0x5502


def find_trackpoint():
    for path in glob.glob("/dev/input/event*"):
        name_path = "/sys/class/input/" + os.path.basename(path) + "/device/name"
        try:
            with open(name_path, encoding="utf-8") as name_file:
                if name_file.read().strip() == "Elan TrackPoint":
                    return path
        except FileNotFoundError:
            continue
    raise RuntimeError("Elan TrackPoint input device not found")


def stop(_signum, _frame):
    raise KeyboardInterrupt


def main():
    source = find_trackpoint()
    input_fd = os.open(source, os.O_RDONLY | os.O_NONBLOCK)
    output_fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
    created = False
    grabbed = False
    try:
        for event_type in (EV_KEY, EV_REL):
            fcntl.ioctl(output_fd, UI_SET_EVBIT, event_type)
        for code in BUTTONS:
            fcntl.ioctl(output_fd, UI_SET_KEYBIT, code)
        for code in (REL_X, REL_Y):
            fcntl.ioctl(output_fd, UI_SET_RELBIT, code)

        name = b"ThinkPad Upper Buttons"
        setup = struct.pack("HHHH80sI", 0x06, 0x0FAC, 0x2ADE, 1, name, 0)
        fcntl.ioctl(output_fd, UI_DEV_SETUP, setup)
        fcntl.ioctl(output_fd, UI_DEV_CREATE)
        created = True
        fcntl.ioctl(input_fd, EVIOCGRAB, 1)
        grabbed = True
        print(f"Filtering TrackPoint motion on {source}", flush=True)

        pending = False
        while True:
            select.select([input_fd], [], [])
            data = os.read(input_fd, EVENT.size * 64)
            if not data:
                raise RuntimeError("Elan TrackPoint disconnected")
            if len(data) % EVENT.size:
                raise RuntimeError("Incomplete input event")
            for offset in range(0, len(data), EVENT.size):
                sec, usec, event_type, code, value = EVENT.unpack_from(data, offset)
                if event_type == EV_KEY and code in BUTTONS:
                    os.write(output_fd, EVENT.pack(sec, usec, event_type, code, value))
                    pending = True
                elif event_type == EV_SYN and code == SYN_REPORT and pending:
                    os.write(output_fd, EVENT.pack(sec, usec, EV_SYN, SYN_REPORT, 0))
                    pending = False
    finally:
        if grabbed:
            fcntl.ioctl(input_fd, EVIOCGRAB, 0)
        if created:
            fcntl.ioctl(output_fd, UI_DEV_DESTROY)
        os.close(output_fd)
        os.close(input_fd)


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, stop)
    try:
        main()
    except KeyboardInterrupt:
        pass
