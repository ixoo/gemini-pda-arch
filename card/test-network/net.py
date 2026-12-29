"""Answers router solicitations on an interface, as a router with PREFIX. A TUN device named wwan0
stands for the modem's: no link layer, point to point, no ARP."""
import fcntl, ipaddress, os, socket, struct, sys, threading, time
def csum(b):
    b += b"\0" * (len(b) % 2); s = sum(struct.unpack(f"!{len(b)//2}H", b))
    while s >> 16: s = (s & 0xffff) + (s >> 16)
    return ~s & 0xffff
def ra(prefix, src, life=1800, pref=0):
    n = ipaddress.ip_network(prefix)
    body = struct.pack("!BBHBBHII", 134, 0, 0, 64, pref << 3, life, 0, 0)
    body += struct.pack("!BBBBIII", 3, 4, 64, 0xc0, 7200, 3600, 0) + n.network_address.packed
    dst = ipaddress.ip_address("ff02::1").packed; s = ipaddress.ip_address(src).packed
    c = csum(s + dst + struct.pack("!II", len(body), 58) + body)
    body = body[:2] + struct.pack("!H", c) + body[4:]
    return struct.pack("!IHBB", 6 << 28, len(body), 58, 255) + s + dst + body
mode, name, prefix = sys.argv[1:4]
if mode == "tun":
    fd = os.open("/dev/net/tun", os.O_RDWR)
    fcntl.ioctl(fd, 0x400454ca, struct.pack("16sH", name.encode(), 0x1001))
    print("ready", flush=True)
    while True:
        p = os.read(fd, 2000)
        if p[0] >> 4 == 6 and p[6] == 58 and p[40] == 133:
            print("RS on", name, "from", ipaddress.ip_address(p[8:24]), flush=True)
            os.write(fd, ra(prefix, "fe80::1"))
        elif p[0] >> 4 == 6 and p[6] != 58 or p[0] >> 4 == 4:
            print("packet on", name, "v%d" % (p[0] >> 4), flush=True)
else:
    s = socket.socket(socket.AF_PACKET, socket.SOCK_RAW, socket.htons(0x86dd)); s.bind((name, 0x86dd))
    mac = s.getsockname()[4]
    def send(): s.send(bytes.fromhex("333300000001") + mac + b"\x86\xdd" + ra(prefix, "fe80::2"))
    while True:
        p = s.recv(2000)
        if p[20] == 58 and p[54] == 133: print("RS on", name, flush=True); send()
