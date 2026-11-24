#!/data/data/com.termux/files/usr/bin/python
"""test-serve.py — prove `serve`'s status block survives terminal resizes.

It runs `serve` inside a real pseudo-terminal, resizes that pty to several
widths (which makes the kernel deliver SIGWINCH, exactly like dragging the
window), and feeds the raw bytes serve emits through a miniature terminal
emulator — the same way a real terminal would interpret them. Then it checks the
reported bug is gone:

  * every repaint starts from the home position (no drift down the screen);
  * no line "staircases" — every line begins at column 0, not creeping right;
  * no visible line is wider than the terminal;
  * the links are actually present.

Usage:  python test-serve.py           # offline test (local serve)
Exit code 0 = all passed, 1 = a check failed.
"""
import pty, os, sys, re, fcntl, termios, struct, time, signal, select, tempfile

PORT = 8711
SGR = re.compile(r'\x1b\[[0-9;]*m')

class Term:
    """Just enough VT100 to catch drift/staircase: home, clear, CR, LF, text."""
    def __init__(self, rows, cols):
        self.rows, self.cols = rows, cols
        self.grid = {}
        self.r = self.c = 0
        self.max_c = 0
    def feed(self, data):
        i, n = 0, len(data)
        while i < n:
            ch = data[i]
            if ch == '\x1b':
                m = re.match(r'\x1b\[([0-9;]*)([A-Za-z])', data[i:])
                if m:
                    params, cmd = m.group(1), m.group(2)
                    if cmd == 'H':                       # cursor home / move
                        a = [int(x) for x in params.split(';') if x] or [1, 1]
                        self.r = (a[0] - 1) if a else 0
                        self.c = (a[1] - 1) if len(a) > 1 else 0
                    elif cmd == 'J':                     # clear screen
                        if params in ('2', '3'):
                            self.grid = {}
                        elif params in ('', '0'):        # clear to end
                            for (rr, cc) in list(self.grid):
                                if rr > self.r or (rr == self.r and cc >= self.c):
                                    del self.grid[(rr, cc)]
                    # SGR 'm' and anything else: ignored (no cursor effect)
                    i += m.end()
                    continue
                i += 1
                continue
            if ch == '\r':
                self.c = 0
            elif ch == '\n':
                self.r += 1                              # LF does NOT reset column
            elif ch == '\t':
                self.c += 4
            else:
                self.grid[(self.r, self.c)] = ch
                self.c += 1
                self.max_c = max(self.max_c, self.c)
            i += 1
    def lines(self):
        if not self.grid:
            return []
        maxr = max(r for r, _ in self.grid)
        out = []
        for r in range(0, maxr + 1):
            cols = [c for (rr, c) in self.grid if rr == r]
            if not cols:
                out.append((r, -1, "")); continue
            lo, hi = min(cols), max(cols)
            s = "".join(self.grid.get((r, c), " ") for c in range(0, hi + 1))
            out.append((r, lo, s))
        return out


def set_winsize(fd, rows, cols):
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))


def drain(fd, seconds):
    out, end = "", time.time() + seconds
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.2)
        if r:
            try:
                d = os.read(fd, 65536)
            except OSError:
                break
            if not d:
                break
            out += d.decode("utf-8", "replace")
    return out


def check(sizebytes, rows, cols):
    """Return (ok, problems[]) for one resize's output."""
    t = Term(rows, cols)
    t.feed(sizebytes)
    lines = t.lines()
    probs = []
    content = [(r, lo, s) for (r, lo, s) in lines if s.strip()]
    if not content:
        return False, ["no content drawn"]
    # 1) block starts at the very top (row 0 or 1) — no downward drift
    first_row = content[0][0]
    if first_row > 1:
        probs.append(f"block starts at row {first_row} (drifted down)")
    # 2) no staircase: every content line starts at column 0 or 2 (our indents),
    #    never creeping rightward
    bad_cols = sorted({lo for (_, lo, _) in content if lo not in (0, 2)})
    if bad_cols:
        probs.append(f"lines start at unexpected columns {bad_cols} (staircase/offset)")
    # 3) nothing wider than the terminal
    toowide = [(r, len(s)) for (r, _, s) in content if len(s) > cols]
    if toowide:
        probs.append(f"line(s) exceed width {cols}: {toowide}")
    # 4) the local URL must be visible
    joined = "\n".join(s for (_, _, s) in content)
    if f":{PORT}/" not in joined:
        probs.append("expected URL not found in output")
    return (not probs), probs


def main():
    site = tempfile.mkdtemp(prefix="serve-test-")
    with open(os.path.join(site, "index.html"), "w") as f:
        f.write("<!doctype html><title>t</title><body>hi</body>")
    serve = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "bin", "serve")

    pid, fd = pty.fork()
    if pid == 0:
        os.execvp("python", ["python", "-u", serve, site, "-n", "--no-qr", str(PORT)])
        os._exit(127)

    sizes = [(24, 80), (24, 40), (24, 120), (30, 54), (20, 32), (40, 100)]
    allok = True
    try:
        set_winsize(fd, *sizes[0])
        time.sleep(1.2)
        first = drain(fd, 0.8)
        results = [("initial %dx%d" % (sizes[0][1], sizes[0][0]), check(first, sizes[0][0], sizes[0][1]))]
        for rows, cols in sizes[1:]:
            set_winsize(fd, rows, cols)
            os.kill(pid, signal.SIGWINCH)
            data = drain(fd, 0.8)
            results.append(("resize %dx%d" % (cols, rows), check(data, rows, cols)))
    finally:
        try: os.kill(pid, signal.SIGTERM)
        except OSError: pass
        try: os.waitpid(pid, 0)
        except OSError: pass

    print("─" * 56)
    for label, (ok, probs) in results:
        print(f"  {'✓ PASS' if ok else '✗ FAIL'}  {label}")
        for p in probs:
            print(f"           → {p}"); allok = False
    print("─" * 56)
    print("ALL PASSED ✓" if allok else "SOME CHECKS FAILED ✗")
    sys.exit(0 if allok else 1)


if __name__ == "__main__":
    main()
