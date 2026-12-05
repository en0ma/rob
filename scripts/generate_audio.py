"""Generate original mono PCM sound design drafts; no samples or dependencies."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 24000
OUT = Path(__file__).resolve().parents[1] / "build" / "audio"


def write(name, samples):
    peak = max(abs(x) for x in samples)
    assert 0 < peak < 10 and all(math.isfinite(x) for x in samples)
    pcm = [round(x * 0.75 / peak * 32767) for x in samples]
    with wave.open(str(OUT / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack("<" + "h" * len(pcm), *pcm))
    with wave.open(str(OUT / (name + ".wav")), "rb") as stream:
        assert stream.getnchannels() == 1 and stream.getframerate() == RATE
        assert stream.getnframes() == len(samples)
    print(f"PASS: {name}: {len(samples)/RATE:.2f}s, peak {max(map(abs, pcm))}")


def bell(t, frequency, decay):
    if t < 0:
        return 0.0
    attack = min(t / 0.018, 1)
    return attack * math.exp(-t * decay) * (
        0.7 * math.sin(math.tau * frequency * t)
        + 0.23 * math.sin(math.tau * frequency * 2.41 * t)
        + 0.07 * math.sin(math.tau * frequency * 3.83 * t)
    )


def chime(name, notes, length):
    samples = []
    for i in range(round(RATE * length)):
        t = i / RATE
        tail = min(1, (length - t) / 0.08)
        samples.append(tail * sum(bell(t-start, freq, decay) for start, freq, decay in notes))
    write(name, samples)


def wind():
    length = 12
    rng = random.Random(913)
    # Integer-frequency Fourier components make a repeatable seamless loop.
    bands = [(rng.randint(70, 1800), rng.random() * math.tau) for _ in range(48)]
    samples = []
    for i in range(RATE * length):
        t = i / RATE
        envelope = 0.65 + 0.2 * math.sin(math.tau * t / length)
        value = sum(math.sin(math.tau * k * t / length + p) / math.sqrt(k) for k, p in bands)
        samples.append(envelope * value)
    write("island_wind", samples)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    chime("restoration", [(0, 392, 3.0), (0.13, 523.25, 2.8), (0.28, 659.25, 2.5)], 2.5)
    chime("archive", [(0, 293.66, 2.1), (0.2, 440, 2.2), (0.5, 587.33, 2.1)], 3.5)
    chime("watcher_warning", [(0, 164.81, 5), (0.3, 174.61, 5), (0.6, 164.81, 5)], 1.25)
    wind()
