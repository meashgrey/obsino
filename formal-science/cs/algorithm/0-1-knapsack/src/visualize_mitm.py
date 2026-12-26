"""Visualize Algorithm 3: meet-in-the-middle exact 0/1 knapsack.

Run from the leaf root with uv:

    uv run --directory src python visualize_mitm.py
"""

from __future__ import annotations

from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"

ITEMS = [(2, 3), (3, 4), (4, 5), (5, 8)]
CAPACITY = 8


def subset_pairs(items: list[tuple[int, int]], capacity: int) -> list[tuple[int, int, tuple[int, ...]]]:
    results: list[tuple[int, int, tuple[int, ...]]] = []
    n = len(items)
    for mask in range(1 << n):
        weight = sum(items[i][0] for i in range(n) if mask & (1 << i))
        value = sum(items[i][1] for i in range(n) if mask & (1 << i))
        if weight <= capacity:
            chosen = tuple(i for i in range(n) if mask & (1 << i))
            results.append((weight, value, chosen))
    return results


def pareto_frontier(pairs: list[tuple[int, int]]) -> list[tuple[int, int]]:
    rows = sorted(pairs, key=lambda p: (p[0], -p[1]))
    frontier = []
    best = -1
    for weight, value in rows:
        if value > best:
            frontier.append((weight, value))
            best = value
    return frontier


def main() -> None:
    left_items = ITEMS[:2]
    right_items = ITEMS[2:]
    left_global = [(i + 1, w, v) for i, (w, v) in enumerate(left_items)]
    right_global = [(i + 3, w, v) for i, (w, v) in enumerate(right_items)]

    left_pairs = subset_pairs(left_items, CAPACITY)
    right_pairs = subset_pairs(right_items, CAPACITY)
    right_all = [
        (
            sum(right_items[i][0] for i in range(len(right_items)) if mask & (1 << i)),
            sum(right_items[i][1] for i in range(len(right_items)) if mask & (1 << i)),
        )
        for mask in range(1 << len(right_items))
    ]
    frontier = pareto_frontier([(w, v) for w, v, _ in right_pairs])
    frontier_weights = [w for w, _ in frontier]
    frontier_values = [v for _, v in frontier]

    results = []
    for wl, vl, chosen_l in left_pairs:
        rem = CAPACITY - wl
        indices = [j for j, w in enumerate(frontier_weights) if w <= rem]
        if indices:
            j = max(indices, key=lambda k: frontier_weights[k])
            fw, fv = frontier[j]
        else:
            j, fw, fv = -1, 0, 0
        results.append(
            {
                "left": chosen_l,
                "wl": wl,
                "vl": vl,
                "rem": rem,
                "right": frontier[j] if j >= 0 else None,
                "total": vl + fv,
            }
        )
    best = max(results, key=lambda r: r["total"])
    assert best["total"] == 12, best

    plt.rcParams.update(
        {
            "figure.facecolor": "white",
            "axes.facecolor": "white",
            "text.color": "#1a1a1a",
            "axes.labelcolor": "#1a1a1a",
            "xtick.color": "#333333",
            "ytick.color": "#333333",
            "font.family": "serif",
            "font.serif": ["Libertinus Serif", "DejaVu Serif"],
            "font.size": 9,
            "svg.fonttype": "path",
            "svg.hashsalt": "obsino-knapsack-mitm",
        }
    )
    blue = "#1f6fb2"
    gold = "#b8860b"
    green = "#2e8b57"
    red = "#c0392b"
    muted = "#666666"
    panel = "#eef4fb"

    fig = plt.figure(figsize=(12.6, 4.4), constrained_layout=True)
    gs = fig.add_gridspec(1, 3, width_ratios=[1.25, 1.0, 1.0])
    fig.suptitle(
        "Algorithm 3: meet-in-the-middle for 0/1 knapsack (W = 8)",
        fontsize=13,
        fontweight="bold",
    )

    # Panel 1: split and enumerate.
    ax1 = fig.add_subplot(gs[0, 0])
    ax1.axis("off")
    ax1.set_title("1. Split and enumerate subset pairs", fontsize=10.5)
    ax1.set_xlim(0, 10)
    ax1.set_ylim(0, 8)
    y = 6.6
    for idx, (w, v) in enumerate(ITEMS, start=1):
        x = 0.5 + (idx - 1) * 2.35
        color = blue if idx <= 2 else green
        ax1.add_patch(
            plt.matplotlib.patches.FancyBboxPatch(
                (x, y), 1.9, 0.65,
                boxstyle="round,pad=0.02,rounding_size=0.1",
                facecolor="white", edgecolor=color, linewidth=1.5,
            )
        )
        ax1.text(x + 0.95, y + 0.32, f"item {idx}: ({w}, {v})", ha="center", va="center", fontsize=8.5)
    ax1.text(2.4, y + 0.95, "L = {1, 2}", ha="center", color=blue, fontsize=9.5, fontweight="bold")
    ax1.text(7.1, y + 0.95, "R = {3, 4}", ha="center", color=green, fontsize=9.5, fontweight="bold")

    l_lines = ["L subset pairs (w, v):"]
    for w, v, chosen in left_pairs:
        label = "{" + ",".join(str(i + 1) for i in chosen) + "}" if chosen else "∅"
        l_lines.append(f"  {label:<8} ({w}, {v})")
    r_lines = ["R subset pairs (w, v):"]
    for w, v, chosen in right_pairs:
        label = "{" + ",".join(str(i + 3) for i in chosen) + "}" if chosen else "∅"
        r_lines.append(f"  {label:<8} ({w}, {v})")
    r_lines.append("  {3,4}   (9,13) discarded w>8")
    ax1.text(
        0.4, 4.6, "\n".join(l_lines), va="top", ha="left", fontsize=8.3,
        family="monospace", bbox=dict(boxstyle="round,pad=0.4", facecolor=panel, edgecolor="none"),
    )
    ax1.text(
        4.9, 4.6, "\n".join(r_lines), va="top", ha="left", fontsize=8.3,
        family="monospace", bbox=dict(boxstyle="round,pad=0.4", facecolor=panel, edgecolor="none"),
    )

    # Panel 2: right half sorted and filtered to Pareto frontier.
    ax2 = fig.add_subplot(gs[0, 1])
    ax2.set_title("2. Sort P_R and keep Pareto frontier F", fontsize=10.5)
    all_weights = [w for w, _ in right_all]
    all_values = [v for _, v in right_all]
    kept_weights = [w for w, _, _ in sorted(right_pairs)]
    kept_values = [v for _, v, _ in sorted(right_pairs)]
    discarded = [p for p in right_all if p not in kept_weights[:0] and p not in kept_weights]  # noqa: F841
    discarded_points = [(w, v) for w, v in right_all if w > CAPACITY]
    ax2.axvspan(CAPACITY, 10.2, color="#f3f3f3", zorder=0)
    ax2.axvline(CAPACITY, color=red, ls="--", lw=1.2, label="capacity W = 8")
    ax2.plot(
        kept_weights, kept_values, color=gold, marker="o", ms=6, lw=2.0,
        label="Pareto frontier F", zorder=4,
    )
    if discarded_points:
        ax2.scatter(
            [p[0] for p in discarded_points], [p[1] for p in discarded_points],
            color=muted, marker="x", s=55, label="w > W discarded", zorder=4,
        )
    for w in kept_weights:
        v = kept_values[kept_weights.index(w)]
        ax2.annotate(f"({w},{v})", (w, v), textcoords="offset points", xytext=(0, 8),
                     ha="center", fontsize=8, color=gold)
    ax2.set_xlim(-0.5, 10.2)
    ax2.set_ylim(-1, 15)
    ax2.set_xlabel("subset weight")
    ax2.set_ylabel("subset value")
    ax2.grid(alpha=0.2)
    ax2.legend(fontsize=7.5, loc="upper left")

    # Panel 3: left subsets with binary search into frontier.
    ax3 = fig.add_subplot(gs[0, 2])
    ax3.set_title("3. Binary-search F for each left subset", fontsize=10.5)
    labels = []
    totals = []
    colors = []
    for r in results:
        left_label = "{" + ",".join(str(i + 1) for i in r["left"]) + "}" if r["left"] else "∅"
        labels.append(left_label + f"\nrem={r['rem']}")
        totals.append(r["total"])
        colors.append(green if r is best else blue)
    x = np.arange(len(results))
    bars = ax3.bar(x, totals, color=colors, alpha=0.82, width=0.62)
    for bar, r in zip(bars, results):
        right = r["right"]
        partner = f"+ right ({right[0]},{right[1]})" if right else "+ none"
        ax3.text(
            bar.get_x() + bar.get_width() / 2,
            bar.get_height() + 0.25,
            f"{r['total']}\n{partner}",
            ha="center", va="bottom", fontsize=7.4,
        )
    ax3.set_xticks(x)
    ax3.set_xticklabels(labels, fontsize=8)
    ax3.set_ylim(0, max(totals) + 4.2)
    ax3.set_ylabel("total value v_L + F[j].v")
    ax3.set_xlabel("left subset and remaining capacity")
    ax3.grid(axis="y", alpha=0.2)
    ax3.text(
        0.5, 0.92,
        f"best = {best['total']} at L={{{','.join(str(i+1) for i in best['left'])}}} + F({best['right'][0]},{best['right'][1]})",
        transform=ax3.transAxes, ha="center", fontsize=8.4, color=green,
        bbox=dict(boxstyle="round,pad=0.25", facecolor="white", edgecolor=green),
    )

    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    path = FIG_ROOT / "algorithm-3-meet-in-the-middle.svg"
    fig.savefig(path, format="svg", facecolor="white", metadata={"Date": None, "Creator": "obsino-knapsack"})
    plt.close(fig)
    print(f"figure  {path.relative_to(ROOT)}")
    print(f"frontier={frontier} best={best}")


if __name__ == "__main__":
    main()
