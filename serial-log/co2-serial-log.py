#!/usr/bin/env python3
"""Copy the office CO2 node's USB serial log to stdout, for journald on axp-rpi.

Waits for the port when the node is gone (unplugged, or in deep sleep) and opens it
again when it comes back. Read it with: journalctl -u co2-serial-log
"""
import glob
import re
import sys
import time

import serial

PORT_GLOB = "/dev/serial/by-id/usb-Espressif*"
# ESPHome colours its log lines; journald stores a line with ESC in it as a blob.
ANSI = re.compile(rb"\x1b\[[0-9;]*m")


def main():
    waiting = False
    while True:
        ports = [sys.argv[1]] if len(sys.argv) > 1 else sorted(glob.glob(PORT_GLOB))
        if not ports or not glob.glob(ports[0]):
            if not waiting:
                print("Waiting for the node's USB port", flush=True)
                waiting = True
            time.sleep(2)
            continue
        waiting = False
        try:
            # DTR and RTS stay as the kernel set them at open (both on). Setting them one
            # at a time can pass through RTS on + DTR off, which resets the ESP32-C6.
            with serial.Serial(ports[0], 115200) as port:
                print(f"Connected: {ports[0]}", flush=True)
                while True:
                    line = ANSI.sub(b"", port.readline()).decode("utf-8", "replace").rstrip()
                    if line:
                        print(line, flush=True)
        except (serial.SerialException, OSError) as err:
            print(f"Port lost: {err}", flush=True)
            time.sleep(2)


if __name__ == "__main__":
    main()
