"""A3: diffusion cone, last-byte weakness and order of XOR vs multiply."""

from __future__ import annotations

import random

import numpy as np

from viz.core import (
    FNV_PRIME,
    OFFSET_BASIS,
    avalanche_matrix,
    avalanche_summary,
    fnv1,
    fnv1a,
    fnv1a_finalized,
    popcount,
)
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


def diff_popcounts(fn, length: int = 8, samples: int = 2000, seed: int = 5) -> dict:
    """Popcount of hash difference when flipping a bit in byte 0 vs final byte."""
    rng = random.Random(seed)
    first = []
    last = []
    for _ in range(samples):
        msg = rng.randbytes(length)
        base = fn(msg)
        b = rng.randrange(8)
        m1 = bytearray(msg)
        m1[0] ^= 1 << b
        first.append((base ^ fn(bytes(m1))).bit_count())
        b = rng.randrange(8)
        m2 = bytearray(msg)
        m2[-1] ^= 1 << b
        last.append((base ^ fn(bytes(m2))).bit_count())
    return {
        "first_byte": first,
        "last_byte": last,
        "first_mean": float(np.mean(first)),
        "last_mean": float(np.mean(last)),
    }


def run() -> dict:
    variants = [
        ("FNV-1", fnv1, GOLD),
        ("FNV-1a", fnv1a, YELLOW),
        ("FNV-1a + finalizer", fnv1a_finalized, BLUE),
    ]
    matrices = {}
    summary = {}
    for key, fn, color in variants:
        matrix = avalanche_matrix(fn, length=8, samples=80)
        matrices[key] = matrix
        summary[key] = avalanche_summary(matrix)

    pop = diff_popcounts(fnv1a)
    multiply_popcounts = [popcount((FNV_PRIME << k) & ((1 << 64) - 1)) for k in range(64)]
    multiply_span = list(range(64))

    out = {
        "variants": summary,
        "fnv1a_diff_popcount": pop,
        "prime_popcount": popcount(FNV_PRIME),
        "prime_bit_length": FNV_PRIME.bit_length(),
        "multiply_popcounts": multiply_popcounts,
    }

    with styled():
        # ---- Figure 1: avalanche by input byte ----------------------------
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.8, 4.2))
        style_axes(ax1, "y")
        for key, fn, color in variants:
            by_bit = summary[key]["input_bits"]
            by_byte = np.array(by_bit).reshape(8, 8).mean(axis=1)
            ax1.plot(range(8), by_byte, color=color, marker="o", lw=1.9, label=key)
        ax1.axhline(0.5, color=RED, ls="--", lw=1.2)
        ax1.text(7.35, 0.51, "ideal $0.5$", color=RED, ha="right", va="bottom", fontsize=9)
        ax1.set_xticks(range(8))
        ax1.set_xlabel("input byte position")
        ax1.set_ylabel("mean avalanche for that byte")
        ax1.set_title("Avalanche by input byte (8-byte messages)")
        ax1.set_ylim(0, 0.58)
        ax1.legend(loc="lower left", fontsize=8.4)

        style_axes(ax2, "y")
        bins = np.arange(0, 65) - 0.5
        ax2.hist(pop["first_byte"], bins=bins, color=BLUE, alpha=0.55, label="flip in byte 0", edgecolor="white", lw=0.4)
        ax2.hist(pop["last_byte"], bins=bins, color=GOLD, alpha=0.6, label="flip in final byte", edgecolor="white", lw=0.4)
        ax2.axvline(32, color=RED, ls="--", lw=1.2)
        ax2.text(32.4, ax2.get_ylim()[1] * 0.9, "ideal 32 bits", color=RED, fontsize=9)
        ax2.set_xlabel("changed output bits (popcount of XOR diff)")
        ax2.set_ylabel("messages")
        ax2.set_title(r"FNV-1a: single-bit flip in byte 0 vs byte 7")
        ax2.set_xlim(0, 40)
        ax2.legend(loc="upper right", fontsize=8.4)
        fig.suptitle(
            "A3. The final byte passes only one multiply; earlier bytes pass more rounds",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "A3_last_byte_weakness")

        # ---- Figure 2: popcount of one pure multiply ----------------------
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.8, 3.8))
        style_axes(ax1, "y")
        ax1.bar(multiply_span, multiply_popcounts, color=GOLD, width=0.75, alpha=0.9)
        ax1.axhline(32, color=RED, ls="--", lw=1.2)
        ax1.text(0, 34, "ideal avalanche: 32 of 64 bits", color=RED, fontsize=9)
        ax1.set_xlabel(r"bit position $k$ flipped before one multiply")
        ax1.set_ylabel(r"popcount of diff $p\cdot 2^k \;\mathrm{mod}\; 2^{64}$")
        ax1.set_title(r"One multiply changes only popcount$(p\cdot 2^k)$ bits")
        ax1.set_ylim(0, 40)

        style_axes(ax2, "y")
        labels = ["FNV-1", "FNV-1a"]
        means_first = []
        means_last = []
        for key, fn, _ in variants[:2]:
            matrix = matrices[key]
            means_first.append(float(matrix[:, :8].mean()))
            means_last.append(float(matrix[:, -8:].mean()))
        x = np.arange(2)
        width = 0.34
        ax2.bar(x - width / 2, means_first, width=width, color=BLUE, label="flip in byte 0")
        ax2.bar(x + width / 2, means_last, width=width, color=GOLD, label="flip in final byte")
        ax2.axhline(0.5, color=RED, ls="--", lw=1.2)
        ax2.set_xticks(x)
        ax2.set_xticklabels(labels)
        ax2.set_ylabel("mean avalanche")
        ax2.set_ylim(0, 0.62)
        ax2.set_title("Order matters: multiply-then-XOR leaves final byte linear")
        ax2.legend(loc="upper right")
        for xi, f, l in zip(x, means_first, means_last):
            ax2.text(xi - width / 2, f + 0.015, f"{f:.2f}", ha="center", color=FG, fontsize=8.5)
            ax2.text(xi + width / 2, l + 0.015, f"{l:.2f}", ha="center", color=FG, fontsize=8.5)
        fig.suptitle(
            "A3. Multiplication is an upward triangular map; XOR before it makes the final byte diffuse",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "A3_multiply_diffusion")

    save_json("a3_diffusion", out)
    return out


if __name__ == "__main__":
    run()
