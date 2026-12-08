#!/usr/bin/env python3
"""Olta'nın bütün seslerini kodla üretir (sentez; dışarıdan ses dosyası yok).
Yapı taşları, buluntu ve arayüz sesleri Kazı'nın tools/make_sounds.py'sinden; balık tutma
sesleri bu oyun için yazıldı.

Çıktı (assets/audio/):
  sfx/<ad>_<n>.wav   kısa efektler (mono, 44,1 kHz, 16 bit); aynı adın 1..n çeşidi
  loops/<ad>.wav     döngüler (makara, gerilim gıcırtısı)
  ambience/<ad>.ogg  ortam döngüleri (göl: su, kuş, rüzgâr; gece: cırcır böceği, kurbağa; yağmur; Buz Gölü: rüzgâr ve
                     buzun çınlaması (ice), kar (snow))
  music/<ad>.ogg     müzik: dört vaktin sakin döngüleri ve Nine'nin dükkânının valsi (stereo)

Kullanım:  python3 tools/make_sounds.py            (hepsi)
           python3 tools/make_sounds.py bite reel  (adı bunlarla başlayanlar)
Gerekenler: python3 + numpy; .ogg için ffmpeg (libvorbis). Rastgelelik sabit tohumlu:
aynı komut hep aynı sesleri üretir. Üretimden sonra: godot --headless --path . --import
Ses adları scripts/autoload/sounds.gd'deki BANK ve LOOPS ile aynı olmalı (test denetler).
"""

import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

SR = 44100
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")


# --- Yapı taşları ----------------------------------------------------------------

def frames(dur):
    return int(round(dur * SR))


def tl(n):
    return np.arange(n) / SR


def rng(seed):
    return np.random.default_rng(seed)


def fit(x, n):
    """x'i n örneğe kırpar ya da sıfırla uzatır."""
    if len(x) >= n:
        return x[:n]
    return np.concatenate([x, np.zeros(n - len(x))])


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[: len(p)] += p
    return out


def place(out, x, start):
    """x'i out içine start örneğinden itibaren ekler (taşan kısım atılır)."""
    if start >= len(out) or start + len(x) <= 0:
        return
    a = max(start, 0)
    b = min(start + len(x), len(out))
    out[a:b] += x[a - start: b - start]


def spectral(x, lo=None, hi=None, slope=2.0, peaks=()):
    """Sıfır fazlı FFT süzgeci: lo üstünü / hi altını geçirir (yumuşak kenar), peaks:
    [(merkez Hz, genişlik Hz, kazanç)] tepe bantları ekler."""
    n = len(x)
    size = 1 << (2 * n - 1).bit_length()
    spec = np.fft.rfft(x, size)
    f = np.fft.rfftfreq(size, 1.0 / SR)
    h = np.ones_like(f)
    if hi is not None:
        h *= 1.0 / np.sqrt(1.0 + (f / hi) ** (2 * slope))
    if lo is not None:
        h *= 1.0 / np.sqrt(1.0 + (lo / np.maximum(f, 1e-3)) ** (2 * slope))
    for center, width, gain in peaks:
        h += gain / (1.0 + ((f - center) / (width * 0.5)) ** 2)
    return np.fft.irfft(spec * h, size)[:n]


def band(x, lo, hi, slope=2.0):
    return spectral(x, lo, hi, slope)


def sweep_band(x, f_from, f_to, q=2.0, block=1024):
    """Merkezi zamanla kayan bant geçiren (whoosh): örtüşen pencerelerle FFT."""
    n = len(x)
    hop = block // 2
    win = np.hanning(block)
    out = np.zeros(n + 2 * block)
    count = max(1, (n + hop - 1) // hop)
    padded = np.concatenate([x, np.zeros(2 * block)])
    f = np.fft.rfftfreq(block, 1.0 / SR)
    for k in range(count + 1):
        s = k * hop
        seg = padded[s: s + block] * win
        t = min(1.0, s / max(1, n))
        center = f_from * (f_to / f_from) ** t
        width = center / q
        h = 1.0 / (1.0 + ((f - center) / (width * 0.5)) ** 2)
        out[s: s + block] += np.fft.irfft(np.fft.rfft(seg) * h, block)
    return out[:n]


def env_exp(n, tau, attack=0.0):
    t = tl(n)
    e = np.exp(-t / max(tau, 1e-5))
    if attack > 0:
        e *= np.clip(t / attack, 0.0, 1.0)
    return e


def env_ar(n, attack, release):
    """Yükselip (attack) sonra doğrusal sönen zarf; toplam n örnek."""
    t = tl(n)
    dur = n / SR
    up = np.clip(t / max(attack, 1e-5), 0.0, 1.0)
    down = np.clip((dur - t) / max(release, 1e-5), 0.0, 1.0)
    return np.minimum(up, down)


def sine(freq, n, phase=0.0):
    """Sabit ya da zamanla değişen (dizi) frekansta sinüs."""
    if np.isscalar(freq):
        return np.sin(2 * np.pi * freq * tl(n) + phase)
    return np.sin(2 * np.pi * np.cumsum(freq) / SR + phase)


def noise(n, seed):
    return rng(seed).standard_normal(n)


def brown(n, seed):
    w = rng(seed).standard_normal(n)
    b = np.cumsum(w)
    b -= spectral(b, None, 20.0, 1.0)  # yavaş kaymayı at
    return b / (np.max(np.abs(b)) + 1e-9)


def partials(freq, n, spec, seed=0):
    """Toplamsal ton: spec = [(oran, genlik, sönüm saniye)]. Rastgele başlangıç fazlı."""
    r = rng(seed)
    out = np.zeros(n)
    t = tl(n)
    for ratio, amp, tau in spec:
        f = freq * ratio
        if f >= SR * 0.45:
            continue
        out += amp * np.sin(2 * np.pi * f * t + r.uniform(0, 2 * np.pi)) * np.exp(-t / tau)
    return out


def thump(freq, n, tau, drop=0.8, drop_tau=0.015):
    """Darbe gümbürtüsü: perdesi hızla düşen sinüs."""
    t = tl(n)
    f = freq * (1.0 + drop * np.exp(-t / drop_tau))
    return sine(f, n) * np.exp(-t / tau)


def crackles(n, seed, count, spread, lo, hi, tau=0.004, start=0.0):
    """Döküntü: zamana yayılmış kısa kırıntı sesleri (sıklık başta fazla)."""
    r = rng(seed)
    out = np.zeros(n)
    grain = frames(0.03)
    for _ in range(count):
        at = start + spread * (r.random() ** 2)
        g = band(r.standard_normal(grain), lo, hi) * env_exp(grain, tau * r.uniform(0.6, 1.6))
        place(out, g * r.uniform(0.3, 1.0), frames(at))
    return out


def fm(freq, n, ratio, index, tau, index_tau=None):
    t = tl(n)
    idx = index * np.exp(-t / (index_tau or tau))
    mod = np.sin(2 * np.pi * freq * ratio * t) * idx
    return np.sin(2 * np.pi * freq * t + mod) * np.exp(-t / tau)


def midi(note):
    return 440.0 * 2.0 ** ((note - 69) / 12.0)


def reverb(x, seconds=1.6, seed=7, damp=3500.0):
    """Sentetik yankı: sönen gürültüden darbe yanıtı ile FFT evrişimi (yalnızca ıslak)."""
    n_ir = frames(seconds)
    ir = noise(n_ir, seed) * np.exp(-tl(n_ir) / (seconds / 5.0))
    ir = spectral(ir, 120.0, damp, 1.0)
    ir[: frames(0.012)] = 0.0  # ön gecikme
    ir /= np.sqrt(np.sum(ir ** 2)) + 1e-9
    size = 1 << (len(x) + n_ir).bit_length()
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)
    return y[: len(x) + n_ir]


def finish(x, peak_db=-1.0, fade_out=0.01, fade_in=0.0):
    """Sonu yumuşat, tepe seviyesini ayarla."""
    x = np.array(x, dtype=np.float64)
    if fade_out > 0:
        k = min(len(x), frames(fade_out))
        x[-k:] *= np.linspace(1.0, 0.0, k)
    if fade_in > 0:
        k = min(len(x), frames(fade_in))
        x[:k] *= np.linspace(0.0, 1.0, k)
    peak = np.max(np.abs(x)) + 1e-9
    return x * (10 ** (peak_db / 20.0) / peak)


def soft_clip(x, drive=1.0):
    return np.tanh(x * drive) / np.tanh(drive)


def loop_seam(x, overlap):
    """Döngünün sonunu başına harmanlar: dikişsiz döngü (uzunluk overlap kadar kısalır)."""
    k = frames(overlap)
    body = x[:-k].copy()
    fade = np.linspace(0.0, 1.0, k)
    body[:k] = body[:k] * fade + x[-k:] * (1.0 - fade)
    return body


# --- Yazma ------------------------------------------------------------------------

def write_wav(path, x, channels=1):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = np.clip(x, -1.0, 1.0)
    pcm = (data * 32767.0).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


def write_ogg(path, x, channels=1, quality=4):
    """ffmpeg (libvorbis) ile .ogg; yoksa yanına .wav yazar."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, "a.wav")
        write_wav(wav, x, channels)
        try:
            subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis",
                            "-q:a", str(quality), path], check=True)
        except (OSError, subprocess.CalledProcessError):
            write_wav(path[:-4] + ".wav", x, channels)
            print("  ffmpeg yok: .wav yazıldı")


def stereo(left, right):
    n = max(len(left), len(right))
    out = np.zeros(n * 2)
    out[0::2] = fit(left, n)
    out[1::2] = fit(right, n)
    return out


def unit(x):
    return x / (np.max(np.abs(x)) + 1e-9)


# --- Buluntu ve arayüz (Kazı'dan) ------------------------------------------------------

def chime(freq, n, bright=1.0, tau=0.6):
    """Çelesta / müzik kutusu tınısı."""
    x = partials(freq, n, [(1.0, 1.0, tau), (2.0, 0.35 * bright, tau * 0.55), (3.0, 0.12 * bright, tau * 0.3),
                           (4.12, 0.08 * bright, tau * 0.15)])
    return x * np.clip(tl(n) / 0.003, 0, 1)


def arpeggio(notes, gap, n, bright=1.0, tau=0.6, decay=1.0):
    out = np.zeros(n)
    for i, note in enumerate(notes):
        tone = chime(midi(note), n, bright, tau) * (decay ** i)
        place(out, tone, frames(i * gap))
    return out


def brass(freq, n, hold):
    """Basit bakır üflemeli: süzgeci açılıp kapanan testere dişi."""
    t = tl(n)
    saw = np.zeros(n)
    for k in range(1, 16):
        if freq * k > 9000:
            break
        saw += np.sin(2 * np.pi * freq * k * t + 0.3 * k) / k
    attack = np.clip(t / 0.02, 0, 1)
    release = np.clip((hold + 0.15 - t) / 0.15, 0, 1)
    bright = spectral(saw, None, 2500.0, 1.5)
    return bright * attack * release


def find(rarity):
    """Nadirliğe göre buluntu sesi (1 Sıradan .. 5 Efsanevi)."""
    if rarity <= 1:
        n = frames(0.7)
        x = arpeggio([84, 91], 0.06, n, 0.7, 0.45)
        return finish(x, -1.0, 0.1)
    if rarity == 2:
        n = frames(0.9)
        x = arpeggio([84, 88, 91], 0.055, n, 0.8, 0.5)
        return finish(x + 0.25 * reverb(x, 0.8)[:n], -1.0, 0.15)
    if rarity == 3:
        n = frames(1.4)
        x = arpeggio([79, 84, 88, 91, 96], 0.06, n, 1.0, 0.55, 0.92)
        shimmer = band(noise(n, 3), 5000, 11000) * env_ar(n, 0.15, 0.9) * 0.05
        x = x + shimmer
        return finish(x + 0.3 * reverb(x, 1.2)[:n], -1.0, 0.2)
    if rarity == 4:
        n = frames(1.9)
        x = arpeggio([81, 84, 88, 93, 96, 100], 0.07, n, 1.0, 0.6, 0.94)
        pad = np.zeros(n)
        for note in (57, 60, 64):
            pad += sine(midi(note), n) * env_ar(n, 0.35, 1.2)
        x = x + 0.25 * pad
        x = x + 0.06 * band(noise(n, 4), 6000, 12000) * env_ar(n, 0.3, 1.4)
        return finish(x + 0.35 * reverb(x, 1.6)[:n], -1.0, 0.3)
    # Efsanevi: bakır üflemeli kısa fanfar + çelesta + timpani + parıltı.
    n = frames(2.6)
    out = np.zeros(n)
    stabs = [(0.0, 0.12), (0.13, 0.12), (0.26, 0.9)]
    chord = [60, 64, 67, 72]
    for at, dur in stabs:
        seg_n = frames(dur + 0.3)
        seg = np.zeros(seg_n)
        for note in chord:
            seg += brass(midi(note), seg_n, dur)
        place(out, seg, frames(at))
    out = unit(out) * 0.6
    out += 0.45 * unit(arpeggio([84, 88, 91, 96, 100], 0.07, n, 1.0, 0.7))
    out += 0.4 * thump(55, n, 0.35, 0.3)
    out += 0.07 * band(noise(n, 5), 6000, 12000) * env_ar(n, 0.4, 2.0)
    return finish(out + 0.35 * reverb(out, 1.8)[:n], -1.0, 0.4)


def buzz(notes, each):
    n = frames(each * len(notes) + 0.05)
    out = np.zeros(n)
    for i, note in enumerate(notes):
        seg_n = frames(each)
        t = tl(seg_n)
        f = midi(note)
        sq = sum(np.sin(2 * np.pi * f * k * t) / k for k in (1, 3, 5, 7))
        seg = spectral(sq, None, 1800.0) * env_ar(seg_n, 0.008, 0.04)
        place(out, seg, frames(i * each))
    return finish(out, -1.0, 0.02)


def ui_tap(seed):
    n = frames(0.08)
    f = 1650 * (1.0 + 0.06 * (seed - 1))
    x = sine(f, n) * env_exp(n, 0.016, 0.001) + 0.25 * sine(f * 2, n) * env_exp(n, 0.01)
    x += 0.2 * unit(band(noise(n, seed), 3000, 9000)) * env_exp(n, 0.002)
    return finish(x, -1.0, 0.01)


def panel(opening):
    n = frames(0.26)
    a, b = (500, 2200) if opening else (2000, 450)
    x = unit(sweep_band(noise(n, 13 if opening else 14), a, b, 2.0)) * fit(env_ar(frames(0.17), 0.03, 0.12), n)
    t = tl(n)
    pop_f = (600 + 300 * np.clip(t / 0.05, 0, 1)) if opening else (520 - 160 * np.clip(t / 0.05, 0, 1))
    pop = sine(pop_f, n) * np.exp(-np.maximum(t - 0.13, 0) / 0.04) * (t > 0.13)
    return finish(0.6 * x + 0.5 * pop, -1.0, 0.02)


def card():
    n = frames(0.2)
    t = tl(n)
    x = unit(sweep_band(noise(n, 15), 900, 3200, 2.0)) * fit(env_ar(frames(0.16), 0.02, 0.12), n)
    x *= 0.75 + 0.25 * np.sin(2 * np.pi * 42 * t)
    return finish(x, -1.0, 0.02)


def travel():
    """Haritadan geçiş: ekran kararırken yumuşak bir hışırtı, varışta hafif bir çan."""
    n = frames(0.8)
    swoosh = unit(sweep_band(noise(n, 17), 280, 1700, 1.8)) * fit(env_ar(frames(0.48), 0.2, 0.28), n)
    bell = np.zeros(n)
    place(bell, chime(midi(84), frames(0.45), 0.6, 0.3), frames(0.32))
    place(bell, 0.6 * chime(midi(91), frames(0.4), 0.5, 0.25), frames(0.4))
    return finish(0.55 * swoosh + 0.4 * bell, -3.0, 0.05)


def record():
    n = frames(1.0)
    x = arpeggio([79, 84, 88, 91], 0.07, n, 0.9, 0.45)
    return finish(x + 0.25 * reverb(x, 0.9)[:n], -1.0, 0.15)


def tutorial():
    n = frames(1.0)
    x = arpeggio([79, 76], 0.18, n, 0.6, 0.5, 0.9)
    return finish(x + 0.2 * reverb(x, 0.8)[:n], -1.0, 0.15)


# --- Balık tutma ---------------------------------------------------------------------

def bubble(f_from, f_to, n, tau, glide=0.03):
    """Su damlası / kabarcık: perdesi hızla yükselen sinüs (plop)."""
    t = tl(n)
    f = f_from + (f_to - f_from) * (1.0 - np.exp(-t / glide))
    return sine(f, n) * env_exp(n, tau, 0.002)


def splash_noise(n, seed, lo=400, hi=6000, tau=0.12, attack=0.004):
    return unit(band(noise(n, seed), lo, hi)) * env_exp(n, tau, attack)


def cast(seed):
    """Atış: oltanın havayı yarması (vınlama) ve makaradan boşalan misina."""
    n = frames(0.5)
    whoosh = unit(sweep_band(noise(n, seed), 500, 2600, 2.2)) * fit(env_ar(frames(0.32), 0.05, 0.25), n)
    zip_n = frames(0.42)
    ticks = np.zeros(zip_n)
    tick = unit(band(noise(frames(0.01), seed + 5), 2500, 8000)) * env_exp(frames(0.01), 0.0015)
    rate = 34.0
    k = 0
    at = 0.06
    while at < 0.4:
        place(ticks, tick * (1.0 - at / 0.45), frames(at))
        k += 1
        at += 1.0 / (rate * (1.0 - 0.5 * at))
    return finish(0.8 * whoosh + 0.35 * fit(ticks, n), -1.0, 0.03)


def plop(seed):
    """Şamandıra suya düşer: kabarcık + kısa sıçrama."""
    r = rng(seed)
    n = frames(0.45)
    x = 0.9 * bubble(r.uniform(380, 460), r.uniform(1050, 1300), n, 0.07)
    x += 0.35 * splash_noise(n, seed, 800, 6000, 0.05)
    x += 0.2 * bubble(900, 1800, n, 0.03) * (tl(n) > 0.05)
    return finish(x + 0.12 * reverb(x, 0.6)[:n], -1.0, 0.05)


def nibble(seed):
    """Dürtme: şamandıranın tıkırdaması ve minik bir kabarcık."""
    r = rng(seed)
    n = frames(0.16)
    x = 0.7 * bubble(r.uniform(700, 820), r.uniform(1500, 1700), n, 0.025, 0.01)
    x += 0.35 * unit(band(noise(n, seed), 2500, 7000)) * env_exp(n, 0.004)
    return finish(x, -1.0, 0.02)


def bite():
    """Isırma: şamandıra dalar (derin bloop + sıçrama) ve zil çalar."""
    n = frames(0.9)
    t = tl(n)
    dive = sine(260 - 120 * np.clip(t / 0.15, 0, 1), n) * env_exp(n, 0.12, 0.003)
    splash = splash_noise(n, 71, 300, 5000, 0.16)
    bell = np.zeros(n)
    place(bell, fm(midi(88), frames(0.7), 3.5, 1.4, 0.28, 0.06), frames(0.05))
    place(bell, 0.6 * fm(midi(93), frames(0.6), 3.5, 1.2, 0.22, 0.05), frames(0.14))
    x = 0.7 * dive + 0.45 * splash + 0.55 * unit(bell)
    return finish(x + 0.18 * reverb(x, 0.8)[:n], -1.0, 0.1)


def hook():
    """VUR: oltanın şaklaması ve balığın ağırlığı."""
    n = frames(0.4)
    whip = unit(sweep_band(noise(n, 72), 3000, 700, 3.0)) * fit(env_ar(frames(0.12), 0.005, 0.1), n)
    x = 0.7 * whip + 0.7 * thump(120, n, 0.09, 0.6) + 0.3 * splash_noise(n, 73, 400, 4000, 0.1)
    return finish(x, -1.0, 0.05)


def warn():
    """Patlama uyarısı: misinanın gerilip gıcırdaması."""
    n = frames(0.32)
    t = tl(n)
    f = 420 + 160 * np.sin(2 * np.pi * 7 * t) + 90 * t / 0.32
    rasp = np.zeros(n)
    for k in range(1, 9):
        rasp += np.sin(2 * np.pi * np.cumsum(f * k) / SR) / k
    grain = 0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 38 * t))
    x = spectral(rasp, 300, 3500) * grain * env_ar(n, 0.02, 0.12)
    return finish(x, -1.0, 0.03)


def snap():
    """Misina kopar: tel çınlaması (perdesi düşen) ve boşalan çıt."""
    n = frames(0.6)
    t = tl(n)
    f = 1500 * np.exp(-t / 0.25) + 300
    twang = (sine(f, n) + 0.4 * sine(f * 2.01, n)) * env_exp(n, 0.12, 0.001)
    crack = unit(band(noise(n, 74), 2000, 9000)) * env_exp(n, 0.006)
    return finish(0.7 * twang + 0.6 * crack, -1.0, 0.05)


def escape():
    """Balık kaçtı: alçalan bloop ve uzaklaşan sıçrama."""
    n = frames(0.7)
    t = tl(n)
    blub = sine(520 * np.exp(-t / 0.2) + 140, n) * env_exp(n, 0.18, 0.004)
    swish = splash_noise(n, 75, 400, 3500, 0.2) * np.clip(1.0 - t / 0.6, 0, 1)
    return finish(0.7 * blub + 0.35 * swish, -1.0, 0.08)


def splash(seed):
    """Balık suyu döver (patlama): kısa, dolu bir şapırtı."""
    r = rng(seed)
    n = frames(0.42)
    x = splash_noise(n, seed, 250, 6000, 0.1)
    x += 0.4 * unit(crackles(n, seed + 1, 14, 0.25, 1500, 7000))
    x += 0.3 * bubble(r.uniform(300, 420), r.uniform(800, 1000), n, 0.05)
    return finish(x, -1.0, 0.06)


def wood_step(seed):
    """İskele tahtasında adım (karada da yumuşak ses olarak kullanılır)."""
    r = rng(seed)
    n = frames(0.14)
    x = 0.8 * thump(140 * r.uniform(0.9, 1.1), n, 0.03, 0.5)
    x += 0.4 * unit(band(noise(n, seed), 200, 1800)) * env_exp(n, 0.018, 0.002)
    return finish(x, -1.0, 0.02)


def scare():
    """Gölge korktu: hızlı kaçışın suda bıraktığı fışırtı."""
    n = frames(0.45)
    x = unit(sweep_band(noise(n, 76), 2400, 600, 2.0)) * fit(env_ar(frames(0.35), 0.01, 0.3), n)
    return finish(0.8 * x + 0.3 * splash_noise(n, 77, 500, 4000, 0.08), -1.0, 0.04)


def reel_in():
    """Geri sarma: makaranın hızlı tıkırtısı."""
    n = frames(0.42)
    out = np.zeros(n)
    tick = unit(band(noise(frames(0.012), 78), 1800, 7000)) * env_exp(frames(0.012), 0.002)
    for i in range(int(0.38 * 28)):
        place(out, tick * (0.6 + 0.4 * (i % 2)), frames(i / 28.0))
    return finish(out, -1.0, 0.03)


def reel_loop():
    """Makara döngüsü (1 sn, dikişsiz): saniyede 24 tık ve hafif mekanik vızıltı."""
    n = frames(1.0)
    t = tl(n)
    out = np.zeros(n)
    tick = unit(band(noise(frames(0.012), 79), 1500, 6500)) * env_exp(frames(0.012), 0.0025)
    for i in range(24):
        place(out, tick * (0.75 + 0.25 * ((i * 7) % 3) / 2.0), frames(i / 24.0))
    hum = 0.08 * np.sin(2 * np.pi * 96 * t) + 0.04 * np.sin(2 * np.pi * 192 * t)
    return finish(out + hum, -2.0, 0.0)


def strain_loop():
    """Gerilim döngüsü (1,2 sn): kopmak üzere olan misinanın inleyen gıcırtısı."""
    dur = 1.2
    n = frames(dur)
    # Üç tur üretilip süzülür, ortadaki tur alınır: süzgecin kenar etkisi dikişe düşmez.
    n3 = 3 * n
    t = tl(n3)
    f = 330 + 40 * np.sin(2 * np.pi * (1.0 / dur) * t) + 18 * np.sin(2 * np.pi * (5.0 / dur) * t)
    tone = np.zeros(n3)
    for k in range(1, 10):
        tone += np.sin(2 * np.pi * k * (np.cumsum(f) - f[0]) / SR + k) / (k ** 1.2)
    grain = 0.55 + 0.45 * np.abs(np.sin(2 * np.pi * (45.0 / dur) * t))
    x = (spectral(tone, 250, 3200) * grain)[n: 2 * n]
    return finish(x, -3.0, 0.0)


def amb_lake():
    """Göl: kıyıya vuran küçük dalgalar, uzak kuşlar, hafif rüzgâr (24 sn döngü)."""
    dur = 24.0
    n = frames(dur + 3.0)
    t = tl(n)
    wind = spectral(brown(n, 81), 40.0, 500.0, 1.0)
    gust = 0.5 + 0.25 * np.sin(2 * np.pi * 0.06 * t) + 0.15 * np.sin(2 * np.pi * 0.15 * t + 0.8)
    x = 0.5 * unit(wind) * gust
    r = rng(82)
    laps = np.zeros(n)
    at = 0.3
    while at < dur + 2.5:
        ln = frames(r.uniform(0.5, 0.9))
        lap = unit(band(noise(ln, int(at * 100)), 250, 2200)) * env_ar(ln, r.uniform(0.15, 0.3), 0.4)
        place(laps, lap * r.uniform(0.4, 0.9), frames(at))
        at += r.uniform(1.0, 2.2)
    x += 0.35 * laps
    birds = np.zeros(n)
    for group in range(5):
        at = 2.0 + group * 4.6 + r.uniform(-0.8, 0.8)
        base = r.uniform(2400, 3800)
        for k in range(r.integers(2, 5)):
            cn = frames(r.uniform(0.08, 0.16))
            ct = tl(cn)
            f = base * (1.0 + 0.2 * np.sin(2 * np.pi * r.uniform(10, 20) * ct)) * (1 + 0.12 * ct / (cn / SR))
            place(birds, sine(f, cn) * env_ar(cn, 0.01, 0.06) * r.uniform(0.5, 1.0), frames(at + k * r.uniform(0.12, 0.22)))
    x += 0.14 * birds + 0.05 * reverb(birds, 1.4, 83)[:n]
    return finish(loop_seam(x, 3.0), -7.0, 0.0)


# --- Dükkân ----------------------------------------------------------------------------

def coin_clink(freq, n, seed):
    """Tek bir madeni paranın çınlaması: uyumsuz kısmi tonlar, hızlı sönüm."""
    x = partials(freq, n, [(1.0, 1.0, 0.18), (2.76, 0.6, 0.12), (5.4, 0.35, 0.07), (8.93, 0.2, 0.04)], seed)
    x += 0.15 * unit(band(noise(n, seed), 4000, 11000)) * env_exp(n, 0.004)
    return x * np.clip(tl(n) / 0.001, 0, 1)


def coins():
    """Satış: tezgâha dökülen paralar (birkaç çınlama), sonda kısa bir çelesta."""
    n = frames(1.0)
    out = np.zeros(n)
    r = rng(601)
    at = 0.0
    for k in range(7):
        place(out, coin_clink(r.uniform(2400, 3600), frames(0.35), 610 + k) * r.uniform(0.5, 1.0), frames(at))
        at += r.uniform(0.04, 0.09)
    out = unit(out) * 0.7 + 0.45 * unit(arpeggio([88, 91, 96], 0.06, n, 0.8, 0.4))
    return finish(out + 0.2 * reverb(out, 0.7)[:n], -1.0, 0.1)


def buy():
    """Satın alma: tezgâh zili (iki vuruş) ve bir para çınlaması."""
    n = frames(0.9)
    bell = partials(midi(88), n, [(1.0, 1.0, 0.5), (2.0, 0.4, 0.3), (2.98, 0.25, 0.2), (4.1, 0.12, 0.1)], 620)
    place(bell, partials(midi(93), n, [(1.0, 1.0, 0.45), (2.0, 0.35, 0.25), (3.0, 0.2, 0.15)], 621), frames(0.09))
    out = 0.6 * unit(bell)
    place(out, 0.4 * unit(coin_clink(3100, frames(0.3), 622)), frames(0.02))
    return finish(out + 0.25 * reverb(out, 0.8)[:n], -1.0, 0.1)


def sting():
    """Efsanevi gölge yakında: alçak bir akorun üstünde yükselen, yankılı gizemli üç nota."""
    n = frames(2.2)
    pad = np.zeros(n)
    for note in (50, 57, 62):
        pad += sine(midi(note), n) * env_ar(n, 0.5, 1.6)
    pad = spectral(pad, None, 1800.0)
    x = 0.35 * unit(pad) + 0.6 * unit(arpeggio([74, 78, 81, 86], 0.16, n, 0.7, 0.9, 0.95))
    x += 0.05 * band(noise(n, 640), 5000, 11000) * env_ar(n, 0.6, 1.5)
    return finish(x + 0.45 * reverb(x, 1.8)[:n], -1.0, 0.4)


def rank_up():
    """Rütbe atlama: yükselen parlak arpej, altında kısa bir bakır akor."""
    n = frames(1.5)
    x = 0.7 * unit(arpeggio([72, 76, 79, 84, 88], 0.08, n, 1.0, 0.5))
    horn = np.zeros(n)
    for note in (60, 64, 67):
        place(horn, brass(midi(note), frames(0.75), 0.42), frames(0.36))
    x += 0.32 * unit(horn)
    return finish(x + 0.3 * reverb(x, 1.0)[:n], -1.0, 0.2)


def equip():
    """Kuşanma: takımın yerine oturan kısa tahta vuruşu ve metal tıkırtısı."""
    n = frames(0.18)
    out = 0.7 * unit(thump(240, n, 0.03, 0.4)) + 0.45 * unit(band(noise(n, 630), 2500, 8000)) * env_exp(n, 0.006)
    m = frames(0.05)
    place(out, 0.35 * unit(band(noise(m, 631), 3000, 9000)) * env_exp(m, 0.004), frames(0.06))
    return finish(out, -1.0, 0.01)


def lure_plop(seed):
    """Yapay yem suya düşer: şamandıradan küçük ve keskin bir kabarcık, hafif metal tıkırtısı."""
    r = rng(seed)
    n = frames(0.3)
    x = 0.8 * bubble(r.uniform(600, 700), r.uniform(1500, 1800), n, 0.04)
    x += 0.25 * splash_noise(n, seed, 1500, 8000, 0.03)
    x += 0.2 * unit(partials(r.uniform(3200, 3600), n, [(1.0, 1.0, 0.05), (2.7, 0.4, 0.03)], seed))
    return finish(x + 0.1 * reverb(x, 0.4)[:n], -1.0, 0.04)


def strike():
    """Yırtıcının saldırısı (spin): suyun şaplaması ve kısa bir gümbürtü."""
    n = frames(0.55)
    slap = splash_noise(n, 761, 300, 7000, 0.09, 0.002)
    x = 0.8 * slap + 0.7 * thump(150, n, 0.07, 0.7) + 0.3 * bubble(300, 900, n, 0.05)
    return finish(x + 0.15 * reverb(x, 0.6)[:n], -1.0, 0.06)


def snag():
    """Yem takıldı (spin): gerilen misinanın titremesi ve ota takılan yemin boğuk vuruşu."""
    n = frames(0.5)
    twang = unit(partials(196, n, [(1.0, 1.0, 0.18), (2.0, 0.5, 0.12), (3.0, 0.3, 0.08)], 771))
    x = 0.55 * twang + 0.6 * thump(90, n, 0.06, 0.3)
    x += 0.25 * unit(band(noise(n, 772), 200, 1200)) * env_exp(n, 0.05)
    return finish(x, -1.0, 0.08)


def rise(seed):
    """Alabalık sineği alır (sinek, halka): yüzeyde küçük bir şapırtı ve kısa emme kabarcığı."""
    r = rng(seed)
    n = frames(0.35)
    x = 0.7 * bubble(r.uniform(480, 560), r.uniform(1300, 1600), n, 0.03)
    x += 0.35 * splash_noise(n, seed, 900, 6000, 0.05, 0.003)
    return finish(x + 0.1 * reverb(x, 0.4)[:n], -1.0, 0.04)


def bell_tink(seed):
    """Dip zili tek tük (koklama): küçük pirinç zilin kısa çınlaması ve dilinin tıkırtısı."""
    r = rng(seed)
    n = frames(0.5)
    f = r.uniform(2350, 2650)
    x = unit(partials(f, n, [(1.0, 1.0, 0.22), (2.32, 0.45, 0.12), (4.1, 0.25, 0.06), (5.6, 0.12, 0.04)], seed))
    m = frames(0.02)
    place(x, 0.3 * unit(band(noise(m, seed + 1), 3000, 9000)) * env_exp(m, 0.003), 0)
    return finish(x + 0.12 * reverb(x, 0.5, seed)[:n], -1.0, 0.05)


def bell_loop():
    """Koşu döngüsü (1 sn, dikişsiz): durmadan çalan zil (saniyede 11 vuruş) ve makaradan boşalan
    misinanın hızlı tıkırtısı."""
    n = frames(1.0)
    out = np.zeros(n)
    r = rng(790)
    for i in range(11):
        f = 2500 * (1.0 + 0.04 * ((i * 5) % 3 - 1))
        ting = unit(partials(f, frames(0.12), [(1.0, 1.0, 0.06), (2.32, 0.4, 0.04), (4.1, 0.2, 0.02)], 791 + i))
        place(out, ting * r.uniform(0.6, 1.0), frames(i / 11.0))
    tick = unit(band(noise(frames(0.008), 795), 2500, 8000)) * env_exp(frames(0.008), 0.002)
    for i in range(36):
        place(out, 0.25 * tick, frames(i / 36.0))
    return finish(out, -2.0, 0.0)


def drill_loop():
    """Buz burgusu döngüsü (1 sn, dikişsiz; Buz Gölü): bıçağın buzu kazıyan hırıltısı (saniyede 4 kazıma: burgu saniyede
    iki tur döner, iki bıçak), alttan boğuk gıcırtı ve kırılan buz kırıntılarının çıtırtısı."""
    overlap = 0.25
    n = frames(1.0 + overlap)
    t = tl(n)
    grind = unit(band(noise(n, 861), 700, 5000))
    pulse = 0.35 + 0.65 * np.abs(np.sin(2 * np.pi * 2.0 * t)) ** 2
    groan = unit(spectral(brown(n, 862), 90.0, 500.0, 1.5, ((240.0, 60.0, 1.5),)))
    r = rng(864)
    ticks = np.zeros(n)
    for _ in range(30):
        tn = frames(0.03)
        tick = band(r.standard_normal(tn), 2500, 9000) * env_exp(tn, 0.004)
        place(ticks, tick * r.uniform(0.3, 1.0), frames(r.uniform(0.0, 1.0 + overlap)))
    x = 0.6 * grind * pulse + 0.3 * groan * (0.6 + 0.4 * pulse) + 0.35 * unit(ticks)
    return finish(loop_seam(x, overlap), -2.0, 0.0)


def trap_place(seed):
    """Kerevit tuzağı suya bırakılır: iri bir plop, tel kafesin kısa tıkırtıları ve batan kabarcıklar."""
    r = rng(seed)
    n = frames(0.75)
    x = 0.8 * bubble(r.uniform(320, 380), r.uniform(900, 1100), n, 0.06)
    x += 0.4 * splash_noise(n, seed, 500, 5000, 0.09)
    for i, t in enumerate((0.03, 0.07, 0.12)):
        m = frames(0.06)
        clink = partials(r.uniform(2600, 3400), m, [(1.0, 1.0, 0.02), (2.4, 0.5, 0.012)], seed + i)
        place(x, 0.22 * unit(clink), frames(t))
    for i in range(4):
        m = frames(0.12)
        place(x, 0.25 * bubble(r.uniform(700, 900), r.uniform(1500, 2000), m, 0.03), frames(0.22 + 0.09 * i))
    return finish(x + 0.12 * reverb(x, 0.5)[:n], -1.0, 0.08)


def trap_collect():
    """Tuzak çekilir (şıkırtı): sudan çıkan kafesin şıpırtısı, damlalar ve kerevitlerin kabuğunun tel
    kafese çarpan kuru tıkırtıları."""
    r = rng(811)
    n = frames(0.9)
    x = 0.5 * splash_noise(n, 812, 600, 7000, 0.12, 0.01)
    for i in range(6):
        m = frames(0.08)
        drop = bubble(r.uniform(900, 1300), r.uniform(1800, 2600), m, 0.015)
        place(x, 0.3 * drop, frames(0.15 + 0.1 * i + r.uniform(0.0, 0.04)))
    for i in range(10):
        m = frames(0.025)
        tick = unit(band(noise(m, 820 + i), 2500, 9000)) * env_exp(m, 0.004)
        place(x, r.uniform(0.15, 0.3) * tick, frames(0.1 + 0.06 * i + r.uniform(0.0, 0.03)))
    return finish(x + 0.1 * reverb(x, 0.4)[:n], -1.0, 0.1)


# --- Çalgılar (vakit müzikleri, dükkân ezgisi ve Reels müziği) --------------------------------
# tools/reels_music.py bunları buradan alır (Reels müziği bit bit aynı kalır). Süreler saniye; bas ve
# süpürme örnek sayısı alır (Reels vuruşa, oyunun müziği ölçüye göre keser).

def kick(gain=1.0):
    n = frames(0.45)
    body = thump(50.0, n, 0.26, 1.6, 0.025)
    click = band(noise(n, 11), 1800, 7000) * env_exp(n, 0.003)
    return (body + 0.35 * click) * gain


def clap(seed):
    n = frames(0.35)
    out = np.zeros(n)
    r = rng(seed)
    for k, at in enumerate((0.0, 0.011, 0.023)):
        burst = band(r.standard_normal(n), 900, 5200) * env_exp(n, 0.009 if k < 2 else 0.05)
        place(out, burst * (0.7 if k < 2 else 1.0), frames(at))
    return out * 0.5


def snare(seed, gain=1.0):
    n = frames(0.25)
    hiss = band(noise(n, seed), 1500, 9000) * env_exp(n, 0.05)
    body = sine(185.0, n) * env_exp(n, 0.04)
    return (0.7 * hiss + 0.5 * body) * gain


def shaker(seed, gain=1.0):
    n = frames(0.09)
    return band(noise(n, seed), 5500, 14000) * env_ar(n, 0.006, 0.07) * gain


def hat(seed, gain=1.0):
    n = frames(0.06)
    return band(noise(n, seed), 8000, 16000) * env_exp(n, 0.012) * gain


def crash(seed, gain=1.0, length=2.2):
    n = frames(length)
    x = band(noise(n, seed), 2800, 15000) * env_exp(n, length / 3.2, 0.002)
    return x * gain


def timpani(note, gain=1.0):
    n = frames(1.4)
    f = midi(note)
    x = partials(f, n, [(1.0, 1.0, 0.7), (1.5, 0.35, 0.4), (2.0, 0.2, 0.3)], seed=note)
    x += 0.4 * thump(f, n, 0.3, 0.4)
    return x * np.clip(tl(n) / 0.004, 0, 1) * gain


def bass(note, n, seed):
    """Tellere vurulmuş bas (n örnek): sinüs + ikinci harmonik, yumuşak süzgeç."""
    f = midi(note)
    t = tl(n)
    x = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(4 * np.pi * f * t + 0.4) + 0.12 * np.sin(6 * np.pi * f * t)
    env = np.exp(-t / 0.32) * np.clip(t / 0.004, 0, 1)
    env *= np.clip((n / SR - t) / 0.03, 0, 1)
    return spectral(x * env, None, 900.0, 1.5)


def marimba(note, seed, gain=1.0):
    n = frames(0.8)
    f = midi(note)
    x = partials(f, n, [(1.0, 1.0, 0.36), (3.93, 0.32, 0.07), (9.2, 0.08, 0.025)], seed=seed)
    mallet = band(noise(n, seed + 5), 1500, 6000) * env_exp(n, 0.002)
    return (x + 0.15 * mallet) * np.clip(tl(n) / 0.002, 0, 1) * gain


def celesta(note, seed, gain=1.0, tau=0.7):
    n = frames(min(3.0, tau * 4.0))
    return chime(midi(note), n, 0.9, tau) * gain


def bell(note, seed, gain=1.0):
    """Çan: uyumsuz kısmi tonlarla uzun sönüm (efsanevi gölgenin sessizliği)."""
    n = frames(3.0)
    f = midi(note)
    x = partials(f, n, [(1.0, 1.0, 1.6), (2.76, 0.4, 0.9), (5.4, 0.18, 0.5), (8.93, 0.08, 0.3)], seed=seed)
    return x * np.clip(tl(n) / 0.002, 0, 1) * gain


def pluck(note, length, seed, bright=0.6):
    """Karplus-Strong tel: y[n] = d · (y[n-P] + y[n-P+1]) / 2. Blok blok (P-1 örnek): her blok yalnızca
    hesaplanmış örnekleri okur. bright düşükse ud gibi koyu."""
    n = frames(length)
    f = midi(note)
    period = max(3, int(round(SR / f)))
    r = rng(seed)
    excite = spectral(r.uniform(-1.0, 1.0, period * 4), None, 2000 + 6000 * bright, 1.0)[:period]
    out = np.zeros(n)
    out[: min(period, n)] = excite[: min(period, n)]
    decay = 0.996
    k = period
    while k < n:
        end = min(n, k + period - 1)
        out[k:end] = decay * 0.5 * (out[k - period: end - period] + out[k - period + 1: end - period + 1])
        k = end
    return out * np.clip((length - tl(n)) / 0.05, 0, 1)


def kalimba(note, seed, gain=1.0, tau=0.9):
    """Kalimba (başparmak piyanosu): metal dilin temel tonu ve uyumsuz üst tonu, parmak tıkı."""
    n = frames(min(3.0, tau * 3.5))
    f = midi(note)
    x = partials(f, n, [(1.0, 1.0, tau), (5.95, 0.22, tau * 0.12), (3.01, 0.07, tau * 0.3)], seed=seed)
    tick = band(noise(n, seed + 3), 2000, 7000) * env_exp(n, 0.0015)
    return (x + 0.12 * tick) * np.clip(tl(n) / 0.0015, 0, 1) * gain


def pad(notes, n, attack=0.4, release=0.5, bright=2200.0, seed=0):
    """Telli pad: notalar başına üç hafif akortsuz testere dişi, yumuşak süzgeç; stereo (sol, sağ)."""
    t = tl(n)
    left = np.zeros(n)
    right = np.zeros(n)
    r = rng(seed)
    for note in notes:
        f = midi(note)
        for detune, side in ((-0.09, 0), (0.0, 2), (0.08, 1)):
            ff = f * 2 ** (detune / 12.0)
            saw = np.zeros(n)
            phase = r.uniform(0, 2 * np.pi)
            for h in range(1, 12):
                if ff * h > 8000:
                    break
                saw += np.sin(2 * np.pi * ff * h * t + phase * h) / h
            if side in (0, 2):
                left += saw
            if side in (1, 2):
                right += saw
    env = env_ar(n, attack, release)
    left = spectral(left, None, bright, 1.2) * env
    right = spectral(right, None, bright, 1.2) * env
    scale = 1.0 / max(1, len(notes) * 3)
    return left * scale, right * scale


def brass_chord(notes, hold, gain=1.0):
    n = frames(hold + 0.5)
    out = np.zeros(n)
    for note in notes:
        out += brass(midi(note), n, hold)
    return unit(out) * gain


def riser(n, seed, gain=1.0):
    """Yükselen süpürme (n örnek): bandı yükselen gürültü + yükselen sinüs; sonu bir sonraki vuruşa varır."""
    x = sweep_band(noise(n, seed), 400.0, 7000.0, 2.5)
    t = tl(n)
    tone = np.sin(2 * np.pi * np.cumsum(220.0 * 2 ** (2.0 * t / (n / SR))) / SR) * 0.15
    ramp = (t / (n / SR)) ** 2
    return (x * 0.8 + tone) * ramp * gain


class Mix:
    """Stereo karıştırıcı: kaydırma (pan), yankı gönderimi, insan eli gibi küçük kayma ve ses farkı."""

    def __init__(self, n, seed=2024):
        self.n = n
        self.l = np.zeros(n)
        self.r = np.zeros(n)
        self.send = np.zeros(n)
        self.rng = np.random.default_rng(seed)

    def add(self, x, start, gain=1.0, pan=0.0, rev=0.0, humanize=True):
        if humanize:
            start += int(self.rng.integers(-150, 151))  # ±3 ms
            gain *= float(self.rng.uniform(0.9, 1.05))
        a = (pan + 1.0) * np.pi / 4.0
        place(self.l, x * gain * np.cos(a), start)
        place(self.r, x * gain * np.sin(a), start)
        if rev > 0.0:
            place(self.send, x * gain * rev, start)

    def add_stereo(self, left, right, start, gain=1.0, rev=0.0):
        place(self.l, left * gain, start)
        place(self.r, right * gain, start)
        if rev > 0.0:
            place(self.send, (left + right) * 0.5 * gain * rev, start)

    def render(self):
        wet_l = reverb(self.send, 2.2, 31, 5000.0)[: self.n]
        wet_r = reverb(self.send, 2.2, 37, 5000.0)[: self.n]
        left = self.l + 0.55 * wet_l
        right = self.r + 0.55 * wet_r
        return left, right


# --- Müzik: vakitler ve dükkân (Dalga 4) -----------------------------------------------------
# Sakin, dikişsiz döngüler (40–46 sn; dükkân ezgisi daha kısa): kalimba, ud (koyu Karplus-Strong),
# marimba, çelesta, pad ve bas. Ezgiler elle yazıldı: ölçü başına [(nota, vuruş)], None sus. Döngü
# dairesel çizilir: sonda taşan çınlama ve yankı başa eklenir (dikiş yok). Her parça aynı RMS'e
# çekilir (vakit değişince ses düzeyi zıplamasın), tepe -1 dBFS'i geçmez.

MUSIC_CHORDS = {
    "G": (43, [55, 59, 62, 67]),
    "Em": (40, [52, 55, 59, 64]),
    "Em9": (40, [52, 55, 59, 62, 66]),
    "C": (36, [48, 52, 55, 60]),
    "Cmaj7": (36, [48, 52, 55, 59]),
    "D": (38, [50, 54, 57, 62]),
    "Dsus4": (38, [50, 55, 57, 62]),
    "Am": (45, [57, 60, 64, 69]),
    "Am7": (45, [57, 60, 64, 67]),
    "F": (41, [53, 57, 60, 65]),
    "Bm7": (47, [50, 54, 57, 59]),
}

# Vakitlerin parçaları: tempo, ölçü (vuruş), akorlar (ölçü başına), ezgi (ölçü başına notalar),
# ezginin çalgısı ve eşlik tarzı.
SONGS = {
    "morning": {
        "bpm": 88, "meter": 4, "lead": "kalimba", "style": "morning",
        "chords": ["G", "G", "Em", "Em", "C", "C", "D", "D", "G", "G", "Em", "Em", "C", "C", "Dsus4", "D"],
        "melody": [
            [(74, 1), (71, 1), (67, 1), (71, 1)], [(74, 2), (76, 1), (74, 1)],
            [(71, 1), (67, 1), (64, 1), (67, 1)], [(71, 2), (72, 1), (71, 1)],
            [(72, 1), (76, 1), (79, 1), (76, 1)], [(74, 2), (72, 1), (71, 1)],
            [(69, 1), (74, 1), (78, 1), (76, 1)], [(74, 3), (None, 1)],
            [(79, 1), (78, 1), (76, 1), (74, 1)], [(71, 2), (74, 1), (79, 1)],
            [(78, 1), (76, 1), (71, 1), (67, 1)], [(71, 2), (74, 2)],
            [(72, 1), (76, 1), (79, 1), (81, 1)], [(79, 2), (76, 1), (74, 1)],
            [(74, 2), (72, 1), (69, 1)], [(71, 3), (None, 1)],
        ],
    },
    "noon": {
        "bpm": 92, "meter": 4, "lead": "marimba", "style": "noon",
        "chords": ["C", "C", "Am", "Am", "F", "F", "G", "G", "C", "C", "Am", "Am", "F", "G", "C", "C"],
        "melody": [
            [(76, 1), (79, 1), (76, 0.5), (74, 0.5), (72, 1)], [(74, 1), (76, 1), (72, 2)],
            [(72, 1), (76, 1), (72, 0.5), (71, 0.5), (69, 1)], [(71, 1), (72, 1), (69, 2)],
            [(69, 1), (72, 1), (77, 1), (76, 1)], [(74, 1), (72, 1), (74, 2)],
            [(71, 1), (74, 1), (79, 1), (77, 1)], [(76, 2), (74, 2)],
            [(76, 1), (79, 1), (84, 1), (79, 1)], [(76, 1), (79, 1), (76, 2)],
            [(76, 1), (72, 1), (69, 0.5), (71, 0.5), (72, 1)], [(71, 1), (69, 1), (64, 2)],
            [(65, 1), (69, 1), (72, 1), (77, 1)], [(74, 1), (79, 1), (77, 1), (74, 1)],
            [(72, 3), (None, 1)], [(None, 2), (67, 1), (71, 1)],
        ],
    },
    "evening": {
        "bpm": 84, "meter": 4, "lead": "oud", "style": "evening",
        "chords": ["Cmaj7", "Cmaj7", "Bm7", "Bm7", "Em9", "Em9", "D", "D",
                   "Cmaj7", "Cmaj7", "Bm7", "Bm7", "Am7", "Am7", "Dsus4", "D"],
        "melody": [
            [(71, 1.5), (72, 0.5), (74, 1), (76, 1)], [(79, 2), (76, 2)],
            [(74, 1.5), (76, 0.5), (74, 1), (71, 1)], [(69, 2), (66, 2)],
            [(67, 1), (71, 1), (74, 1), (78, 1)], [(76, 3), (None, 1)],
            [(74, 1), (72, 1), (71, 1), (69, 1)], [(66, 2), (69, 2)],
            [(71, 1.5), (72, 0.5), (74, 1), (76, 1)], [(79, 2), (81, 1), (79, 1)],
            [(78, 1.5), (76, 0.5), (74, 1), (71, 1)], [(74, 2), (71, 2)],
            [(72, 1), (76, 1), (79, 1), (76, 1)], [(72, 2), (71, 1), (69, 1)],
            [(69, 2), (67, 2)], [(66, 3), (None, 1)],
        ],
    },
    "night": {
        "bpm": 66, "meter": 4, "lead": "celesta", "style": "night",
        "chords": ["Em9", "Em9", "Cmaj7", "Cmaj7", "Am7", "Am7", "Bm7", "Bm7", "Em9", "Cmaj7", "Am7", "Dsus4"],
        "melody": [
            [(83, 2), (79, 2)], [(78, 2), (76, 2)],
            [(79, 2), (76, 2)], [(74, 2), (71, 2)],
            [(76, 2), (72, 2)], [(71, 2), (69, 2)],
            [(74, 2), (71, 2)], [(69, 1), (71, 1), (66, 2)],
            [(71, 1), (74, 1), (78, 2)], [(79, 2), (76, 2)],
            [(72, 2), (76, 2)], [(74, 3), (None, 1)],
        ],
    },
    # Gölün Bekçisi (final): yavaş, gizemli; derin pad, uzak kalp atışı gibi iki pes vuruş, seyrek çelesta ezgisi
    # ve uzak çanlar (sisli gece, X).
    "keeper": {
        "bpm": 64, "meter": 4, "lead": "celesta", "style": "keeper",
        "chords": ["Em9", "Em9", "Cmaj7", "Cmaj7", "Am7", "Am7", "Bm7", "Bm7", "Em9", "Cmaj7", "Am7", "Bm7"],
        "melody": [
            [(76, 3), (None, 1)], [(79, 1.5), (78, 0.5), (76, 2)],
            [(72, 3), (None, 1)], [(76, 1.5), (74, 0.5), (71, 2)],
            [(69, 2), (72, 2)], [(76, 3), (None, 1)],
            [(78, 2), (74, 2)], [(71, 3), (None, 1)],
            [(83, 2), (79, 2)], [(81, 1.5), (79, 0.5), (76, 2)],
            [(76, 2), (72, 2)], [(74, 3), (None, 1)],
        ],
    },
    # Nine'nin dükkânı: neşeli bir vals (3/4, "um-pa-pa"), 8 ölçülük ezgi üç kez (ikincisi bir oktav
    # yukarıda çelestayla, üçüncüsü marimbayla).
    "shop": {
        "bpm": 132, "meter": 3, "lead": "kalimba", "style": "shop",
        "chords": ["G", "G", "D", "D", "C", "D", "G", "G"] * 3,
        "melody": [
            [(74, 1), (71, 1), (74, 1)], [(79, 2), (78, 1)],
            [(78, 1), (74, 1), (78, 1)], [(81, 2), (79, 1)],
            [(76, 1), (72, 1), (76, 1)], [(74, 1), (78, 1), (81, 1)],
            [(79, 2), (74, 1)], [(71, 2), (None, 1)],
        ] * 3,
    },
}
# Bitiş filmi ve jenerik: sabahın ezgisi daha yavaş ve geniş (tema geri döner): kalimba, bir oktav yukarıda çelesta,
# sıcak pad, dört ölçüde bir çan.
SONGS["ending"] = {
    "bpm": 76, "meter": 4, "lead": "kalimba", "style": "ending",
    "chords": SONGS["morning"]["chords"], "melody": SONGS["morning"]["melody"],
}
MUSIC_RMS_DB = -21.0


def _lead(kind, note, seed, beat_s, beats):
    if kind == "kalimba":
        return kalimba(note, seed, 1.0, 0.8)
    if kind == "marimba":
        return marimba(note, seed)
    if kind == "oud":
        return pluck(note, max(0.6, beats * beat_s + 0.4), seed, 0.25)
    return celesta(note, seed, 1.0, 0.9)


def song(name):
    """Bir vaktin (ya da dükkânın) müziği: dairesel çizilmiş dikişsiz döngü, stereo (sol, sağ)."""
    spec = SONGS[name]
    beat_s = 60.0 / spec["bpm"]
    meter = spec["meter"]
    bars = len(spec["chords"])
    bar_n = frames(meter * beat_s)
    total = bars * bar_n
    tail = frames(3.5)
    # Ön pay: insan eli kayması (±3 ms) ilk notaları sıfırın önüne düşürür; kesilmesinler, sona katlanırlar.
    pre = frames(0.05)
    m = Mix(pre + total + tail, 77 + len(name))
    seed = 4000 + sum(ord(c) for c in name)
    style = spec["style"]

    def at(bar, beat):
        return pre + bar * bar_n + frames(beat * beat_s)

    # Pad: art arda aynı akorun ölçüleri tek akor (her ölçüde yeniden vurulmasın); sonu bir sonrakine örtüşür.
    bright = {"morning": 1800.0, "noon": 2000.0, "evening": 1400.0, "night": 1000.0, "shop": 2200.0, "keeper": 850.0,
              "ending": 2000.0}[style]
    pad_gain = {"morning": 0.12, "noon": 0.1, "evening": 0.15, "night": 0.2, "shop": 0.08, "keeper": 0.24,
                "ending": 0.16}[style]
    slow_pad = style in ("night", "keeper")
    chords = spec["chords"]
    bar = 0
    while bar < bars:
        run = 1
        while bar + run < bars and chords[bar + run] == chords[bar]:
            run += 1
        _, voicing = MUSIC_CHORDS[chords[bar]]
        left, right = pad(voicing, run * bar_n + frames(0.6), 0.9 if slow_pad else 0.35, 0.6, bright,
                          seed + bar)
        m.add_stereo(left, right, at(bar, 0), pad_gain, 0.35)
        bar += run
    for bar, chord in enumerate(chords):
        root, voicing = MUSIC_CHORDS[chord]
        tones = sorted(voicing)
        s = at(bar, 0)
        # Bas: dörtlükte kök ve beşli (gece tek, uzun), valsta yalnızca birinci vuruş.
        low = root + 12 if root < 40 else root
        if style in ("night", "keeper"):
            m.add(bass(low, bar_n, seed + bar), s, 0.2 if style == "keeper" else 0.18, humanize=False)
        elif style == "shop":
            m.add(bass(low, frames(beat_s), seed + bar), s, 0.4, humanize=False)
        else:
            half = frames(2 * beat_s)
            m.add(bass(low, half, seed + bar), s, 0.32, humanize=False)
            m.add(bass(low + 7, half, seed + 50 + bar), s + half, 0.24, humanize=False)
        # Eşlik.
        if style == "morning":
            pattern = [0, 2, 1, 3, 2, 1, 3, 2]
            for k in range(8):
                note = tones[pattern[k] % len(tones)]
                m.add(marimba(note, seed + 8 * bar + k), at(bar, k * 0.5), 0.13, pan=-0.35, rev=0.3)
            if bar >= 4:
                for k in range(8):
                    m.add(shaker(seed + 16 * bar + k, 0.6 if k % 2 == 0 else 1.0), at(bar, k * 0.5), 0.05, pan=0.4)
        elif style == "noon":
            # Ud: kök, beşli, oktav, beşli (sekizlik); hafif tıkırtı ikinci ve dördüncü vuruşta.
            line = [root + 12, root + 19, root + 24, root + 19] * 2
            for k in range(8):
                m.add(pluck(line[k], 0.7, seed + 8 * bar + k, 0.3), at(bar, k * 0.5), 0.16, pan=0.3, rev=0.2)
            for b in (1, 3):
                m.add(hat(seed + 4 * bar + b, 1.0), at(bar, b), 0.05, pan=-0.2)
            m.add(shaker(seed + 9 * bar, 1.0), at(bar, 2.5), 0.04, pan=0.4)
        elif style == "evening":
            # Ud ile yavaş arpej (dörtlük), ezgi bitişlerinde çelesta parıltısı.
            for k in range(4):
                note = tones[[0, 2, 1, 3][k] % len(tones)]
                m.add(pluck(note, 1.2, seed + 8 * bar + k, 0.22), at(bar, k), 0.12, pan=-0.3, rev=0.35)
            if bar % 2 == 1:
                m.add(celesta(tones[-1] + 24, seed + bar, 1.0, 1.0), at(bar, 3), 0.06, pan=0.4, rev=0.6)
        elif style == "night":
            # Gece: her dört ölçüde bir uzak çan, ikinci yarıda yumuşak kalimba yankısı.
            if bar % 4 == 0:
                m.add(bell(tones[0] + 24, seed + bar, 1.0), s, 0.05, pan=-0.3, rev=0.8)
            m.add(kalimba(tones[1] + 12, seed + 40 + bar, 1.0, 1.2), at(bar, 2), 0.06, pan=0.35, rev=0.6)
        elif style == "keeper":
            # Bekçi: her ölçünün başında uzaktan kalp atışı gibi iki pes vuruş, üçüncü vuruşun arkasında yankılı
            # çelesta pırıltısı, iki ölçüde bir uzak çan.
            m.add(timpani(low, 0.9), s, 0.2, humanize=False)
            m.add(timpani(low, 0.6), at(bar, 0.42), 0.12, humanize=False)
            m.add(celesta(tones[-1] + 24, seed + 60 + bar, 1.0, 1.2), at(bar, 2.5), 0.05, pan=0.4, rev=0.85)
            if bar % 2 == 0:
                m.add(bell(tones[0] + 24, seed + 90 + bar, 1.0), at(bar, 1), 0.045, pan=-0.35, rev=0.9)
        elif style == "ending":
            # Bitiş: sabahın marimba arpeji (daha yumuşak), dört ölçüde bir çan.
            pattern = [0, 2, 1, 3, 2, 1, 3, 2]
            for k in range(8):
                note = tones[pattern[k] % len(tones)]
                m.add(marimba(note, seed + 8 * bar + k), at(bar, k * 0.5), 0.1, pan=-0.35, rev=0.4)
            if bar % 4 == 0:
                m.add(bell(tones[0] + 24, seed + 70 + bar, 1.0), s, 0.07, pan=0.3, rev=0.8)
        elif style == "shop":
            # Vals: "pa-pa" ikinci ve üçüncü vuruşta marimba akoru; yumuşak shaker.
            for b in (1, 2):
                for j, note in enumerate(tones[1:4]):
                    m.add(marimba(note, seed + 12 * bar + 3 * b + j), at(bar, b), 0.07, pan=-0.25, rev=0.2)
                m.add(shaker(seed + 5 * bar + b, 0.8), at(bar, b), 0.04, pan=0.4)
    # Ezgi.
    lead = spec["lead"]
    for bar, notes in enumerate(spec["melody"]):
        beat = 0.0
        kind = lead
        shift = 0
        if style == "shop" and bar >= 16:
            kind = "marimba"
        elif style == "shop" and bar >= 8:
            kind, shift = "celesta", 12
        for k, (note, beats) in enumerate(notes):
            if note is not None:
                gain = {"kalimba": 0.3, "marimba": 0.28, "oud": 0.3, "celesta": 0.22}[kind]
                m.add(_lead(kind, note + shift, seed + 100 * bar + k, beat_s, beats), at(bar, beat), gain,
                      pan=0.15, rev=0.45)
                if style == "ending":
                    # Bitiş: ezgiyi bir oktav yukarıda çelesta da çalar (geniş, parıltılı).
                    m.add(_lead("celesta", note + 12, seed + 300 + 100 * bar + k, beat_s, beats), at(bar, beat), 0.08,
                          pan=-0.25, rev=0.65)
            beat += beats
    left, right = m.render()
    # 35 Hz altı atılır (telefon çalamaz). Süzgeç katlamadan önce: FFT süzgeci diziyi dairesel saymaz,
    # katlanmış döngüde dikişte tık bırakırdı.
    left = spectral(left, 35.0, None, 2.0)
    right = spectral(right, 35.0, None, 2.0)
    # Dairesel: döngünün sonundan taşan çınlama ve yankı başa, ön paya düşen sona eklenir.
    left = _fold(left, total, pre)
    right = _fold(right, total, pre)
    rms = np.sqrt(np.mean((left ** 2 + right ** 2) * 0.5)) + 1e-9
    gain = 10 ** (MUSIC_RMS_DB / 20.0) / rms
    peak = max(np.max(np.abs(left)), np.max(np.abs(right))) * gain
    if peak > 10 ** (-1.0 / 20.0):
        gain *= 10 ** (-1.0 / 20.0) / peak
    return left * gain, right * gain


def _fold(x, n, pre=0):
    """Dairesel döngü: x'in [pre, pre + n) aralığı; sonrası başa, ön pay (pre'den önce) sona eklenir."""
    out = x[pre:pre + n].copy()
    rest = x[pre + n:]
    while len(rest) > 0:
        k = min(n, len(rest))
        out[:k] += rest[:k]
        rest = rest[k:]
    if pre > 0:
        out[n - pre:] += x[:pre]
    return out


def music(name):
    left, right = song(name)
    return stereo(left, right)


# --- Canlı dünya: ortam ve efektler (Dalga 4) ----------------------------------------------------

def amb_night():
    """Gece: cırcır böcekleri (dört ses, kendi aralıklarıyla), arada kurbağa, hafif rüzgâr ve dalga
    (24 sn döngü; kuş yok)."""
    dur = 24.0
    n = frames(dur + 3.0)
    t = tl(n)
    wind = spectral(brown(n, 91), 40.0, 400.0, 1.0)
    x = 0.35 * unit(wind) * (0.5 + 0.2 * np.sin(2 * np.pi * 0.05 * t))
    r = rng(92)
    laps = np.zeros(n)
    at = 0.6
    while at < dur + 2.5:
        ln = frames(r.uniform(0.5, 0.9))
        lap = unit(band(noise(ln, int(at * 100) + 7), 200, 1600)) * env_ar(ln, r.uniform(0.15, 0.3), 0.4)
        place(laps, lap * r.uniform(0.3, 0.7), frames(at))
        at += r.uniform(1.4, 2.8)
    x += 0.2 * laps
    crickets = np.zeros(n)
    for c, carrier in enumerate((4300.0, 4700.0, 5100.0, 3900.0)):
        gap = r.uniform(0.55, 1.1)
        gain = r.uniform(0.35, 0.8)
        at = r.uniform(0.0, gap)
        while at < dur + 2.5:
            pulses = int(r.integers(3, 6))
            for k in range(pulses):
                pn = frames(0.016)
                pulse = sine(carrier * (1.0 + 0.01 * k), pn) * env_ar(pn, 0.003, 0.01)
                place(crickets, pulse * gain, frames(at + k * 0.032))
            at += gap * r.uniform(0.85, 1.15)
    x += 0.11 * crickets + 0.04 * reverb(crickets, 0.9, 93)[:n]
    frogs = np.zeros(n)
    at = 3.0
    while at < dur:
        for k in range(2):
            fn = frames(0.16)
            ft = tl(fn)
            f = r.uniform(190.0, 260.0)
            buzz_tone = np.sign(np.sin(2 * np.pi * f * ft)) * (0.6 + 0.4 * np.sin(2 * np.pi * 55.0 * ft))
            croak = spectral(buzz_tone, 150.0, 1400.0, 1.5) * env_ar(fn, 0.02, 0.09)
            place(frogs, croak, frames(at + k * 0.22))
        at += r.uniform(4.0, 7.5)
    x += 0.12 * unit(frogs) + 0.04 * reverb(frogs, 1.2, 94)[:n]
    return finish(loop_seam(x, 3.0), -8.0, 0.0)


def amb_rain():
    """Yağmur: göle düşen damlaların hışırtısı (yavaş dalgalanan), sık damla tıkırtıları, arada iri
    damla şıpırtısı ve uzak hafif uğultu (20 sn döngü)."""
    dur = 20.0
    n = frames(dur + 3.0)
    t = tl(n)
    hiss = spectral(noise(n, 101), 350.0, 5500.0, 1.2, ((1800.0, 2500.0, 0.5),))
    swell = 0.75 + 0.15 * np.sin(2 * np.pi * 0.07 * t) + 0.1 * np.sin(2 * np.pi * 0.19 * t + 1.3)
    x = 0.5 * unit(hiss) * swell
    r = rng(103)
    # Sık damla tıkırtıları, zamana eşit yayılmış (döngü boyunca aynı sıklık).
    ticks = np.zeros(n)
    grain = frames(0.02)
    for _ in range(int((dur + 2.5) * 90)):
        g = band(r.standard_normal(grain), 2000, 7000) * env_exp(grain, 0.003 * r.uniform(0.6, 1.6))
        place(ticks, g * r.uniform(0.3, 1.0), frames(r.uniform(0.0, dur + 2.5)))
    x += 0.25 * unit(ticks)
    drops = np.zeros(n)
    at = 0.2
    while at < dur + 2.5:
        dn = frames(0.12)
        drop = bubble(r.uniform(900, 1600), r.uniform(1800, 2600), dn, 0.03)
        place(drops, drop * r.uniform(0.3, 0.8), frames(at))
        at += r.uniform(0.08, 0.35)
    x += 0.12 * unit(drops)
    rumble = spectral(brown(n, 104), 30.0, 180.0, 1.0)
    x += 0.15 * unit(rumble)
    # Yağmur sıktır (tepesi düşük, enerjisi yüksek): göl ve gece sesleriyle aynı düzeyde dursun diye kısık.
    return finish(loop_seam(x, 3.0), -10.0, 0.0)


def ice_ping(n, seed, f_hi, f_lo):
    """Göl buzunun "şarkısı": uzaktan gelen, perdesi hızla düşen tiz bir çınlama (buz çatlarken dalga yayılır)."""
    t = tl(n)
    dur = n / SR
    f = f_lo + (f_hi - f_lo) * np.exp(-t / (dur * 0.28))
    tone = sine(f, n) + 0.35 * sine(f * 2.01, n)
    x = band(tone, 150, 5000) * env_ar(n, 0.004, dur * 0.85)
    return x + 0.15 * unit(band(noise(n, seed), 1500, 6000)) * env_exp(n, 0.01)


def amb_ice():
    """Buz Gölü: soğuk dağ rüzgârı (yavaş esintiler), arada uzaktan buzun şarkısı (perdesi düşen çınlama), alçak bir
    gümbürtü ve küçük çıtırtılar (24 sn döngü; kuş, dalga ve böcek yok)."""
    dur = 24.0
    n = frames(dur + 3.0)
    t = tl(n)
    wind = spectral(brown(n, 121), 50.0, 900.0, 1.0)
    gust = 0.45 + 0.3 * np.sin(2 * np.pi * 0.05 * t) + 0.15 * np.sin(2 * np.pi * 0.13 * t + 1.1)
    whistle = spectral(noise(n, 122), 600.0, 1600.0, 1.5, ((950.0, 180.0, 1.0),))
    x = 0.55 * unit(wind) * gust + 0.05 * unit(whistle) * np.clip(gust - 0.5, 0.0, 1.0)
    r = rng(123)
    pings = np.zeros(n)
    at = 1.5
    while at < dur + 1.0:
        pn = frames(r.uniform(0.5, 0.9))
        place(pings, ice_ping(pn, int(at * 10) + 124, r.uniform(1700, 2600), r.uniform(220, 380)) * r.uniform(0.5, 1.0), frames(at))
        at += r.uniform(5.0, 8.5)
    x += 0.16 * unit(pings) + 0.1 * reverb(pings, 2.2, 125)[:n]
    booms = np.zeros(n)
    for start in (7.3, 18.6):
        bn = frames(1.6)
        boom = spectral(brown(bn, int(start * 10) + 126), 30.0, 160.0, 1.0) * env_ar(bn, 0.03, 1.4)
        place(booms, boom, frames(start))
    x += 0.16 * unit(booms)
    ticks = np.zeros(n)
    for _ in range(int(dur * 1.2)):
        tn = frames(0.03)
        tick = band(r.standard_normal(tn), 2500, 8000) * env_exp(tn, 0.004)
        place(ticks, tick * r.uniform(0.2, 0.8), frames(r.uniform(0.0, dur + 2.5)))
    x += 0.06 * unit(ticks)
    return finish(loop_seam(x, 3.0), -4.5, 0.0)


def amb_snow():
    """Kar yağarken Buz Gölü: karın yuttuğu sessizlik: yumuşak, boğuk rüzgâr, çok hafif kar hışırtısı, arada uzun bir
    esinti (20 sn döngü)."""
    dur = 20.0
    n = frames(dur + 3.0)
    t = tl(n)
    wind = spectral(brown(n, 131), 40.0, 500.0, 1.0)
    swell = 0.55 + 0.2 * np.sin(2 * np.pi * 0.05 * t) + 0.12 * np.sin(2 * np.pi * 0.17 * t + 0.6)
    x = 0.6 * unit(wind) * swell
    hush = spectral(noise(n, 132), 2500.0, 9000.0, 1.0)
    x += 0.05 * unit(hush) * (0.8 + 0.2 * np.sin(2 * np.pi * 0.11 * t))
    r = rng(133)
    gusts = np.zeros(n)
    at = 2.0
    while at < dur + 1.0:
        gn = frames(r.uniform(2.5, 4.0))
        g = spectral(noise(gn, int(at * 10) + 134), 200.0, 1400.0, 1.2) * env_ar(gn, gn / SR * 0.45, gn / SR * 0.5)
        place(gusts, g * r.uniform(0.5, 1.0), frames(at))
        at += r.uniform(5.0, 8.0)
    x += 0.14 * unit(gusts)
    return finish(loop_seam(x, 3.0), -9.0, 0.0)


def thunder():
    """Uzak gök gürültüsü (çocuklar için yumuşak): kısa bir çatırtı, sonra dalga dalga uğultu."""
    n = frames(4.8)
    t = tl(n)
    r = rng(111)
    crack = unit(band(noise(n, 112), 300, 3500)) * env_ar(n, 0.01, 0.25) * 0.35
    rumble = np.zeros(n)
    low = spectral(brown(n, 113), 25.0, 260.0, 1.2)
    for k in range(4):
        start = r.uniform(0.05, 1.6) if k else 0.08
        env = np.clip((t - start) / 0.25, 0, 1) * np.exp(-np.maximum(t - start, 0) / r.uniform(0.6, 1.3))
        rumble += unit(low) * env * r.uniform(0.5, 1.0)
    x = crack + unit(rumble)
    return finish(x + 0.3 * reverb(x, 2.4, 114, 1800.0)[:n], -2.0, 0.4)


def tea():
    """Çay: bardağa akan çay (yükselen tını, şırıltı) ve kaşığın bardağa iki tıkı."""
    n = frames(1.7)
    pour_n = frames(0.95)
    pour = sweep_band(noise(pour_n, 121), 500.0, 1500.0, 5.0)
    gurgle = 0.7 + 0.3 * np.sin(2 * np.pi * 23.0 * tl(pour_n)) * np.sin(2 * np.pi * 3.1 * tl(pour_n))
    pour = unit(pour * gurgle) * env_ar(pour_n, 0.08, 0.25)
    x = np.zeros(n)
    place(x, 0.5 * pour, 0)
    for k, at in enumerate((1.12, 1.3)):
        tn = frames(0.35)
        tink = partials(2900.0 + 180.0 * k, tn, [(1.0, 1.0, 0.09), (2.4, 0.4, 0.05), (4.1, 0.2, 0.03)], 122 + k)
        place(x, 0.4 * tink * (1.0 - 0.3 * k), frames(at))
    return finish(x + 0.15 * reverb(x, 0.6)[:n], -2.0, 0.08)


def phase_chime():
    """Vakit değişti: üç notalı yumuşak çan (Sol majör; buluntu seslerinden kısık)."""
    n = frames(1.6)
    x = arpeggio([79, 83, 86], 0.12, n, 0.5, 0.7, 0.85)
    return finish(x + 0.35 * reverb(x, 1.4)[:n], -3.0, 0.2)


def lantern():
    """Nine'nin feneri: fitilin tutuşması (yumuşak hışırtı) ve sıcak bir majör akor."""
    n = frames(1.5)
    whoosh = unit(sweep_band(noise(n, 131), 300.0, 2200.0, 2.0)) * fit(env_ar(frames(0.5), 0.18, 0.3), n)
    glow = arpeggio([72, 76, 79, 84], 0.05, n, 0.6, 0.8, 0.9)
    x = 0.35 * whoosh + 0.6 * unit(glow)
    return finish(x + 0.3 * reverb(x, 1.2)[:n], -2.0, 0.2)


def love_up():
    """Göl sevgisi bir seviye arttı: arp gibi yükselen sıcak arpej ve su damlası parıltısı."""
    n = frames(1.8)
    x = np.zeros(n)
    for k, note in enumerate((67, 71, 74, 79, 83)):
        place(x, pluck(note, 1.4, 151 + k, 0.55) * (0.9 - 0.08 * k), frames(0.07 * k))
    drops = np.zeros(n)
    for k, f0 in enumerate((1900.0, 2500.0, 3100.0)):
        place(drops, bubble(f0, f0 * 1.5, frames(0.1), 0.03) * 0.5, frames(0.42 + 0.1 * k))
    x = unit(x) + 0.35 * unit(drops)
    return finish(x + 0.35 * reverb(x, 1.4)[:n], -2.0, 0.2)


def trash():
    """Çöp çıktı: sudan çekilen ıslak bir şey (şıpırtı, damlalar), çamurlu tok bir vuruş, tenekenin kısa
    tınısı; sonunda "temizlendi" diye iki yükselen nota."""
    r = rng(161)
    n = frames(1.3)
    x = 0.45 * splash_noise(n, 162, 400, 5000, 0.1, 0.008)
    x += 0.5 * thump(95, n, 0.12, 0.5)
    tin = partials(620.0, frames(0.5), [(1.0, 1.0, 0.12), (2.76, 0.5, 0.08), (5.4, 0.25, 0.05)], 163)
    place(x, 0.25 * unit(tin), frames(0.05))
    for i in range(4):
        m = frames(0.1)
        drop = bubble(r.uniform(900, 1300), r.uniform(1700, 2300), m, 0.02)
        place(x, 0.22 * drop, frames(0.2 + 0.09 * i + r.uniform(0.0, 0.03)))
    sparkle = np.zeros(n)
    for k, note in enumerate((79, 86)):
        place(sparkle, pluck(note, 0.6, 164 + k, 0.4) * (0.8 - 0.2 * k), frames(0.62 + 0.1 * k))
    x = x + 0.3 * unit(sparkle)
    return finish(x + 0.15 * reverb(x, 0.6)[:n], -1.0, 0.1)


def bottle():
    """Şişe alındı (Gölün Sırrı): sudan kalkan şişe (şıpırtı, damlalar), camın iki ince tınısı ve mantarın
    "pop"u; sonunda gizemli iki nota (sırrın sesi)."""
    r = rng(171)
    n = frames(1.5)
    x = 0.35 * splash_noise(n, 172, 600, 6000, 0.08, 0.006)
    for k, f0 in enumerate((2350.0, 3120.0)):
        glass = partials(f0, frames(0.6), [(1.0, 1.0, 0.18), (2.7, 0.35, 0.1), (5.1, 0.15, 0.05)], 173 + k)
        place(x, 0.3 * unit(glass) * (1.0 - 0.25 * k), frames(0.12 + 0.11 * k))
    pop = unit(band(noise(frames(0.05), 175), 500, 2600)) * env_ar(frames(0.05), 0.002, 0.04)
    place(x, 0.45 * pop, frames(0.42))
    for i in range(3):
        m = frames(0.1)
        place(x, 0.18 * bubble(r.uniform(1000, 1400), r.uniform(1800, 2400), m, 0.02), frames(0.25 + 0.12 * i))
    mystery = np.zeros(n)
    for k, note in enumerate((76, 83)):
        place(mystery, pluck(note, 0.9, 176 + k, 0.35) * (0.8 - 0.15 * k), frames(0.62 + 0.16 * k))
    x = x + 0.35 * unit(mystery)
    return finish(x + 0.3 * reverb(x, 1.2)[:n], -2.0, 0.15)


def paper():
    """Mektup açıldı: katlı kâğıdın üç kısa hışırtısı (açılan kat) ve hafif bir sürtünme."""
    r = rng(181)
    n = frames(0.9)
    x = np.zeros(n)
    for k, at in enumerate((0.0, 0.17, 0.36)):
        m = frames(r.uniform(0.09, 0.14))
        crinkle = band(noise(m, 182 + k), 1800, 7500) * env_ar(m, 0.006, 0.07)
        crinkle *= 0.6 + 0.4 * np.abs(np.sin(2 * np.pi * r.uniform(60, 110) * tl(m)))
        place(x, unit(crinkle) * (0.9 - 0.15 * k), frames(at))
    m = frames(0.35)
    slide = sweep_band(noise(m, 186), 2500.0, 900.0, 2.5) * env_ar(m, 0.05, 0.2)
    place(x, 0.35 * unit(slide), frames(0.5))
    return finish(x + 0.08 * reverb(x, 0.4)[:n], -4.0, 0.05)


def dive():
    """Gölün Bekçisi dalıyor: derinden gelen pes bir gümbürtü, aşağı süzülen su hışırtısı ve yükselen kabarcıklar."""
    n = frames(1.9)
    x = 0.7 * thump(46, n, 0.55, 0.6, 0.08)
    whoosh = sweep_band(noise(n, 911), 2600.0, 240.0, 1.8) * env_ar(n, 0.06, 1.3)
    x += 0.45 * unit(whoosh)
    r = rng(912)
    at = 0.18
    for k in range(10):
        bn = frames(r.uniform(0.08, 0.16))
        b = bubble(r.uniform(420, 820), r.uniform(900, 1700), bn, r.uniform(0.03, 0.06))
        place(x, 0.12 * unit(b), frames(at))
        at += r.uniform(0.06, 0.12)
    return finish(x + 0.35 * reverb(x, 1.5)[:n], -1.0, 0.35)


def find_mythic():
    """Masalsı buluntu (Gölün Bekçisi): Efsanevi'nin fanfarı daha geniş, koro gibi pad ve çanlar."""
    n = frames(3.6)
    out = np.zeros(n)
    stabs = [(0.0, 0.14), (0.16, 0.14), (0.32, 1.4)]
    for at, dur in stabs:
        seg_n = frames(dur + 0.4)
        seg = np.zeros(seg_n)
        for note in (55, 62, 67, 71, 74):
            seg += brass(midi(note), seg_n, dur)
        place(out, seg, frames(at))
    out = unit(out) * 0.5
    choir_l, choir_r = pad([67, 71, 74, 79, 83], n, 0.5, 1.6, 2600.0, 141)
    out += 0.5 * unit(choir_l + choir_r)
    out += 0.4 * unit(arpeggio([86, 91, 95, 98, 103], 0.08, n, 1.0, 0.9))
    for k, note in enumerate((79, 86)):
        place(out, 0.18 * unit(bell(note, 142 + k)), frames(0.9 + 0.45 * k))
    out += 0.4 * thump(49, n, 0.45, 0.3)
    out += 0.08 * band(noise(n, 143), 6000, 12000) * env_ar(n, 0.5, 2.6)
    return finish(out + 0.4 * reverb(out, 2.2)[:n], -1.0, 0.5)


# --- Tekir (Dalga 5) ---------------------------------------------------------------------

def meow(seed=150):
    """Tekir'in miyavı: perdesi yükselip alçalan harmonikli ses ("mi-yaav"); başta parlak, sonda koyu (ağız
    kapanır), hafif titreme."""
    n = frames(0.62)
    t = tl(n)
    u = t / t[-1]
    f0 = 520.0 + 260.0 * np.sin(np.pi * np.clip(u * 1.15, 0.0, 1.0)) - 120.0 * u
    f0 = f0 * (1.0 + 0.012 * np.sin(2 * np.pi * 6.5 * t))
    phase = 2 * np.pi * np.cumsum(f0) / SR
    bright = 0.25 + 0.75 * np.sin(np.pi * np.clip(u * 1.1, 0.0, 1.0)) * (1.0 - 0.55 * u)
    x = np.zeros(n)
    for k in range(1, 9):
        x += np.sin(k * phase) * (bright ** (k - 1)) / k
    x += 0.04 * band(noise(n, seed), 2000, 6000) * env_ar(n, 0.02, 0.3)
    x *= env_ar(n, 0.05, 0.22)
    return finish(x + 0.08 * reverb(x, 0.4, seed)[:n], -3.0, 0.05)


def purr(seed=151):
    """Mırlama: alçak, saniyede ~26 vuruşlu hırıltı; nefes alıp verir gibi iki bölüm (verirken biraz pes)."""
    n = frames(1.5)
    t = tl(n)
    x = np.zeros(n)
    for k, (start, dur, rate) in enumerate(((0.0, 0.68, 26.0), (0.74, 0.7, 23.5))):
        sn = frames(dur)
        st = tl(sn)
        grain = band(noise(sn, seed + k), 50, 520, 2.0)
        pulse = (0.5 + 0.5 * np.sin(2 * np.pi * rate * st)) ** 2.2
        body = grain * pulse + 0.5 * np.sin(2 * np.pi * rate * 2.0 * st) * pulse
        place(x, unit(body) * env_ar(sn, 0.12, 0.2) * (1.0 - 0.15 * k), frames(start))
    return finish(x, -4.0, 0.05)


def cat_eat(seed=152):
    """Tekir yiyor: üç küçük çıtırtı (çiğneme) ve sonunda memnun, kısa bir "mrrp"."""
    n = frames(1.05)
    x = np.zeros(n)
    for k, at in enumerate((0.0, 0.2, 0.38)):
        cn = frames(0.09)
        crunch = band(noise(cn, seed + k), 1200, 5000) * env_exp(cn, 0.02, 0.002)
        place(x, 0.55 * unit(crunch), frames(at))
        place(x, 0.25 * thump(180.0 + 30 * k, frames(0.06), 0.02), frames(at))
    mn = frames(0.3)
    mt = tl(mn)
    f0 = 600.0 + 180.0 * np.clip(mt / 0.3, 0.0, 1.0)
    trill = 0.6 + 0.4 * np.sin(2 * np.pi * 32.0 * mt)
    phase = 2 * np.pi * np.cumsum(f0) / SR
    mrrp = (np.sin(phase) + 0.4 * np.sin(2 * phase) + 0.15 * np.sin(3 * phase)) * trill * env_ar(mn, 0.03, 0.12)
    place(x, 0.5 * mrrp, frames(0.68))
    return finish(x + 0.06 * reverb(x, 0.4, seed)[:n], -3.0, 0.05)


def shutter(seed=161):
    """Fotoğraf makinesi (Dalga 5, fotoğraf modu): iki kısa mekanik tık (perde açılır, kapanır) ve aralarında
    hafif bir hışırtı."""
    n = frames(0.22)
    x = np.zeros(n)
    for k, at in enumerate((0.0, 0.085)):
        cn = frames(0.03)
        click = band(noise(cn, seed + k), 1800, 7000) * env_exp(cn, 0.006, 0.001)
        place(x, (0.9 if k == 0 else 0.7) * unit(click), frames(at))
        place(x, 0.35 * thump(320.0 - 60 * k, frames(0.025), 0.008), frames(at))
    hn = frames(0.07)
    hiss = band(noise(hn, seed + 7), 3000, 9000) * env_ar(hn, 0.01, 0.05)
    place(x, 0.18 * unit(hiss), frames(0.012))
    return finish(x, -2.0, 0.01)


# --- Liste ve çalıştırma ----------------------------------------------------------------

def registry():
    """Ad -> (klasör, üretici). Çeşitli sesler ad_1, ad_2... olarak yazılır."""
    items = []
    for v in range(1, 3):
        items.append(("sfx", "cast_%d" % v, lambda v=v: cast(500 + v)))
        items.append(("sfx", "ui_tap_%d" % v, lambda v=v: ui_tap(v)))
    for v in range(1, 4):
        items.append(("sfx", "plop_%d" % v, lambda v=v: plop(510 + v)))
        items.append(("sfx", "nibble_%d" % v, lambda v=v: nibble(520 + v)))
        items.append(("sfx", "splash_%d" % v, lambda v=v: splash(530 + v)))
        items.append(("sfx", "step_%d" % v, lambda v=v: wood_step(540 + v)))
    for v in range(1, 3):
        items.append(("sfx", "lure_%d" % v, lambda v=v: lure_plop(750 + v)))
        items.append(("sfx", "bell_%d" % v, lambda v=v: bell_tink(780 + v)))
        items.append(("sfx", "rise_%d" % v, lambda v=v: rise(800 + v)))
    for rarity in range(1, 6):
        items.append(("sfx", "find_%d_1" % rarity, lambda r=rarity: find(r)))
    singles = {
        "bite_1": bite, "hook_1": hook, "warn_1": warn, "snap_1": snap, "escape_1": escape,
        "scare_1": scare, "reel_in_1": reel_in, "record_1": record, "error_1": lambda: buzz([50], 0.16),
        "panel_open_1": lambda: panel(True), "panel_close_1": lambda: panel(False), "card_1": card,
        "hint_1": tutorial, "coins_1": coins, "buy_1": buy, "equip_1": equip,
        "sting_1": sting, "rank_up_1": rank_up, "travel_1": travel, "strike_1": strike, "snag_1": snag,
        "trap_place_1": lambda: trap_place(830), "trap_collect_1": trap_collect,
        "find_6_1": find_mythic, "thunder_1": thunder, "tea_1": tea, "phase_1": phase_chime,
        "lantern_1": lantern, "love_up_1": love_up, "trash_1": trash,
        # Gölün Sırrı (Dalga 4, 5. adım): şişe ve mektup; final: Bekçi'nin dalışı.
        "bottle_1": bottle, "paper_1": paper, "dive_1": dive,
        # Tekir (Dalga 5): miyav, mırlama, yeme; fotoğraf modunun deklanşörü.
        "meow_1": meow, "purr_1": purr, "cat_eat_1": cat_eat, "shutter_1": shutter,
    }
    for name, fn in singles.items():
        items.append(("sfx", name, fn))
    items.append(("loops", "reel", reel_loop))
    items.append(("loops", "strain", strain_loop))
    items.append(("loops", "bell_run", bell_loop))
    items.append(("loops", "drill", drill_loop))
    items.append(("ambience", "lake", amb_lake))
    items.append(("ambience", "night", amb_night))
    items.append(("ambience", "rain", amb_rain))
    items.append(("ambience", "ice", amb_ice))
    items.append(("ambience", "snow", amb_snow))
    for name in SONGS:
        items.append(("music", name, lambda name=name: music(name)))
    return items


def main():
    only = sys.argv[1:]
    for folder, name, fn in registry():
        if only and not any(name.startswith(o) or folder.startswith(o) for o in only):
            continue
        x = fn()
        channels = 2 if folder == "music" else 1
        if folder in ("sfx", "loops"):
            path = os.path.join(ROOT, folder, name + ".wav")
            write_wav(path, x)
        else:
            path = os.path.join(ROOT, folder, name + ".ogg")
            write_ogg(path, x, channels, 3)
        print("%-9s %-18s %5.2f sn" % (folder, name, len(x) / SR / channels))


if __name__ == "__main__":
    main()
