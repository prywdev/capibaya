"""Sintetiza los efectos de sonido chiptune del juego (WAV 16-bit mono 22050 Hz).

Uso:  python tools/gen_sfx.py
Salida: assets/sfx/*.wav
"""
from pathlib import Path
import math
import random
import struct
import wave

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "sfx"
SR = 22050
rnd = random.Random(7)

NOTES = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}


def hz(note):
    """'A4' -> 440, 'C#5' -> ..."""
    name, octave = note[:-1], int(note[-1])
    semi = NOTES[name[0]] + (1 if "#" in name else 0) + (octave - 4) * 12
    return 440.0 * 2 ** (semi / 12)


def tone(freq, dur, vol=0.35, wave_="square", duty=0.5, slide=0.0, vib=0.0, attack=0.005,
         release=0.05):
    """Genera una nota. slide: Hz/s; vib: profundidad de vibrato en semitonos."""
    n = int(SR * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = freq + slide * t
        if vib:
            f *= 2 ** (vib * math.sin(2 * math.pi * 7 * t) / 12)
        phase = (phase + f / SR) % 1.0
        if wave_ == "square":
            s = 1.0 if phase < duty else -1.0
        elif wave_ == "triangle":
            s = 4 * abs(phase - 0.5) - 1
        elif wave_ == "noise":
            s = rnd.uniform(-1, 1)
        else:
            s = math.sin(2 * math.pi * phase)
        env = 1.0
        if t < attack:
            env = t / attack
        rem = dur - t
        if rem < release:
            env *= max(rem / release, 0.0)
        out.append(s * vol * env)
    return out


def silence(dur):
    return [0.0] * int(SR * dur)


def seq(*parts):
    out = []
    for p in parts:
        out.extend(p)
    return out


def mix(*tracks):
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, s in enumerate(t):
            out[i] += s
    return out


def write(name, samples):
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32000)) for s in samples))


def notes(names, dur, **kw):
    return seq(*[tone(hz(n), dur, **kw) for n in names])


def main():
    write("click", tone(1400, 0.03, vol=0.2, duty=0.25, release=0.02))
    write("happy", seq(  # chirrido de capibara feliz
        tone(hz("E5"), 0.07, duty=0.25, vib=0.3),
        tone(hz("G5"), 0.07, duty=0.25, vib=0.3),
        tone(hz("C6"), 0.16, duty=0.25, vib=0.6, slide=200)))
    write("complain", seq(  # quejido grave "mmmh"
        tone(330, 0.28, vol=0.3, wave_="triangle", slide=-260, vib=0.8, release=0.08),
        silence(0.05),
        tone(290, 0.35, vol=0.3, wave_="triangle", slide=-200, vib=1.0, release=0.12)))
    write("eat", seq(*[seq(tone(0, 0.05, vol=0.25, wave_="noise", release=0.03), silence(0.07))
                       for _ in range(3)]))
    write("coin", seq(tone(hz("B5"), 0.06, duty=0.5), tone(hz("E6"), 0.22, duty=0.5, release=0.15)))
    write("buy", seq(tone(hz("C6"), 0.05), tone(hz("E6"), 0.05), tone(hz("G6"), 0.15, release=0.1)))
    write("error", tone(110, 0.25, vol=0.3, duty=0.3, release=0.05))
    write("levelup", notes(["C5", "E5", "G5", "C6", "E6", "G6"], 0.07, duty=0.25) +
          tone(hz("C7"), 0.3, duty=0.25, release=0.2))
    write("box_shake", mix(tone(90, 0.15, vol=0.4, wave_="triangle", slide=-200),
                           tone(0, 0.12, vol=0.15, wave_="noise")))
    write("box_open", seq(tone(0, 0.08, vol=0.3, wave_="noise"),
                          tone(300, 0.35, vol=0.3, duty=0.25, slide=1800, release=0.1)))
    write("escape", notes(["G4", "E4", "C4"], 0.22, wave_="triangle", vol=0.4) +
          tone(hz("C4") / 2 * 1.5, 0.6, wave_="triangle", vol=0.4, slide=-60, release=0.3))
    write("platinum", seq(
        notes(["C5", "C5", "C5"], 0.1, duty=0.25), tone(hz("C5"), 0.3, duty=0.25),
        notes(["G#4", "A#4"], 0.15, duty=0.25), tone(hz("C5"), 0.15, duty=0.25),
        silence(0.05), tone(hz("A#4"), 0.1, duty=0.25), tone(hz("C5"), 0.6, duty=0.25, release=0.3)))
    write("clean", tone(0, 0.5, vol=0.18, wave_="noise", attack=0.1, release=0.3))
    write("bounce", tone(500, 0.08, vol=0.3, duty=0.5, slide=2500, release=0.04))
    write("flip", tone(900, 0.04, vol=0.2, duty=0.125, slide=-3000))
    write("miss", tone(0, 0.08, vol=0.2, wave_="noise"))
    write("sleep", seq(tone(hz("C5"), 0.25, wave_="sine", vol=0.3), tone(hz("G4"), 0.25, wave_="sine", vol=0.3),
                       tone(hz("E4"), 0.5, wave_="sine", vol=0.3, release=0.3)))
    write("wake", notes(["E4", "G4", "C5"], 0.1, wave_="triangle", vol=0.4))
    write("dance", notes(["C5", "E5", "D5", "F5", "E5", "G5"], 0.09, duty=0.25))
    write("play", seq(tone(hz("G5"), 0.06), tone(hz("C6"), 0.06), tone(hz("G5"), 0.06),
                      tone(hz("C6"), 0.12)))
    write("count", tone(hz("A5"), 0.1, duty=0.5))
    write("go", tone(hz("A6"), 0.25, duty=0.5, release=0.1))
    write("purr", seq(*[seq(tone(70, 0.07, vol=0.3, wave_="triangle", vib=2.0, release=0.03),
                            tone(0, 0.03, vol=0.04, wave_="noise")) for _ in range(6)]))
    write("snap", mix(tone(0, 0.12, vol=0.35, wave_="noise", release=0.05),
                      tone(180, 0.12, vol=0.3, duty=0.3, slide=-900)))
    write("jump", tone(250, 0.15, vol=0.25, duty=0.25, slide=1600, release=0.06))
    write("swipe", tone(300, 0.08, vol=0.2, duty=0.25, slide=3000, release=0.04))
    for i, n in enumerate(["C5", "E5", "G5", "C6"]):
        write(f"note_{i}", tone(hz(n), 0.12, duty=0.25, release=0.08))

    # Pista para el minijuego de baile: 120 BPM, 64 tiempos (32 s)
    bpm = 120
    beat = 60 / bpm
    bass_line = ["C3", "C3", "G2", "G2", "A2", "A2", "F2", "G2"]
    lead = ["E5", "G5", "C6", "G5", "D5", "G5", "B5", "G5", "C5", "E5", "A5", "E5", "F5", "A5", "C6", "B5"]
    total = int(64 * beat * SR)
    track = [0.0] * total
    for b in range(64):
        start = int(b * beat * SR)
        bass = tone(hz(bass_line[(b // 2) % 8]), beat * 0.9, vol=0.22, wave_="triangle", release=0.05)
        hat = tone(0, 0.03, vol=0.08 if b % 2 else 0.14, wave_="noise", release=0.02)
        mel = tone(hz(lead[b % 16]), beat * 0.45, vol=0.08, duty=0.25, release=0.05) if b >= 8 else []
        for part in (bass, hat, mel):
            for i, s in enumerate(part):
                if start + i < total:
                    track[start + i] += s
        if b % 2 == 0:
            kick = tone(120, 0.08, vol=0.3, wave_="sine", slide=-900)
            for i, s in enumerate(kick):
                if start + i < total:
                    track[start + i] += s
    write("dance_track", track)
    print("sfx generados en", OUT)


if __name__ == "__main__":
    main()
