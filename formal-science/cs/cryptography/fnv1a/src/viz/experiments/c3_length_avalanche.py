"""C3: avalanche saturation as a function of message length."""

from __future__ import annotations

import numpy as np

from viz.core import avalanche_matrix, fnv1, fnv1a, fnv1a_finalized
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

LENGTHS = [1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48, 64]
SAMPLES = 32

VARIANTS = [
    ("FNV-1", fnv1, GOLD),
    ("FNV-1a", fnv1a, YELLOW),
    ("FNV-1a + finalizer", fnv1a_finalized, BLUE),
]


def run() -> dict:
    curves = {}
    for key, fn, color in VARIANTS:
        means = []
        last_byte = []
        for length in LENGTHS:
            matrix = avalanche_matrix(fn, length=length, samples=SAMPLES, seed=404)
            means.append(float(matrix.mean()))
            last_byte.append(float(matrix[:, -8:].mean()))
        curves[key] = {"mean": means, "last_byte": last_byte}

    out = {"lengths": LENGTHS, "samples": SAMPLES, "variants": curves}

    with styled():
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.8, 4.4))

        style_axes(ax1, "y")
        for key, fn, color in VARIANTS:
            ax1.plot(LENGTHS, curves[key]["mean"], color=color, marker="o", ms=3.8, label=key)
        ax1.axhline(0.5, color=RED, ls="--", lw=1.2, zorder=5)
        ax1.text(1.1, 0.507, "ideal $0.5$", color=RED, fontsize=9)
        ax1.set_xscale("log", base=2)
        ax1.set_xticks(LENGTHS)
        ax1.set_xticklabels([str(x) for x in LENGTHS], fontsize=8.5)
        ax1.set_ylim(0, 0.56)
        ax1.set_xlabel("message length in bytes (log scale)")
        ax1.set_ylabel(r"mean avalanche $\bar{A}$")
        ax1.set_title("Mean avalanche vs key length")
        ax1.legend(loc="lower right", fontsize=8.6)
        for key, color in [("FNV-1a", YELLOW), ("FNV-1a + finalizer", BLUE)]:
            idx = LENGTHS.index(8)
            ax1.annotate(
                f"len 8: {curves[key]['mean'][idx]:.3f}",
                xy=(8, curves[key]["mean"][idx]),
                xytext=(-12 if key == "FNV-1a" else 12, 14 if key == "FNV-1a" else -20),
                textcoords="offset points",
                color=color,
                fontsize=8.6,
                arrowprops=dict(arrowstyle="-", color=color, lw=0.8),
            )

        style_axes(ax2, "y")
        for key, fn, color in VARIANTS:
            ax2.plot(LENGTHS, curves[key]["last_byte"], color=color, marker="s", ms=3.5, label=key)
        ax2.axhline(0.5, color=RED, ls="--", lw=1.2, zorder=5)
        ax2.set_xscale("log", base=2)
        ax2.set_xticks(LENGTHS)
        ax2.set_xticklabels([str(x) for x in LENGTHS], fontsize=8.5)
        ax2.set_ylim(0, 0.56)
        ax2.set_xlabel("message length in bytes (log scale)")
        ax2.set_ylabel("mean avalanche for the final input byte")
        ax2.set_title("Final-byte avalanche is the short-key bottleneck")
        ax2.legend(loc="lower right", fontsize=8.6)

        fig.suptitle(
            "C3. Short keys cannot accumulate carry rounds; a finalizer closes the gap immediately",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "C3_avalanche_vs_length")

    save_json("c3_length_avalanche", out)
    return out


if __name__ == "__main__":
    run()
