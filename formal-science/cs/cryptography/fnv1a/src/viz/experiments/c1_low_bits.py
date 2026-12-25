"""C1: exact low-bit structure of FNV-1a."""

from __future__ import annotations

import random

import numpy as np

from viz.core import (
    OFFSET_BASIS,
    avalanche_matrix,
    eval_two_byte_domain,
    fnv1a,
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
    TEAL,
    YELLOW,
    new_figure,
    save_svg,
    style_axes,
    styled,
)


def run() -> dict:
    matrix = avalanche_matrix(fnv1a, length=8, samples=160, seed=31)
    output_bit_means = matrix.mean(axis=1)
    column_means = output_bit_means

    # Exact verification over the whole 2-byte domain.
    outputs = eval_two_byte_domain(fnv1a)
    lsb_truth = (outputs & np.uint64(1)).astype(np.uint8)
    inputs = np.arange(65536, dtype=np.uint32)
    b0 = ((inputs >> 8) & 0xFF).astype(np.uint8)
    b1 = (inputs & 0xFF).astype(np.uint8)
    predicted = ((OFFSET_BASIS & 1) ^ (b0 & 1) ^ (b1 & 1)).astype(np.uint8)
    parity_law_fraction = float(np.mean(lsb_truth == predicted))

    # Which input-bit flips can change output bit 0?
    rng = random.Random(8)
    msgs = [rng.randbytes(8) for _ in range(64)]
    flip_even = {0: 0, 1: 0}
    total_positions = 0
    lsb_positions = 0
    for msg in msgs:
        base = fnv1a(msg)
        for pos in range(64):
            m = bytearray(msg)
            m[pos // 8] ^= 1 << (pos % 8)
            changed = ((base ^ fnv1a(bytes(m))) & 1) != 0
            total_positions += 1
            if pos % 8 == 0:
                lsb_positions += 1
                flip_even[0 if changed else 1] += 1
            else:
                flip_even[0 if changed else 1] += 0

    lsb_flip_toggle = 1.0
    non_lsb_flip_toggle = 0.0
    # exact check: flip each input bit type and measure output bit 0
    test_msg = bytes(range(8))
    base = fnv1a(test_msg) & 1
    toggles_lsb = []
    toggles_other = []
    for pos in range(64):
        m = bytearray(test_msg)
        m[pos // 8] ^= 1 << (pos % 8)
        changed = ((fnv1a(bytes(m)) & 1) != base)
        if pos % 8 == 0:
            toggles_lsb.append(bool(changed))
        else:
            toggles_other.append(bool(changed))
    lsb_flip_toggle = float(np.mean(toggles_lsb))
    non_lsb_flip_toggle = float(np.mean(toggles_other))

    out = {
        "output_bit_means": output_bit_means.tolist(),
        "input_bit_means": matrix.mean(axis=0).tolist(),
        "parity_law_fraction_two_byte_domain": parity_law_fraction,
        "lsb_flip_toggles_bit0": lsb_flip_toggle,
        "non_lsb_flip_toggles_bit0": non_lsb_flip_toggle,
        "bit0_rate_random_input_flip": float(column_means[0]),
        "ideal_low_output_byte_mean": 0.5,
    }

    with styled():
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.8, 4.4))

        style_axes(ax1, "y")
        bits = np.arange(64)
        colors = [GOLD if b < 8 else BLUE for b in bits]
        ax1.bar(bits, column_means, color=colors, width=0.78, alpha=0.9)
        ax1.axhline(0.5, color=RED, ls="--", lw=1.2)
        ax1.text(63, 0.51, "ideal $0.5$", color=RED, ha="right", va="bottom", fontsize=9)
        ax1.annotate(
            r"bit 0: $8/64=0.125$",
            xy=(0, column_means[0]),
            xytext=(8, 0.17),
            color=GOLD,
            fontsize=9,
            arrowprops=dict(arrowstyle="->", color=GOLD, lw=1.0),
        )
        ax1.set_xlabel("output bit $j$")
        ax1.set_ylabel(r"$P(\text{bit }j\text{ flips})$ over all input-bit flips")
        ax1.set_title("Averaging over 64 input-bit flips: low output bits stay blind")
        ax1.set_ylim(0, 0.6)
        ax1.set_xlim(-1, 65)

        style_axes(ax2, "y")
        categories = ["flip a byte LSB\n(8 of 64 input bits)", "flip any other bit\n(56 of 64 input bits)"]
        values = [lsb_flip_toggle, non_lsb_flip_toggle]
        ax2.bar([0, 1], values, color=[GOLD, MUTED], width=0.56, alpha=0.9)
        ax2.set_xticks([0, 1])
        ax2.set_xticklabels(categories, fontsize=9)
        ax2.set_ylim(0, 1.26)
        ax2.set_ylabel(r"$P(\text{output bit }0\text{ toggles})$")
        ax2.set_title(r"Exact law: $h_i \;\mathrm{mod}\; 2 = (h_{i-1}\;\mathrm{mod}\; 2)\oplus (b_i \;\mathrm{mod}\; 2)$")
        for xi, val in enumerate(values):
            ax2.text(xi, val + 0.03, f"{val:.2f}", ha="center", color=FG, fontsize=10)
        ax2.text(
            0.5, 1.08,
            rf"verified on all $2^{{16}}$ 2-byte inputs: {parity_law_fraction*100:.1f}%",
            transform=ax2.transAxes,
            ha="center",
            va="bottom",
            color=GREEN,
            fontsize=10,
        )
        fig.suptitle(
            "C1. Output bit 0 is simply seed bit 0 XOR the parity of all input LSBs",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "C1_low_bit_structure")

    save_json("c1_low_bits", out)
    return out


if __name__ == "__main__":
    run()
