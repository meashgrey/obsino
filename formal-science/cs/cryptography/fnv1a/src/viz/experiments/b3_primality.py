"""B3: primality vs matched low-bit structure modulo 2^64.

A naive random prime/composite comparison is confounded by low-bit sparsity:
many weight-7 constants have p mod 1024 = 1, which freezes the low 10 bits
under multiplication regardless of primality. We therefore pair every 41-bit
weight-7 prime with a composite that has the exact same low 12 bits, bit
length and popcount. Any remaining statistical gap could only come from
primality.
"""

from __future__ import annotations

import random

import numpy as np
from scipy.stats import wilcoxon

from viz.core import FNV_PRIME, avalanche_matrix, bucket_counts, chi_square, fnv1a, popcount
from viz.io import save_json
from viz.style import (
    BLUE,
    FG,
    GOLD,
    GREEN,
    MUTED,
    PURPLE,
    RED,
    YELLOW,
    new_figure,
    save_svg,
    style_axes,
    styled,
)


def is_prime_u64(n: int) -> bool:
    if n < 2:
        return False
    for p in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]:
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in [2, 325, 9375, 28178, 450775, 9780504, 1795265022]:
        if a % n == 0:
            continue
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def random_weight7_prime(rng: random.Random) -> int:
    while True:
        bits = [0, 40] + rng.sample(range(1, 40), 5)
        p = 0
        for b in bits:
            p |= 1 << b
        if p != FNV_PRIME and is_prime_u64(p):
            return p


def matched_composite(p: int, rng: random.Random) -> int:
    low = p & 0xFFF
    low_w = popcount(low)
    need = 7 - low_w - 1  # bit 40 is always present
    positions = list(range(13, 40))
    if need < 0 or need > len(positions):
        return None
    for _ in range(5000):
        q = low | (1 << 40)
        for b in rng.sample(positions, need):
            q |= 1 << b
        if q != p and not is_prime_u64(q):
            return q
    return None


def avalanche_len(p: int, length: int = 4, samples: int = 64) -> float:
    matrix = avalanche_matrix(
        lambda data, p=p: fnv1a(data, prime=p), length=length, samples=samples, seed=77
    )
    return float(matrix.mean())


def chi2_ratio(p: int, keys: list[bytes], m: int = 1024) -> float:
    counts = bucket_counts([fnv1a(k, prime=p) for k in keys], m, mode="low")
    return chi_square(counts)[1]


def run() -> dict:
    rng = random.Random(20261216)
    primes = []
    composites = []
    tried = 0
    while len(primes) < 24 and tried < 200:
        tried += 1
        p = random_weight7_prime(rng)
        q = matched_composite(p, rng)
        if q is None:
            continue
        primes.append(p)
        composites.append(q)

    keys = [rng.randbytes(8) for _ in range(4096)]
    rows = []
    for p, q in zip(primes, composites):
        rows.append(
            {
                "p_prime": p,
                "p_composite": q,
                "hex_prime": hex(p),
                "hex_composite": hex(q),
                "popcount": popcount(p),
                "bit_length": p.bit_length(),
                "same_low12": (p & 0xFFF) == (q & 0xFFF),
                "prime_avalanche": avalanche_len(p),
                "composite_avalanche": avalanche_len(q),
                "prime_chi2": chi2_ratio(p, keys),
                "composite_chi2": chi2_ratio(q, keys),
            }
        )

    pa = np.array([r["prime_avalanche"] for r in rows])
    ca = np.array([r["composite_avalanche"] for r in rows])
    pc = np.array([r["prime_chi2"] for r in rows])
    cc = np.array([r["composite_chi2"] for r in rows])
    p_aval = float(wilcoxon(pa, ca).pvalue)
    chi2_identical = bool(np.allclose(pc, cc))
    p_chi = None if chi2_identical else float(wilcoxon(pc, cc).pvalue)

    fnv_row = {
        "p": FNV_PRIME,
        "hex": hex(FNV_PRIME),
        "popcount": popcount(FNV_PRIME),
        "bit_length": FNV_PRIME.bit_length(),
        "p_mod_1024": FNV_PRIME % 1024,
        "avalanche_len4": avalanche_len(FNV_PRIME),
        "bucket_chi2_ratio": chi2_ratio(FNV_PRIME, keys),
    }

    out = {
        "n_pairs": len(rows),
        "rows": rows,
        "paired_wilcoxon_p_avalanche": p_aval,
        "paired_wilcoxon_p_chi2": p_chi,
        "chi2_identical_for_matched_low10": chi2_identical,
        "mean_prime_avalanche": float(pa.mean()),
        "mean_composite_avalanche": float(ca.mean()),
        "mean_prime_chi2": float(pc.mean()),
        "mean_composite_chi2": float(cc.mean()),
        "fnv_prime": fnv_row,
    }

    with styled():
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.4, 4.6))

        def paired_plot(ax, prime_vals, comp_vals, title, xlabel, pval, log_scale=False):
            style_axes(ax, "both")
            lo = min(prime_vals.min(), comp_vals.min()) * 0.9
            hi = max(prime_vals.max(), comp_vals.max()) * 1.08
            ax.plot([lo, hi], [lo, hi], color=MUTED, ls="--", lw=1.0, label="no primality effect")
            ax.scatter(prime_vals, comp_vals, s=34, color=GREEN, edgecolor=FG, lw=0.35, alpha=0.85, zorder=4)
            if log_scale:
                ax.set_xscale("log")
                ax.set_yscale("log")
            if pval is None:
                ax.scatter(prime_vals, comp_vals, s=90, facecolors="none", edgecolors=FG, lw=0.8, zorder=5)
            ax.set_xlim(lo, hi)
            ax.set_ylim(lo, hi)
            ax.set_xlabel("prime multiplier: " + xlabel)
            ax.set_ylabel("matched composite: " + xlabel)
            ax.set_title(title)
            note = (
                "paired differences all exactly $0$:\n"
                + r"low 10 bits depend only on $p\;\mathrm{mod}\;2^{10}$"
                if pval is None
                else f"paired Wilcoxon $p={pval:.3f}$"
            )
            ax.text(
                0.04,
                0.94,
                note + f"\n$n={len(prime_vals)}$, same low 12 bits, weight 7, 41 bits",
                transform=ax.transAxes,
                va="top",
                color=MUTED,
                fontsize=8.6,
            )
            ax.legend(loc="lower right", fontsize=8.5)

        paired_plot(
            ax1,
            pa,
            ca,
            "Mean avalanche (4-byte messages)",
            r"$\bar{A}$",
            p_aval,
        )
        paired_plot(
            ax2,
            pc,
            cc,
            "Bucket uniformity (4096 random 8-byte keys)",
            r"$\chi^2/\mathrm{df}$ (low 10 bits)",
            p_chi,
            log_scale=True,
        )
        fig.suptitle(
            "B3. Matched low bits: bucket counts identical, avalanche shows no primality effect",
            fontsize=12.2,
            y=1.02,
        )
        save_svg(fig, "B3_prime_vs_composite")

    save_json("b3_primality", out)
    return out


if __name__ == "__main__":
    run()
