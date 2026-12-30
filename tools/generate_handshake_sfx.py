"""Original, quiet handshake Foley. No external recordings required."""
import math, random, struct, wave
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "assets" / "sfx" / "handshake"
OUT.mkdir(parents=True, exist_ok=True)
RATE = 44100

def render(name, duration, seed, kind):
    rng = random.Random(seed)
    low = mid = 0.0
    samples = []
    for i in range(round(RATE * duration)):
        t = i / RATE
        u = t / duration
        noise = rng.uniform(-1, 1)
        low += 0.035 * (noise - low)
        mid += 0.26 * (noise - mid)
        band = mid - low
        if kind == "contact":
            # A soft skin transient followed by a short, muffled friction tail.
            envelope = (1 - math.exp(-t * 1800)) * math.exp(-t * 62)
            sound = envelope * (0.65 * band + 0.35 * low)
            sound += 0.20 * math.sin(2 * math.pi * 185 * t) * (1-math.exp(-t*900)) * math.exp(-t*90)
        else:
            # Broad, slowly changing fabric/friction envelope.
            envelope = math.sin(math.pi * u) ** 2
            sound = envelope * (0.62 * band + 0.15 * low)
        edge = min(1.0, t / 0.003, (duration-t) / 0.012)
        samples.append(sound * max(0, edge))
    peak = max(abs(x) for x in samples) or 1
    level = 0.22 if kind == "contact" else 0.075
    pcm = [int(max(-1, min(1, x / peak * level)) * 32767) for x in samples]
    with wave.open(str(OUT / (name + ".wav")), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
        f.writeframes(struct.pack("<" + "h" * len(pcm), *pcm))

render("contact", 0.18, 417, "contact")
render("fabric", 0.28, 418, "friction")
render("movement", 0.22, 419, "friction")
