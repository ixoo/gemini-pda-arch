# SPDX-License-Identifier: MIT
"""A stand-in for the modem's AT port, on a pseudo-terminal: made-up SIM, made-up network."""
import os
import pty
import sys
import tty

sys.path.insert(0, "/mnt")
from fake_at import RAKUTEN, FakeAT

at = FakeAT([RAKUTEN])
master, slave = pty.openpty()
tty.setraw(slave)
os.symlink(os.ttyname(slave), sys.argv[1] if len(sys.argv) > 1 else "/dev/wwan0at0")
line = b""
while True:
    line += os.read(master, 1024)
    while b"\r" in line:
        command, line = line.split(b"\r", 1)
        os.write(master, at.command(command.decode())[1].encode())
