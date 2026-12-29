# SPDX-License-Identifier: MIT
# Shows the console in the log each time the test finds no login, and gives up sooner.
import sys
s = open(sys.argv[1]).read()


def r(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)


r("""        if "check: begin" in m.serial():
            break
""", """        if "check: begin" in m.serial():
            break
        picture = m.out / f"try{attempt}.png"
        m.qmp.run("screendump", filename=str(picture), format="png")
        print(f"PICTURE {picture.parent.name} {picture.name}",
              __import__("base64").b64encode(picture.read_bytes()).decode(), flush=True)
    else:
        raise SystemExit("no login on the console")
""")
r('m.wait_serial("^check: end", 1200)', 'm.wait_serial("^check: end", 700)')
open(sys.argv[1], "w").write(s)
