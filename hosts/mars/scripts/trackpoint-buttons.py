#!/usr/bin/env python3
"""Expose the Elan TrackPoint buttons without its faulty pointer motion.

The virtual uinput device is created once and kept for the lifetime of the
process. The physical TrackPoint may vanish (suspend/resume, psmouse/i2c
re-probe): when that happens we release it quietly and wait for it to come
back instead of crashing.
"""

import errno
import fcntl
import glob
import os
import select
import signal
import struct
import time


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

# Errors meaning "the source device went away".
GONE = (errno.ENODEV, errno.ENOENT, errno.ENXIO, errno.EIO)
POLL_INTERVAL = 1.0


class DeviceGone(Exception):
    pass


def find_trackpoint():
    for path in glob.glob("/dev/input/event*"):
        name_path = "/sys/class/input/" + os.path.basename(path) + "/device/name"
        try:
            with open(name_path, encoding="utf-8") as name_file:
                if name_file.read().strip() == "Elan TrackPoint":
                    return path
        except OSError:
            continue
    return None


def wait_for_trackpoint(announce):
    while True:
        path = find_trackpoint()
        if path is not None:
            return path
        if announce:
            print("Elan TrackPoint not present, waiting for it", flush=True)
            announce = False
        time.sleep(POLL_INTERVAL)


def stop(_signum, _frame):
    raise KeyboardInterrupt


def create_uinput():
    output_fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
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
    except BaseException:
        os.close(output_fd)
        raise
    return output_fd


def release_buttons(output_fd):
    """Make sure no button stays logically pressed after the source vanished."""
    now = time.time()
    sec, usec = int(now), int((now % 1) * 1_000_000)
    try:
        for code in BUTTONS:
            os.write(output_fd, EVENT.pack(sec, usec, EV_KEY, code, 0))
        os.write(output_fd, EVENT.pack(sec, usec, EV_SYN, SYN_REPORT, 0))
    except OSError:
        pass


def forward(source, output_fd):
    """Forward button events from source until it disappears (DeviceGone)."""
    try:
        input_fd = os.open(source, os.O_RDONLY | os.O_NONBLOCK)
    except OSError as exc:
        if exc.errno in GONE:
            raise DeviceGone from exc
        raise

    grabbed = False
    try:
        try:
            fcntl.ioctl(input_fd, EVIOCGRAB, 1)
            grabbed = True
            print(f"Filtering TrackPoint motion on {source}", flush=True)

            pending = False
            while True:
                select.select([input_fd], [], [])
                try:
                    data = os.read(input_fd, EVENT.size * 64)
                except BlockingIOError:
                    continue
                if not data:
                    raise DeviceGone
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
        except OSError as exc:
            if exc.errno in GONE:
                raise DeviceGone from exc
            raise
    finally:
        if grabbed:
            try:
                fcntl.ioctl(input_fd, EVIOCGRAB, 0)
            except OSError:
                pass  # device already gone, grab died with it
        os.close(input_fd)


def main():
    output_fd = create_uinput()
    try:
        announce = True
        while True:
            source = wait_for_trackpoint(announce)
            try:
                forward(source, output_fd)
            except DeviceGone:
                print(f"TrackPoint {source} disappeared, waiting for it to return", flush=True)
                release_buttons(output_fd)
                announce = False
                time.sleep(POLL_INTERVAL)
    finally:
        try:
            fcntl.ioctl(output_fd, UI_DEV_DESTROY)
        except OSError:
            pass
        os.close(output_fd)


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, stop)
    try:
        main()
    except KeyboardInterrupt:
        pass
