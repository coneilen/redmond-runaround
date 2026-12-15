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
            if length >= .85 and name in ('horn', 'trumpet', 'bone', 'clarinet'):
                voice += '_long'
            play(voice, start+offset, pitch+transpose, length, level*accent)

    def run(name, at, pitches, step, level, swell=.38):
        for i, pitch in enumerate(pitches):
            play(name, at+i*step, pitch, step*.91, level*(1-swell+swell*i/len(pitches)))

    def brass(at, notes, length=.39, gain=1):
        # Spread voicing: trombone, paired horns and two trumpet chairs.
        chairs = [('bone', .89, .44), ('horn', .89, -.41), ('horn', .74, -.2),
                  ('trumpet', .6, .14), ('trumpet', .73, .35)]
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
            play('harp', at+i/7, root+interval, 2, gain*.59)
            if i >= 4:
                play('flute', at+i/7, root+interval, .24, gain*.59)

    # Cloud fanfare. Upper D major over a low C, then a sideways shift to Ab.
    C = (48, 55, 64, 71, 78)
    D_C = (48, 57, 62, 66, 76)
    Ab = (44, 55, 60, 67, 74)
    G = (43, 54, 59, 69, 73)
    F = (41, 52, 57, 67, 71)
    D7 = (50, 57, 60, 66, 76)
    G7 = (43, 53, 59, 65, 74)
    flourish(0, 60, 1.32)
    bass(0, 36, 1.36, 1.0, True)
    drum('splash', 0, .44, 3.2)
    play('tremolo', 0, 79, 3.25, .65)
    play('bow', .25, 83, 3.21, .49)
    line('horn', 0, [(0, 55, 1.32, .84), (1.5, 60, 1.6, 1.34), (3.25, 59, .35, 1),
                     (3.75, 54, .61, 1), (4.5, 55, 1.4, 1.3), (6.25, 60, 1.5, 1.22)])
    brass(1.5, C, 1.43, 1.15)
    brass(3.25, D_C, .32, 1.12)
    brass(3.75, C, .54, 1.08)
    drum('boom', 1.5, 1.36, 2)
    drum('crash', 1.5, .75, 3)
    flourish(4.25, 56, 1.25)
    brass(4.5, Ab, 1.18, .99)
    bass(4.5, 32, 1.2, .97, True)
    brass(6.25, (46, 56, 62, 68, 76), 1.3, 1.22)
    play('bow', 6.25, 82, 1.42, .84)
    drum('roll', 6.75, .48, 1.15)
    run('clarinet', 7.75, [59, 60, 64, 66, 67, 71, 74, 78, 79], .25, 1.18)
    run('violins', 7.75, [59, 60, 64, 66, 67, 71, 74, 78, 79], .25, .77)
    run('piccolo', 8.75, [79, 83, 86, 90, 91], .25, .44)
    for t, chord in [(8, G7), (9.5, D_C), (10.5, C)]:
        brass(t, chord, .42, 1.15)
        drum('snare', t, .79)
    play('bells', 10.5, 90, 1.1, .48)
    drum('clack', 11.52, .5)

    # The little upbeat and long, anticipated last note are the signature.
    # Several entrances duck under the last eighth of the preceding phrase.
    hook = [(.5, 67, .33, .91), (.875, 72, .64, 1.17), (1.75, 71, .39, .94),
            (2.5, 66, .24, .8), (2.75, 67, .56, 1), (3.5, 76, 1.05, 1.19),
            (4.75, 74, .22, .9), (5, 72, .26, .89), (5.5, 71, .34, 1),
            (6.25, 67, .27, .76), (6.5, 69, .74, 1.01), (7.5, 64, .29, .86)]

    def motor(at, root, upper, variation, level):
        # Interlocking string figures, separated by rests, not a drum loop.
        patterns = [(.0, 1.5, 2.75, 3.5), (.25, 1.0, 2.5, 3.25), (0, .75, 2.25, 3.5)]
        for i, offset in enumerate(patterns[variation%3]):
            bass(at+offset, root + [0, 7, 12, 7][i], .44, level*(1 if i == 0 else .72), i == 0)
        for i, offset in enumerate((.5, 1.25, 1.75, 2.5, 3.25, 3.75)):
            pitch = upper[(i+variation) % len(upper)]
            play('violas', at+offset, pitch, .33, level*(.52 if i%2 else .38))
            play('violins', at+offset, pitch+12, .30, level*(.46 if i%2 else .32))

    # Mart: a clarinet pickup, trumpet answer, then the sign shakes loose.
    line('clarinet', 12, hook, 1.31)
    line('xylo', 12, hook[:6], .44)
    line('trumpet', 12, hook[2:9], .76)
    motor(12, 36, (60, 64, 67, 71), 0, .87)
    motor(16, 33, (57, 60, 64, 67), 1, .84)
    for t, chord in [(12, C), (13.5, D_C), (15.25, C), (17.25, (45, 55, 60, 64, 71)), (18.5, D7)]:
        brass(t, chord, .34, .72)
    drum('ratchet', 18, .36, 1.35)
    run('flute', 19.5, [91, 90, 88, 86, 83, 81, 79, 78, 76, 74], .25, .91)
    play('fall', 20.5, 58, 1.5, 1.22)
    drum('boom', 22, 1.61, 2.2)
    drum('crash', 22, .76, 2.7)
    brass(22, F, .53, 1.24)
    bass(22, 41, .77, 1, True)
    for t, key in [(22.75, 53), (23.5, 47), (23.75, 48), (24.5, 54), (25.25, 55), (26.5, 59)]:
        play('bassoon', t, key, .43, 1.08)
        play('pizz', t, key, .65, .93)
    brass(24.5, D7, .41, .87)
    brass(25.75, G7, .29, .86)
    line('oboe', 24, [(0, 69, .42, 1), (.75, 74, .5, 1), (1.5, 73, .28, .92),
                      (2, 72, .48, 1), (2.75, 71, .35, .9), (3.5, 67, .44, 1)])
    drum('tamb', 27.5, .45)

    # Latte: a muted, conspiratorial version of the tune in F Lydian.
    line('mute', 28, hook[:6], 1.05, -7)
    motor(28, 41, (57, 60, 64, 67), 2, .81)
    for t in (28.75, 30.5, 31.25):
        play('horn', t, 57, .29, .62)
        play('bone', t, 41, .34, .75)
    brass(32, (47, 53, 57, 62, 74), .34, .99)
    flourish(32, 55)
    run('clarinet', 32, [55, 59, 62, 66, 67, 71, 74, 78], .375, .96)
    run('flute', 34.25, [74, 78, 79, 83, 86, 90, 91], .25, 1.08)
    play('tremolo', 34, 79, 2.02, .67)
    drum('triangle', 36, .48, 1.4)
    run('piccolo', 36.5, [95, 93, 91, 90, 88, 86, 84], .25, .7, -.12)
    run('xylo', 37.5, [88, 86, 84, 83, 81, 79, 78, 76, 74, 72], .25, .7)
    play('bells', 40, 91, 1.7, .69)
    drum('clack', 40, .9)
    # Leave air for the look to camera. A lone bassoon comments on the hat.
    line('bassoon', 41, [(.25, 48, .29, .81), (.75, 54, .35, .83), (1.5, 55, .71, .94)])
    drum('tap', 43.5, .53)

    # School: Eb Lydian (A natural). A diving-board fanfare and a 3/4 stumble.
    Eb = (51, 58, 62, 67, 75)
    F_Eb = (51, 57, 60, 69, 77)
    line('trumpet', 44, hook, 1.13, 3)
    line('horn', 44, hook, .87, -9)
    motor(44, 39, (58, 62, 67, 69), 1, .93)
    motor(48, 39, (57, 60, 65, 69), 0, .88)
    for t, chord in [(44, Eb), (45.5, F_Eb), (46.25, Eb), (48.75, F_Eb)]:
        brass(t, chord, .32, .79)
        drum('tap', t, .58)
    run('flute', 49.125, [75, 77, 79, 81, 82, 86, 87, 93], .25, 1.15)
    play('bells', 51.125, 93, 1.8, .65)
    drum('splash', 51.125, .72, 3)
    run('violins', 51.25, [86, 82, 81, 79, 77, 75, 74, 72], .33, .78)
    play('bow', 52, 82, 2.3, .72)
    drum('roll', 53.5, .54, 1.91)
    for t, chord, dur in [(55.5, Eb, .35), (56.25, F_Eb, .38), (57, Eb, 1.88)]:
        brass(t, chord, dur, 1.01)
        bass(t, 39, dur, .95, True)
    drum('crash', 57, .72, 2.62)
    play('bow', 57, 82, 1.91, 1)
    for t, key in [(59.75, 50), (60.5, 57), (61.25, 54), (62.5, 60)]:
        play('bone', t, key, .4, .96)
        play('bassoon', t, key, .37, .81)
        drum('snare', t, .57)

    # Car chase: G Lydian to Db Lydian across a tritone. String and woodwind
    # runs trade places with the brass instead of doubling every attack.
    for i, (root, keys, chord, scale) in enumerate([
        (31, (55, 59, 62, 66), G, [67,69,71,73,74,78,79,83]),
        (38, (57, 60, 62, 66), D7, [81,78,76,74,73,71,69,66]),
        (37, (56, 60, 65, 67), (49, 56, 60, 65, 79), [65,67,68,72,73,77,79,80]),
        (32, (55, 60, 63, 67), Ab, [80,79,77,75,74,72,68,67]),
    ]):
        start = 63 + i*4
        motor(start, root, keys, i, 1.02)
        run('violins', start, scale, .5, .96)
        run('flute' if i % 2 == 0 else 'clarinet', start+.25, scale, .44, .91)
        for offset in ((.75, 2.5, 3.25) if i % 2 == 0 else (.5, 1.25, 3.5)):
            brass(start+offset, chord, .29, .92)
        drum('snare', start+1.5, .67)
        drum('tamb', start+2.75, .51)
        drum('tap', start+3.5, .42)
    drum('boom', 63, 1.18)
    drum('crash', 63, .77, 2.6)
    play('fall', 77.75, 55, 1.59, 1.03)

    # Hansel and Andrew: two self-important low reeds and a pinched reply.
    sneer = [(0, 47, .54, 1), (.75, 54, .34, .82), (1.25, 53, .25, .83),
             (1.75, 54, .62, .94), (3.25, 59, .54, 1.15), (4.5, 53, .37, 1),
             (5.25, 54, .37, .81), (6.5, 47, .72, 1)]
    line('bassoon', 79, sneer, 1.19)
    line('tuba', 79, sneer, .83, -12)
    line('mute', 79, [(2.5, 74, .4, .89), (3.25, 73, .59, .96), (5.75, 70, .42, .89),
                      (6.5, 71, 1.08, 1)])
    for t, key in [(79.5, 59), (81.25, 62), (83, 66), (84.75, 65), (86.5, 59)]:
        play('pizz', t, key, .49, .73)
        drum('clack', t, .29)
    brass(87.5, D7, .43, .88)
    run('clarinet', 87.5, [62, 66, 69, 72, 76, 81, 84], .5, .98)
    flourish(88.25, 62, 1.09)
    play('tremolo', 89, 81, 2.21, .87)
    # Five beats, grouped 3+2: suspended in the air, then down the scale.
    brass(91, G7, 1.45, 1.11)
    drum('roll', 91, .64, 2.92)
    run('piccolo', 91.5, [98, 95, 93, 91, 89, 88], .33, .63)
    run('violins', 93.5, [86, 83, 81, 79, 77, 76, 74, 71, 69, 67], .25, 1)
    play('fall', 94.5, 58, 1.48, 1.08)

    # Donut lands on the first beat of bar 25. Stop cold. The price doubles.
    brass(96, C, .49, 1.35)
    bass(96, 36, .51, 1.07, True)
    drum('boom', 96, 1.51)
    drum('crash', 96, .94, 1.52)
    play('fall', 96.34, 48, 1.54, 1.23)
    play('bassoon', 99, 42, .5, .87)
    drum('ratchet', 99.65, .42, 1.14)
    for t, key in [(100.5, 83), (101, 90)]:
        play('bells', t, key, 1.32, .64)
        play('xylo', t, key-12, .54, .56)
    line('clarinet', 101.25, hook[:6], .92)
    for t, key in [(102, 36), (102.75, 43), (104.25, 38), (105.5, 45), (106.75, 43)]:
        bass(t, key, .46, .86)
    brass(105.5, D7, .46, .84)
    brass(106.75, G7, .38, 1.02)
    drum('roll', 106.75, .5, 1.18)

    # Company photograph: the hook returns, now in full orchestral colour.
    line('trumpet', 108, hook, 1.06)
    line('flute', 108, hook, .61, 12)
    line('horn', 108, hook, .83, -12)
    for i, (root, chord, keys) in enumerate([(36, C, (60, 64, 67, 71)),
                                               (33, (45, 55, 60, 64, 71), (57, 60, 64, 67)),
                                               (41, F, (57, 60, 64, 67)), (31, G7, (55, 59, 62, 65))]):
        start = 108 + 4*i
        motor(start, root, keys, i, .95)
        for off in ([0, 1.5, 3.25] if i%2 == 0 else [.75, 2.5]):
            brass(start+off, chord, .37, .87)
        play('bow', start+.1, keys[2]+12, 2.9, .64)
        drum('snare', start+1.5, .53)
        drum('tamb', start+2.5, .42)
    drum('crash', 108, .76, 2.92)
    for t in [114, 117, 120]:
        play('bells', t, 91, .69, .41)
    flourish(116, 57)
    run('oboe', 116.5, [69, 71, 72, 76, 77, 81, 79], .5, .91)
    run('trumpet', 118.5, [65, 69, 71, 72, 76, 77, 79], .5, .92)
    drum('roll', 120.25, .73, 2.59)
    run('violins', 120.5, [60, 62, 64, 66, 67, 71, 72, 76, 78, 79], .25, 1.23)
    run('piccolo', 121.5, [79, 83, 84, 88, 90, 91], .25, .73)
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
