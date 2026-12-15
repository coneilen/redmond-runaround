#!/usr/bin/env python3
"""Synthesize The Great Donut Getaway, a stereo cartoon overture.

Run from any directory with ``python3 tools/generate_intro_audio.py``.
Eighteen bars of 4/4 at 150 BPM. Every instrument and sight-gag cue is
synthesized here; no samples or third-party packages are needed.
"""

from array import array
import math
from pathlib import Path
import random
import sys
import wave

RATE = 44_100
BEAT = 60.0 / 150.0
DURATION = 72 * BEAT
SAMPLE_COUNT = int(RATE * DURATION)
TAU = math.tau
OUTPUT = Path(__file__).resolve().parents[1] / "assets" / "audio" / "intro_theme.wav"
RNG = random.Random(731_905)


def frequency(midi):
    return 440.0 * (2.0 ** ((midi - 69) / 12.0))


class Score:
    def __init__(self):
        self.left = [0.0] * SAMPLE_COUNT
        self.right = [0.0] * SAMPLE_COUNT
        self.pan = 0.0

    def add(self, start, values, gain=1.0):
        first = int(round(start * RATE))
        left = gain * math.sqrt(1 - self.pan)
        right = gain * math.sqrt(1 + self.pan)
        for offset, value in enumerate(values):
            index = first + offset
            if 0 <= index < SAMPLE_COUNT:
                self.left[index] += value * left
                self.right[index] += value * right

    def strings(self, start, duration, midi, gain=0.06):
        """Two slightly detuned desks, with independent bow and vibrato."""
        pan = self.pan
        for side in (-1, 1):
            self.pan = side * 0.66
            hz = frequency(midi) * (1 + side * 0.0029)
            values = []
            for i in range(int(duration * RATE)):
                t = i / RATE
                p = TAU * hz * t + 0.28 * math.sin(TAU * (5.3 + 0.24 * side) * t)
                env = min(1, t / 0.087, (duration - t) / 0.16)
                sound = (math.sin(p) + 0.54 * math.sin(2*p) + 0.32 * math.sin(3*p)
                         + 0.23 * math.sin(4*p) + 0.16 * math.sin(5*p) + 0.1 * math.sin(7*p))
                values.append(sound * env * (0.37 + 0.14 * math.sin(math.pi * t / duration)))
            self.add(start + (0.009 if side > 0 else 0), values, gain)
        self.pan = pan

    def reed(self, start, duration, midi, gain=0.12):
        hz = frequency(midi)
        values = []
        for i in range(int(duration * RATE)):
            t = i / RATE
            p = TAU * hz * t + 0.13 * math.sin(34*t)
            env = min(1, t / 0.014, (duration - t) / 0.055)
            values.append(env * (math.sin(p) + 0.29 * math.sin(3*p) + 0.09 * math.sin(5*p)))
        self.add(start, values, gain)

    def slide(self, start, duration, low, high, gain=0.11, buzz=0.0):
        """Integrated glissando, from a slide whistle to a plunger trombone."""
        values = []
        p = 0.0
        for i in range(int(duration * RATE)):
            u = i / (duration * RATE)
            p += TAU * low * (high / low) ** u / RATE
            env = math.sin(math.pi * u) ** 0.45
            values.append(env * (math.sin(p) + buzz * (math.sin(2*p) + 0.55*math.sin(3*p))))
        self.add(start, values, gain)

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
            phase = phase_step * i + 0.19 * math.sin(32*t) + 0.8 * math.exp(-t*58)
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

    score.strings(0.12, 2.68, 69, 0.086)
    score.strings(0.38, 2.52, 78, 0.072)
    score.strings(0.83, 2.23, 54, 0.104)
    # Each row is one bar: bass, harmony, soloist, eighth-note events.
    # Negative entries extend a note; zeros leave room for a visual punchline.
    bars = [
        (38, (54,57,62), score.brass, [74,-1,69,71,78,-1,76,74]),  # rooftop
        (47, (54,59,62), score.reed,  [71,69,66,62,59,62,66,69]),
        (43, (55,59,62), score.reed,  [71,74,79,-1,83,81,79,74]),  # flying latte
        (45, (55,61,64), score.xylophone, [76,73,69,64,0,0,0,0]),
        (40, (55,59,64), score.reed,  [64,67,71,76,79,83,88,-1]),  # school
        (45, (55,61,64), score.brass, [85,81,76,73,81,-1,0,69]),
        (38, (54,57,62), score.brass, [74,-1,69,71,78,-1,76,74]),  # chase
        (42, (52,58,61), score.reed,  [73,76,78,82,85,82,78,76]),
        (47, (54,59,62), score.reed,  [47,0,54,55,54,0,50,0]),     # toll
        (40, (56,59,62), score.xylophone, [64,68,71,74,80,83,80,74]),
        (45, (55,61,64), score.reed,  [45,-1,0,0,0,0,0,0]),       # stunned pause
        (45, (55,61,64), score.reed,  [57,0,61,64,69,0,73,76]),
        (43, (55,59,62), score.brass, [79,-1,74,76,83,-1,81,79]),  # group rush
        (45, (57,61,64), score.reed,  [76,79,81,85,88,-1,85,81]),
    ]
    for bar, (root, chord, solo, notes) in enumerate(bars):
        start = (bar + 2) * 4 * BEAT
        quiet = bar in (3, 8, 10, 11)
        chase = bar in (6, 7, 12, 13)
        score.pan = -0.24 if solo == score.reed else 0.23
        for step, note in enumerate(notes):
            if note <= 0:
                continue
            t = start + step * BEAT / 2
            length = 0.41 if notes[step+1:step+2] == [-1] else 0.19
            solo(t, length, note, 0.19 if solo == score.brass else 0.115)
            if chase:
                score.xylophone(t, 0.32, note, 0.08)
            if not quiet and step in (0, 4):
                score.glock(t, 0.55, note + 12, 0.04)
        if bar == 10:
            continue
        score.pan = 0.0
        for beat in range(2 if bar == 3 else 4):
            t = start + BEAT * beat
            score.pizzicato(t, 0.32, root + [0, 12, 7, 12][beat], 0.22)
            if not quiet:
                if beat % 2:
                    score.snare(t, 0.10)
                else:
                    score.kick(t, 0.18)
                score.hat(t + 0.2, 0.024)
            if chase:
                score.strings(t + 0.19, 0.21, chord[beat % 3] + 12, 0.108)
        if not quiet:
            score.strings(start, 1.6, chord[0], 0.072)
            score.strings(start, 1.6, chord[2], 0.06)
            for note in chord:
                for offset in (0.2, 0.6, 1.18):
                    score.brass(start + offset, 0.21, note, 0.072)

    # Foley is part of the same render: skipping cannot leave a stray sound.
    score.pan = 0.0
    score.cloud_whoosh(2.72, 1.28, 0.066)
    score.slide(4.42, 0.78, 1060, 117)
    score.kick(5.2, 0.37)
    score.cymbal(5.2, 0.76, 0.08)
    score.slide(5.22, 0.3, 92, 360, 0.16, 0.6)
    score.cloud_whoosh(6.78, 0.8, 0.11)
    score.slide(7.2, 0.77, 505, 1600, 0.064)
    score.slide(8.04, 0.76, 1600, 505, 0.064)
    score.glock(8.8, 0.75, 89, 0.18)
    score.xylophone(8.81, 0.29, 56, 0.21)
    score.slide(10.04, 0.75, 243, 985, 0.075)
    score.cymbal(11.6, 0.8, 0.065)
    for note in (62, 66, 69, 74):
        score.brass(11.6, 0.58, note, 0.106)
    for t in (13.24, 13.51):
        score.slide(t, 0.21, 387, 354, 0.105, 0.66)
        score.slide(t, 0.21, 484, 443, 0.085, 0.66)
    for i in range(8):
        score.pizzicato(14.52 + 0.18*i, 0.145, 48 + 7*(i%2), 0.19)
    score.slide(17.73, 0.65, 303, 1320, 0.08)
    score.slide(18.45, 0.75, 1320, 85, 0.09)
    score.kick(19.2, 0.37)
    score.slide(19.21, 0.69, 180, 61, 0.21, 0.68)
    score.snare(20.46, 0.16)
    for i, note in enumerate((83, 88)):
        score.glock(20.61 + i*0.12, 0.78, note, 0.13)
    # Camera timer, one very late arrival, shutter and a big D6/9 button.
    for i in range(3):
        score.reed(24.0 + i*0.8, 0.11, 93, 0.077)
    for i in range(12):
        score.snare(25.6 + i*0.085, 0.022 + 0.007*i)
    score.slide(25.95, 0.84, 190, 938, 0.13, 0.22)
    score.snare(26.8, 0.35)
    score.hat(26.86, 0.17, True)
    for note in (38, 50, 57, 62, 66, 71, 76, 81):
        score.brass(27.2, 0.94, note, 0.117)
        score.strings(27.2, 1.37, note, 0.054)
    score.kick(27.2, 0.28)
    score.cymbal(27.2, 1.2, 0.095)
    score.glock(27.2, 1.36, 90, 0.122)
    score.pizzicato(28.25, 0.38, 38, 0.31)

    # Cross-feed the hall's early reflections and normalize both sides together.
    for i in range(SAMPLE_COUNT - 1, 3800, -1):
        score.left[i] += 0.15*score.right[i-1521] + 0.08*score.left[i-3271]
        score.right[i] += 0.13*score.left[i-2003] + 0.09*score.right[i-3800]
    peak = max(max(map(abs, score.left)), max(map(abs, score.right)))
    scale = 0.94 / max(peak, 1.0e-9)
    pcm = array("h")
    fade_samples = int(0.14 * RATE)
    for index, frame in enumerate(zip(score.left, score.right)):
        fade = min(1.0, index / (0.012 * RATE), (SAMPLE_COUNT-index) / fade_samples)
        for value in frame:
            master = math.tanh(value * scale * 1.45) / math.tanh(1.45)
            pcm.append(round(master * fade * 32760.0))
    if sys.byteorder != "little":
        pcm.byteswap()
    return pcm


def main():
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    pcm = compose()
    with wave.open(str(OUTPUT), "wb") as wav:
        wav.setnchannels(2)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(pcm.tobytes())
    print(f"Generated {OUTPUT} | {DURATION:.3f}s | {RATE} Hz | stereo | 16-bit PCM")


if __name__ == "__main__":
    main()
