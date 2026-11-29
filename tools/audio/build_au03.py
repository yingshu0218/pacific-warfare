"""Build three original fictional game cues (NumPy/SciPy; no recorded weapons)."""
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

SR = 48000
ROOT = Path(__file__).resolve().parents[2] / "assets/audio/au03"

# The three families are artistic sound designs, not real-world acoustics.
SPECS = {
    "naval_main": (1.58, 407, (48, 180), (.7, 1.0, .26), .30, (.048, .121, .233, .383)),
    "naval_secondary": (.87, 812, (92, 360), (1., .59, .31), .16, (.037, .092, .174)),
    "autocannon": (.29, 915, (220, 830), (.95, .28, .53), .055, (.029, .058)),
}

def cue(spec):
    length, seed, body_band, levels, decay, reflections = spec
    n = int(length * SR)
    t = np.arange(n) / SR
    rng = np.random.default_rng(seed)

    def noise(lo, hi):
        v = sosfilt(butter(2, (lo, hi), btype="bandpass", fs=SR, output="sos"),
                    rng.normal(size=n))
        return v / np.std(v)

    crack_level, body_level, metal_level = levels
    crack = noise(680, 2600) * np.exp(-t / (.013 if decay > .06 else .007))
    shell = noise(*body_band)
    body = shell * (1 - np.exp(-t / .003)) * np.exp(-t / (decay * .29))
    # An uneven, softer wash follows the initial impact; no regular echo train.
    tail_noise = noise(85 if decay > .06 else 260, 730 if decay > .06 else 1350)
    wash = tail_noise * (.7 + .24 * np.sin(t * 61 + seed)) * np.exp(-t / decay)
    wash *= np.minimum(t / .021, 1)
    body += .26 * wash
    metal = np.zeros(n)
    for k, delay in enumerate((.009, .024, .047) if decay < .06 else (.013, .041)):
        at = int(SR * delay)
        dt = t[:n-at]
        tap = noise(1300 + k*210, 4900)[0:n-at]
        metal[at:] += tap * np.exp(-dt / (.0038 + .003*k)) * (.68 ** k)
    x = t*0 + crack_level*.58*crack + body_level*body + metal_level*.76*metal
    for i, dt in enumerate(reflections):
        at = int(dt * SR)
        y = sosfilt(butter(2, 1100 / (1 + i*.58), fs=SR, output="sos"), x[:n-at])
        mask = np.exp(-t[:n-at] / (decay*.5 + .017))
        x[at:] += .20 * (.77 ** i) * y * mask
    x = np.tanh(x*.91)
    x *= np.minimum(t/.0017, 1) * np.clip((length-t)/.045, 0, 1)
    return np.rint(32767 * .74 * x / np.max(np.abs(x))).astype("<i2")

def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    for name, spec in SPECS.items():
        with wave.open(str(ROOT / (name + ".wav")), "wb") as f:
            f.setparams((1, 2, SR, 0, "NONE", "not compressed"))
            f.writeframes(cue(spec).tobytes())

if __name__ == "__main__":
    main()
