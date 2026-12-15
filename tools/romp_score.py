"""Quirky Cartoon Romp — full orchestra arrangement, 174 BPM, 128 beats.

The ABC tune's G-C-B-F#-G-E hook is passed between sections. Chord stacks
are written in concert pitch, low to high. All offsets are quarter notes.
"""


def arrange(orchestra):
    play = orchestra.play

    def drum(name, at, gain=1, duration=1.2):
        play(name, at, 0, duration, gain)

    def line(name, start, notes, level=1, transpose=0):
        for offset, pitch, length, accent in notes:
            voice = name
            if length >= .8 and name in ('horn', 'trumpet', 'bone', 'clarinet', 'flute'):
                voice += '_long'
            play(voice, start+offset, pitch+transpose, length, level*accent)

    def run(name, at, pitches, step, level, swell=.38):
        for i, pitch in enumerate(pitches):
            play(name, at+i*step, pitch, step*.91, level*(1-swell+swell*i/len(pitches)))

    def brass(at, notes, length=.39, gain=1):
        # Spread voicing: trombone, paired horns and two trumpet chairs.
        chairs = [('bone', .72, .44), ('horn', .85, -.41), ('horn', .7, -.2),
                  ('trumpet', .43, .14), ('trumpet', .51, .35)]
        for key, (name, weight, seat) in zip(notes, chairs):
            play(name + ('_long' if length >= .88 else ''), at, key, length, gain*weight, seat)

    def bass(at, key, length=.52, gain=1, heavy=False):
        play('bass', at, key, length+.38, gain*1.3)
        play('celli' if heavy else 'pizz', at, key+12, length, gain*.87)
        if heavy:
            play('tuba', at, key, length, gain*1.04)

    def flourish(at, root, gain=1):
        arp = [0, 4, 7, 11, 14, 18, 19, 23, 26, 30]
        for i, interval in enumerate(arp):
            play('harp', at+i/7, root+interval, 2, gain*.43)

    def strings(start, phrases, gain=.5):
        # Let common tones carry across the barline instead of retriggering
        # every chair when the harmony changes. Each row is one bow division.
        for column, (section, level) in enumerate([('cello_bow', .92), ('viola_bow', .87), ('bow', 1)]):
            at = start
            held = 0
            for i, (beats, *voicing) in enumerate(phrases):
                held += beats
                if i+1 < len(phrases) and phrases[i+1][column+1] == voicing[column] and held < 6:
                    continue
                play(section, at, voicing[column], held, gain*level)
                at += held
                held = 0

    def pulse(start, root, chord, gain, length=4, pickup=False):
        # Bounce between bass and the three pizzicato desks. The two upper
        # voices stay close together while the cello changes the inversion.
        low, mid, high = chord
        for beat in range(length):
            t = start + beat
            if beat % 2 == 0:
                bottom = root if beat == 0 else root+7
                play('bass', t, bottom, .98, gain*1.12)
                play('pizz', t, bottom+12, .67, gain*.81)
            else:
                play('pizz', t, low, .59, gain*.54)
            if beat != 3 or pickup:
                weight = gain * (.82 if beat % 2 == 0 else .61)
                play('viola_pizz', t+.5, mid, .63, weight)
                play('violin_pizz', t+.5, high, .63, weight*.94)
                play('pizz', t+.5, low if beat % 2 == 0 else mid-12, .54, weight*.74)
            if beat == 3 and pickup:
                play('bass', t+.5, root+2, .48, gain*.59)

    # Cloud fanfare. Upper D major over a low C, then a sideways shift to Ab.
    C = (48, 55, 64, 71, 78)
    D_C = (48, 57, 62, 66, 76)
    Ab = (44, 55, 60, 67, 74)
    G = (43, 54, 59, 69, 73)
    F = (41, 52, 57, 67, 71)
    D7 = (50, 57, 60, 66, 76)
    G7 = (43, 53, 59, 65, 74)
    strings(0, [(4, 48, 64, 71), (2, 44, 63, 72), (2, 46, 62, 68), (4, 43, 59, 67)], .61)
    flourish(0, 60, 1.18)
    bass(0, 36, 1.36, 1.0, True)
    drum('splash', 0, .44, 3.2)
    line('horn', 0, [(0, 55, 1.48, .83), (1.5, 60, 1.94, 1.15), (3.5, 59, .46, .83),
                     (4, 60, 1.94, 1.04), (6, 62, 1.91, .98), (8, 59, 2.3, 1.15)])
    brass(1.5, C, 2.36, 1.03)
    drum('boom', 1.5, .89, 2)
    drum('crash', 1.5, .53, 3)
    flourish(4, 56, .93)
    brass(4.5, Ab, 1.34, .79)
    bass(4, 32, 1.2, .81, True)
    brass(6, (46, 56, 62, 68, 76), 1.95, .88)
    drum('roll', 6.5, .38, 1.39)
    pulse(8, 31, (53, 59, 67), .86, pickup=True)
    run('clarinet', 8, [59, 62, 65, 67, 71, 74], .5, .98)
    brass(9.5, G7, .6, .84)
    line('flute', 10, [(0, 79, 1, .72), (1, 78, .48, .63), (1.5, 76, .49, .65)])
    drum('tap', 11.5, .46)

    # The little upbeat and long, anticipated last note are the signature.
    # Several entrances duck under the last eighth of the preceding phrase.
    hook = [(.5, 67, .44, .91), (1, 72, .98, 1.12), (2, 71, .45, .94),
            (2.5, 66, .42, .77), (3, 67, .45, .9), (3.5, 76, 1.46, 1.13),
            (5, 74, .44, .84), (5.5, 72, .44, .84), (6, 71, .95, .97),
            (7, 69, .92, .89)]

    # Mart: a clarinet pickup, trumpet answer, then the sign shakes loose.
    line('clarinet', 12, hook, 1.09)
    line('horn', 12, hook, .9, -12)
    line('trumpet', 12, hook[5:], .56)
    pulse(12, 36, (55, 64, 71), .87, pickup=True)
    pulse(16, 33, (52, 60, 67), .86)
    pulse(20, 38, (54, 60, 69), .72, length=2)
    pulse(22, 41, (53, 60, 69), .79, length=2)
    pulse(24, 31, (53, 59, 67), .78, pickup=True)
    strings(14, [(2, 48, 64, 71), (4, 45, 60, 67), (2, 50, 60, 69),
                 (2, 53, 60, 69), (4, 43, 59, 65)], .48)
    brass(12, C, .66, .82)
    brass(13.5, D_C, .48, .61)
    drum('ratchet', 18, .21, 1.09)
    run('flute', 20, [86, 84, 81, 78, 76, 74, 72, 69], .25, .71)
    play('fall', 20.5, 58, 1.5, .9)
    drum('boom', 22, 1.12, 2.2)
    drum('crash', 22, .51, 2.7)
    brass(22, F, .92, .98)
    run('bassoon', 22.5, [53, 52, 50, 47], .5, .94)
    line('clarinet', 24, [(0, 74, 1.42, 1), (1.5, 72, .46, .86), (2, 71, .95, .94), (3, 67, .96, 1)])
    brass(26.5, G7, .93, .74)
    drum('tamb', 27.5, .45)

    # Latte: a muted, conspiratorial version of the tune in F Lydian.
    line('mute', 28, hook[:6], 1.05, -7)
    pulse(28, 41, (53, 60, 69), .84)
    pulse(32, 31, (55, 62, 71), .83, pickup=True)
    pulse(36, 36, (55, 64, 72), .86)
    strings(28, [(4, 53, 60, 69), (4, 55, 59, 71), (4, 52, 60, 67), (3.5, 48, 58, 67)], .58)
    brass(32, G, .59, .77)
    run('clarinet', 32, [59, 62, 66, 67, 71, 74, 78, 79], .5, 1.08)
    line('flute', 34, [(0, 71, .45, .7), (.5, 74, .42, .8), (1, 78, .93, .87),
                       (2, 79, 1.42, 1), (3.5, 76, .44, .8), (4, 74, .91, .83), (5, 72, .97, .85)])
    drum('triangle', 36, .48, 1.4)
    run('xylo', 38.5, [79, 78, 76, 74, 72, 71], .25, .53)
    play('bells', 40, 91, 1.7, .69)
    drum('clack', 40, .9)
    pulse(40, 36, (55, 60, 70), .52)
    line('bassoon', 41, [(0, 48, .43, .81), (.5, 54, .41, .83), (1.5, 55, .71, .94)])
    drum('tap', 43.5, .53)

    # School: Eb Lydian (A natural). A diving-board fanfare and a 3/4 stumble.
    Eb = (51, 58, 62, 67, 75)
    F_Eb = (51, 57, 60, 69, 77)
    line('trumpet', 44, hook, .92, 3)
    line('horn', 44, hook, .87, -9)
    pulse(44, 39, (58, 62, 67), .94)
    pulse(48, 39, (57, 60, 65), .88, pickup=True)
    pulse(52, 34, (53, 60, 68), .84)
    pulse(56, 39, (58, 62, 67), .76)
    strings(48, [(4, 51, 60, 69), (4, 46, 62, 68), (4, 51, 58, 67), (3, 50, 60, 66)], .55)
    for t, chord in [(44, Eb), (46.5, F_Eb), (48, Eb)]:
        brass(t, chord, .55, .69)
        drum('tap', t, .42)
    run('flute', 49.5, [75, 77, 79, 81, 82, 86], .25, .78)
    play('bells', 51.125, 93, 1.8, .65)
    drum('splash', 51.125, .72, 3)
    line('clarinet', 51.5, [(0, 79, .47, .8), (.5, 77, .97, 1), (1.5, 75, .48, .9),
                           (2, 74, .98, .98), (3, 72, .95, .87)])
    drum('roll', 53.5, .54, 1.91)
    brass(55.5, F_Eb, .93, .81)
    brass(57, Eb, 1.95, .98)
    drum('crash', 57, .51, 2.62)
    pulse(60, 38, (54, 60, 69), .82, length=3)
    for t, key in [(60, 50), (60.5, 57), (61.5, 54), (62.5, 60)]:
        play('bone', t, key, .4, .96)
        play('bassoon', t, key, .37, .81)
        drum('snare', t, .42)

    # The Red Comet changes gear. Slide down a half-step underneath a
    # held upper note instead of sending two scales in opposite directions.
    for i, (root, keys, chord) in enumerate([
        (31, (55, 59, 66), G), (38, (54, 60, 69), D7),
        (37, (53, 60, 68), (49, 56, 60, 65, 75)), (32, (51, 60, 67), Ab),
    ]):
        start = 63 + i*4
        pulse(start, root, keys, .98, pickup=i%2 == 0)
        brass(start + (1.5 if i%2 == 0 else 2.5), chord, .62, .84)
        drum('snare', start+1, .45)
        drum('tamb', start+2.5, .36)
        drum('tap', start+3, .38)
    chase = [(0, 67, .93, 1), (1, 69, .43, .85), (1.5, 71, 1.39, 1.09),
             (3, 73, .47, .82), (3.5, 74, 1.91, 1.12), (5.5, 72, .43, .88),
             (6, 69, .94, .93), (7, 66, .95, .89)]
    line('horn', 63, chase, 1.12, -12)
    line('clarinet', 63, chase, .93)
    line('flute', 71, hook, .87, 1)
    line('horn', 71, hook, .98, -11)
    play('bow', 69, 72, 4.5, .66)
    run('violins', 65, [71, 73, 74, 78], .5, .64)
    run('oboe', 75, [75, 74, 72, 70, 68, 67], .5, .66)
    drum('boom', 63, 1.18)
    drum('crash', 63, .77, 2.6)
    play('fall', 77.75, 55, 1.59, 1.03)

    # Hansel and Andrew: bassoon with a tuba shadow and a pinched reply.
    sneer = [(0, 47, .65, 1), (1, 54, .45, .82), (1.5, 53, .4, .83),
             (2, 54, .73, .94), (3.5, 59, .65, 1.1), (4.5, 53, .47, 1),
             (5, 54, .62, .81), (6.5, 47, .72, 1)]
    pulse(79, 35, (54, 62, 66), .73)
    pulse(83, 35, (54, 59, 65), .72, pickup=True)
    play('viola_bow', 79, 62, 6.45, .68)
    line('bassoon', 79, sneer, 1.08)
    line('tuba', 79, sneer[::3], .74, -12)
    line('mute', 79, [(2.5, 74, .44, .89), (3, 73, 1.34, .96), (5.5, 70, .47, .89),
                      (6, 71, 1.84, 1)])
    pulse(87, 38, (54, 60, 69), .87)
    pulse(91, 31, (53, 59, 67), .86, length=5)
    brass(87.5, D7, .65, .77)
    run('clarinet', 87.5, [62, 66, 69, 72, 74, 76, 78], .5, .87)
    play('tremolo', 89, 81, 2.21, .73)
    # Five beats, grouped 3+2: suspended in the air, then down the scale.
    brass(91, G7, 1.93, .91)
    drum('roll', 91, .64, 2.92)
    line('flute', 91, [(.5, 86, 1.42, .82), (2, 83, .94, .73), (3, 81, .45, .76), (3.5, 79, 1.35, .84)])
    run('violins', 93, [83, 81, 79, 77, 76, 74], .5, .78)
    play('fall', 94.5, 58, 1.48, 1.08)

    # Donut lands on the first beat of bar 25. A lone viola bridges the pause.
    brass(96, C, .7, 1.14)
    bass(96, 36, .66, .96, True)
    drum('boom', 96, 1.19)
    drum('crash', 96, .68, 1.52)
    play('fall', 96.5, 48, 1.54, .97)
    play('viola_bow', 96, 64, 4, .57)
    pulse(98, 36, (55, 64, 71), .6, length=2)
    play('bassoon', 99, 42, .5, .87)
    drum('ratchet', 99.65, .42, 1.14)
    for t, key in [(100.5, 83), (101, 90)]:
        play('bells', t, key, 1.32, .64)
        play('xylo', t, key-12, .54, .56)
    pulse(100, 36, (55, 64, 71), .73)
    pulse(104, 38, (54, 60, 69), .86, length=2)
    pulse(106, 31, (53, 59, 67), .91, length=2)
    line('clarinet', 100.5, hook[:8], 1.03)
    brass(105.5, D7, .46, .74)
    brass(106.5, G7, 1.24, .86)
    drum('roll', 106.75, .5, 1.18)

    # Company photograph: the hook returns, now in full orchestral colour.
    line('trumpet', 108, hook, 1.06)
    line('flute', 108, hook[5:], .52, 12)
    line('horn', 108, hook, .83, -12)
    strings(108, [(4, 48, 64, 71), (4, 45, 64, 72), (4, 41, 60, 69), (3, 43, 59, 67)], .57)
    for i, (root, chord, keys) in enumerate([(36, C, (55, 64, 71)),
                                             (33, (45, 55, 60, 64, 71), (52, 60, 67)),
                                             (41, F, (53, 60, 69)), (31, G7, (53, 59, 67))]):
        start = 108 + 4*i
        pulse(start, root, keys, .92, length=3 if i == 3 else 4)
        for off in ([0, 2.5] if i%2 == 0 else [1.5]):
            brass(start+off, chord, .56, .79)
        drum('snare', start+1, .48)
        drum('tamb', start+2.5, .42)
    drum('crash', 108, .76, 2.92)
    for t in [114, 117, 120]:
        play('bells', t, 91, .69, .41)
    run('oboe', 116.5, [69, 71, 72, 76, 77, 76, 74], .5, .81)
    line('trumpet', 116, [(0, 69, 1.42, .86), (1.5, 71, .46, .8), (2, 72, 1.89, .94),
                          (4, 74, .93, 1), (5, 77, .44, .82), (5.5, 79, 1.34, 1.03)])
    drum('roll', 120.25, .73, 2.59)
    run('violins', 120.5, [60, 62, 64, 66, 67, 71, 72, 76, 78, 79], .25, 1.23)
    run('piccolo', 122, [84, 88, 90, 91], .25, .5)
    drum('clack', 123, .8)
    brass(124, (48, 55, 64, 72, 79), .49, 1.37)
    bass(124, 36, .49, 1.35, True)
    for name, key in [('bow', 76), ('violins', 84), ('flute', 91), ('clarinet', 72),
                      ('xylo', 84), ('horn', 60), ('bone', 43)]:
        play(name, 124, key, .53, .87)
    drum('boom', 124, 1.35, 1.43)
    drum('snare', 124, .92)
    drum('crash', 124, .83, 2.1)
    drum('triangle', 124, .53, 2)
