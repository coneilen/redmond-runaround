#!/usr/bin/env python3
"""Compile Quirky Cartoon Romp to MIDI and render the game's stereo opening."""

from array import array
import argparse
import math
from pathlib import Path
import random
import subprocess
import sys
import wave

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
ABC = Path(__file__).with_name("quirky_cartoon_romp.abc")
MIDI = BUILD / "Quirky-Cartoon-Romp.mid"
RENDER = BUILD / "Quirky-Cartoon-Romp.wav"
OUTPUT = ROOT / "assets/audio/intro_theme.wav"
RATE = 44100
BEAT = 60 / 174
# The 3/4 and 5/4 bars cancel each other out.
FRAMES = round(128 * BEAT * RATE)


def compile_score(soundfont):
    BUILD.mkdir(exist_ok=True)
    (BUILD / ".gdignore").touch()
    subprocess.run(["abc2midi", ABC, "-Werror", "-o", MIDI], check=True)
    subprocess.run([
        "fluidsynth", "-ni", "-F", RENDER, "-T", "wav", "-O", "s16", "-r", str(RATE),
        "-g", "0.48", "-C", "no", "-o", "synth.reverb.level=0.15", soundfont, MIDI,
    ], check=True)


def foley():
    """Short, original effects keyed to the beats of the picture edit."""
    effects = array("f", [0]) * FRAMES
    rng = random.Random(731905)

    def cue(beat, beats, start_hz, end_hz, level, buzz=0.0):
        offset = round(beat * BEAT * RATE)
        count = round(beats * BEAT * RATE)
        phase = 0.0
        for i in range(count):
            u = i / count
            if start_hz:
                phase += math.tau * start_hz * (end_hz / start_hz) ** u / RATE
                sound = math.sin(phase) + buzz * math.sin(2 * phase)
            else:
                sound = rng.uniform(-1, 1)
            effects[offset + i] += level * math.sin(math.pi * u) * sound

    cue(10, 4, 0, 0, 0.011)              # Dive through the clouds
    cue(18, 4, 1060, 117, 0.056)         # Donut falls, then rebounds
    cue(22, 0.9, 88, 324, 0.10, 0.53)
    cue(31, 2, 0, 0, 0.024)
    cue(32, 4, 505, 1580, 0.029)        # Zeke's coffee
    cue(36, 4, 1580, 505, 0.029)
    cue(40, 0.49, 690, 305, 0.058, 0.36)
    for beat in (65, 66):               # Red Comet horn
        cue(beat, 0.59, 387, 354, 0.046, 0.66)
        cue(beat, 0.59, 484, 443, 0.043, 0.66)
    cue(88, 4, 302, 1230, 0.036)
    cue(92, 4, 1230, 85, 0.04)
    cue(96, 1.6, 179, 61, 0.084, 0.7)   # The boss gets a new belt
    cue(100.5, 0.23, 0, 0, 0.047)
    for beat in (114, 117, 120):        # Photo countdown, leap and shutter
        cue(beat, 0.26, 1760, 1760, 0.037)
    cue(120.75, 2.25, 190, 938, 0.051)
    cue(123, 0.15, 0, 0, 0.16)
    cue(123.22, 0.22, 0, 0, 0.11)
    return effects


def master():
    # FluidSynth appends a variable release tail. Keep exactly the scored rest
    # after the bar-32 stinger so that Godot can cut cleanly to the menu.
    with wave.open(str(RENDER), "rb") as src:
        if src.getparams()[:3] != (2, 2, RATE) or src.getnframes() < FRAMES:
            raise ValueError("Expected a complete stereo, 16-bit, 44.1 kHz render")
        pcm = array("h", src.readframes(FRAMES))
    if sys.byteorder != "little":
        pcm.byteswap()
    if max(map(abs, pcm)) >= 32767:
        raise ValueError("SoundFont render clipped; reduce FluidSynth gain")
    effects = foley()
    for i, sample in enumerate(pcm):
        frame = i // 2
        fade = min(1, (FRAMES - frame) / (0.15 * RATE))
        value = sample / 32768 + effects[frame]
        pcm[i] = round(31300 * fade * math.tanh(2.65 * value))
    if sys.byteorder != "little":
        pcm.byteswap()
    with wave.open(str(OUTPUT), "wb") as out:
        out.setparams((2, 2, RATE, 0, "NONE", "not compressed"))
        out.writeframes(pcm.tobytes())
    print(f"{OUTPUT}: {FRAMES/RATE:.3f}s stereo, {RATE} Hz")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("soundfont", nargs="?", type=Path, default=BUILD / "GeneralUser-GS.sf2")
    args = parser.parse_args()
    if not args.soundfont.is_file():
        parser.error("Provide the GeneralUser-GS.sf2 path (see README.md)")
    compile_score(args.soundfont)
    master()
