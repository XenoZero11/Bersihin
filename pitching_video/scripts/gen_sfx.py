"""Synthesize clean, modern UI sound effects (stdlib only) -> sfx/*.wav
Peak levels are set between -12 and -15 dBFS so they stay crisp under the VO."""
import math, random, struct, wave, pathlib

SR = 48000
OUT = pathlib.Path(__file__).resolve().parent.parent / "sfx"
OUT.mkdir(exist_ok=True)
random.seed(7)


def write(name, samples, peak_db):
    # remove DC, normalize to target peak, tiny fade-in/out to avoid clicks
    n = len(samples)
    m = sum(samples) / n
    s = [x - m for x in samples]
    fade = int(0.002 * SR)
    for i in range(fade):
        s[i] *= i / fade
        s[n - 1 - i] *= i / fade
    pk = max(abs(x) for x in s) or 1.0
    g = (10 ** (peak_db / 20)) / pk
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = bytearray()
        for x in s:
            v = int(max(-1, min(1, x * g)) * 32767)
            frames += struct.pack("<hh", v, v)
        w.writeframes(bytes(frames))
    print(f"{name}: {n / SR:.2f}s peak {peak_db} dBFS")


def whoosh(dur=0.65):
    n = int(dur * SR)
    out, lp1, lp2, bp = [], 0.0, 0.0, 0.0
    for i in range(n):
        t = i / n
        # bell-shaped envelope peaking ~45%
        env = (math.sin(math.pi * min(1, t / 0.9)) ** 2) * (1 - 0.3 * t)
        # cutoff sweeps up then down -> "air passing by"
        fc = 300 + 3800 * math.sin(math.pi * t) ** 1.5
        a = 1 - math.exp(-2 * math.pi * fc / SR)
        x = random.uniform(-1, 1)
        lp1 += a * (x - lp1)
        lp2 += a * (lp1 - lp2)
        hp = lp2 - bp  # remove rumble
        bp += 0.02 * (lp2 - bp)
        out.append(hp * env)
    return out


def pop(dur=0.14):
    n = int(dur * SR)
    out, ph = [], 0.0
    for i in range(n):
        t = i / SR
        f = 260 + 900 * math.exp(-t * 45)  # fast downward pitch glide
        ph += 2 * math.pi * f / SR
        env = (1 - math.exp(-t * 900)) * math.exp(-t * 32)
        out.append((math.sin(ph) + 0.25 * math.sin(2 * ph)) * env)
    return out


def click(dur=0.06):
    n = int(dur * SR)
    out, lp = [], 0.0
    for i in range(n):
        t = i / SR
        tick = math.sin(2 * math.pi * 3200 * t) * math.exp(-t * 400)
        body = math.sin(2 * math.pi * 1200 * t) * math.exp(-t * 160) * 0.6
        nz = random.uniform(-1, 1) * math.exp(-t * 900) * 0.5
        lp += 0.5 * (nz - lp)
        out.append(tick + body + lp)
    return out


def chime(dur=2.2):
    n = int(dur * SR)
    # bright major arpeggio (E6, G#6, B6, E7) with bell partials, staggered
    notes = [(1318.5, 0.00), (1661.2, 0.07), (1975.5, 0.14), (2637.0, 0.21)]
    out = [0.0] * n
    for f, delay in notes:
        d0 = int(delay * SR)
        for i in range(d0, n):
            t = (i - d0) / SR
            env = (1 - math.exp(-t * 300)) * math.exp(-t * 2.6)
            v = (math.sin(2 * math.pi * f * t)
                 + 0.35 * math.sin(2 * math.pi * f * 2.76 * t) * math.exp(-t * 6)
                 + 0.15 * math.sin(2 * math.pi * f * 5.4 * t) * math.exp(-t * 12))
            out[i] += v * env
    # soft sparkle tail via short feedback delay
    dl = int(0.11 * SR)
    for i in range(dl, n):
        out[i] += 0.28 * out[i - dl]
    return out


write("whoosh.wav", whoosh(), -14)
write("pop.wav", pop(), -12)
write("click.wav", click(), -13)
write("chime.wav", chime(), -12)
