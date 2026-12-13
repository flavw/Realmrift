"""Synthesizes layered, studio-style combat and spell SFX in Ogg Vorbis.

Uses resonant state-variable filtering (SVF), detuned unison harmonics, FM bell
partials, pitch-enveloped sub impacts, soft tape saturation, and early-reflection
room tails so spells feel weighty and crisp like modern digital card games.
"""
import math
import random
import struct
from pathlib import Path
from audio_encoding import write_ogg

SR = 48000
OUT = Path(__file__).resolve().parents[1] / "assets" / "audio"


class SVF:
    """Chamberlin State-Variable Filter with dynamic cutoff and resonance."""
    def __init__(self) -> None:
        self.low = 0.0
        self.band = 0.0

    def step(self, x: float, cutoff_hz: float, q: float = 1.4) -> tuple[float, float, float]:
        cutoff = max(30.0, min(SR * 0.42, cutoff_hz))
        f = 2.0 * math.sin(math.pi * cutoff / SR)
        damp = max(0.08, min(1.8, 1.0 / max(0.35, q)))
        self.low += f * self.band
        high = x - self.low - damp * self.band
        self.band += f * high
        # Guard numerical blowup at high Q
        self.low = max(-4.0, min(4.0, self.low))
        self.band = max(-4.0, min(4.0, self.band))
        return self.low, self.band, high


def env_ad(t: float, attack: float, decay: float) -> float:
    if t < 0.0:
        return 0.0
    a = 1.0 if attack <= 0.0 else min(1.0, t / attack)
    return a * math.exp(-t * decay)


def sub_impact(t: float, f_start: float = 130.0, f_end: float = 38.0, p_decay: float = 22.0, a_decay: float = 12.0) -> float:
    if t < 0.0:
        return 0.0
    # Exact integral of f_end + (f_start - f_end) * exp(-p_decay * t)
    phase = 2.0 * math.pi * (f_end * t + (f_start - f_end) * (1.0 - math.exp(-p_decay * t)) / p_decay)
    raw = math.sin(phase) + 0.25 * math.sin(2.0 * phase)
    return math.tanh(raw * 1.45) * env_ad(t, 0.002, a_decay)


def fm_bell(t: float, freq: float, ratio: float = 2.41, index: float = 2.0, decay: float = 6.5, attack: float = 0.002) -> float:
    if t < 0.0:
        return 0.0
    mod_env = math.exp(-t * decay * 1.65)
    mod = index * mod_env * math.sin(2.0 * math.pi * freq * ratio * t)
    carrier = math.sin(2.0 * math.pi * freq * t + mod)
    octave = 0.24 * math.sin(4.0 * math.pi * freq * t + mod * 0.5)
    return (carrier + octave) * env_ad(t, attack, decay)


def unison_chord(t: float, freqs: list[float], detune: float = 0.0045, attack: float = 0.015, decay: float = 4.0, bright: float = 0.35) -> float:
    if t < 0.0:
        return 0.0
    total = 0.0
    for f in freqs:
        for mult in (1.0 - detune, 1.0, 1.0 + detune):
            w = 2.0 * math.pi * f * mult * t
            total += math.sin(w) + bright * math.sin(2.0 * w) + (bright * 0.45) * math.sin(3.0 * w)
    return (total / (len(freqs) * 3.0)) * env_ad(t, attack, decay)


def add_stereo_space(samples: list[float], wet: float = 0.24, room_damp: float = 0.46, pan_sweep: float = 0.0, width: float = 0.32) -> tuple[list[float], list[float]]:
    """Builds a true stereo image from native 48 kHz synthesis:
    - Anchors sub-bass (<180 Hz) dead-center for physical punch
    - Applies subtle stereo chorus & optional pan motion on mid/high frequencies
    - Adds decorrelated Left/Right early reflections & cross-fed damped comb reverb
    """
    n = len(samples)
    sub_svf = SVF()
    chorus_delay_base = int(0.0085 * SR)
    chorus_depth = int(0.0028 * SR)

    dry_l = [0.0] * n
    dry_r = [0.0] * n
    for i, x in enumerate(samples):
        t = i / SR
        progress = i / max(1, n - 1)
        low, _, _ = sub_svf.step(x, 180.0, q=0.75)
        mid_high = x - low
        # True stereo chorus offset on upper spectrum
        mod = math.sin(2.0 * math.pi * 2.6 * t)
        d_l = chorus_delay_base + int(mod * chorus_depth)
        d_r = chorus_delay_base - int(mod * chorus_depth)
        ch_l = (samples[i - d_l] - low) if i >= d_l else 0.0
        ch_r = (samples[i - d_r] - low) if i >= d_r else 0.0
        pan = pan_sweep * (progress * 2.0 - 1.0)
        gain_l = math.cos((pan + 1.0) * math.pi * 0.25) * 1.4142
        gain_r = math.sin((pan + 1.0) * math.pi * 0.25) * 1.4142
        dry_l[i] = low + mid_high * gain_l + ch_l * width * 0.35
        dry_r[i] = low + mid_high * gain_r - ch_r * width * 0.35

    if wet <= 0.0:
        return dry_l, dry_r

    # Decorrelated Left/Right early reflection taps
    taps_l = [(int(0.013 * SR), 0.38), (int(0.029 * SR), -0.26), (int(0.047 * SR), 0.20), (int(0.067 * SR), 0.14)]
    taps_r = [(int(0.019 * SR), 0.36), (int(0.037 * SR), -0.25), (int(0.053 * SR), 0.21), (int(0.073 * SR), 0.14)]
    er_l = [0.0] * n
    er_r = [0.0] * n
    for i in range(n):
        er_l[i] = sum(dry_l[i - d] * g for d, g in taps_l if i >= d)
        er_r[i] = sum(dry_r[i - d] * g for d, g in taps_r if i >= d)

    # Mutually prime stereo damped comb pairs with gentle cross-feed
    rev_l = [0.0] * n
    rev_r = [0.0] * n
    for delay_l_ms, delay_r_ms, fb in ((0.079, 0.089, 0.38), (0.107, 0.119, 0.33)):
        dl = int(delay_l_ms * SR)
        dr = int(delay_r_ms * SR)
        buf_l = [0.0] * n
        buf_r = [0.0] * n
        lp_l = 0.0
        lp_r = 0.0
        for i in range(n):
            del_l = buf_l[i - dl] if i >= dl else 0.0
            del_r = buf_r[i - dr] if i >= dr else 0.0
            lp_l = lp_l * room_damp + del_l * (1.0 - room_damp)
            lp_r = lp_r * room_damp + del_r * (1.0 - room_damp)
            buf_l[i] = dry_l[i] + 0.45 * er_l[i] + (lp_l * 0.82 + lp_r * 0.18) * fb
            buf_r[i] = dry_r[i] + 0.45 * er_r[i] + (lp_r * 0.82 + lp_l * 0.18) * fb
            rev_l[i] += del_l * 0.5
            rev_r[i] += del_r * 0.5

    out_l = [0.0] * n
    out_r = [0.0] * n
    dry_mix = 1.0 - wet * 0.32
    for i in range(n):
        out_l[i] = dry_l[i] * dry_mix + (er_l[i] * 0.65 + rev_l[i] * 0.58) * wet
        out_r[i] = dry_r[i] * dry_mix + (er_r[i] * 0.65 + rev_r[i] * 0.58) * wet
    return out_l, out_r


def render_and_save(name: str, duration: float, generator, wet: float = 0.24, pan_sweep: float = 0.0, width: float = 0.30, target_peak: int = 24000, drive: float = 1.25) -> None:
    count = round(SR * duration)
    raw = generator(count)
    left, right = add_stereo_space(raw, wet=wet, pan_sweep=pan_sweep, width=width)
    shaped_l = []
    shaped_r = []
    for i in range(count):
        t = i / SR
        fade = max(0.0, min(1.0, t / 0.003, (duration - t) / 0.045))
        shaped_l.append(math.tanh(left[i] * drive) * fade)
        shaped_r.append(math.tanh(right[i] * drive) * fade)
    peak = max(max((abs(x) for x in shaped_l), default=1.0), max((abs(x) for x in shaped_r), default=1.0)) or 1.0
    scale = target_peak / peak
    interleaved = []
    for l_val, r_val in zip(shaped_l, shaped_r):
        interleaved.append(max(-32767, min(32767, round(l_val * scale))))
        interleaved.append(max(-32767, min(32767, round(r_val * scale))))
    pcm = struct.pack("<" + "h" * len(interleaved), *interleaved)
    out_path = OUT / f"{name}.ogg"
    write_ogg(out_path, pcm, sample_rate=SR, channels=2, quality=6)
    print(f"{name:14s} | {duration:.2f}s | 48kHz stereo q6 | {out_path.stat().st_size:6d} bytes")


# ---------------------------------------------------------------------------
# Sound Recipes
# ---------------------------------------------------------------------------

def gen_magic(n: int) -> list[float]:
    rng = random.Random(101)
    svf = SVF()
    sparkle_svf = SVF()
    out = []
    notes = [(0.00, 587.33), (0.04, 880.00), (0.08, 1174.66), (0.13, 1479.98)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        cutoff = 380.0 + 1700.0 * math.sin(min(1.0, t / 0.36) * math.pi)
        _, band, _ = svf.step(noise, cutoff, q=3.2)
        whoosh = band * env_ad(t, 0.025, 5.2) * 0.85
        chimes = sum(0.28 * fm_bell(t - st, f, ratio=2.0, index=1.6, decay=7.0) for st, f in notes)
        swirl = 0.28 * math.sin(2.0 * math.pi * (340.0 * t + 520.0 * t * t)) * env_ad(t, 0.01, 5.5)
        _, sp_band, _ = sparkle_svf.step(noise * (1.0 if rng.random() < 0.14 else 0.1), 3200.0, q=4.5)
        sparkles = sp_band * env_ad(t - 0.05, 0.01, 6.5) * 0.45
        punch = 0.35 * sub_impact(t, 120.0, 48.0, 18.0, 14.0)
        out.append(whoosh + chimes + swirl + sparkles + punch)
    return out


def gen_astral(n: int) -> list[float]:
    """Chama Astral: cosmic starfire comet whoosh -> radiant astral detonation."""
    rng = random.Random(102)
    comet_svf = SVF()
    blast_svf = SVF()
    out = []
    hit_t = 0.19
    bells = [(hit_t, 783.99), (hit_t + 0.025, 1174.66), (hit_t + 0.055, 1567.98), (hit_t + 0.09, 1975.53)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        # Rising comet
        c_cut = 420.0 + 2400.0 * min(1.0, t / hit_t) ** 1.5
        _, c_band, _ = comet_svf.step(noise, c_cut, q=3.6)
        comet_env = math.sin(min(1.0, t / (hit_t + 0.05)) * math.pi) if t < hit_t + 0.05 else 0.0
        comet = c_band * comet_env * 0.9 + 0.32 * unison_chord(t, [392.0 + 480.0 * t, 587.33 + 720.0 * t], attack=0.01, decay=6.5)
        # Astral nova impact
        u = t - hit_t
        boom = 0.85 * sub_impact(u, 155.0, 40.0, 22.0, 10.5)
        b_cut = 2800.0 * math.exp(-max(0.0, u) * 7.5) + 260.0
        b_low, b_band, _ = blast_svf.step(noise, b_cut, q=1.9)
        plasma = (b_low * 0.55 + b_band * 0.65) * env_ad(u, 0.003, 7.2)
        star_chimes = sum(0.24 * fm_bell(t - st, f, ratio=2.41, index=1.9, decay=6.2) for st, f in bells)
        out.append(comet + boom + plasma + star_chimes)
    return out


def gen_lightning(n: int) -> list[float]:
    """Descarga Condutora: high-voltage electric arc snap, jagged crackle & thunder."""
    rng = random.Random(103)
    arc_svf = SVF()
    thunder_svf = SVF()
    out = []
    arc_gate = 0.0
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        if rng.random() < 0.035 * math.exp(-t * 4.2):
            arc_gate = rng.uniform(0.7, 1.4)
        arc_gate *= 0.92
        zap_phase = 2.0 * math.pi * (2600.0 * t * math.exp(-t * 16.0) + 190.0 * t)
        zap = 0.55 * math.sin(zap_phase + 1.8 * math.sin(zap_phase * 2.7)) * env_ad(t, 0.001, 22.0)
        _, arc_bp, arc_hp = arc_svf.step(noise, 1900.0 + 2200.0 * arc_gate, q=4.2)
        crackle = (arc_bp * 0.8 + arc_hp * 0.35) * (0.35 * env_ad(t, 0.001, 9.0) + arc_gate)
        t_low, _, _ = thunder_svf.step(noise, 340.0 * math.exp(-t * 3.0) + 95.0, q=1.6)
        flutter = 0.72 + 0.28 * math.sin(2.0 * math.pi * 23.0 * t)
        thunder = t_low * env_ad(t, 0.004, 4.8) * flutter * 1.15
        punch = 0.95 * sub_impact(t, 165.0, 36.0, 26.0, 11.0)
        out.append(zap + crackle + thunder + punch)
    return out


def gen_fire(n: int) -> list[float]:
    """Mãos Flamejantes / Fire burst: crisp ignition whoosh, roaring turbulence & embers."""
    rng = random.Random(104)
    roar_svf = SVF()
    whoosh_svf = SVF()
    ember_svf = SVF()
    out = []
    ember = 0.0
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        turb = 1.0 + 0.28 * math.sin(2.0 * math.pi * 12.5 * t) + 0.18 * math.sin(2.0 * math.pi * 27.0 * t)
        low, band, _ = roar_svf.step(noise, (1650.0 * math.exp(-t * 3.4) + 320.0) * turb, q=1.75)
        roar = (low * 0.75 + band * 0.65) * env_ad(t, 0.014, 3.6) * 1.15
        _, w_band, _ = whoosh_svf.step(noise, 600.0 + 1500.0 * math.exp(-((t - 0.08) / 0.09) ** 2), q=2.8)
        ignition = w_band * env_ad(t, 0.005, 8.5) * 0.9
        if rng.random() < 0.0045:
            ember = rng.uniform(0.6, 1.2)
        ember *= 0.88
        _, e_bp, _ = ember_svf.step(noise * ember, 2900.0, q=5.0)
        punch = 0.72 * sub_impact(t, 118.0, 42.0, 18.0, 10.0)
        out.append(roar + ignition + e_bp * 0.9 + punch)
    return out


def gen_fireball(n: int) -> list[float]:
    """Bola de Fogo: incoming blazing meteor whistle -> massive concussive explosion."""
    rng = random.Random(105)
    fly_svf = SVF()
    boom_svf = SVF()
    crackle_svf = SVF()
    out = []
    impact = 0.22
    ember = 0.0
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        # Incoming projectile whoosh
        fly_cut = 280.0 + 1450.0 * min(1.0, t / max(0.01, impact)) ** 1.7
        _, f_band, _ = fly_svf.step(noise, fly_cut, q=3.4)
        fly_env = math.sin(min(1.0, t / (impact + 0.04)) * math.pi) if t < impact + 0.04 else 0.0
        whistle = 0.22 * math.sin(2.0 * math.pi * (520.0 * t - 340.0 * t * t)) * fly_env
        fly = f_band * fly_env * 0.95 + whistle
        # Concussive detonation
        u = t - impact
        sub = 1.15 * sub_impact(u, 160.0, 33.0, 24.0, 8.5)
        turb = 1.0 + 0.25 * math.sin(2.0 * math.pi * 15.0 * max(0.0, u))
        b_low, b_band, _ = boom_svf.step(noise, (2900.0 * math.exp(-max(0.0, u) * 5.2) + 240.0) * turb, q=1.65)
        blast = (b_low * 0.85 + b_band * 0.75) * env_ad(u, 0.003, 4.2)
        if u > 0.0 and rng.random() < 0.006:
            ember = rng.uniform(0.6, 1.3)
        ember *= 0.90
        _, c_bp, _ = crackle_svf.step(noise * ember, 2700.0, q=4.5)
        out.append(fly + sub + blast + c_bp * 0.8)
    return out


def gen_sandstorm(n: int) -> list[float]:
    """Tempestade de Areia: howling dual-formant desert gale & swirling sand grit."""
    rng = random.Random(106)
    wind1 = SVF()
    wind2 = SVF()
    grit_svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        gust1 = math.sin(min(1.0, t / 0.85) * math.pi)
        gust2 = math.sin(min(1.0, max(0.0, (t - 0.08) / 0.78)) * math.pi)
        _, b1, _ = wind1.step(noise, 290.0 + 540.0 * gust1 + 90.0 * math.sin(2.0 * math.pi * 5.5 * t), q=4.6)
        _, b2, _ = wind2.step(noise, 680.0 + 920.0 * gust2 + 140.0 * math.cos(2.0 * math.pi * 7.2 * t), q=4.0)
        _, g_bp, g_hp = grit_svf.step(noise, 2900.0 + 800.0 * gust1, q=2.2)
        sand_grit = (g_bp * 0.45 + g_hp * 0.28) * (0.5 + 0.5 * math.sin(2.0 * math.pi * 14.0 * t)) * gust1
        rumble = 0.34 * math.sin(2.0 * math.pi * (78.0 * t + 6.0 * math.sin(4.0 * t))) * gust1
        out.append((b1 * 0.95 + b2 * 0.75) * gust1 + sand_grit + rumble)
    return out


def gen_necrotic(n: int) -> list[float]:
    """Maré Sepulcral / Disparo Necrótico: abyssal tritone drone, spectral whisper & hollow bell."""
    rng = random.Random(107)
    crypt1 = SVF()
    crypt2 = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        swell = math.sin(min(1.0, t / 0.32) * math.pi * 0.5) * math.exp(-max(0.0, t - 0.18) * 3.8)
        _, f1, _ = crypt1.step(noise, 560.0 - 250.0 * min(1.0, t / 0.65), q=6.0)
        _, f2, _ = crypt2.step(noise, 1220.0 - 520.0 * min(1.0, t / 0.65), q=5.2)
        whisper = (f1 * 0.85 + f2 * 0.65) * swell
        # Dark tritone sub-choir (D2 + Ab2 + D3)
        drone = unison_chord(t, [73.42, 103.83, 146.83], detune=0.007, attack=0.03, decay=3.6, bright=0.42) * 0.65
        # Eerie descending soul chime
        bend_f = 622.25 - 75.0 * min(1.0, t / 0.5)
        soul_bell = 0.32 * fm_bell(t - 0.04, bend_f, ratio=1.414, index=1.8, decay=5.2, attack=0.012)
        pulse = 0.55 * sub_impact(t, 105.0, 36.0, 14.0, 8.5)
        out.append(whisper + drone + soul_bell + pulse)
    return out


def gen_roots(n: int) -> list[float]:
    """Raízes Enredantes: earthen thud, taut creaking wood fibers & leafy snap."""
    rng = random.Random(108)
    wood_svf = SVF()
    leaf_svf = SVF()
    out = []
    creak_times = [0.02, 0.06, 0.105, 0.155, 0.21, 0.27, 0.34, 0.42]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        earth = 0.78 * sub_impact(t, 110.0, 40.0, 20.0, 11.0)
        creak_exc = 0.0
        for idx, ct in enumerate(creak_times):
            u = t - ct
            if 0.0 <= u < 0.06:
                f = 210.0 + idx * 34.0
                creak_exc += math.sin(2.0 * math.pi * (f * u - 90.0 * u * u)) * math.exp(-u * 65.0)
        _, w_band, _ = wood_svf.step(creak_exc + noise * 0.18 * env_ad(t, 0.01, 5.0), 460.0 + 380.0 * t, q=3.8)
        _, l_band, _ = leaf_svf.step(noise, 2600.0, q=3.0)
        leaves = l_band * env_ad(t - 0.03, 0.015, 6.8) * 0.55
        out.append(earth + creak_exc * 0.55 + w_band * 0.9 + leaves)
    return out


def gen_regeneration(n: int) -> list[float]:
    """Seiva Renovadora / Regeneração: warm organic marimba-harp triad & sap droplets."""
    rng = random.Random(109)
    breeze_svf = SVF()
    out = []
    notes = [(0.00, 392.00), (0.07, 493.88), (0.14, 587.33), (0.21, 783.99)]
    drops = [(0.04, 1150.0), (0.13, 1420.0), (0.23, 1680.0)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, b_band, _ = breeze_svf.step(noise, 900.0 + 700.0 * math.sin(min(1.0, t / 0.5) * math.pi), q=3.0)
        chimes = sum(0.32 * fm_bell(t - st, f, ratio=2.0, index=0.85, decay=7.5, attack=0.004) for st, f in notes)
        sap = 0.0
        for st, f in drops:
            u = t - st
            if u >= 0.0:
                sap += 0.22 * math.sin(2.0 * math.pi * (f * u + 1200.0 * u * u)) * math.exp(-u * 42.0)
        out.append(chimes + sap + b_band * env_ad(t, 0.02, 5.5) * 0.25)
    return out


def gen_heal(n: int) -> list[float]:
    """Cura / Luz Restauradora: warm celestial choir swell + crystalline bell cascade."""
    rng = random.Random(110)
    air_svf = SVF()
    out = []
    bells = [(0.00, 659.25), (0.075, 830.61), (0.15, 987.77), (0.225, 1318.51)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, shimmer_bp, _ = air_svf.step(noise, 2400.0 + 900.0 * math.sin(t * 6.0), q=4.0)
        pad = 0.42 * unison_chord(t, [329.63, 415.30, 493.88, 659.25], detune=0.004, attack=0.035, decay=3.6, bright=0.28)
        cascade = sum(0.28 * fm_bell(t - st, f, ratio=2.0, index=1.1, decay=6.0, attack=0.004) for st, f in bells)
        halo = shimmer_bp * env_ad(t, 0.04, 4.8) * 0.24
        out.append(pad + cascade + halo)
    return out


def gen_holy_beam(n: int) -> list[float]:
    """Luz Restauradora vs Undead: focused searing sunbeam & sanctifying chime."""
    rng = random.Random(111)
    sear_svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, s_band, _ = sear_svf.step(noise, 2500.0 * math.exp(-t * 4.5) + 650.0, q=3.2)
        choir = 0.52 * unison_chord(t, [440.0, 659.25, 880.0, 1108.73], detune=0.005, attack=0.008, decay=4.5, bright=0.5)
        bell = 0.38 * fm_bell(t, 1318.51, ratio=2.0, index=1.8, decay=6.5) + 0.25 * fm_bell(t - 0.04, 1760.0, ratio=2.0, index=1.5, decay=7.5)
        punch = 0.65 * sub_impact(t, 135.0, 48.0, 20.0, 12.0)
        out.append(choir + bell + s_band * env_ad(t, 0.004, 6.2) * 0.65 + punch)
    return out


def gen_shadow(n: int) -> list[float]:
    """Passo das Sombras / Emboscada: silky double shadow-whoosh & blade whisper."""
    rng = random.Random(112)
    w1 = SVF()
    w2 = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, b1, _ = w1.step(noise, 1950.0 * math.exp(-t * 7.5) + 320.0, q=3.8)
        _, b2, _ = w2.step(noise, 450.0 + 1850.0 * math.exp(-((t - 0.16) / 0.08) ** 2), q=4.2)
        swoosh = b1 * env_ad(t, 0.006, 9.0) * 0.85 + b2 * env_ad(t - 0.08, 0.012, 7.5) * 0.85
        blade = 0.20 * fm_bell(t - 0.04, 2480.0, ratio=1.57, index=1.6, decay=18.0, attack=0.001)
        sub = 0.52 * sub_impact(t, 92.0, 38.0, 18.0, 13.0)
        out.append(swoosh + blade + sub)
    return out


def gen_fortify(n: int) -> list[float]:
    """Postura de Ferro / Reconstrução: forged armor lock, anvil ring & bastion thud."""
    rng = random.Random(113)
    clank_svf = SVF()
    out = []
    modes = [(430.0, 0.45, 9.0), (712.0, 0.36, 11.0), (1185.0, 0.28, 13.5), (1860.0, 0.22, 16.0), (2740.0, 0.15, 21.0)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, bp, _ = clank_svf.step(noise, 1450.0, q=2.4)
        impact_transient = bp * env_ad(t, 0.001, 42.0) * 0.9
        lock_click = bp * env_ad(t - 0.075, 0.001, 48.0) * 0.55
        metal = sum(a * math.sin(2.0 * math.pi * f * t) * env_ad(t, 0.001, d) for f, a, d in modes)
        chord = 0.28 * unison_chord(t - 0.02, [220.0, 329.63, 440.0], attack=0.01, decay=5.5, bright=0.35)
        sub = 0.82 * sub_impact(t, 128.0, 44.0, 22.0, 12.0)
        out.append(impact_transient + lock_click + metal + chord + sub)
    return out


def gen_roar(n: int) -> list[float]:
    """Clamor da Ruína / Pintura de Guerra / Matilha: primal war-drum & warhorn surge."""
    rng = random.Random(114)
    horn_svf = SVF()
    breath_svf = SVF()
    out = []
    phase1 = 0.0
    phase2 = 0.0
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        drum = 0.95 * sub_impact(t, 125.0, 38.0, 22.0, 9.5)
        vib = 1.0 + 0.012 * math.sin(2.0 * math.pi * 17.0 * t)
        f1 = (130.81 + 14.0 * min(1.0, t / 0.18)) * vib
        f2 = f1 * 1.498
        phase1 += f1 / SR
        phase2 += f2 / SR
        # Band-limited rich brass/growl waveform
        brass = sum((1.0 / k) * (math.sin(2.0 * math.pi * k * phase1) + 0.7 * math.sin(2.0 * math.pi * k * phase2)) for k in range(1, 9))
        swell = math.sin(min(1.0, t / 0.22) * math.pi * 0.5) * math.exp(-max(0.0, t - 0.16) * 4.2)
        low, band, _ = horn_svf.step(brass * 0.45, 380.0 + 1250.0 * swell, q=2.3)
        _, b_bp, _ = breath_svf.step(noise, 720.0 + 500.0 * swell, q=2.6)
        out.append(drum + (low * 0.75 + band * 0.55) * swell + b_bp * swell * 0.35)
    return out


def gen_antimagic(n: int) -> list[float]:
    """Antimagia: arcane forcefield magnetic deflection + prism crystal shatter."""
    rng = random.Random(115)
    ward_svf = SVF()
    out = []
    shards = [(0.03, 2150.0), (0.065, 2680.0), (0.10, 3180.0), (0.145, 2420.0), (0.19, 3620.0)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        # Deflection warp
        deflect = 0.55 * math.sin(2.0 * math.pi * (520.0 * t - 360.0 * t * t) + 2.2 * math.sin(2.0 * math.pi * 180.0 * t) * math.exp(-t * 10.0)) * env_ad(t, 0.002, 7.5)
        counter = 0.32 * math.sin(2.0 * math.pi * (310.0 * t + 780.0 * t * t)) * env_ad(t, 0.005, 8.5)
        prism = sum(0.24 * fm_bell(t - st, f, ratio=2.73, index=2.1, decay=16.0, attack=0.001) for st, f in shards)
        _, bp, _ = ward_svf.step(noise, 1800.0, q=3.5)
        punch = 0.65 * sub_impact(t, 140.0, 50.0, 24.0, 14.0)
        out.append(deflect + counter + prism + bp * env_ad(t, 0.002, 18.0) * 0.4 + punch)
    return out


def gen_acid(n: int) -> list[float]:
    """Sopro Ácido: pressurized corrosive breath & bubbling vitriol sizzle."""
    rng = random.Random(116)
    hiss_svf = SVF()
    sizzle_svf = SVF()
    out = []
    bubbles = [(0.05 + k * 0.055, 420.0 + (k * 173) % 460) for k in range(10)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        env = math.sin(min(1.0, t / 0.68) * math.pi)
        _, h_bp, _ = hiss_svf.step(noise, 950.0 + 1100.0 * env, q=2.6)
        _, s_bp, s_hp = sizzle_svf.step(noise, 3400.0, q=3.4)
        bub = 0.0
        for st, f in bubbles:
            u = t - st
            if 0.0 <= u < 0.08:
                bub += 0.25 * math.sin(2.0 * math.pi * (f * u + 1600.0 * u * u)) * math.exp(-u * 40.0)
        low_growl = 0.28 * math.sin(2.0 * math.pi * 92.0 * t) * env
        out.append(h_bp * env * 0.85 + (s_bp * 0.4 + s_hp * 0.25) * env + bub + low_growl)
    return out


def gen_buff(n: int) -> list[float]:
    rng = random.Random(117)
    svf = SVF()
    out = []
    notes = [(0.00, 440.0), (0.055, 554.37), (0.11, 659.25), (0.165, 880.0)]
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, bp, _ = svf.step(noise, 900.0 + 1400.0 * min(1.0, t / 0.35), q=3.2)
        chord = 0.38 * unison_chord(t, [220.0, 329.63, 440.0], attack=0.015, decay=5.2, bright=0.35)
        bells = sum(0.26 * fm_bell(t - st, f, ratio=2.0, index=1.2, decay=8.0) for st, f in notes)
        out.append(chord + bells + bp * env_ad(t, 0.015, 7.0) * 0.32 + 0.35 * sub_impact(t, 110.0, 48.0, 16.0, 14.0))
    return out


def gen_resonance(n: int) -> list[float]:
    rng = random.Random(118)
    svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, bp, _ = svf.step(noise, 1600.0 + 600.0 * math.sin(t * 14.0), q=4.5)
        chord = 0.45 * unison_chord(t, [440.0, 659.25, 880.0, 1318.51], detune=0.006, attack=0.012, decay=4.2, bright=0.4)
        shimmer = 0.28 * fm_bell(t, 880.0, ratio=3.0, index=1.4, decay=5.8) + 0.22 * fm_bell(t - 0.06, 1318.51, ratio=2.0, index=1.3, decay=6.5)
        out.append(chord + shimmer + bp * env_ad(t, 0.02, 5.5) * 0.25)
    return out


def gen_devotion(n: int) -> list[float]:
    rng = random.Random(119)
    svf = SVF()
    out = []
    notes = [(0.00, 523.25), (0.065, 659.25), (0.13, 783.99), (0.195, 1046.50)]
    for i in range(n):
        t = i / SR
        _, bp, _ = svf.step(rng.uniform(-1.0, 1.0), 2100.0, q=3.8)
        pad = 0.40 * unison_chord(t, [261.63, 392.00, 523.25], detune=0.004, attack=0.025, decay=3.5, bright=0.32)
        bells = sum(0.28 * fm_bell(t - st, f, ratio=2.0, index=1.15, decay=5.2) for st, f in notes)
        out.append(pad + bells + bp * env_ad(t, 0.03, 4.8) * 0.2)
    return out


def gen_fury(n: int) -> list[float]:
    rng = random.Random(120)
    svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        low, band, _ = svf.step(noise, 420.0 + 1300.0 * math.exp(-((t - 0.1) / 0.14) ** 2), q=2.5)
        surge = 0.55 * unison_chord(t, [146.83, 220.0, 293.66], detune=0.008, attack=0.01, decay=4.8, bright=0.55)
        punch = 0.85 * sub_impact(t, 135.0, 42.0, 20.0, 11.0)
        out.append(surge + (low * 0.45 + band * 0.65) * env_ad(t, 0.008, 6.0) + punch)
    return out


def gen_block(n: int) -> list[float]:
    rng = random.Random(121)
    svf = SVF()
    out = []
    modes = [(315.0, 0.65, 13.0), (785.0, 0.48, 15.0), (1320.0, 0.34, 18.0), (2240.0, 0.22, 23.0)]
    for i in range(n):
        t = i / SR
        _, bp, _ = svf.step(rng.uniform(-1.0, 1.0), 1700.0, q=2.8)
        clang = sum(a * math.sin(2.0 * math.pi * f * t + 0.6 * math.sin(4.0 * math.pi * f * t) * math.exp(-t * 30.0)) * env_ad(t, 0.001, d) for f, a, d in modes)
        punch = 0.72 * sub_impact(t, 145.0, 52.0, 26.0, 16.0)
        out.append(clang + bp * env_ad(t, 0.001, 45.0) * 0.75 + punch)
    return out


def gen_poison_throw(n: int) -> list[float]:
    rng = random.Random(122)
    svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        _, bp, _ = svf.step(rng.uniform(-1.0, 1.0), 600.0 + 1500.0 * min(1.0, t / 0.28), q=3.4)
        clink = 0.28 * fm_bell(t, 2350.0, ratio=1.71, index=1.4, decay=24.0, attack=0.001)
        spin = 0.26 * math.sin(2.0 * math.pi * (420.0 * t + 640.0 * t * t)) * env_ad(t, 0.01, 8.5)
        out.append(bp * env_ad(t, 0.012, 7.5) * 0.85 + clink + spin)
    return out


def gen_poison_apply(n: int) -> list[float]:
    rng = random.Random(123)
    svf = SVF()
    out = []
    bubbles = [(0.00, 580.0), (0.065, 430.0), (0.13, 690.0), (0.20, 370.0), (0.27, 520.0)]
    for i in range(n):
        t = i / SR
        _, bp, hp = svf.step(rng.uniform(-1.0, 1.0), 2600.0 * math.exp(-t * 3.5) + 700.0, q=3.0)
        glass = 0.30 * fm_bell(t, 2850.0, ratio=2.33, index=1.8, decay=26.0, attack=0.001)
        bub = 0.0
        for st, f in bubbles:
            u = t - st
            if u >= 0.0:
                bub += 0.36 * math.sin(2.0 * math.pi * (f * u - 480.0 * u * u)) * env_ad(u, 0.002, 28.0)
        out.append(glass + bub + (bp * 0.45 + hp * 0.2) * env_ad(t, 0.003, 7.5))
    return out


def gen_poison_tick(n: int) -> list[float]:
    rng = random.Random(124)
    svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        _, bp, _ = svf.step(rng.uniform(-1.0, 1.0), 1900.0 * math.exp(-t * 5.0) + 500.0, q=3.2)
        sting = 0.45 * sub_impact(t, 165.0, 48.0, 22.0, 13.0)
        sizzle = 0.26 * fm_bell(t, 920.0, ratio=1.63, index=1.7, decay=15.0, attack=0.002)
        out.append(sting + sizzle + bp * env_ad(t, 0.002, 11.0) * 0.65)
    return out


def gen_summon(n: int) -> list[float]:
    """Board summon: tactile card-slam thud + noble ascending portal triad."""
    rng = random.Random(125)
    svf = SVF()
    out = []
    notes = [(0.00, 523.25), (0.075, 659.25), (0.15, 783.99)]
    for i in range(n):
        t = i / SR
        _, bp, _ = svf.step(rng.uniform(-1.0, 1.0), 750.0 + 1100.0 * min(1.0, t / 0.25), q=2.8)
        slam = 0.68 * sub_impact(t, 125.0, 44.0, 24.0, 14.0)
        triad = sum(0.28 * fm_bell(t - st, f, ratio=2.0, index=1.05, decay=7.8, attack=0.003) for st, f in notes)
        warm = 0.26 * unison_chord(t, [261.63, 392.00], attack=0.012, decay=5.8, bright=0.3)
        out.append(slam + triad + warm + bp * env_ad(t, 0.006, 8.0) * 0.35)
    return out


def gen_attack(n: int) -> list[float]:
    """Physical combat hit: fast weapon/claw air whoosh -> meaty armored thud."""
    rng = random.Random(126)
    whoosh_svf = SVF()
    hit_svf = SVF()
    out = []
    hit_t = 0.085
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, w_bp, _ = whoosh_svf.step(noise, 550.0 + 1450.0 * math.exp(-((t - 0.045) / 0.035) ** 2), q=3.0)
        whoosh = w_bp * math.exp(-((t - 0.048) / 0.038) ** 2) * 0.72
        u = t - hit_t
        impact = 1.05 * sub_impact(u, 155.0, 40.0, 28.0, 16.0)
        h_low, h_bp, _ = hit_svf.step(noise, 1600.0 * math.exp(-max(0.0, u) * 18.0) + 280.0, q=1.9)
        crunch = (h_low * 0.5 + h_bp * 0.7) * env_ad(u, 0.001, 22.0)
        steel = 0.22 * fm_bell(u, 1180.0, ratio=1.68, index=1.8, decay=28.0, attack=0.001)
        out.append(whoosh + impact + crunch + steel)
    return out


def gen_castle(n: int) -> list[float]:
    """Direct castle strike: heavy siege boom, masonry debris & resonant bell tone."""
    rng = random.Random(127)
    stone_svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        low, bp, _ = stone_svf.step(noise, 1450.0 * math.exp(-t * 8.0) + 190.0, q=1.8)
        siege = 1.15 * sub_impact(t, 118.0, 32.0, 20.0, 8.8)
        debris = (low * 0.65 + bp * 0.75) * env_ad(t, 0.002, 9.5)
        bell = 0.24 * fm_bell(t, 428.0, ratio=1.52, index=1.5, decay=7.5, attack=0.002)
        out.append(siege + debris + bell)
    return out


def gen_death(n: int) -> list[float]:
    """Creature defeated: dark descending spirit sigh, scattering dust & low thud."""
    rng = random.Random(128)
    dust_svf = SVF()
    out = []
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        _, d_bp, _ = dust_svf.step(noise, 1500.0 * math.exp(-t * 4.2) + 260.0, q=2.6)
        fall = 0.52 * math.sin(2.0 * math.pi * (310.0 * t - 185.0 * t * t)) * env_ad(t, 0.006, 5.8)
        undertone = 0.35 * math.sin(2.0 * math.pi * (155.0 * t - 92.0 * t * t)) * env_ad(t, 0.008, 6.2)
        thud = 0.60 * sub_impact(t, 105.0, 36.0, 18.0, 12.0)
        out.append(fall + undertone + thud + d_bp * env_ad(t, 0.008, 6.5) * 0.55)
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    # (name, duration, generator, wet_reverb, stereo_pan_sweep, stereo_width)
    bank = [
        ("summon", 0.56, gen_summon, 0.24, 0.00, 0.32),
        ("attack", 0.36, gen_attack, 0.15, 0.10, 0.20),
        ("castle", 0.62, gen_castle, 0.24, 0.00, 0.28),
        ("death", 0.58, gen_death, 0.24, 0.00, 0.28),
        ("magic", 0.68, gen_magic, 0.26, 0.14, 0.38),
        ("astral", 0.74, gen_astral, 0.28, 0.20, 0.42),
        ("lightning", 0.65, gen_lightning, 0.22, 0.12, 0.36),
        ("fire", 0.76, gen_fire, 0.20, 0.15, 0.32),
        ("fireball", 0.86, gen_fireball, 0.24, 0.24, 0.38),
        ("sandstorm", 0.88, gen_sandstorm, 0.24, 0.34, 0.45),
        ("necrotic", 0.80, gen_necrotic, 0.30, 0.18, 0.44),
        ("roots", 0.64, gen_roots, 0.18, 0.08, 0.28),
        ("regeneration", 0.62, gen_regeneration, 0.26, 0.10, 0.36),
        ("heal", 0.74, gen_heal, 0.30, 0.00, 0.44),
        ("holy_beam", 0.66, gen_holy_beam, 0.28, 0.00, 0.40),
        ("shadow", 0.56, gen_shadow, 0.22, 0.26, 0.38),
        ("fortify", 0.60, gen_fortify, 0.22, 0.00, 0.28),
        ("roar", 0.72, gen_roar, 0.24, 0.00, 0.38),
        ("antimagic", 0.60, gen_antimagic, 0.26, 0.00, 0.42),
        ("acid", 0.72, gen_acid, 0.20, 0.18, 0.34),
        ("buff", 0.56, gen_buff, 0.26, 0.00, 0.36),
        ("resonance", 0.68, gen_resonance, 0.28, 0.00, 0.44),
        ("devotion", 0.76, gen_devotion, 0.30, 0.00, 0.44),
        ("fury", 0.58, gen_fury, 0.20, 0.00, 0.32),
        ("block", 0.44, gen_block, 0.20, 0.00, 0.26),
        ("poison_throw", 0.36, gen_poison_throw, 0.15, 0.22, 0.26),
        ("poison_apply", 0.48, gen_poison_apply, 0.20, 0.00, 0.30),
        ("poison_tick", 0.40, gen_poison_tick, 0.18, 0.00, 0.28),
    ]
    for name, dur, fn, wet, pan, width in bank:
        render_and_save(name, dur, fn, wet=wet, pan_sweep=pan, width=width)


if __name__ == "__main__":
    main()
