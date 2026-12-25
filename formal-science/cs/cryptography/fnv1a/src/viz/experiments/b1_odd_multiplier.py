"""B1: odd multiplier is a hard constraint for a bijection modulo 2^64."""

from __future__ import annotations

import math
import random

import numpy as np

from viz.core import FNV_PRIME, MASK64, fnv1a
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

P_ODD = FNV_PRIME
P_EVEN = FNV_PRIME - 1


def kernel_size(p: int) -> int:
    """Number of x with p*x == 0 mod 2^64 = gcd(p, 2^64)."""
    return math.gcd(p, 1 << 64)


def collision_pair(p: int) -> tuple[int, int, int]:
    """x = 0 and x = 2^63 collide iff p is even."""
    return 0, 1 << 63, (p * (1 << 63)) & MASK64


def bit_bias(p: int, samples: int = 12000, seed: int = 9) -> np.ndarray:
    rng = random.Random(seed)
    counts = np.zeros(64, dtype=np.int64)
    for _ in range(samples):
        h = fnv1a(rng.randbytes(8), prime=p)
        x = h
        while x:
            low = x & -x
            counts[low.bit_length() - 1] += 1
            x ^= low
    return np.abs(counts / samples - 0.5)


def run() -> dict:
    multipliers = [
        ("FNV p (odd)", P_ODD),
        ("p - 1 (v2=1)", P_EVEN),
        ("p * 2^4 (v2=5)", (P_ODD << 4) & MASK64),
        ("2^40", 1 << 40),
    ]
    kernel_rows = [
        {"label": label, "p": p, "kernel": kernel_size(p), "image_fraction": 1.0 / kernel_size(p), "collision": collision_pair(p)}
        for label, p in multipliers
    ]

    bias_odd = bit_bias(P_ODD)
    bias_even = bit_bias(P_EVEN)

    inverse = pow(P_ODD, -1, 1 << 64)
    inverse_ok = (P_ODD * inverse) & MASK64 == 1
    try:
        pow(P_EVEN, -1, 1 << 64)
        even_inverse = True
    except ValueError:
        even_inverse = False

    out = {
        "p_odd": P_ODD,
        "p_even": P_EVEN,
        "gcd_odd": math.gcd(P_ODD, 1 << 64),
        "gcd_even": math.gcd(P_EVEN, 1 << 64),
        "inverse_odd": inverse,
        "inverse_odd_verifies": inverse_ok,
        "inverse_even_exists": even_inverse,
        "kernel_rows": kernel_rows,
        "output_bit_bias_odd": bias_odd.tolist(),
        "output_bit_bias_even": bias_even.tolist(),
        "max_bias_odd": float(bias_odd.max()),
        "max_bias_even": float(bias_even.max()),
    }

    with styled():
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.8, 4.2))

        style_axes(ax1, "y")
        labels = [row["label"] for row in kernel_rows]
        kernels = [row["kernel"] for row in kernel_rows]
        colors = [GREEN, RED, GOLD, PURPLE]
        y = np.arange(len(labels))
        ax1.barh(y, kernels, color=colors, height=0.56, alpha=0.9)
        ax1.set_xscale("log", base=2)
        ax1.set_yticks(y)
        ax1.set_yticklabels(labels)
        ax1.set_xlabel(r"kernel size $\gcd(p,2^{64})$ = preimages per reachable output")
        ax1.set_title("Even factor in $p$ destroys injectivity mod $2^{64}$")
        ax1.invert_yaxis()
        for yi, k in zip(y, kernels):
            label = f"$2^{{{k.bit_length()-1}}}$" if k & (k - 1) == 0 and k > 16 else str(k)
            ax1.text(k * 1.25, yi, label, va="center", color=FG, fontsize=9)
        ax1.set_xlim(0.8, max(kernels) * 8)

        style_axes(ax2, "y")
        x = np.arange(64)
        ax2.bar(x, bias_even, color=RED, width=0.8, alpha=0.85, label=r"even $p = 0x100000001b2$")
        ax2.plot(x, bias_odd, color=BLUE, lw=1.4, marker="o", ms=2.4, label=r"odd $p = 0x100000001b3$")
        ax2.set_xlabel("output bit $j$")
        ax2.set_ylabel(r"$|\mathrm{Pr}[\mathrm{bit}_j=1]-1/2|$ on random 8-byte keys")
        ax2.set_title("Even multiplier pins output bit 0 to zero")
        ax2.set_ylim(0, 0.56)
        ax2.legend(loc="upper right")
        ax2.annotate(
            r"$0.5$ bias at bit 0",
            xy=(0, 0.5),
            xytext=(10, 0.46),
            color=RED,
            fontsize=9.5,
            arrowprops=dict(arrowstyle="->", color=RED, lw=1.0),
        )
        fig.suptitle(
            "B1. Odd $p$ is invertible mod $2^{64}$; $0$ and $2^{63}$ collide iff $p$ is even",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "B1_odd_multiplier")

    save_json("b1_odd_multiplier", out)
    return out


if __name__ == "__main__":
    run()
