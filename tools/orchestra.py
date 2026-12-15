"""Offline sample player for the CC0 Versilian Studios Chamber Orchestra 2 CE."""

from concurrent.futures import ThreadPoolExecutor
from functools import lru_cache
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import re
from urllib.parse import quote
from urllib.request import urlopen

import numpy as np
import soundfile as sf
from scipy import signal

COMMIT = '440300901dfe9275fd84e0b7763af1f8443ae62e'
REPO = 'sgossner/VSCO-2-CE'
CACHE = Path(__file__).resolve().parents[1] / 'build' / 'vsco' / COMMIT
RATE = 44100

# Directory, lowest/highest source key, preferred dynamic layer, stereo seat.
# VSCO labels middle C as C3. Keep alternate takes of the short articulations.
SECTIONS = {
    'trumpet': ('Brass/Trumpet/stac', 57, 84, 3, .24),
    'trumpet_long': ('Brass/Trumpet/sus', 60, 84, 3, .22),
    'mute': ('Brass/Trumpet/harmonM-sus', 60, 77, 3, .33),
    'horn': ('Brass/F Horn/stac', 46, 74, 3, -.37),
    'horn_long': ('Brass/F Horn/sus', 46, 74, 3, -.33),
    'bone': ('Brass/Tenor Trombone/stac', 41, 65, 4, .48),
    'bone_long': ('Brass/Tenor Trombone/sus', 41, 65, 3, .45),
    'fall': ('Brass/OldTrombone/Fall', 46, 60, 1, .48),
    'tuba': ('Brass/Tuba/stac', 34, 53, 2, .17),
    'clarinet': ('Woodwinds/Clarinet/stac', 53, 86, 3, .09),
    'clarinet_long': ('Woodwinds/Clarinet/susLong', 58, 86, 3, .09),
    'oboe': ('Woodwinds/Oboe/Stacc', 62, 82, 3, -.24),
    'flute': ('Woodwinds/Flute/stac', 69, 96, 3, -.21),
    'flute_long': ('Woodwinds/Flute/susvib', 69, 91, 1, -.21),
    'piccolo': ('Woodwinds/Piccolo/Stac', 82, 103, 1, -.39),
    'bassoon': ('Woodwinds/Bassoon/stac', 41, 67, 2, .31),
    'violins': ('Strings/Violin Section/Spic', 57, 86, 2, -.61),
    'bow': ('Strings/Violin Section/susVib', 62, 86, 2, -.58),
    'viola_bow': ('Strings/Viola Section/susvib', 52, 72, 2, -.07),
    'cello_bow': ('Strings/Cello Section/susvib', 36, 60, 2, .45),
    'violin_pizz': ('Strings/Violin Section/Pizz', 57, 81, 2, -.54),
    'viola_pizz': ('Strings/Viola Section/pizz', 48, 72, 2, -.11),
    'tremolo': ('Strings/Violin Section/Trem', 62, 86, 2, -.49),
    'violas': ('Strings/Viola Section/spic', 48, 76, 2, -.06),
    'celli': ('Strings/Cello Section/spic', 36, 64, 2, .53),
    'pizz': ('Strings/Cello Section/pizzT', 36, 64, 2, .51),
    'bass': ('Strings/Solo Contrabass/Pizz', 28, 48, 3, .11),
    'harp': ('Strings/Harp', 52, 91, 1, -.7),
    'xylo': ('Percussion/Xylo', 67, 96, 1, .56),
    'bells': ('Percussion/Glock', 79, 103, 1, -.55),
}

DRUMS = {
    'boom': ('Percussion/BDrumNewhit_v6_rr1_Sum.wav', .02),
    'snare': ('Percussion/Snare2-HitSN_v7_rr1_Sum.wav', -.29),
    'tap': ('Percussion/Snare2-HitSN_v5_rr2_Sum.wav', -.28),
    'roll': ('Percussion/Snare2-rollSN_v5_rr1_Sum.wav', -.29),
    'tamb': ('Percussion/Tamb1-Hit_v2_rr1_Sum.wav', .61),
    'triangle': ('Percussion/Triangle3-Hit_v2_rr1_Sum.wav', .55),
    'clack': ('Percussion/Claves1_Hit_v3_rr2_Sum.wav', .39),
    'ratchet': ('Percussion/Ratchet1-Fast_v1_rr1_Sum.wav', .31),
    'crash': ('VSCO 1 Percussion/varMetal/Cymbals/clash/crash_hit_ff_loose.wav', -.44),
    'splash': ('VSCO 1 Percussion/varMetal/Cymbals/susp/susp_hit_softmall_f.wav', .44),
}


def sources():
    CACHE.mkdir(parents=True, exist_ok=True)
    index = CACHE / 'tree.json'
    if not index.exists():
        url = f'https://api.github.com/repos/{REPO}/git/trees/{COMMIT}?recursive=1'
        with urlopen(url, timeout=30) as response:
            index.write_bytes(response.read())
    tree = json.loads(index.read_text())['tree']
    banks = {}
    for instrument, (folder, low, high, dynamic, _) in SECTIONS.items():
        keys = {}
        for item in tree:
            directory, _, name = item['path'].rpartition('/')
            if directory != folder or not name.endswith('.wav'):
                continue
            match = re.search(r'_([A-G])(#?)([0-7])', name)
            if not match:
                continue
            letter, sharp, octave = match.groups()
            key = 24 + 12*int(octave) + 'C D EF G A B'.index(letter) + bool(sharp)
            if instrument == 'harp':  # This session labels middle C as C4.
                key -= 12
            if low <= key <= high:
                vel = re.search(r'_v(\d+)', name)
                layer = int(vel[1]) if vel else 1
                keys.setdefault(key, {}).setdefault(layer, []).append(item['path'])
        if not keys:
            raise ValueError(f'No samples for {instrument}')
        banks[instrument] = {k: v[min(v, key=lambda d: abs(d-dynamic))][:2] for k, v in keys.items()}
    return banks, {item['path']: item['sha'] for item in tree}


def download():
    banks, hashes = sources()
    paths = {path for keys in banks.values() for takes in keys.values() for path in takes}
    paths.update(path for path, _ in DRUMS.values())

    def fetch(path):
        target = CACHE / path
        if target.exists():
            return
        url = f'https://raw.githubusercontent.com/{REPO}/{COMMIT}/{quote(path)}'
        for attempt in range(3):
            try:
                with urlopen(url, timeout=45) as response:
                    data = response.read()
                if hashlib.sha1(f'blob {len(data)}\0'.encode() + data).hexdigest() != hashes[path]:
                    raise ValueError(f'Invalid sample: {path}')
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
                return
            except OSError:
                if attempt == 2:
                    raise

    with ThreadPoolExecutor(max_workers=8) as executor:
        list(executor.map(fetch, sorted(paths)))
    print(f'{len(paths)} VSCO recordings available in {CACHE}')


@lru_cache(maxsize=180)
def recording(path):
    audio, rate = sf.read(CACHE / path, frames=192000, always_2d=True, dtype='float32')
    if rate != RATE:
        audio = signal.resample_poly(audio, RATE, rate, axis=0)
    # Align the beginning of the recorded attack, keeping the breath or bow
    # just in front of it. Match playing levels by the strongest 40 ms, not peak.
    block = RATE // 25
    power = np.mean(audio**2, axis=1)
    level = np.sqrt(power[:len(power)//block*block].reshape(-1, block).mean(axis=1).max())
    onset = np.argmax(power > (level * .125)**2)
    audio = audio[max(0, onset - 360):] / max(level, .00001)
    return audio[:, :2]


@lru_cache(maxsize=256)
def pitched(path, semitones):
    audio = recording(path)
    if not semitones:
        return audio
    ratio = Fraction(2**(-semitones / 12)).limit_denominator(320)
    return signal.resample_poly(audio, ratio.numerator, ratio.denominator, axis=0)


class Orchestra:
    def __init__(self, beat, frames):
        self.beat = beat
        self.mix = np.zeros((frames, 2), dtype=np.float32)
        self.banks, _ = sources()
        self.takes = {}
        self.rng = np.random.default_rng(45105)

    def play(self, instrument, at, key, beats, gain, pan=None):
        if instrument in DRUMS:
            path, seat = DRUMS[instrument]
            audio = recording(path)
        else:
            seat = SECTIONS[instrument][-1]
            keys = self.banks[instrument]
            source = min(keys, key=lambda k: abs(key-k))
            takes = keys[source]
            take = self.takes.get((instrument, source), 0)
            self.takes[instrument, source] = take + 1
            audio = pitched(takes[take % len(takes)], key-source)
        # Spread entries by a few milliseconds like players reading one baton.
        delay = self.rng.normal(0, .006) if at else 0
        if instrument in ('violins', 'violas', 'celli', 'horn_long', 'trumpet_long', 'bone_long'):
            delay -= .031
        elif instrument in ('bow', 'viola_bow', 'cello_bow', 'tremolo'):
            delay -= .085
        start = max(0, round((at*self.beat + delay)*RATE))
        release = min(.18, beats*self.beat*.42)
        if instrument in ('bow', 'viola_bow', 'cello_bow'):
            # Overlap the next bow's soft attack, including the early entry.
            release = .33
        length = min(len(audio), int((beats*self.beat + release)*RATE), len(self.mix)-start)
        if length <= 0:
            return
        part = audio[:length].copy()
        fade = min(length//2, int(release*RATE))
        part[-fade:] *= np.linspace(1, 0, fade, dtype=np.float32)[:, None]**2
        part[:64] *= np.linspace(0, 1, 64, dtype=np.float32)[:, None]
        seat = seat if pan is None else pan
        balance = np.sqrt([1-seat, 1+seat])
        # Narrow wide stereo mic pairs before positioning the section.
        if part.shape[1] == 2:
            part = .48*part + .52*part.mean(axis=1, keepdims=True)
        self.mix[start:start+length] += part * balance * gain * self.rng.uniform(.95, 1.04)

    def hall(self):
        # Early stage reflections plus a short diffuse tail. Leave the dry
        # attacks intact so pizzicati and the sixteenth-note pickups stay clear.
        output = self.mix.copy()
        t = np.arange(RATE*2) / RATE
        for side in range(2):
            tail = self.rng.normal(size=len(t))*np.exp(-5.2*t)
            tail[t < .039] = 0
            tail = signal.sosfilt(signal.butter(2, 5600, fs=RATE, output='sos'), tail)
            tail *= .23 / np.linalg.norm(tail)
            for ms, gain in [(17, .11), (29, .09), (41, .07), (57, .05)]:
                tail[int((ms+side*3)*RATE/1000)] += gain
            wet = signal.fftconvolve(self.mix[:, 1-side], tail)
            output[:, side] += wet[:len(output)]
        return signal.sosfilt(signal.butter(2, 33, btype='highpass', fs=RATE, output='sos'), output, axis=0)


if __name__ == '__main__':
    download()
