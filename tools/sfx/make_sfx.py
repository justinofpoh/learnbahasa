#!/usr/bin/env python3
"""Synthesizes the app's sound effects into Bahasa/Sounds as 16-bit mono WAV.

Soft marimba and wood-block tones, made from scratch (no samples, nothing to license).
Kept short and quiet on purpose: they sit under the haptics, never over the voices.
Run:  python3 tools/sfx/make_sfx.py
"""
import math, os, random, struct, wave

RATE = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "Bahasa", "Sounds")


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def mix(into, sound, at):
    start = int(at * RATE)
    if len(into) < start + len(sound):
        into.extend([0.0] * (start + len(sound) - len(into)))
    for i, v in enumerate(sound):
        into[start + i] += v


def marimba(freq, length=0.45, decay=0.14, amp=1.0, bright=0.22):
    """A soft mallet on a wooden bar: fundamental, the bar's 4th partial, and a tiny felt thump."""
    n = int(length * RATE)
    out = []
    rnd = random.Random(int(freq))
    for i in range(n):
        t = i / RATE
        attack = min(1.0, t / 0.003)
        body = math.sin(2 * math.pi * freq * t) * math.exp(-t / decay)
        overtone = bright * math.sin(2 * math.pi * freq * 3.93 * t) * math.exp(-t / (decay * 0.28))
        thump = 0.12 * (rnd.random() * 2 - 1) * math.exp(-t / 0.0025)
        out.append(amp * attack * (body + overtone + thump))
    return out


def wood(freqs, length=0.06, decay=0.012, amp=1.0, noise=0.25):
    """A small wood-block click."""
    n = int(length * RATE)
    rnd = random.Random(7)
    out = []
    for i in range(n):
        t = i / RATE
        tone = sum(math.sin(2 * math.pi * f * t) for f in freqs) / len(freqs)
        click = noise * (rnd.random() * 2 - 1) * math.exp(-t / 0.0015)
        out.append(amp * (tone * math.exp(-t / decay) + click))
    return out


def pop(start=520, end=880, length=0.07, amp=1.0):
    """A soft rising bubble pop."""
    n = int(length * RATE)
    out, phase = [], 0.0
    for i in range(n):
        t = i / RATE
        f = start + (end - start) * (t / length)
        phase += 2 * math.pi * f / RATE
        env = math.sin(math.pi * min(1.0, t / length)) ** 1.5
        out.append(amp * env * math.sin(phase))
    return out


def finish(samples, peak, tail=0.02):
    """Normalise to `peak` (0–1), gentle fade at the end, no clicks."""
    top = max(abs(s) for s in samples) or 1.0
    samples = [s / top * peak for s in samples]
    fade = int(tail * RATE)
    for i in range(1, min(fade, len(samples)) + 1):
        samples[-i] *= (i - 1) / fade
    return samples


def write(name, samples):
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))
    print(f"wrote {name}.wav  {len(samples) / RATE:.2f}s")


NOTE = {"F3": 174.61, "A3": 220.0, "C5": 523.25, "E5": 659.25, "G5": 783.99, "C6": 1046.5, "E6": 1318.5}

# Correct: two rising notes, "ba-ding".
s = silence(0.42)
mix(s, marimba(NOTE["G5"], 0.3, 0.10, 0.8), 0.0)
mix(s, marimba(NOTE["C6"], 0.34, 0.13, 1.0), 0.075)
write("correct", finish(s, 0.32))

# Wrong: two muted, falling low taps. Never a buzzer.
s = silence(0.3)
mix(s, marimba(NOTE["A3"], 0.16, 0.05, 1.0, bright=0.05), 0.0)
mix(s, marimba(NOTE["F3"], 0.18, 0.05, 0.75, bright=0.05), 0.1)
write("wrong", finish(s, 0.26))

# Word tile snapping in, and a softer one sliding out.
write("tile", finish(wood([1750, 3080], 0.05, 0.011), 0.2, tail=0.01))
write("tile-out", finish(wood([1350, 2400], 0.045, 0.009, noise=0.15), 0.12, tail=0.01))

# A chat line landing.
write("bubble", finish(pop(), 0.1, tail=0.01))

# Finishing a lesson or a chat: a short rising arpeggio with a soft shimmer.
s = silence(1.1)
for at, note, amp in [(0.0, "C5", 0.75), (0.085, "E5", 0.8), (0.17, "G5", 0.85), (0.27, "C6", 1.0)]:
    mix(s, marimba(NOTE[note], 0.7, 0.24, amp), at)
mix(s, marimba(NOTE["E6"], 0.8, 0.35, 0.22, bright=0.0), 0.3)
write("finish", finish(s, 0.34, tail=0.08))
