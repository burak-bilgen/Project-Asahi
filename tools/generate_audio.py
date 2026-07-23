#!/usr/bin/env python3
"""Synthesizes Project Asahi's audio placeholders with the standard library.

Everything here is project-owned signal math: no samples, no third-party
audio. Ambience loops are crossfaded seamless; SFX are short envelopes.

Usage: tools/.venv/bin/python tools/generate_audio.py
"""
import math
import random
import struct
import wave
from pathlib import Path

SR = 22050
ROOT = Path(__file__).resolve().parent.parent
OUT_AMBIENCE = ROOT / "assets" / "audio" / "ambience"
OUT_SFX = ROOT / "assets" / "audio" / "sfx"


def write_wav(path: Path, samples: list) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(SR)
        frames = b"".join(struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples)
        handle.writeframes(frames)


def lowpass(samples: list, alpha: float) -> list:
    out, prev = [], 0.0
    for sample in samples:
        prev += alpha * (sample - prev)
        out.append(prev)
    return out


def loopify(samples: list, fade: int = SR // 2) -> list:
    total = len(samples)
    for k in range(fade):
        weight = k / fade
        samples[k] = samples[k] * weight + samples[total - fade + k] * (1.0 - weight)
    return samples[:total - fade]


def sine(freq: float, seconds: float) -> list:
    count = int(SR * seconds)
    return [math.sin(2.0 * math.pi * freq * i / SR) for i in range(count)]


def envelope(samples: list, attack: float = 0.02, release: float = 0.3) -> list:
    count = len(samples)
    attack_n = max(1, int(count * attack))
    release_n = max(1, int(count * release))
    out = []
    for i, sample in enumerate(samples):
        gain = min(1.0, i / attack_n) * min(1.0, (count - i) / release_n)
        out.append(sample * gain)
    return out


def noise(rng: random.Random, seconds: float) -> list:
    return [rng.uniform(-1.0, 1.0) for _ in range(int(SR * seconds))]


# ---------------------------------------------------------------------------
def shore_ambience(rng: random.Random) -> list:
    seconds = 8
    raw = noise(rng, seconds)
    out = []
    for i, sample in enumerate(raw):
        t = i / SR
        swell = 0.5 + 0.5 * math.sin(2.0 * math.pi * t / 6.0)
        out.append(sample * (0.2 + 0.45 * swell))
    return [s * 0.8 for s in loopify(lowpass(out, 0.08))]


def wind_ambience(rng: random.Random) -> list:
    seconds = 8
    raw = noise(rng, seconds)
    out = []
    for i, sample in enumerate(raw):
        t = i / SR
        gust = 0.6 + 0.4 * math.sin(2.0 * math.pi * t / 5.0 + 1.3)
        out.append(sample * 0.3 * gust)
    return [s * 0.7 for s in loopify(lowpass(out, 0.03))]


def rain_ambience(rng: random.Random) -> list:
    seconds = 6
    raw = noise(rng, seconds)
    smoothed = lowpass(raw, 0.5)
    # subtract a slower curve to keep the patter bright
    slow = lowpass(raw, 0.05)
    out = [(a - b * 0.6) * 0.5 for a, b in zip(smoothed, slow)]
    return loopify(out)


def footstep(rng: random.Random) -> list:
    raw = lowpass(noise(rng, 0.11), 0.25)
    return [s * 0.7 for s in envelope(raw, 0.05, 0.7)]


def ui_confirm(rng: random.Random) -> list:
    count = int(SR * 0.12)
    out = []
    for i in range(count):
        t = i / count
        freq = 660.0 + 440.0 * t
        out.append(math.sin(2.0 * math.pi * freq * i / SR) * 0.5)
    return envelope(out, 0.1, 0.6)


def job_complete(rng: random.Random) -> list:
    out = []
    for freq in (523.25, 659.25, 783.99):
        out.extend(sine(freq, 0.22))
        out.extend([0.0] * int(SR * 0.03))
    return [s * 0.55 for s in envelope(out, 0.01, 0.35)]


def pickup(rng: random.Random) -> list:
    count = int(SR * 0.16)
    out = []
    for i in range(count):
        t = i / count
        freq = 300.0 + 500.0 * t
        out.append(math.copysign(1.0, math.sin(2.0 * math.pi * freq * i / SR)) * (1.0 - t) * 0.35)
    return envelope(out, 0.05, 0.5)


def purchase(rng: random.Random) -> list:
    out = []
    for freq in (1568.0, 2093.0):
        out.extend(sine(freq, 0.09))
        out.extend([0.0] * int(SR * 0.04))
    return [s * 0.4 for s in envelope(out, 0.02, 0.5)]


def sleep(rng: random.Random) -> list:
    out = []
    for freq in (392.0, 329.63, 261.63, 196.0):
        out.extend(sine(freq, 0.32))
        out.extend([0.0] * int(SR * 0.05))
    return [s * 0.45 for s in envelope(out, 0.02, 0.4)]


def main() -> None:
    jobs = {
        OUT_AMBIENCE / "shore.wav": shore_ambience,
        OUT_AMBIENCE / "wind.wav": wind_ambience,
        OUT_AMBIENCE / "rain.wav": rain_ambience,
        OUT_SFX / "footstep.wav": footstep,
        OUT_SFX / "ui_confirm.wav": ui_confirm,
        OUT_SFX / "job_complete.wav": job_complete,
        OUT_SFX / "pickup.wav": pickup,
        OUT_SFX / "purchase.wav": purchase,
        OUT_SFX / "sleep.wav": sleep,
    }
    for path, builder in jobs.items():
        rng = random.Random(f"asahi-audio-{path.stem}")
        write_wav(path, builder(rng))
        print(f"wrote {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
