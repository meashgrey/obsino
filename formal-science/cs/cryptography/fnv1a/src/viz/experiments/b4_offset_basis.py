"""B4: is the offset basis special, or is any non-zero seed good enough?"""

from __future__ import annotations

import random

import numpy as np

from viz.core import (
    FNV_PRIME,
    OFFSET_BASIS,
    avalanche_matrix,
    bucket_counts,
    chi_square,
    fnv1a,
    leading_collision_rate,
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


def seed_metrics(seed: int, keys: list[bytes]) -> dict:
    matrix = avalanche_matrix(
        lambda data: fnv1a(data, seed=seed), length=4, samples=48, seed=55
    )
    counts = bucket_counts(
        [fnv1a(k, seed=seed) for k in keys], 1024, mode="low"
    )
    return {
        "avalanche_len4": float(matrix.mean()),
        "bucket_chi2_ratio": chi_square(counts)[1],
    }


def run() -> dict:
    rng = random.Random(20261216)
    keys = [rng.randbytes(8) for _ in range(4096)]

    # Leading-zero structural failure for seed 0.
    prefix_rates = {
        "seed = 0": leading_collision_rate(fnv1a, 0, FNV_PRIME),
        "seed = 1": leading_collision_rate(fnv1a, 1, FNV_PRIME),
        "offset basis": leading_collision_rate(fnv1a, OFFSET_BASIS, FNV_PRIME),
    }
    fixed_points = {
        "seed = 0": {
            "hash_empty": fnv1a(b"", seed=0),
            "hash_zeros": fnv1a(b"\x00" * 16, seed=0),
        },
        "offset basis": {
            "hash_empty": fnv1a(b"", seed=OFFSET_BASIS),
            "hash_zeros": fnv1a(b"\x00" * 16, seed=OFFSET_BASIS),
        },
    }

    # Ensemble of random non-zero seeds.
    seeds = []
    for i in range(30):
        s = rng.getrandbits(64) or 1
        if i % 2 == 0:
            s |= 1  # half odd, half even
        else:
            s &= ~1
        seeds.append({"seed": s, "odd": bool(s & 1), "kind": "odd" if s & 1 else "even"})
    # add small seeds as examples of structured non-zero constants
    extra = [1, 2, 0x123456789ABCDEF, 0xDEADBEEFCAFEBABE]
    for s in extra:
        seeds.append({"seed": s, "odd": bool(s & 1), "kind": "small/structured"})

    seed_rows = []
    for row in seeds:
        m = seed_metrics(row["seed"], keys)
        seed_rows.append({**row, **m})

    fnv_metrics = seed_metrics(OFFSET_BASIS, keys)
    zero_metrics = seed_metrics(0, keys)

    aval = np.array([r["avalanche_len4"] for r in seed_rows])
    chi = np.array([r["bucket_chi2_ratio"] for r in seed_rows])

    out = {
        "prefix_zero_collision_rate": prefix_rates,
        "fixed_points": fixed_points,
        "offset_basis": {
            "hex": hex(OFFSET_BASIS),
            "decimal": str(OFFSET_BASIS),
            "popcount": popcount(OFFSET_BASIS),
            "odd": bool(OFFSET_BASIS & 1),
            **fnv_metrics,
        },
        "seed_zero_metrics": zero_metrics,
        "seed_rows": seed_rows,
        "avalanche_quantiles": {
            "q10": float(np.quantile(aval, 0.1)),
            "median": float(np.median(aval)),
            "q90": float(np.quantile(aval, 0.9)),
        },
        "chi2_quantiles": {
            "q10": float(np.quantile(chi, 0.1)),
            "median": float(np.median(chi)),
            "q90": float(np.quantile(chi, 0.9)),
        },
    }

    with styled():
        fig, (ax1, ax2) = new_figure(1, 2, figsize=(11.6, 4.5))

        style_axes(ax1, "y")
        labels = ["seed = 0", "seed = 1", "offset basis", "random non-zero\n(30 seeds)"]
        rates = [
            prefix_rates["seed = 0"],
            prefix_rates["seed = 1"],
            prefix_rates["offset basis"],
            0.0,
        ]
        # For random non-zero seeds we can test a few explicitly for speed.
        random_rates = [
            leading_collision_rate(fnv1a, r["seed"], FNV_PRIME, samples=400)
            for r in seeds[:10]
        ]
        rates[-1] = float(np.mean(random_rates))
        colors = [RED, GREEN, YELLOW, BLUE]
        x = np.arange(len(labels))
        ax1.bar(x, rates, color=colors, width=0.62, alpha=0.9)
        ax1.set_xticks(x)
        ax1.set_xticklabels(labels, fontsize=8.6)
        ax1.set_ylim(0, 1.12)
        ax1.set_ylabel(r"Pr[$H(\mathtt{0x00}+m)=H(m)$] on 8-byte $m$")
        ax1.set_title(r"Seed $0$: leading zeros vanish, $0$ fixed")
        for xi, val in zip(x, rates):
            ax1.text(xi, val + 0.025, f"{val:.3f}", ha="center", color=FG, fontsize=8.8)
        ax1.text(
            0.45, 0.56,
            r"$H_0(\emptyset)=0,\quad H_0(0^{16})=0$",
            transform=ax1.transAxes,
            ha="left",
            color=FG,
            fontsize=9.5,
        )

        style_axes(ax2, "both")
        odd = [r for r in seed_rows if r["kind"] == "odd"]
        even = [r for r in seed_rows if r["kind"] == "even"]
        small = [r for r in seed_rows if r["kind"] == "small/structured"]
        ax2.scatter(
            [r["avalanche_len4"] for r in odd],
            [r["bucket_chi2_ratio"] for r in odd],
            s=30, color=BLUE, alpha=0.75, edgecolor=FG, lw=0.3, label="random odd seed",
        )
        ax2.scatter(
            [r["avalanche_len4"] for r in even],
            [r["bucket_chi2_ratio"] for r in even],
            s=30, color=PURPLE, alpha=0.75, edgecolor=FG, lw=0.3, label="random even seed",
        )
        ax2.scatter(
            [r["avalanche_len4"] for r in small],
            [r["bucket_chi2_ratio"] for r in small],
            s=30, marker="s", color=GREEN, alpha=0.8, edgecolor=FG, lw=0.3, label="small / structured non-zero",
        )
        ax2.scatter(
            [fnv_metrics["avalanche_len4"]],
            [fnv_metrics["bucket_chi2_ratio"]],
            s=95, marker="*", color=YELLOW, edgecolor=FG, lw=0.5, zorder=6, label="FNV offset basis",
        )
        ax2.scatter(
            [zero_metrics["avalanche_len4"]],
            [zero_metrics["bucket_chi2_ratio"]],
            s=70, marker="X", color=RED, edgecolor=FG, lw=0.5, zorder=6, label="seed = 0",
        )
        ax2.set_xlabel(r"mean avalanche at 4-byte messages, $\bar{A}$")
        ax2.set_ylabel(r"$\chi^2/\mathrm{df}$ (4096 random keys, m=1024)")
        ax2.set_title("Offset basis is ordinary among non-zero seeds")
        ax2.legend(
            loc="upper center",
            bbox_to_anchor=(0.5, -0.17),
            ncol=3,
            fontsize=7.8,
            columnspacing=1.0,
            handletextpad=0.4,
        )
        fig.suptitle(
            r"B4. Any non-zero seed works: the constraint is structural, the FNV value is a published convention",
            fontsize=12.5,
            y=1.02,
        )
        save_svg(fig, "B4_offset_basis")

    save_json("b4_offset_basis", out)
    return out


if __name__ == "__main__":
    run()
