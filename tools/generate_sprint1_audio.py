"""Render the original Sprint 1 one-shots using only the Python standard library."""

import argparse
import math
from pathlib import Path
import random
import struct
import wave


RATE = 48_000
TAU = math.tau
OUTPUT = Path(__file__).resolve().parents[1] / "assets/audio/sfx/sprint1"


def envelope(t, length, attack=0.003):
    return min(t / attack, 1.0) * min((length - t) / 0.012, 1.0)


def chirp(t, start, end, length):
    phase = start * t + (end - start) * t * t / (2 * length)
    return math.sin(TAU * phase)


def hit(length, frequency, seed):
    rng = random.Random(seed)
    grit = 0.0
    for frame in range(round(RATE * length)):
        t = frame / RATE
        grit += 0.22 * (rng.uniform(-1.0, 1.0) - grit)
        body = chirp(t, frequency, frequency * 0.55, length) * math.exp(-34 * t)
        edge = chirp(t, 900, 300, length) * math.exp(-75 * t)
        noise = grit * math.exp(-48 * t)
        yield envelope(t, length, 0.0015) * (0.7 * body + 0.24 * edge + 0.65 * noise)


def plucks(length, notes):
    for frame in range(round(RATE * length)):
        t = frame / RATE
        value = 0.0
        for offset, pitch, duration, gain in notes:
            age = t - offset
            if 0 <= age < duration:
                body = math.sin(TAU * pitch * age)
                overtone = 0.24 * math.sin(TAU * pitch * 2 * age) * math.exp(-12 * age)
                value += gain * envelope(age, duration, 0.008) * math.exp(-8 * age) * (
                    body + overtone
                )
        yield value


def tonic():
    length = 0.43
    notes = ((0.01, 274, 0.16, 0.6), (0.09, 418, 0.17, 0.8), (0.17, 548, 0.26, 0.7))
    for frame, tone in enumerate(plucks(length, notes)):
        t = frame / RATE
        bubble = chirp(t, 135, 820, length) * math.sin(TAU * 28 * t) * math.exp(-15 * t)
        yield tone + 0.4 * envelope(t, length) * bubble


def spinner_click(length, pitch, seed):
    rng = random.Random(seed)
    for frame in range(round(RATE * length)):
        t = frame / RATE
        snap = (rng.uniform(-1.0, 1.0) + chirp(t, pitch, pitch * 0.6, length)) * math.exp(
            -105 * t
        )
        yield envelope(t, length, 0.001) * snap


def render(path, samples, peak_db, check):
    samples = list(samples)
    scale = 32767 * 10 ** (peak_db / 20) / max(map(abs, samples))
    pcm = struct.pack(f"<{len(samples)}h", *(round(sample * scale) for sample in samples))
    if check:
        with wave.open(str(path), "rb") as cue:
            assert (cue.getnchannels(), cue.getsampwidth(), cue.getframerate()) == (1, 2, RATE), path
            assert cue.getnframes() == len(samples) and cue.readframes(len(samples)) == pcm, path
    else:
        with wave.open(str(path), "wb") as cue:
            cue.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
            cue.writeframes(pcm)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify the checked-in WAVs")
    check = parser.parse_args().check
    if not check:
        OUTPUT.mkdir(parents=True, exist_ok=True)
    cues = {
        "combat_hit_01": (-10, hit(0.14, 143, 14)),
        "combat_hit_02": (-10, hit(0.15, 119, 15)),
        "combat_hit_03": (-10, hit(0.13, 164, 16)),
        "tonic_use": (-13, tonic()),
        "dungeon_extraction": (
            -11,
            plucks(0.83, ((0, 147, 0.46, 0.9), (0.12, 220, 0.43, 0.8), (0.27, 330, 0.56, 0.75))),
        ),
        "spinner_release": (
            -16,
            plucks(0.17, ((0, 225, 0.095, 0.7), (0.055, 650, 0.115, 1.0))),
        ),
        "spinner_tick_01": (-19, spinner_click(0.039, 1800, 21)),
        "spinner_tick_02": (-19, spinner_click(0.044, 1450, 22)),
        "spinner_success": (
            -13,
            plucks(0.46, ((0, 392, 0.18, 0.9), (0.075, 523, 0.22, 0.8), (0.18, 659, 0.28, 0.85))),
        ),
        "spinner_fail": (
            -13,
            plucks(0.39, ((0, 311, 0.17, 0.95), (0.11, 196, 0.28, 1.0))),
        ),
    }
    for name, (peak_db, samples) in cues.items():
        render(OUTPUT / f"{name}.wav", samples, peak_db, check)
    print(f"{'Verified' if check else 'Rendered'} {len(cues)} mono 48 kHz, 16-bit PCM WAVs.")


if __name__ == "__main__":
    main()
