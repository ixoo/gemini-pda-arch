# SPDX-License-Identifier: MIT
# The keys that switch to the text console are pressed at each try, not once: a busy desktop can miss them.
import sys
s = open(sys.argv[1]).read()
a = """        if attempt:
            m.key("ctrl-c")"""
assert s.count(a) == 1
s = s.replace(a, """        if attempt:
            print("no login at try", attempt, "- colours on the screen:", colours(m.screen()), flush=True)
            m.key("ctrl-alt-tab" if desktop else "ctrl-alt-2")
            time.sleep(3)
            m.key("ctrl-c")""")
open(sys.argv[1], "w").write(s)
