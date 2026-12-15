#!/usr/bin/env python3
"""Generate original, deterministic audio for Redmond Runaround.

No samples or external sound libraries are used. Re-run from the repository
root with `python3 tools/generate_audio.py` to recreate the WAV assets.
"""
from pathlib import Path
import math
import random
import struct
import wave

RATE = 22050
OUT = Path(__file__).resolve().parents[1] / "assets" / "audio"
OUT.mkdir(parents=True, exist_ok=True)
TAU = math.tau


def write_wav(name, samples):
    peak = max(1.0, max(abs(v) for v in samples))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v / peak)) * 24000)) for v in samples))


def tone(freq, duration, volume=0.35, kind="sine"):
    result = []
    for i in range(int(duration * RATE)):
        t = i / RATE
        phase = TAU * freq * t
        if kind == "square":
            wave_value = 1 if math.sin(phase) >= 0 else -1
        elif kind == "soft_square":
            wave_value = math.sin(phase) + 0.24 * math.sin(phase * 3) + 0.1 * math.sin(phase * 5)
        else:
            wave_value = math.sin(phase)
        attack = min(1.0, t / 0.012)
        release = min(1.0, (duration - t) / 0.06)
        result.append(wave_value * volume * attack * max(0, release))
    return result


def chime(notes, note_length=0.12, volume=0.3):
    result = []
    for note in notes:
        result.extend(tone(note, note_length, volume, "soft_square"))
    return result


# Seamless, soft engine hum made from integer-period harmonics.
engine = []
for i in range(RATE):
    t = i / RATE
    value = sum(amp * math.sin(TAU * (90 * harmonic) * t) for harmonic, amp in [(1, 0.28), (2, 0.1), (3, 0.045), (4, 0.025)])
    engine.append(value)
write_wav("engine", engine)

write_wav("pickup", chime([659.25, 880.0, 1174.66], 0.09, 0.26))
write_wav("success", chime([523.25, 659.25, 783.99, 1046.5, 783.99, 1046.5], 0.15, 0.25))
write_wav("talk", chime([330, 390], 0.065, 0.13))
write_wav("door", chime([145, 105], 0.09, 0.22))
horn = []
for i in range(int(RATE * 0.38)):
    t = i / RATE
    envelope = min(1, t / 0.025) * min(1, (0.38 - t) / 0.07)
    horn.append((math.sin(TAU * 370 * t) + 0.7 * math.sin(TAU * 466 * t)) * 0.22 * envelope)
write_wav("horn", horn)

bell = []
for i in range(int(RATE * 1.2)):
    t = i / RATE
    envelope = min(1, t / 0.008) * math.exp(-t * 3.2)
    bell.append((math.sin(TAU * 740 * t) + 0.45 * math.sin(TAU * 1110 * t) + 0.2 * math.sin(TAU * 1776 * t)) * 0.24 * envelope)
write_wav("bell", bell)

# A 16-second, 120 BPM original loop: two cheerful eight-bar phrases.
beat = 0.5
melody = [
    659.25, 783.99, 880.0, 783.99, 659.25, 523.25, 587.33, 659.25,
    783.99, 880.0, 1046.5, 880.0, 783.99, 659.25, 587.33, 523.25,
    587.33, 659.25, 783.99, 880.0, 783.99, 659.25, 587.33, 523.25,
    440.0, 523.25, 659.25, 587.33, 523.25, 493.88, 523.25, 523.25,
]
chords = [(261.63, 329.63, 392.0), (220.0, 261.63, 329.63), (174.61, 220.0, 261.63), (196.0, 246.94, 392.0)]
music = [0.0] * int(RATE * 16)
for index, freq in enumerate(melody):
    start = int(index * beat * RATE)
    notes = tone(freq, beat * 0.8, 0.11, "soft_square")
    for j, value in enumerate(notes):
        music[start + j] += value
for bar in range(8):
    chord = chords[bar % 4]
    start = int(bar * 2 * RATE)
    for freq in chord:
        notes = tone(freq / 2, 1.9, 0.045, "sine")
        for j, value in enumerate(notes):
            music[start + j] += value
# Gentle synthesized percussion.
rng = random.Random(45105)
for step in range(32):
    start = int(step * beat * RATE)
    for j in range(int(0.055 * RATE)):
        envelope = 1 - j / (0.055 * RATE)
        music[start + j] += rng.uniform(-1, 1) * 0.026 * envelope
write_wav("redmond_loop", music)
print(f"Generated 8 original WAV files in {OUT}")
