"""C2: bucket reduction - low bits, high bits, prime modulus and a finalizer."""

from __future__ import annotations

import math
import random

import numpy as np
from matplotlib.colors import LogNorm

from viz.core import (
    bucket_counts,
    chi_square,
    fnv1a,
    fnv1a_finalized,
    splitmix64_finalizer,
)
from viz.io import save_json
from viz.style import (
    BLUE,
    COLORMAP,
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

N_KEYS = 10000
M_POW2 = 1024
M_PRIME = 1009
PRIME_BUCKETS = 1009


def key_families() -> dict[str, list[bytes]]:
    rng = random.Random(20261216)
    sequential = [f"key{i}".encode() for i in range(N_KEYS)]
    random_keys = [rng.randbytes(8) for _ in range(N_KEYS)]
    long_random = [rng.randbytes(64) for _ in range(N_KEYS)]
    return {
        "sequential": sequential,
        "random 8-byte": random_keys,
        "random 64-byte": long_random,
    }


def strategy_counts(hashes: list[int], final_hashes=None) -> dict:
    out = {}
    ranks = [h % M_POW2 for h in hashes]
    out["low10"] = bucket_counts(ranks, M_POW2)
    out["high10"] = bucket_counts([h >> 54 for h in hashes], M_POW2)
    out["prime 1009"] = bucket_counts([h % M_PRIME for h in hashes], M_PRIME)
    if final_hashes is not None:
        out["finalizer + low10"] = bucket_counts(
            [h % M_POW2 for h in final_hashes], M_POW2
        )
    return out


def collisions_small(hashes: list[int], n: int) -> bool:
    seen = set()
    mask = M_POW2 - 1
    for i in range(n):
        b = hashes[i] & mask
        if b in seen:
            return True
        seen.add(b)
    return False


def birthday_experiment(strategy: str, trials: int = 400, max_n: int = 64) -> dict:
    rng = random.Random(99)
    ns = list(range(0, max_n + 1, 4))
    exact = []
    for n in ns:
        p_none = 1.0
        for i in range(n):
            p_none *= 1.0 - i / M_POW2
        exact.append(1.0 - p_none)

    first = []
    for trial in range(trials):
        if strategy == "random":
            keys = [rng.randbytes(8) for _ in range(max_n)]
            hs = [fnv1a(k) for k in keys]
        else:
            keys = [f"row{trial}:{i}".encode() for i in range(max_n)]
            hs = [fnv1a(k) for k in keys]
            if strategy == "finalized":
                hs = [splitmix64_finalizer(h) for h in hs]
        fc = max_n + 1
        seen = set()
        mask = M_POW2 - 1
        for i, h in enumerate(hs):
            b = h & mask
            if b in seen:
                fc = i + 1
                break
            seen.add(b)
        first.append(fc)
    empirical = [sum(1 for f in first if f <= n) / trials for n in ns]
    return {"n": ns, "exact": exact, "empirical": empirical}


def run() -> dict:
    families = key_families()
    results = {}
    for fam, keys in families.items():
        hashes = [fnv1a(k) for k in keys]
        final_hashes = [splitmix64_finalizer(h) for h in hashes]
        counts = strategy_counts(hashes, final_hashes)
        row = {}
        for strategy, buckets in counts.items():
            chi2, ratio = chi_square(buckets)
            n = len(keys)
            m = len(buckets)
            lam = n / m
            row[strategy] = {
                "m": m,
                "chi2": chi2,
                "chi2_per_df": ratio,
                "max_load": int(buckets.max()),
                "empty_buckets": int((buckets == 0).sum()),
                "expected_load": lam,
                "max_over_expected": float(buckets.max() / lam),
                "counts": buckets.tolist(),
            }
        results[fam] = row

    birthday = {
        "sequential_low10": birthday_experiment("sequential"),
        "sequential_finalized": birthday_experiment("finalized"),
        "random_keys_low10": birthday_experiment("random"),
    }

    out = {"m_pow2": M_POW2, "m_prime": M_PRIME, "n_keys": N_KEYS, "families": results, "birthday": birthday}

    with styled():
        # ---- Figure 1: chi2/df heatmap + max load ratio -------------------
        family_names = list(families.keys())
        strategies = ["low10", "high10", "prime 1009", "finalizer + low10"]
        matrix = np.array(
            [[results[f][s]["chi2_per_df"] for s in strategies] for f in family_names]
        )
        max_ratio = np.array(
            [[results[f][s]["max_over_expected"] for s in strategies] for f in family_names]
        )

        fig, (ax1, ax2) = new_figure(1, 2, figsize=(12.8, 4.6))
        fig.subplots_adjust(wspace=0.95)
        style_axes(ax1)
        im = ax1.imshow(
            matrix,
            cmap=COLORMAP,
            norm=LogNorm(vmin=0.2, vmax=100),
            aspect="auto",
            origin="upper",
        )
        ax1.set_xticks(range(len(strategies)))
        ax1.set_xticklabels(["low 10", "high 10", "prime 1009", "finalizer\n+ low 10"], fontsize=9)
        ax1.set_yticks(range(len(family_names)))
        ax1.set_yticklabels(family_names, fontsize=9.5)
        ax1.set_facecolor("white")
        for i in range(matrix.shape[0]):
            for j in range(matrix.shape[1]):
                val = matrix[i, j]
                ax1.text(
                    j, i,
                    f"{val:.2f}" if val < 10 else f"{val:.1f}",
                    ha="center", va="center",
                    color=FG if val < 6 else "#ffffff",
                    fontsize=9.2,
                )
        cbar = fig.colorbar(im, ax=ax1, fraction=0.046, pad=0.03)
        cbar.set_label(r"$\chi^2/\mathrm{df}$ (uniform random $\approx 1$)", color=FG)
        cbar.ax.tick_params(colors=MUTED)
        cbar.outline.set_edgecolor("#cccccc")
        ax1.set_title(r"Bucket uniformity: $\chi^2/\mathrm{df}$ ($10{,}000$ keys)")

        style_axes(ax2, "y")
        x = np.arange(len(family_names))
        width = 0.2
        colors = [BLUE, RED, GREEN, GOLD]
        for j, (strategy, color) in enumerate(zip(strategies, colors)):
            vals = max_ratio[:, j]
            ax2.bar(x + (j - 1.5) * width, vals, width=width, color=color, alpha=0.9, label=strategy)
        ax2.axhline(1.0, color=RED, ls="--", lw=1.0)
        ax2.set_xticks(x)
        ax2.set_xticklabels(family_names, fontsize=9)
        ax2.set_yscale("log")
        ax2.set_ylabel("max bucket load / expected load $\\lambda$")
        ax2.set_title("Collapse shows up as extreme maximum bucket load")
        ax2.legend(fontsize=7.6, loc="upper right", ncol=2)
        fig.suptitle(
            "C2. Same FNV-1a output, very different bucket statistics depending on the reduction",
            fontsize=12.8,
            y=1.02,
        )
        save_svg(fig, "C2_bucket_strategies")

        # ---- Figure 2: birthday collision curves --------------------------
        fig, ax = new_figure(1, 1, figsize=(8.8, 4.9))
        style_axes(ax, "both")
        b = birthday
        ax.plot(b["sequential_low10"]["n"], b["sequential_low10"]["exact"], color=RED, ls="--", lw=1.3, label="birthday model (uniform random)")
        ax.plot(b["sequential_low10"]["n"], b["sequential_low10"]["empirical"], color=GOLD, marker="o", label="sequential keys, low 10 bits")
        ax.plot(b["sequential_finalized"]["n"], b["sequential_finalized"]["empirical"], color=BLUE, marker="s", ms=3.5, label="sequential keys, finalizer + low 10")
        ax.plot(b["random_keys_low10"]["n"], b["random_keys_low10"]["empirical"], color=GREEN, marker="^", ms=3.5, label="random 8-byte keys, low 10 bits")
        ax.set_xlabel("number of keys $n$ in $m=1024$ buckets")
        ax.set_ylabel(r"$\mathrm{Pr}[\text{at least one collision}]$")
        ax.set_title("C2. Collision probability vs the birthday model")
        ax.set_ylim(0, 1.02)
        ax.legend(loc="upper left", fontsize=8.6)
        ax.annotate(
            f"n=64: {b['sequential_low10']['empirical'][-1]:.2f} vs {b['sequential_low10']['exact'][-1]:.2f}",
            xy=(64, b["sequential_low10"]["empirical"][-1]),
            xytext=(34, 0.25),
            color=GOLD,
            fontsize=9,
            arrowprops=dict(arrowstyle="->", color=GOLD, lw=1.0),
        )
        save_svg(fig, "C2_birthday_collision")

    save_json("c2_buckets", out)
    return out


BLACK_TEXT = "#1a1a1a"
if __name__ == "__main__":
    run()
