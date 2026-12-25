"""A1: operation ablation - what do XOR and multiply each contribute?"""

from __future__ import annotations

import random

import numpy as np
from matplotlib.colors import Normalize

from viz.style import RESULT_DIR

from viz.core import (
    FNV_PRIME,
    OFFSET_BASIS,
    add_only,
    avalanche_matrix,
    avalanche_summary,
    fnv1,
    fnv1a,
    mul_add,
    xor_only,
)
from viz.io import save_json
from viz.style import (
    BLUE,
    COLORMAP_AVALANCHE,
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

VARIANTS = [
    ("xor-only", xor_only, {}, r"$h \leftarrow h \oplus b$", BLUE),
    ("add-only", add_only, {}, r"$h \leftarrow h + b$", PURPLE),
    ("mul-add", mul_add, {}, r"$h \leftarrow h\cdot p + b$", GREEN),
    ("FNV-1", fnv1, {}, r"$h \leftarrow (h\cdot p)\oplus b$", GOLD),
    ("FNV-1a", fnv1a, {}, r"$h \leftarrow (h\oplus b)\cdot p$", YELLOW),
    (
        "fnv1a-p33",
        fnv1a,
        {"prime": 33},
        r"$h \leftarrow (h\oplus b)\cdot 33$",
        RED,
    ),
]


def order_collision_rate(fn, kwargs, trials: int = 4000, seed: int = 3) -> float:
    """Fraction of byte pairs with H(a,b) == H(b,a) for a != b."""
    rng = random.Random(seed)
    hits = 0
    tests = 0
    for _ in range(trials):
        a = rng.randrange(256)
        b = rng.randrange(256)
        if a == b:
            continue
        tests += 1
        if fn(bytes((a, b)), **kwargs) == fn(bytes((b, a)), **kwargs):
            hits += 1
    return hits / tests


def run() -> dict:
    out = {
        "sample_sizes": {
            "matrix_samples": 64,
            "length": 8,
            "order_trials": 4000,
            "matrix_seed": 20261216,
        },
        "meta": {
            "xor-only": {"formula": "h <- h XOR b"},
            "add-only": {"formula": "h <- h + b (mod 2^64)"},
            "mul-add": {"formula": "h <- h * p + b (mod 2^64)"},
            "FNV-1": {"formula": "h <- (h * p) XOR b"},
            "FNV-1a": {"formula": "h <- (h XOR b) * p"},
            "fnv1a-p33": {"formula": "h <- (h XOR b) * 33"},
        },
    }
    matrices = {}
    summary = {}
    for key, fn, kwargs, label, color in VARIANTS:
        matrix = avalanche_matrix(fn, length=8, samples=64, **kwargs)
        matrices[key] = matrix
        stats = avalanche_summary(matrix)
        stats["order_collision_rate"] = order_collision_rate(fn, kwargs)
        summary[key] = stats

    out["variants"] = summary

    with styled():
        # ---- Figure 1: avalanche matrices ---------------------------------
        fig, axs = new_figure(2, 3, figsize=(12.6, 7.2), constrained_layout=True)
        norm = Normalize(vmin=0.0, vmax=1.0)
        image = None
        for ax, (key, fn, kwargs, label, color) in zip(axs.flat, VARIANTS):
            style_axes(ax)
            matrix = matrices[key]
            image = ax.imshow(
                matrix,
                origin="lower",
                aspect="auto",
                cmap=COLORMAP_AVALANCHE,
                norm=norm,
                interpolation="nearest",
            )
            ax.set_title(
                f"{label}\n$\\bar{{A}}={summary[key]['overall']:.3f}$",
                fontsize=11,
                pad=8,
            )
            ax.set_xticks([0.5, 16.5, 32.5, 48.5])
            ax.set_xticklabels(["byte 0", "2", "4", "6"])
            ax.set_yticks([0, 15, 31, 47, 63])
            ax.set_yticklabels(["0", "16", "32", "48", "63"])
            ax.set_xlabel("input bit flipped")
            ax.set_ylabel("output bit")
            ax.set_facecolor("white")
            for spine in ax.spines.values():
                spine.set_visible(True)
                spine.set_color("#cccccc")
        cbar = fig.colorbar(image, ax=axs, fraction=0.025, pad=0.025)
        cbar.set_label(r"$P(\text{output bit flips})$")
        cbar.outline.set_edgecolor("#cccccc")
        cbar.ax.tick_params(colors=MUTED)
        fig.suptitle(
            "A1. Avalanche matrix after 8 random bytes: what XOR and multiply each contribute",
            fontsize=14,
        )
        save_svg(fig, "A1_ablation_heatmaps")

        # ---- Figure 2: summary bars --------------------------------------
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.5, 4.0))
        keys = [v[0] for v in VARIANTS]
        labels = ["XOR", "ADD", "Mul+Add", "FNV-1", "FNV-1a", "FNV-1a\n$p=33$"]
        colors = [v[4] for v in VARIANTS]
        x = np.arange(len(keys))

        style_axes(ax1, "y")
        overall = [summary[k]["overall"] for k in keys]
        ax1.bar(x, overall, color=colors, width=0.62, alpha=0.9)
        ax1.axhline(0.5, color=RED, lw=1.2, ls="--")
        ax1.text(len(keys) - 0.45, 0.51, "ideal $0.5$", color=RED, ha="right", fontsize=9.5)
        ax1.set_ylim(0, 0.65)
        ax1.set_xticks(x)
        ax1.set_xticklabels(labels, fontsize=9)
        ax1.set_ylabel(r"mean avalanche $\bar{A}$")
        ax1.set_title("Mean bit-flip avalanche (8-byte inputs)")

        style_axes(ax2, "y")
        order = [summary[k]["order_collision_rate"] for k in keys]
        ax2.bar(x, order, color=colors, width=0.62, alpha=0.9)
        ax2.set_ylim(0, 1.08)
        ax2.set_xticks(x)
        ax2.set_xticklabels(labels, fontsize=9)
        ax2.set_ylabel(r"Pr[$H(a,b)=H(b,a)$], $a\neq b$")
        ax2.set_title("Order sensitivity on 2-byte inputs")
        for xi, value in zip(x, order):
            ax2.text(
                xi,
                value + 0.03,
                f"{value:.3f}",
                ha="center",
                va="bottom",
                color=FG if value > 0 else MUTED,
                fontsize=9,
            )

        fig.suptitle(
            "A1. XOR carries no bit-position movement; add/mul-only lack input cancellation",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "A1_operation_summary")

    # matrices for the interactive explorer; JSON keeps only summaries
    RESULT_DIR.mkdir(parents=True, exist_ok=True)
    npz_path = RESULT_DIR / "a1_matrices.npz"
    np.savez_compressed(npz_path, **{f"m{i}": matrices[v[0]] for i, v in enumerate(VARIANTS)})
    print(f"results {npz_path.relative_to(RESULT_DIR.parents[1])}")
    out["variant_order"] = [v[0] for v in VARIANTS]
    out["matrix_keys"] = [f"m{i}" for i in range(len(VARIANTS))]
    save_json("a1_ablation", out)
    return out


if __name__ == "__main__":
    run()
