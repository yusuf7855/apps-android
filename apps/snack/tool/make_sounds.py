#!/usr/bin/env python3
"""Synthesizes the game's sound effects (no samples, no licences needed).

    python3 tool/make_sounds.py assets/audio

Every sound is built from sine/noise oscillators with envelopes and
written as a 22.05 kHz mono 16-bit WAV, small and quick to load. The
random generator is seeded, so the files are reproducible.
"""
import sys
import wave
from pathlib import Path

import numpy as np

RATE = 22050
rng = np.random.default_rng(7)


def t_axis(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def env(n, attack=0.005, decay=0.2, curve=4.0):
    """Fast attack, exponential decay over the whole length."""
    t = np.arange(n) / RATE
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    d = np.exp(-t * curve / max(decay, 1e-4))
    return a * d


def sine(freq, seconds, phase=0.0):
    t = t_axis(seconds)
    if callable(freq):
        f = freq(t)
        return np.sin(2 * np.pi * np.cumsum(f) / RATE + phase)
    return np.sin(2 * np.pi * freq * t + phase)


def noise(seconds):
    return rng.uniform(-1, 1, int(RATE * seconds))


def lowpass(x, cutoff):
    """One-pole low-pass filter."""
    a = np.exp(-2 * np.pi * cutoff / RATE)
    y = np.zeros_like(x)
    prev = 0.0
    for i, v in enumerate(x):
        prev = (1 - a) * v + a * prev
        y[i] = prev
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[: len(p)] += p
    return out


def pad(x, seconds):
    return np.concatenate([np.zeros(int(RATE * seconds)), x])


def bell(freq, seconds, decay=0.5):
    """Soft bell: a few inharmonic partials."""
    n = int(RATE * seconds)
    out = np.zeros(n)
    for ratio, amp in ((1, 1.0), (2.0, 0.35), (2.76, 0.25), (5.4, 0.08)):
        out += amp * sine(freq * ratio, seconds) * env(n, 0.002, decay / ratio ** 0.5, 4)
    return out


def marimba(freq, seconds=0.5):
    n = int(RATE * seconds)
    body = sine(freq, seconds) * env(n, 0.003, 0.35, 5)
    over = 0.25 * sine(freq * 4, seconds) * env(n, 0.001, 0.05, 5)
    return body + over


def save(path, x, gain=0.9):
    x = np.asarray(x, dtype=float)
    peak = np.max(np.abs(x)) or 1
    x = x / peak * gain
    # Tiny fade-out so nothing clicks at the end.
    fade = min(len(x), int(RATE * 0.01))
    x[-fade:] *= np.linspace(1, 0, fade)
    data = (x * 32767).astype('<i2').tobytes()
    with wave.open(str(path), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data)


def main(out_dir):
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)

    # Vine snip: a bright scissor "snick" with a little ping.
    n = noise(0.09)
    snip = highpass(n, 3000) * env(len(n), 0.001, 0.03, 5)
    ping = 0.4 * sine(2600, 0.09) * env(len(n), 0.001, 0.04, 5)
    save(out / 'snip.wav', mix(snip, ping, pad(0.6 * highpass(noise(0.05), 4000) * env(int(RATE * 0.05), 0.001, 0.02), 0.035)), 0.75)

    # Balloon pop: a sharp noise burst over a short low thump.
    n = noise(0.16)
    burst = lowpass(n, 2600) * env(len(n), 0.0005, 0.05, 6)
    thump = 0.8 * sine(lambda t: 160 - 260 * t, 0.16) * env(len(n), 0.001, 0.08, 5)
    save(out / 'pop.wav', mix(burst, thump))

    # Bubble pop: smaller and higher, with a rising "plip".
    plip = sine(lambda t: 700 + 5000 * t, 0.07) * env(int(RATE * 0.07), 0.001, 0.04, 4)
    n = noise(0.06)
    save(out / 'burst.wav', mix(plip, 0.5 * highpass(n, 2000) * env(len(n), 0.0005, 0.02, 6)), 0.7)

    # Bubble catch: a soft "bloop" sweeping up.
    bloop = sine(lambda t: 260 + 900 * t, 0.22) * env(int(RATE * 0.22), 0.01, 0.15, 3)
    save(out / 'bloop.wav', bloop, 0.6)

    # Mushroom boing: a springy tone with a wobble.
    secs = 0.45
    boing = sine(lambda t: 220 + 260 * np.exp(-t * 9) + 28 * np.sin(2 * np.pi * 14 * t) * np.exp(-t * 3), secs)
    boing = boing * env(len(boing), 0.004, 0.35, 3.5)
    save(out / 'boing.wav', mix(boing, 0.3 * sine(110, secs) * env(len(boing), 0.004, 0.1, 4)), 0.8)

    # Munch: three soft crunchy bites ("hapır hupur").
    bites = []
    for i, (start, f) in enumerate(((0.0, 180), (0.17, 150), (0.36, 165))):
        n = noise(0.12)
        crunch = lowpass(highpass(n, 500), 2500) * env(len(n), 0.003, 0.06, 4)
        jaw = 0.5 * sine(f, 0.12) * env(len(n), 0.004, 0.06, 4)
        bites.append(pad(mix(crunch, jaw) * (1 - 0.15 * i), start))
    save(out / 'munch.wav', mix(*bites), 0.8)

    # Stars: rising chimes (C6, E6, G6).
    for i, f in enumerate((1046.5, 1318.5, 1568.0)):
        save(out / f'star{i + 1}.wav', mix(bell(f, 0.6, 0.5), 0.3 * bell(f * 2, 0.4, 0.3)), 0.7)

    # Cheer: a happy marimba arpeggio and a sparkle on top.
    notes = (523.25, 659.25, 783.99, 1046.5)
    parts = [pad(marimba(f, 0.6), i * 0.11) for i, f in enumerate(notes)]
    parts.append(pad(0.5 * bell(2093.0, 0.8, 0.6), 0.45))
    parts.append(pad(0.6 * marimba(1046.5, 0.8), 0.45))
    save(out / 'cheer.wav', mix(*parts), 0.85)

    # Puff: a breathy whoosh that swells and fades.
    n = noise(0.42)
    t = np.arange(len(n)) / RATE
    shape = np.sin(np.pi * np.clip(t / 0.42, 0, 1)) ** 1.5
    whoosh = lowpass(highpass(n, 300), 1800) * shape
    save(out / 'whoosh.wav', whoosh, 0.7)

    # Plank removed: a soft wooden "tok" and a little poof.
    tok = mix(sine(520, 0.12) * env(int(RATE * 0.12), 0.001, 0.04, 5),
              0.5 * sine(1180, 0.12) * env(int(RATE * 0.12), 0.001, 0.02, 5))
    n = noise(0.25)
    poof = lowpass(n, 900) * env(len(n), 0.02, 0.15, 3)
    save(out / 'poof.wav', mix(tok, pad(0.6 * poof, 0.02)), 0.75)

    # Thud: the snack lands (soft and low).
    n = noise(0.14)
    thud = mix(0.9 * sine(lambda t: 120 - 200 * t, 0.14) * env(len(n), 0.002, 0.07, 4),
               0.3 * lowpass(n, 600) * env(len(n), 0.001, 0.04, 5))
    save(out / 'thud.wav', thud, 0.7)

    # See-saw slam: a wooden clack.
    clack = mix(sine(330, 0.18) * env(int(RATE * 0.18), 0.001, 0.08, 5),
                0.6 * sine(860, 0.18) * env(int(RATE * 0.18), 0.001, 0.03, 5),
                0.4 * lowpass(noise(0.18), 3000) * env(int(RATE * 0.18), 0.0005, 0.02, 6))
    save(out / 'clack.wav', clack, 0.8)

    # Oops: a gentle "uh-oh", two soft falling notes.
    a = marimba(587.33, 0.35) + 0.3 * sine(587.33 * 2, 0.35) * env(int(RATE * 0.35), 0.01, 0.2)
    b = marimba(440.0, 0.5) + 0.3 * sine(440 * 2, 0.5) * env(int(RATE * 0.5), 0.01, 0.3)
    save(out / 'oops.wav', mix(a, pad(b, 0.2)), 0.6)

    # UI tap: a tiny wooden pluck.
    save(out / 'tap.wav', marimba(880, 0.15), 0.5)
    print(f'sounds written to {out}')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'assets/audio')
