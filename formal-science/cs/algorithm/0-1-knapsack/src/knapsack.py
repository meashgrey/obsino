"""0/1 knapsack dynamic programming: reference implementations and experiments.

Run from the leaf root or from src/:

    python3 src/knapsack.py

The script writes four SVG figures to report/figures/ (K1..K4) and the raw
metrics to src/knapsack_experiments.json. All experiments use seed 20261220.
"""

from __future__ import annotations

import json
import random
import time
from bisect import bisect_right
from pathlib import Path
from typing import Any

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.colors import LinearSegmentedColormap, Normalize
from matplotlib.patches import Rectangle

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_PATH = ROOT / "src" / "knapsack_experiments.json"

BG = "#ffffff"
FG = "#1a1a1a"
MUTED = "#666666"
DIM = "#8a8a8a"
GRID = "#d8d8d8"
BLUE = "#1f6fb2"
GREEN = "#2e8b57"
GOLD = "#b8860b"
PURPLE = "#7b4fa0"
RED = "#c0392b"
COLORMAP = LinearSegmentedColormap.from_list(
    "paper_heat", ["#f7fbff", "#c6dbef", "#6baed6", "#2171b5", "#08306b"]
)

Item = tuple[int, int]


def apply_style() -> None:
    plt.rcParams.update(
        {
            "figure.facecolor": BG,
            "savefig.facecolor": BG,
            "axes.facecolor": BG,
            "axes.edgecolor": DIM,
            "axes.labelcolor": FG,
            "axes.titlecolor": FG,
            "axes.linewidth": 0.9,
            "axes.grid": False,
            "grid.color": GRID,
            "grid.linewidth": 0.7,
            "xtick.color": MUTED,
            "ytick.color": MUTED,
            "xtick.labelcolor": FG,
            "ytick.labelcolor": FG,
            "text.color": FG,
            "font.family": "serif",
            "font.serif": ["Libertinus Serif", "DejaVu Serif", "STIXGeneral"],
            "font.size": 10,
            "mathtext.fontset": "cm",
            "legend.frameon": False,
            "legend.labelcolor": FG,
            "figure.dpi": 110,
            "savefig.dpi": 110,
            "svg.fonttype": "path",
            "svg.hashsalt": "obsino-knapsack",
            "axes.titlesize": 11.5,
            "axes.titleweight": "normal",
            "axes.labelsize": 10,
            "xtick.labelsize": 8.5,
            "ytick.labelsize": 8.5,
            "legend.fontsize": 8.5,
            "lines.linewidth": 1.7,
        }
    )


def new_figure(nrows: int = 1, ncols: int = 1, figsize=(9.0, 5.0), **kwargs):
    apply_style()
    return plt.subplots(nrows, ncols, figsize=figsize, **kwargs)


def style_axes(ax, grid_axis: str | None = None) -> None:
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.tick_params(length=3, width=0.8)
    if grid_axis:
        ax.grid(True, axis=grid_axis, color=GRID, linewidth=0.7, alpha=0.9)
        ax.set_axisbelow(True)


def save_svg(fig, name: str) -> Path:
    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    path = FIG_ROOT / f"{name}.svg"
    fig.savefig(
        path,
        format="svg",
        bbox_inches="tight",
        pad_inches=0.12,
        facecolor=BG,
        edgecolor="none",
        metadata={"Date": None, "Creator": "obsino-knapsack"},
    )
    plt.close(fig)
    print(f"figure  {path.relative_to(ROOT)}")
    return path


def save_json(payload: dict[str, Any]) -> Path:
    def clean(value):
        if isinstance(value, dict):
            return {str(k): clean(v) for k, v in value.items()}
        if isinstance(value, (list, tuple)):
            return [clean(v) for v in value]
        if isinstance(value, np.ndarray):
            return clean(value.tolist())
        if isinstance(value, (np.floating, float)):
            return round(float(value), 8)
        if isinstance(value, (np.integer, int)):
            return int(value)
        if isinstance(value, (np.bool_, bool)):
            return bool(value)
        return value

    RESULT_PATH.parent.mkdir(parents=True, exist_ok=True)
    RESULT_PATH.write_text(json.dumps(clean(payload), indent=1, sort_keys=True))
    print(f"results {RESULT_PATH.relative_to(ROOT)}")
    return RESULT_PATH


def dp_table(items: list[Item], capacity: int) -> np.ndarray:
    """Fill the classic (n + 1) x (W + 1) 0/1 knapsack table."""
    n = len(items)
    table = np.zeros((n + 1, capacity + 1), dtype=np.int64)
    for i, (weight, value) in enumerate(items, start=1):
        table[i] = table[i - 1]
        if weight <= capacity:
            take = table[i - 1, : capacity + 1 - weight] + value
            table[i, weight:] = np.maximum(table[i, weight:], take)
    return table


def reconstruct(table: np.ndarray, items: list[Item], capacity: int) -> list[int]:
    """Return chosen item indices from a filled DP table."""
    chosen: list[int] = []
    w = capacity
    for i in range(len(items), 0, -1):
        weight, _ = items[i - 1]
        if w >= weight and table[i, w] != table[i - 1, w]:
            chosen.append(i - 1)
            w -= weight
    chosen.reverse()
    return chosen


def dp_1d(items: list[Item], capacity: int) -> int:
    """Rolling-array DP iterating capacities downwards."""
    dp = [0] * (capacity + 1)
    for weight, value in items:
        for w in range(capacity, weight - 1, -1):
            candidate = dp[w - weight] + value
            if candidate > dp[w]:
                dp[w] = candidate
    return dp[capacity]


def brute_force(items: list[Item], capacity: int) -> tuple[int, list[int]]:
    """Exhaustive subset enumeration for small instances."""
    best_value = 0
    best_mask = 0
    n = len(items)
    for mask in range(1 << n):
        total_weight = 0
        total_value = 0
        for i, (weight, value) in enumerate(items):
            if mask & (1 << i):
                total_weight += weight
                total_value += value
        if total_weight <= capacity and total_value > best_value:
            best_value = total_value
            best_mask = mask
    chosen = [i for i in range(n) if best_mask & (1 << i)]
    return best_value, chosen


def meet_in_the_middle(items: list[Item], capacity: int) -> int:
    """Exact meet-in-the-middle algorithm for moderate n."""
    mid = len(items) // 2
    left = items[:mid]
    right = items[mid:]

    def subset_pairs(group: list[Item]) -> list[tuple[int, int]]:
        pairs = [(0, 0)]
        for weight, value in group:
            pairs += [
                (w + weight, v + value)
                for w, v in pairs
                if w + weight <= capacity
            ]
        return pairs

    right_pairs = sorted(subset_pairs(right))
    rights: list[tuple[int, int]] = []
    best_value = -1
    for weight, value in right_pairs:
        if value > best_value:
            rights.append((weight, value))
            best_value = value
    right_weights = [w for w, _ in rights]
    right_values = [v for _, v in rights]
    answer = 0
    for weight, value in subset_pairs(left):
        idx = bisect_right(right_weights, capacity - weight) - 1
        if idx >= 0:
            answer = max(answer, value + right_values[idx])
    return answer


def greedy_ratio(items: list[Item], capacity: int) -> int:
    """Greedy heuristic sorting by value density."""
    ordered = sorted(items, key=lambda item: item[1] / item[0], reverse=True)
    total_weight = 0
    total_value = 0
    for weight, value in ordered:
        if total_weight + weight <= capacity:
            total_weight += weight
            total_value += value
    return total_value


def reachable_sums(weights: list[int], capacity: int) -> int:
    """Count distinct subset sums <= capacity with a bitset."""
    bits = 1
    mask = (1 << (capacity + 1)) - 1
    for weight in weights:
        bits |= (bits << weight) & mask
    return int(bits.bit_count())


def improvement_fraction(items: list[Item], capacity: int) -> float:
    """Fraction of 2D DP cells where taking the item strictly improves the value."""
    table = dp_table(items, capacity)
    return float((table[1:] > table[:-1]).mean())


def random_instance(
    rng: random.Random,
    n: int,
    weight_max: int,
    value_max: int = 100,
) -> list[Item]:
    return [(rng.randint(1, weight_max), rng.randint(1, value_max)) for _ in range(n)]


def run() -> dict[str, Any]:
    rng = random.Random(20261220)

    # K1: worked example with traceback
    work_items: list[Item] = [(2, 3), (3, 4), (4, 5), (5, 8)]
    work_capacity = 8
    table = dp_table(work_items, work_capacity)
    chosen = reconstruct(table, work_items, work_capacity)
    optimal_value = int(table[-1, -1])
    trace: list[tuple[int, int, bool]] = []
    i, w = len(work_items), work_capacity
    trace.append((i, w, False))
    while i > 0:
        weight, _ = work_items[i - 1]
        if w >= weight and table[i, w] != table[i - 1, w]:
            w -= weight
            i -= 1
            trace.append((i, w, True))
        else:
            i -= 1
            trace.append((i, w, False))

    worked = {
        "items": work_items,
        "capacity": work_capacity,
        "table": table.tolist(),
        "chosen": chosen,
        "optimal_value": optimal_value,
        "trace": trace,
    }

    # K2: complexity scaling
    capacities = list(range(10, 51, 2))
    scaling = {
        "n": capacities,
        "dp_1d": [n * 1000 for n in capacities],
        "meet_in_middle": [n * (2 ** (n / 2)) for n in capacities],
        "brute_force": [2**n for n in capacities],
    }

    # K2/K3: validation, greedy ratio, and exact cross-checks
    validation_trials = 160
    validation_total = 0
    validation_matches = 0
    for n in range(1, 13):
        for _ in range(validation_trials):
            items = random_instance(rng, n, weight_max=30)
            capacity = rng.randint(1, 3 * n)
            expect, chosen_items = brute_force(items, capacity)
            got = int(dp_table(items, capacity)[-1, -1])
            got_1d = dp_1d(items, capacity)
            got_mim = meet_in_the_middle(items, capacity)
            if got == got_1d == got_mim == expect:
                validation_matches += 1
            validation_total += 1
            assert sum(items[j][0] for j in chosen_items) <= capacity
            assert sum(items[j][1] for j in chosen_items) == expect

    greedy_ratios: list[float] = []
    greedy_equal = 0
    greedy_trials = 1200
    for _ in range(greedy_trials):
        items = random_instance(rng, 24, weight_max=60)
        capacity = rng.randint(60, 360)
        opt = int(dp_table(items, capacity)[-1, -1])
        if opt == 0:
            continue
        ratio = greedy_ratio(items, capacity) / opt
        greedy_ratios.append(ratio)
        if ratio == 1.0:
            greedy_equal += 1

    # K4: weight distribution and state structure
    length = 80
    capacity_4 = 2000
    distributions: dict[str, list[list[int]]] = {
        "small weights [1,10]": [
            [rng.randint(1, 10) for _ in range(i)] for i in range(1, length + 1)
        ],
        "medium [1,50]": [
            [rng.randint(1, 50) for _ in range(i)] for i in range(1, length + 1)
        ],
        "wide [1,200]": [
            [rng.randint(1, 200) for _ in range(i)] for i in range(1, length + 1)
        ],
        "all weights = 17": [[17 for _ in range(i)] for i in range(1, length + 1)],
    }
    state_rows: dict[str, dict[str, list[float]]] = {}
    ns = list(range(5, length + 1, 5))
    for label, weight_prefixes in distributions.items():
        reachable = []
        improved = []
        for n in ns:
            weights = weight_prefixes[n - 1]
            reachable.append(reachable_sums(weights, capacity_4))
            items = [(w, rng.randint(1, 100)) for w in weights]
            improved.append(improvement_fraction(items, capacity_4))
        state_rows[label] = {"reachable": reachable, "improved": improved}

    runtime_rows = []
    for n, cap in [
        (40, 500),
        (40, 1000),
        (40, 2000),
        (80, 500),
        (80, 1000),
        (80, 2000),
    ]:
        items = random_instance(rng, n, weight_max=100)
        start = time.perf_counter()
        for _ in range(5):
            dp_1d(items, cap)
        runtime_rows.append(
            {
                "n": n,
                "capacity": cap,
                "states": n * cap,
                "seconds_per_run": (time.perf_counter() - start) / 5,
            }
        )

    out: dict[str, Any] = {
        "worked_example": worked,
        "scaling": scaling,
        "validation": {
            "trials": validation_total,
            "matches": validation_matches,
            "all_match": validation_matches == validation_total,
            "greedy_trials": len(greedy_ratios),
            "greedy_equal_fraction": greedy_equal / len(greedy_ratios),
            "greedy_mean_ratio": float(np.mean(greedy_ratios)),
            "greedy_median_ratio": float(np.median(greedy_ratios)),
            "greedy_min_ratio": float(np.min(greedy_ratios)),
        },
        "state_structure": {"n": ns, "distributions": state_rows},
        "runtime_probe": runtime_rows,
    }

    # Figure K1: DP table and traceback
    fig, ax = new_figure(1, 1, figsize=(10.2, 4.8))
    style_axes(ax)
    norm = Normalize(vmin=0, vmax=max(1, int(table.max())))
    image = ax.imshow(
        table,
        origin="lower",
        aspect="auto",
        cmap=COLORMAP,
        norm=norm,
        interpolation="nearest",
    )
    for i in range(table.shape[0]):
        for w_idx in range(table.shape[1]):
            val = int(table[i, w_idx])
            ax.text(
                w_idx,
                i,
                str(val),
                ha="center",
                va="center",
                color="#ffffff" if val > 0.55 * table.max() else FG,
                fontsize=8.5,
            )
    for idx, (ti, tw, _took) in enumerate(trace):
        ax.add_patch(
            Rectangle(
                (tw - 0.5, ti - 0.5),
                1,
                1,
                edgecolor=GOLD,
                facecolor="none",
                lw=2.0,
            )
        )
        if idx + 1 < len(trace):
            ni, nw, ntook = trace[idx + 1]
            ax.annotate(
                "",
                xy=(nw, ni),
                xytext=(tw, ti),
                arrowprops=dict(
                    arrowstyle="->",
                    color=GOLD if ntook else MUTED,
                    lw=2.0 if ntook else 1.0,
                    ls="-" if ntook else "--",
                ),
            )
    ax.set_xticks(range(work_capacity + 1))
    ax.set_yticks(range(len(work_items) + 1))
    ax.set_yticklabels(
        ["0: (0,0)"]
        + [f"{i + 1}: (w={w}, v={v})" for i, (w, v) in enumerate(work_items)],
        fontsize=8.5,
    )
    ax.set_xlabel("remaining capacity w")
    ax.set_ylabel("first i items")
    ax.set_title(
        f"K1. 0/1 knapsack DP table and traceback; optimal value = {optimal_value}, "
        f"chosen = {[j + 1 for j in chosen]} (gold arrows = take)"
    )
    cbar = fig.colorbar(image, ax=ax, fraction=0.035, pad=0.02)
    cbar.set_label("dp[i][w]", color=FG)
    cbar.ax.tick_params(colors=MUTED)
    cbar.outline.set_edgecolor(DIM)
    save_svg(fig, "K1_dp_table")

    # Figure K2: scaling curves
    fig, ax = new_figure(1, 1, figsize=(9.2, 4.8))
    style_axes(ax, "y")
    ax.set_yscale("log")
    ax.plot(capacities, scaling["brute_force"], color=RED, lw=1.8, label=r"brute force: $2^n$")
    ax.plot(
        capacities,
        scaling["meet_in_middle"],
        color=GOLD,
        lw=1.8,
        label=r"meet-in-the-middle: $O(n 2^{n/2})$",
    )
    ax.plot(capacities, scaling["dp_1d"], color=BLUE, lw=2.2, label=r"DP: $n W$ states ($W=1000$)")
    ax.axvline(20, color=MUTED, ls="--", lw=1.0)
    ax.text(20.5, 2.5e3, "n ~ 20: DP overtakes MITM for W = 1000", color=MUTED, fontsize=8.6)
    ax.set_xlabel("number of items n")
    ax.set_ylabel("operation / state count (log scale)")
    ax.set_title("K2. Pseudo-polynomial DP versus exponential exact methods (W = 1000)")
    ax.set_xlim(10, 50)
    ax.set_ylim(1e3, 1e16)
    ax.legend(loc="upper left", fontsize=8.8)
    save_svg(fig, "K2_complexity_scaling")

    # Figure K3: greedy ratio
    fig, ax = new_figure(1, 1, figsize=(8.8, 4.6))
    style_axes(ax, "y")
    ax.hist(greedy_ratios, bins=30, color=GREEN, alpha=0.82, edgecolor="#0d1f11", lw=0.5)
    mean_ratio = float(np.mean(greedy_ratios))
    ax.axvline(mean_ratio, color=RED, ls="--", lw=1.4)
    ax.text(
        mean_ratio - 0.006,
        ax.get_ylim()[1] * 0.92,
        f"mean = {mean_ratio:.4f}",
        color=RED,
        ha="right",
        fontsize=9,
    )
    ax.set_xlabel("greedy value / optimal value")
    ax.set_ylabel("number of random instances")
    ax.set_title(
        "K3. Density-greedy heuristic is not exact: ratio distribution over "
        f"{len(greedy_ratios)} random instances"
    )
    ax.text(
        0.02,
        0.95,
        f"validation: {validation_matches}/{validation_total} exact matches\n"
        "DP 2D = DP 1D = meet-in-the-middle = brute force",
        transform=ax.transAxes,
        va="top",
        color=MUTED,
        fontsize=8.8,
    )
    save_svg(fig, "K3_greedy_ratio")

    # Figure K4: weight distributions and DP state structure
    fig, (ax1, ax2) = new_figure(1, 2, figsize=(12.0, 4.6))
    colors = [BLUE, GREEN, GOLD, PURPLE]
    for (label, row), color in zip(state_rows.items(), colors):
        style_axes(ax1, "y")
        style_axes(ax2, "y")
        ax1.plot(ns, row["reachable"], color=color, lw=1.9, label=label)
        ax2.plot(ns, [100.0 * x for x in row["improved"]], color=color, lw=1.9, label=label)
    ax1.set_xlabel("number of items n")
    ax1.set_ylabel("distinct reachable subset sums <= W")
    ax1.set_title("Reachable subset sums (W = 2000)")
    ax1.legend(loc="lower right", fontsize=8)
    ax2.set_xlabel("number of items n")
    ax2.set_ylabel("% of dp cells strictly improved by taking item")
    ax2.set_title("Active DP cells: weight distribution matters")
    fig.suptitle(
        "K4. Same n and W, different weight distributions: state sparsity versus full table work",
        fontsize=12.5,
        y=1.02,
    )
    save_svg(fig, "K4_state_structure")

    save_json(out)
    return out


if __name__ == "__main__":
    run()
