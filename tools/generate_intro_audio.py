#!/usr/bin/env python3
"""Synthesize Redmond Runaround's original 18-second intro theme.

Run from any directory with ``python3 tools/generate_intro_audio.py``.
The score is a new 132 BPM, eight-bar D-major/B-minor/G-major composition,
not an arrangement of any existing theme. Every sound is synthesized here;
there are no samples, third-party packages, or nondeterministic inputs.
"""

from array import array
import math
from pathlib import Path
import random
import sys
import wave

RATE = 22_050
DURATION = 18.0
SAMPLE_COUNT = int(RATE * DURATION)
BEAT = 60.0 / 132.0
TAU = math.tau
OUTPUT = Path(__file__).resolve().parents[1] / "assets" / "audio" / "intro_theme.wav"
RNG = random.Random(731_905)


def frequency(midi):
    return 440.0 * (2.0 ** ((midi - 69) / 12.0))


class Score:
    def __init__(self):
        self.samples = [0.0] * SAMPLE_COUNT

    def add(self, start, values, gain=1.0):
        first = int(round(start * RATE))
        for offset, value in enumerate(values):
            index = first + offset
            if 0 <= index < SAMPLE_COUNT:
                self.samples[index] += value * gain

    def brass(self, start, duration, midi, gain=0.12):
        """A rounded brass-like additive synth with a quick expressive bite."""
        hz = frequency(midi)
        count = int(duration * RATE)
        phase_step = TAU * hz / RATE
        values = [0.0] * count
        for i in range(count):
            t = i / RATE
            attack = min(1.0, t / 0.018)
            release = min(1.0, (duration - t) / 0.105)
            body = 0.93 + 0.07 * math.exp(-t * 7.0)
            phase = phase_step * i
            tone = (
                math.sin(phase)
                + 0.46 * math.sin(2.0 * phase)
                + 0.24 * math.sin(3.0 * phase)
                + 0.12 * math.sin(4.0 * phase)
                + 0.045 * math.sin(5.0 * phase)
            ) / 1.865
            values[i] = tone * attack * max(0.0, release) * body
        self.add(start, values, gain)

    def glock(self, start, duration, midi, gain=0.10):
        """Long, glassy inharmonic partials for the cloud sparkle."""
        hz = frequency(midi)
        count = int(duration * RATE)
        phase_step = TAU * hz / RATE
        values = [0.0] * count
        for i in range(count):
            t = i / RATE
            phase = phase_step * i
            attack = min(1.0, t / 0.003)
            release = min(1.0, (duration - t) / 0.08)
            tone = (
                math.sin(phase) * math.exp(-t * 3.4)
                + 0.30 * math.sin(2.76 * phase) * math.exp(-t * 5.0)
                + 0.13 * math.sin(5.40 * phase) * math.exp(-t * 7.5)
            )
            values[i] = tone * attack * max(0.0, release)
        self.add(start, values, gain)

    def xylophone(self, start, duration, midi, gain=0.14):
        """A short wooden bar with its bright, non-octave overtones."""
        hz = frequency(midi)
        count = int(duration * RATE)
        phase_step = TAU * hz / RATE
        values = [0.0] * count
        for i in range(count):
            t = i / RATE
            phase = phase_step * i
            attack = min(1.0, t / 0.0025)
            release = min(1.0, (duration - t) / 0.035)
            tone = (
                math.sin(phase) * math.exp(-t * 8.5)
                + 0.27 * math.sin(3.93 * phase) * math.exp(-t * 13.0)
                + 0.09 * math.sin(9.20 * phase) * math.exp(-t * 18.0)
            )
            values[i] = tone * attack * max(0.0, release)
        self.add(start, values, gain)

    def pizzicato(self, start, duration, midi, gain=0.19):
        hz = frequency(midi)
        count = int(duration * RATE)
        phase_step = TAU * hz / RATE
        values = [0.0] * count
        for i in range(count):
            t = i / RATE
            phase = phase_step * i
            attack = min(1.0, t / 0.006)
            release = min(1.0, (duration - t) / 0.045)
            tone = (
                math.sin(phase)
                + 0.37 * math.sin(2.0 * phase)
                + 0.16 * math.sin(3.0 * phase)
                + 0.06 * math.sin(4.0 * phase)
            ) / 1.59
            values[i] = tone * math.exp(-t * 6.3) * attack * max(0.0, release)
        self.add(start, values, gain)

    def kick(self, start, gain=0.25):
        duration = 0.30
        count = int(duration * RATE)
        values = [0.0] * count
        for i in range(count):
            t = i / RATE
            # Integrated exponential pitch drop: 142 Hz to 48 Hz.
            phase = TAU * (48.0 * t + 94.0 * 0.025 * (1.0 - math.exp(-t / 0.025)))
            click = RNG.uniform(-1.0, 1.0) * math.exp(-t * 180.0) * 0.12
            envelope = min(1.0, t / 0.002) * math.exp(-t * 13.0)
            values[i] = (math.sin(phase) + click) * envelope
        self.add(start, values, gain)

    def snare(self, start, gain=0.12):
        duration = 0.20
        count = int(duration * RATE)
        values = [0.0] * count
        previous_noise = 0.0
        for i in range(count):
            t = i / RATE
            noise = RNG.uniform(-1.0, 1.0)
            crisp_noise = noise - previous_noise * 0.72
            previous_noise = noise
            envelope = min(1.0, t / 0.002) * math.exp(-t * 22.0)
            body = math.sin(TAU * 185.0 * t) * math.exp(-t * 28.0) * 0.34
            values[i] = (crisp_noise * 0.62 + body) * envelope
        self.add(start, values, gain)

    def hat(self, start, gain=0.035, open_hat=False):
        duration = 0.15 if open_hat else 0.052
        count = int(duration * RATE)
        values = [0.0] * count
        previous_noise = 0.0
        for i in range(count):
            t = i / RATE
            noise = RNG.uniform(-1.0, 1.0)
            high_noise = noise - previous_noise
            previous_noise = noise
            decay = 25.0 if open_hat else 65.0
            values[i] = high_noise * min(1.0, t / 0.001) * math.exp(-t * decay)
        self.add(start, values, gain)

    def cymbal(self, start, duration=0.75, gain=0.055):
        count = int(duration * RATE)
        values = [0.0] * count
        previous_noise = 0.0
        for i in range(count):
            t = i / RATE
            noise = RNG.uniform(-1.0, 1.0)
            high_noise = noise - previous_noise * 0.88
            previous_noise = noise
            shimmer = 0.18 * math.sin(TAU * 6_137.0 * t) + 0.12 * math.sin(TAU * 8_291.0 * t)
            values[i] = (high_noise * 0.7 + shimmer) * min(1.0, t / 0.004) * math.exp(-t * 5.5)
        self.add(start, values, gain)

    def cloud_whoosh(self, start, duration=1.1, gain=0.04):
        count = int(duration * RATE)
        values = [0.0] * count
        smoothed = 0.0
        for i in range(count):
            t = i / RATE
            noise = RNG.uniform(-1.0, 1.0)
            smoothed = 0.88 * smoothed + 0.12 * noise
            airy = noise - smoothed
            envelope = math.sin(math.pi * t / duration) ** 2
            values[i] = airy * envelope * (0.55 + 0.45 * t / duration)
        self.add(start, values, gain)


def compose():
    score = Score()

    # A brief, upward cloud-logo flourish. The long glock tails leave room for
    # the title while a suspended brass sonority makes the reveal feel broad.
    flourish = [62, 66, 69, 73, 78, 81, 85]
    flourish_times = [0.02, 0.19, 0.36, 0.54, 0.75, 0.96, 1.20]
    for midi, start in zip(flourish, flourish_times):
        score.glock(start, 1.15, midi, 0.085)
    score.cloud_whoosh(0.03, 1.35, 0.038)
    for midi in [50, 57, 62, 66, 69]:
        score.brass(0.86, 1.20, midi, 0.075)
    score.cymbal(0.86, 0.95, 0.025)
    for index, midi in enumerate([78, 81, 85, 90]):
        score.glock(1.67 + index * 0.18, 0.85, midi, 0.058)
    score.cloud_whoosh(2.12, 0.82, 0.027)
    for midi in [62, 66, 69, 74]:
        score.brass(2.55, 0.43, midi, 0.085)
    score.kick(2.78, 0.14)

    # Eight original bars. Melody entries are MIDI notes at eighth-note
    # positions; None is a deliberate syncopated breath. This melody and the
    # D-Bm-G-A / Em-A-G-D harmonic plan were written specifically for this game.
    melody = [
        [74, None, 78, 81, 83, 81, 78, 76],
        [74, 76, 78, None, 83, 81, 78, 74],
        [79, 81, 83, 86, 83, 81, 79, 78],
        [76, 78, 81, None, 85, 83, 81, 78],
        [76, None, 79, 83, 86, 83, 79, 76],
        [81, 83, 85, 88, 85, 83, 81, 79],
        [79, 83, 86, 88, 90, 88, 86, 83],
        [86, 85, 83, 81, 78, 81, 86, 90],
    ]
    chords = [
        (50, [62, 66, 69]),
        (47, [59, 62, 66]),
        (43, [59, 62, 67]),
        (45, [61, 64, 69]),
        (40, [59, 62, 67]),
        (45, [61, 64, 69]),
        (43, [59, 62, 67]),
        (50, [62, 66, 69]),
    ]
    tour_start = 3.0
    for bar in range(8):
        bar_start = tour_start + bar * 4.0 * BEAT
        root, chord = chords[bar]

        # Brass punches on the edges of the beat, alternating with the bass.
        for beat_in_bar, length in [(0.0, 0.42), (1.5, 0.24), (2.5, 0.30)]:
            for chord_note in chord:
                score.brass(bar_start + beat_in_bar * BEAT, length, chord_note, 0.056)
        for beat_in_bar, interval in [(0.0, 0), (0.75, 0), (1.5, 7), (2.0, 12), (2.75, 7), (3.5, 0)]:
            score.pizzicato(bar_start + beat_in_bar * BEAT, 0.40 * BEAT + 0.08, root + interval, 0.19)

        for step, midi in enumerate(melody[bar]):
            if midi is None:
                continue
            note_start = bar_start + step * 0.5 * BEAT
            score.xylophone(note_start, 0.46, midi, 0.145)
            if step in (0, 4, 7):
                score.glock(note_start, 0.64, midi + 12, 0.028)

        # A buoyant kick/snare groove with very light sixteenth-note shaker.
        for beat_in_bar in range(4):
            beat_start = bar_start + beat_in_bar * BEAT
            if beat_in_bar in (0, 2):
                score.kick(beat_start, 0.22 if beat_in_bar == 0 else 0.19)
            else:
                score.snare(beat_start, 0.105)
            score.hat(beat_start, 0.030, beat_in_bar == 3)
            score.hat(beat_start + 0.5 * BEAT, 0.026)
            for subdivision in (0.25, 0.75):
                score.hat(beat_start + subdivision * BEAT, 0.012)
        if bar % 2 == 0:
            score.cymbal(bar_start, 0.68, 0.026)

    # Final unison-button chord, synchronized with the last road/car framing.
    final_hit = tour_start + 7.0 * 4.0 * BEAT + 3.0 * BEAT
    for midi in [50, 57, 62, 66, 69, 74]:
        score.brass(final_hit, 0.76, midi, 0.092)
    score.glock(final_hit, 0.82, 90, 0.065)
    score.kick(final_hit, 0.25)
    score.cymbal(final_hit, 0.83, 0.048)

    # Gentle master saturation and deterministic normalization. A short final
    # fade prevents a tail click while retaining the full 18.000-second file.
    peak = max(abs(value) for value in score.samples)
    scale = 0.94 / max(peak, 1.0e-9)
    pcm = array("h")
    fade_samples = int(0.14 * RATE)
    for index, value in enumerate(score.samples):
        master = math.tanh(value * scale * 1.25) / math.tanh(1.25)
        if index < int(0.012 * RATE):
            master *= index / (0.012 * RATE)
        remaining = SAMPLE_COUNT - index
        if remaining < fade_samples:
            master *= remaining / fade_samples
        pcm.append(int(round(max(-1.0, min(1.0, master)) * 32760.0)))
    if sys.byteorder != "little":
        pcm.byteswap()
    return pcm


def main():
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    pcm = compose()
    with wave.open(str(OUTPUT), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(pcm.tobytes())
    print(f"Generated {OUTPUT} | {DURATION:.3f}s | {RATE} Hz | mono | 16-bit PCM")


if __name__ == "__main__":
    main()
