#!/usr/bin/env python3
"""Render the full orchestra arrangement offline. See README for dependencies."""

from pathlib import Path

import numpy as np
import soundfile as sf
from scipy import ndimage

from orchestra import Orchestra, RATE
from romp_score import arrange

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / 'assets/audio/intro_theme.wav'
BEAT = 60 / 174
FRAMES = round(128 * BEAT * RATE)


def master(stereo):
    """Linked dynamics: rein in the loudest tutti chords without pumping the room."""
    power = np.mean(stereo**2, axis=1)
    rms = np.sqrt(np.maximum(0, ndimage.uniform_filter1d(power, int(.25*RATE))))
    stereo *= (1 / np.maximum(1, rms/1.45)**.55)[:, None]
    stereo *= .126 / np.sqrt(np.mean(stereo**2))
    # Limit short percussion transients with a smooth lookahead on both ears.
    peak = ndimage.maximum_filter1d(np.max(np.abs(stereo), axis=1), int(.07*RATE))
    gain = ndimage.uniform_filter1d(.88 / np.maximum(.88, peak), int(.045*RATE))
    stereo *= gain[:, None]
    fade = int(.16 * RATE)
    stereo[-fade:] *= np.linspace(1, 0, fade)[:, None]
    if not np.isfinite(stereo).all() or np.max(np.abs(stereo)) >= 1:
        raise ValueError('Invalid or clipped master')
    return stereo


def main():
    orchestra = Orchestra(BEAT, FRAMES)
    arrange(orchestra)
    audio = master(orchestra.hall())
    sf.write(OUTPUT, audio, RATE, subtype='PCM_16')
    print(f'{OUTPUT}: {FRAMES/RATE:.3f}s stereo, {RATE} Hz')


if __name__ == '__main__':
    main()
