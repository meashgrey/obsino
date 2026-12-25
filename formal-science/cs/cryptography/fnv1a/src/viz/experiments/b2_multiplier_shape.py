"""B2: multiplier bit-length and popcount control diffusion per round and cost."""

from __future__ import annotations

import random

import numpy as np

from viz.core import FNV_PRIME, avalanche_matrix, popcount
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

LENGTHS = [1, 2, 3, 4, 6, 8, 12, 16, 24, 32]
SAMPLES = 48

SINGLES = [
    ("33", 33, RED),
    ("65599", 65599, PURPLE),
    (r"$2^{32}+1$", (1 << 32) + 1, TEAL),
    (r"$2^{40}+1$", (1 << 40) + 1, BLUE),
    (r"$2^{40}+0xb3$", (1 << 40) + 0xB3, GREEN),
    ("FNV $p$", FNV_PRIME, YELLOW),
]


def random_odd_41(rng: random.Random) -> int:
    return (1 << 40) | rng.getrandbits(40) | 1


def random_odd_64(rng: random.Random) -> int:
    return (1 << 63) | rng.getrandbits(63) | 1


def fnv_with_prime(p: int):
    from viz.core import fnv1a

    def fn(data: bytes, seed: int = 0xCBF29CE484222325, prime: int = p) -> int:
        return fnv1a(data, seed=seed, prime=p)

    return fn


def avalanche_mean(p: int, length: int, samples: int = SAMPLES, seed: int = 101) -> float:
    matrix = avalanche_matrix(fnv_with_prime(p), length=length, samples=samples, seed=seed)
    return float(matrix.mean())


def run() -> dict:
    # Single multipliers: curve over key length.
    curves = {}
    params = []
    for label, p, color in SINGLES:
        values = [avalanche_mean(p, length) for length in LENGTHS]
        curves[label] = {"p": p, "popcount": popcount(p), "bit_length": p.bit_length(), "curve": values}
        params.append(
            {
                "label": label,
                "p": p,
                "popcount": popcount(p),
                "bit_length": p.bit_length(),
                "avalanche_len2": values[LENGTHS.index(2)],
                "avalanche_len8": values[LENGTHS.index(8)],
            }
        )

    # Random odd ensembles: same bit width, different constants.
    rng = random.Random(2026)
    ensembles = {}
    for name, gen, color, count in [
        ("random41", random_odd_41, BLUE, 12),
        ("random64", random_odd_64, PURPLE, 12),
    ]:
        ps = [gen(rng) for _ in range(count)]
        curves_i = np.array(
            [[avalanche_mean(p, length, samples=32) for length in LENGTHS] for p in ps]
        )
        ens_params = [
            {
                "p": p,
                "popcount": popcount(p),
                "bit_length": p.bit_length(),
                "avalanche_len2": avalanche_mean(p, 2, samples=64),
                "avalanche_len8": avalanche_mean(p, 8, samples=48),
            }
            for p in ps
        ]
        ensembles[name] = {
            "multipliers": ens_params,
            "mean_curve": curves_i.mean(axis=0).tolist(),
            "q10_curve": np.quantile(curves_i, 0.1, axis=0).tolist(),
            "q90_curve": np.quantile(curves_i, 0.9, axis=0).tolist(),
        }

    out = {
        "lengths": LENGTHS,
        "singles": curves,
        "ensemble": ensembles,
        "params": params,
        "fnv_prime_popcount": popcount(FNV_PRIME),
        "fnv_prime_bit_length": FNV_PRIME.bit_length(),
    }

    with styled():
        # ---- Figure 1: avalanche saturation vs key length -----------------
        fig, ax = new_figure(1, 1, figsize=(8.8, 5.2))
        ax = ax
        style_axes(ax, "y")
        ax.axhline(0.5, color=RED, ls="--", lw=1.2)
        ax.text(31.5, 0.508, "ideal $0.5$", color=RED, ha="right", va="bottom", fontsize=9)

        for name, style in [("random41", (BLUE, 0.16)), ("random64", (PURPLE, 0.14))]:
            color, alpha = style
            curve = ensembles[name]
            ax.fill_between(
                LENGTHS,
                curve["q10_curve"],
                curve["q90_curve"],
                color=color,
                alpha=alpha,
                lw=0,
            )
            ax.plot(
                LENGTHS,
                curve["mean_curve"],
                color=color,
                lw=1.6,
                ls="--",
                label=f"random odd {name[6:]} ($q_{{10}}$-$q_{{90}}$ band)",
            )

        for label, p, color in SINGLES:
            ax.plot(
                LENGTHS,
                curves[label]["curve"],
                color=color,
                marker="o",
                ms=3.6,
                lw=1.8,
                label=(
                    "FNV $p=0x100000001b3$"
                    if label.startswith("FNV")
                    else (f"$p={label[1:-1]}$" if label.startswith("$") else f"$p={label}$")
                ),
            )

        ax.set_xscale("log", base=2)
        ax.set_xticks(LENGTHS)
        ax.set_xticklabels([str(x) for x in LENGTHS])
        ax.set_xlabel("message length in bytes (log scale)")
        ax.set_ylabel(r"mean avalanche $\bar{A}$")
        ax.set_ylim(0, 0.56)
        ax.set_title("B2. Sparse multipliers diffuse slowly per round; dense odd constants saturate faster")
        ax.legend(
            loc="upper center",
            bbox_to_anchor=(0.5, -0.17),
            ncol=3,
            fontsize=7.8,
            columnspacing=1.2,
            handlelength=1.6,
        )
        save_svg(fig, "B2_multiplier_avalanche_by_length")

        # ---- Figure 2: cost (popcount) vs early avalanche -----------------
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.8, 4.4))
        style_axes(ax1, "y")
        labels = [p["label"] for p in params] + ["random41", "random64"]
        popcounts = [p["popcount"] for p in params] + [
            float(np.mean([m["popcount"] for m in ensembles["random41"]["multipliers"]])),
            float(np.mean([m["popcount"] for m in ensembles["random64"]["multipliers"]])),
        ]
        colors = [c for _, _, c in SINGLES] + [BLUE, PURPLE]
        x = np.arange(len(labels))
        ax1.bar(x, popcounts, color=colors, width=0.62, alpha=0.9)
        ax1.set_xticks(x)
        ax1.set_xticklabels(labels, rotation=20, ha="right", fontsize=8.5)
        ax1.set_ylabel("popcount(p) = shift-add terms")
        ax1.set_title("Cost proxy: number of set bits in p")
        for xi, val in zip(x, popcounts):
            ax1.text(xi, val + 0.4, f"{val:.0f}", ha="center", color=FG, fontsize=8.5)

        style_axes(ax2, "y")
        # random clouds
        for name, color in [("random41", BLUE), ("random64", PURPLE)]:
            cloud = ensembles[name]["multipliers"]
            ax2.scatter(
                [m["popcount"] for m in cloud],
                [m["avalanche_len2"] for m in cloud],
                s=22,
                color=color,
                alpha=0.55,
                edgecolor="none",
                label=f"random odd {name[6:]} (12 draws)",
            )
        offsets = {
            "33": (-4, 8),
            "65599": (-6, 8),
            r"$2^{32}+1$": (7, 12),
            r"$2^{40}+1$": (7, -20),
            r"$2^{40}+0xb3$": (5, 6),
            "FNV $p$": (7, 2),
        }
        for label, p, color in SINGLES:
            row = next(item for item in params if item["label"] == label)
            ax2.scatter([row["popcount"]], [row["avalanche_len2"]], s=60, color=color, edgecolor=FG, linewidth=0.5, zorder=5)
            dx, dy = offsets[label]
            ax2.annotate(
                label if not label.startswith("FNV") else "FNV $p$",
                xy=(row["popcount"], row["avalanche_len2"]),
                xytext=(dx, dy),
                textcoords="offset points",
                color=FG,
                fontsize=8,
            )
        ax2.axhline(0.5, color=RED, ls="--", lw=1.1)
        ax2.set_xlabel("popcount(p) (multiply cost)")
        ax2.set_ylabel("mean avalanche at 2-byte messages")
        ax2.set_title("Cheaper sparse multipliers diffuse less per round")
        ax2.set_xlim(0, 36)
        ax2.set_ylim(0, 0.55)
        ax2.legend(loc="lower right", fontsize=8.5)
        fig.suptitle(
            "B2. FNV $p$ is a sparse 41-bit odd constant: cheap (popcount 7), lower per-round diffusion",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "B2_multiplier_cost_vs_diffusion")

    save_json("b2_multiplier_shape", out)
    return out


if __name__ == "__main__":
    run()
