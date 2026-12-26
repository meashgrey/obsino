"""Algorithms and experiments for the minimum squared deviation partition.

Problem: given a[1..n] and L, partition a into contiguous nonempty segments.
A segment with sum S costs (S - L)^2; minimize the sum of segment costs.

Run from the leaf root with uv:

    uv run --directory src python partition_dp.py
"""

from __future__ import annotations

import json
import random
import statistics
import time
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import FancyBboxPatch

ROOT = Path(__file__).resolve().parents[1]
FIG_ROOT = ROOT / "report" / "figures"
DATA_ROOT = ROOT / "src"

SEED = 20261227
WORKED_A = [3, 2, -1, 4, 2]
WORKED_L = 3
MAX_N = 3000
MAX_ABS_A = 100000
MAX_L = 2**20 - 1


def prefix_sums(a: list[int]) -> list[int]:
    s = [0]
    for value in a:
        s.append(s[-1] + value)
    return s


def dp_quadratic(a: list[int], L: int) -> tuple[int, list[int]]:
    """O(n^2) DP with prefix sums; returns (dp[n], parent array)."""
    n = len(a)
    s = prefix_sums(a)
    dp = [0] * (n + 1)
    parent = [-1] * (n + 1)
    for i in range(1, n + 1):
        best = None
        best_j = -1
        si = s[i]
        for j in range(i):
            diff = si - s[j] - L
            candidate = dp[j] + diff * diff
            if best is None or candidate < best:
                best = candidate
                best_j = j
        dp[i] = best
        parent[i] = best_j
    return dp[n], parent


def reconstruct(parent: list[int], n: int) -> list[tuple[int, int]]:
    cuts = []
    i = n
    while i > 0:
        j = parent[i]
        cuts.append((j + 1, i))
        i = j
    cuts.reverse()
    return cuts


def partition_cost(a: list[int], L: int, segments: list[tuple[int, int]]) -> int:
    total = 0
    for lo, hi in segments:
        total += (sum(a[lo - 1 : hi]) - L) ** 2
    return total


def brute_force(a: list[int], L: int) -> int:
    """Enumerate all 2^(n-1) cut patterns; used only for small n."""
    n = len(a)
    best = None
    for mask in range(1 << (n - 1)):
        segment_sum = 0
        total = 0
        for i in range(n - 1):
            segment_sum += a[i]
            if mask & (1 << i):
                total += (segment_sum - L) ** 2
                segment_sum = 0
        total += (segment_sum + a[-1] - L) ** 2
        if best is None or total < best:
            best = total
    return best


class LiChaoMin:
    """Li Chao tree over compressed query coordinates, supporting min queries."""

    def __init__(self, xs: list[int]) -> None:
        self.xs = sorted(set(xs))
        self.index = {x: i for i, x in enumerate(self.xs)}
        self.tree: list[tuple[int, int, int] | None] = [None] * (4 * len(self.xs))

    @staticmethod
    def eval_line(line: tuple[int, int, int], x: int) -> int:
        m, b, _ = line
        return m * x + b

    def add_line(self, m: int, b: int, tag: int) -> None:
        self._insert((m, b, tag), 1, 0, len(self.xs) - 1)

    def _insert(
        self,
        line: tuple[int, int, int],
        node: int,
        left: int,
        right: int,
    ) -> None:
        if self.tree[node] is None:
            self.tree[node] = line
            return
        mid = (left + right) // 2
        x_mid = self.xs[mid]
        current = self.tree[node]
        if self.eval_line(line, x_mid) < self.eval_line(current, x_mid):
            self.tree[node], line = line, current
            current = self.tree[node]
        if left == right:
            return
        x_left = self.xs[left]
        x_right = self.xs[right]
        if self.eval_line(line, x_left) < self.eval_line(current, x_left):
            self._insert(line, node * 2, left, mid)
        elif self.eval_line(line, x_right) < self.eval_line(current, x_right):
            self._insert(line, node * 2 + 1, mid + 1, right)

    def query(self, x: int) -> tuple[int, int]:
        idx = self.index[x]
        node, left, right = 1, 0, len(self.xs) - 1
        best_value = None
        best_tag = -1
        while True:
            line = self.tree[node]
            if line is not None:
                value = self.eval_line(line, x)
                if best_value is None or value < best_value:
                    best_value = value
                    best_tag = line[2]
            if left == right:
                break
            mid = (left + right) // 2
            if idx <= mid:
                node, right = node * 2, mid
            else:
                node, left = node * 2 + 1, mid + 1
        assert best_value is not None
        return best_value, best_tag


def dp_lichao(a: list[int], L: int) -> tuple[int, list[int]]:
    """O(n log n) DP using a Li Chao tree over arbitrary query x-values."""
    n = len(a)
    s = prefix_sums(a)
    query_xs = [s[i] - L for i in range(1, n + 1)]
    tree = LiChaoMin(query_xs)
    dp = [0] * (n + 1)
    parent = [-1] * (n + 1)
    tree.add_line(-2 * s[0], dp[0] + s[0] * s[0], 0)
    for i in range(1, n + 1):
        x = s[i] - L
        best_line_value, best_j = tree.query(x)
        dp[i] = x * x + best_line_value
        parent[i] = best_j
        tree.add_line(-2 * s[i], dp[i] + s[i] * s[i], i)
    return dp[n], parent


def candidate_matrix(a: list[int], L: int) -> list[list[int | None]]:
    s = prefix_sums(a)
    dp = [0]
    rows: list[list[int | None]] = []
    for i in range(1, len(a) + 1):
        row: list[int | None] = []
        for j in range(len(a)):
            if j < i:
                diff = s[i] - s[j] - L
                row.append(dp[j] + diff * diff)
            else:
                row.append(None)
        rows.append(row)
        dp.append(min(v for v in row if v is not None))
    return rows


def overflow_bounds() -> dict[str, int]:
    max_abs_prefix = MAX_N * MAX_ABS_A
    max_abs_segment_sum = max_abs_prefix
    max_abs_x = max_abs_segment_sum + MAX_L
    max_single_term = max_abs_x * max_abs_x
    max_total_cost = (
        max_abs_segment_sum * max_abs_segment_sum
        + 2 * MAX_L * max_abs_segment_sum
        + MAX_N * MAX_L * MAX_L
    )
    max_line_intercept = max_total_cost + max_abs_segment_sum * max_abs_segment_sum
    max_line_eval_abs = 2 * max_abs_segment_sum * max_abs_x + max_line_intercept
    return {
        "n": MAX_N,
        "max_abs_a": MAX_ABS_A,
        "L_max": MAX_L,
        "max_abs_prefix_sum": max_abs_prefix,
        "max_abs_segment_sum": max_abs_segment_sum,
        "max_abs_x": max_abs_x,
        "max_single_squared_term": max_single_term,
        "max_upper_bound_total_cost": max_total_cost,
        "max_abs_line_expression_bound": max_line_eval_abs,
        "signed_64bit_max": 2**63 - 1,
    }


def run_experiments() -> dict:
    worked_value, worked_parent = dp_quadratic(WORKED_A, WORKED_L)
    worked_lichao, lichao_parent = dp_lichao(WORKED_A, WORKED_L)
    assert worked_value == worked_lichao == 2
    assert reconstruct(worked_parent, len(WORKED_A)) == [
        (1, 1),
        (2, 2),
        (3, 4),
        (5, 5),
    ]
    assert reconstruct(lichao_parent, len(WORKED_A)) == reconstruct(
        worked_parent, len(WORKED_A)
    )

    rng = random.Random(SEED)
    validation_total = 0
    validation_mismatches = 0
    reconstruction_mismatches = 0
    different_optimal_partitions = 0
    for n in range(1, 11):
        for _ in range(100):
            a = [rng.randint(-10, 10) for _ in range(n)]
            L = rng.randint(1, 15)
            exact = brute_force(a, L)
            quad, parent = dp_quadratic(a, L)
            lichao, lichao_parent = dp_lichao(a, L)
            validation_total += 1
            if quad != exact or lichao != exact:
                validation_mismatches += 1
            segments = reconstruct(parent, n)
            lichao_segments = reconstruct(lichao_parent, n)
            if (
                partition_cost(a, L, segments) != quad
                or partition_cost(a, L, lichao_segments) != lichao
            ):
                reconstruction_mismatches += 1
            if lichao_segments != segments:
                # Both partitions are optimal; only the tie-breaking differs.
                different_optimal_partitions += 1

    scaling: list[dict[str, float | int]] = []
    for n in [100, 250, 500, 1000, 2000, 3000]:
        a = [rng.randint(-MAX_ABS_A, MAX_ABS_A) for _ in range(n)]
        # Keep values within the original constraint and make L typical.
        L = MAX_L // 7
        repeats = 3 if n <= 1000 else 2
        quad_times = []
        lichao_times = []
        quad_value = None
        lichao_value = None
        for _ in range(repeats):
            start = time.perf_counter()
            quad_value, _ = dp_quadratic(a, L)
            quad_times.append(time.perf_counter() - start)
            start = time.perf_counter()
            lichao_value, _ = dp_lichao(a, L)
            lichao_times.append(time.perf_counter() - start)
        assert quad_value == lichao_value
        scaling.append(
            {
                "n": n,
                "quadratic_median_ms": statistics.median(quad_times) * 1000,
                "lichao_median_ms": statistics.median(lichao_times) * 1000,
                "answer": quad_value,
                "naive_transitions": n * (n + 1) // 2,
                "lichao_scale": n * (n.bit_length()),
            }
        )

    return {
        "seed": SEED,
        "worked_example": {
            "a": WORKED_A,
            "L": WORKED_L,
            "prefix_sums": prefix_sums(WORKED_A),
            "answer": worked_value,
            "segments": reconstruct(worked_parent, len(WORKED_A)),
            "segment_costs": [
                (sum(WORKED_A[lo - 1 : hi]) - WORKED_L) ** 2
                for lo, hi in reconstruct(worked_parent, len(WORKED_A))
            ],
            "candidates": candidate_matrix(WORKED_A, WORKED_L),
            "line_slopes_intercepts": [
                [-2 * s, dp + s * s]
                for s, dp in zip(
                    prefix_sums(WORKED_A),
                    [0]
                    + [
                        min(v for v in row if v is not None)
                        for row in candidate_matrix(WORKED_A, WORKED_L)
                    ],
                )
            ],
        },
        "validation": {
            "instances": validation_total,
            "value_mismatches": validation_mismatches,
            "reconstruction_mismatches": reconstruction_mismatches,
            "different_optimal_partitions_due_to_ties": different_optimal_partitions,
            "n_range": [1, 10],
            "a_range": [-10, 10],
            "L_range": [1, 15],
        },
        "scaling": scaling,
        "overflow": overflow_bounds(),
    }


def configure_matplotlib() -> None:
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
            "svg.hashsalt": "obsino-min-squared-deviation-partition",
        }
    )


BLUE = "#1f6fb2"
GOLD = "#b8860b"
GREEN = "#2e8b57"
RED = "#c0392b"
MUTED = "#666666"
PANEL = "#eef4fb"
CHOSEN = "#fff4d6"


def save_fig(fig: plt.Figure, name: str) -> None:
    FIG_ROOT.mkdir(parents=True, exist_ok=True)
    path = FIG_ROOT / name
    fig.savefig(
        path,
        format="svg",
        facecolor="white",
        metadata={"Date": None, "Creator": "obsino-min-squared-deviation-partition"},
    )
    plt.close(fig)
    print(f"figure  {path.relative_to(ROOT)}")


def plot_worked_partition(experiments: dict) -> None:
    worked = experiments["worked_example"]
    a = worked["a"]
    segments = worked["segments"]
    costs = worked["segment_costs"]
    prefixes = worked["prefix_sums"]

    fig, ax = plt.subplots(figsize=(9.8, 4.3), constrained_layout=True)
    ax.axis("off")
    ax.set_xlim(-0.3, 10.4)
    ax.set_ylim(0, 6.4)
    ax.set_title(
        "Worked example: optimal partition of a = [3, 2, -1, 4, 2], L = 3",
        fontsize=12.5,
        fontweight="bold",
    )

    box_w = 1.15
    gap = 0.35
    x0 = 0.7
    positions = [x0 + (i - 1) * (box_w + gap) for i in range(1, len(a) + 1)]

    # Optimal segment brackets behind the element boxes.
    group_colors = [BLUE, GREEN, GOLD, RED, "#6a4c93"]
    for seg_idx, ((lo, hi), cost) in enumerate(zip(segments, costs)):
        left = positions[lo - 1] - 0.12
        right = positions[hi - 1] + box_w + 0.12
        color = group_colors[seg_idx % len(group_colors)]
        ax.add_patch(
            FancyBboxPatch(
                (left, 3.75),
                right - left,
                1.15,
                boxstyle="round,pad=0.03,rounding_size=0.12",
                facecolor=color,
                alpha=0.13,
                edgecolor=color,
                linewidth=1.6,
            )
        )
        mid = (left + right) / 2
        seg_sum = sum(a[lo - 1 : hi])
        ax.text(
            mid,
            3.22,
            f"sum = {seg_sum}\ncost = {cost}",
            ha="center",
            va="top",
            fontsize=8.3,
            color=color,
        )
        ax.text(
            mid,
            5.18,
            f"segment [{lo}..{hi}]",
            ha="center",
            va="bottom",
            fontsize=8.1,
            color=color,
            fontweight="bold",
        )

    for i, (x, value) in enumerate(zip(positions, a), start=1):
        ax.add_patch(
            FancyBboxPatch(
                (x, 3.95),
                box_w,
                0.75,
                boxstyle="round,pad=0.01,rounding_size=0.08",
                facecolor="white",
                edgecolor="#333333",
                linewidth=1.2,
            )
        )
        ax.text(
            x + box_w / 2,
            4.33,
            f"a{i} = {value}",
            ha="center",
            va="center",
            fontsize=9.2,
        )

    ax.text(
        0.2,
        2.35,
        "Prefix sums S[0..5]:",
        ha="left",
        va="center",
        fontsize=9.2,
        fontweight="bold",
    )
    for i, s in enumerate(prefixes):
        x = x0 + i * 1.38
        ax.add_patch(
            FancyBboxPatch(
                (x, 1.25),
                1.05,
                0.65,
                boxstyle="round,pad=0.01,rounding_size=0.08",
                facecolor=PANEL,
                edgecolor="#9fb6cc",
                linewidth=0.9,
            )
        )
        ax.text(x + 0.525, 1.58, f"S[{i}] = {s}", ha="center", va="center", fontsize=8.6)

    total_cost = worked["answer"]
    ax.text(
        5.15,
        0.35,
        f"Optimal partition: [1] | [2] | [3..4] | [5]    total cost = {total_cost}",
        ha="center",
        va="center",
        fontsize=9.8,
        color=GOLD,
        fontweight="bold",
        bbox=dict(boxstyle="round,pad=0.38", facecolor="white", edgecolor=GOLD),
    )

    save_fig(fig, "P1_worked_partition.svg")


def plot_candidate_table(experiments: dict) -> None:
    worked = experiments["worked_example"]
    rows = worked["candidates"]
    n = len(rows)
    dp_values = [0] + [
        min(v for v in row if v is not None) for row in rows
    ]

    fig, ax = plt.subplots(figsize=(8.8, 5.0), constrained_layout=True)
    ax.axis("off")
    ax.set_xlim(-0.2, n + 2.6)
    ax.set_ylim(n + 1.4, -1.2)
    ax.set_title(
        "DP transition candidates: dp[j] + (S[i] - S[j] - L)^2",
        fontsize=12,
        fontweight="bold",
    )

    col_x = [0.75 + j for j in range(n)]
    for j, x in enumerate(col_x):
        ax.text(x, 0.05, f"j = {j}", ha="center", va="center", fontsize=9.3, fontweight="bold")
    ax.text(n + 1.55, 0.05, "dp[i]", ha="center", va="center", fontsize=9.3, fontweight="bold")
    ax.text(-0.55, -0.7, "i", ha="center", va="center", fontsize=9.3, fontweight="bold")

    for row_idx, row in enumerate(rows, start=1):
        y = row_idx
        ax.text(-0.55, y, str(row_idx), ha="center", va="center", fontsize=9.3, fontweight="bold")
        min_value = min(v for v in row if v is not None)
        chosen_j = next(j for j, v in enumerate(row) if v == min_value)
        for j, value in enumerate(row):
            x = col_x[j]
            if value is None:
                fill = "#f6f6f6"
                edge = "#dddddd"
                label = ""
            else:
                is_chosen = j == chosen_j
                fill = CHOSEN if is_chosen else PANEL
                edge = GOLD if is_chosen else "#b8c6d6"
                label = str(value)
            ax.add_patch(
                FancyBboxPatch(
                    (x - 0.45, y - 0.37),
                    0.9,
                    0.74,
                    boxstyle="round,pad=0.01,rounding_size=0.06",
                    facecolor=fill,
                    edgecolor=edge,
                    linewidth=1.6 if j == chosen_j else 0.8,
                )
            )
            if label:
                ax.text(
                    x,
                    y,
                    label,
                    ha="center",
                    va="center",
                    fontsize=9.0,
                    color="#1a1a1a",
                    fontweight="bold" if j == chosen_j else "normal",
                )
        ax.text(
            n + 1.55,
            y,
            f"{dp_values[row_idx]}  (j* = {chosen_j})",
            ha="center",
            va="center",
            fontsize=8.8,
            color=GOLD,
            fontweight="bold",
        )

    fig.text(
        0.5,
        0.02,
        "Gold cells mark the minimum candidate for each prefix i; blank cells have j >= i.",
        ha="center",
        va="bottom",
        fontsize=8.5,
        color=MUTED,
    )
    save_fig(fig, "P2_candidate_table.svg")


def plot_scaling(experiments: dict) -> None:
    rows = experiments["scaling"]
    ns = np.array([r["n"] for r in rows], dtype=float)
    quad_ms = np.array([r["quadratic_median_ms"] for r in rows], dtype=float)
    li_ms = np.array([r["lichao_median_ms"] for r in rows], dtype=float)
    quad_ops = np.array([r["naive_transitions"] for r in rows], dtype=float)
    li_ops = np.array([r["lichao_scale"] for r in rows], dtype=float)

    fig, axes = plt.subplots(1, 2, figsize=(11.2, 4.1), constrained_layout=True)
    fig.suptitle(
        "Scaling of O(n^2) prefix-sum DP versus O(n log n) Li Chao DP",
        fontsize=12.5,
        fontweight="bold",
    )

    ax = axes[0]
    ax.plot(ns, quad_ops, "o-", color=BLUE, lw=2.0, ms=6, label=r"$n(n+1)/2$ transitions")
    ax.plot(ns, li_ops, "s-", color=GREEN, lw=2.0, ms=6, label=r"$n\lceil\log_2 n\rceil$ scale")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel("n")
    ax.set_ylabel("operation scale")
    ax.set_title("Theoretical work scale", fontsize=10.5)
    ax.grid(alpha=0.22)
    ax.legend(fontsize=7.8)

    ax = axes[1]
    ax.plot(ns, quad_ms, "o-", color=BLUE, lw=2.0, ms=6, label="O(n^2) DP")
    ax.plot(ns, li_ms, "s-", color=GREEN, lw=2.0, ms=6, label="Li Chao DP")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.set_xlabel("n")
    ax.set_ylabel("median wall-clock time (ms)")
    ax.set_title("Measured single-process Python time", fontsize=10.5)
    ax.grid(alpha=0.22)
    ax.legend(fontsize=7.8)

    save_fig(fig, "P4_scaling.svg")


def plot_line_geometry(experiments: dict) -> None:
    worked = experiments["worked_example"]
    s = worked["prefix_sums"]
    L = worked["L"]
    lines = worked["line_slopes_intercepts"]
    candidate_rows = worked["candidates"]
    dp_values = [0] + [min(v for v in row if v is not None) for row in candidate_rows]

    fig, ax = plt.subplots(figsize=(9.2, 4.8), constrained_layout=True)
    xs = np.linspace(-0.5, 7.8, 500)
    colors = [BLUE, GREEN, GOLD, RED, "#6a4c93", "#2c7a7b"]
    for j, (m, b) in enumerate(lines):
        ax.plot(xs, m * xs + b, lw=1.8, color=colors[j % len(colors)], label=f"line {j}")
    for i in range(1, len(s)):
        x = s[i] - L
        y = dp_values[i] - x * x
        ax.scatter([x], [y], marker="*", s=170, color="#1a1a1a", zorder=6)
        ax.annotate(
            f"i={i}",
            (x, y),
            textcoords="offset points",
            xytext=(7, -11),
            fontsize=8.2,
            color="#1a1a1a",
        )
    ax.set_xlim(-0.5, 7.8)
    ax.set_ylim(-55, 35)
    ax.axhline(0, color="#999999", lw=0.8)
    ax.set_xlabel("query coordinate x = S[i] - L")
    ax.set_ylabel("line value  -2 S[j] x + dp[j] + S[j]^2")
    ax.set_title(
        "Line formulation: non-monotone prefix sums produce arbitrary slope order",
        fontsize=11.5,
        fontweight="bold",
    )
    ax.grid(alpha=0.22)
    ax.legend(fontsize=7.3, ncol=2, loc="upper right")
    fig.text(
        0.5,
        0.02,
        "Stars mark the minimum line value at each query; dp[i] = x^2 + min_j line_j(x).",
        ha="center",
        va="bottom",
        fontsize=8.4,
        color=MUTED,
    )
    save_fig(fig, "P3_lichao_geometry.svg")


def main() -> None:
    experiments = run_experiments()
    DATA_ROOT.mkdir(parents=True, exist_ok=True)
    json_path = DATA_ROOT / "partition_dp_experiments.json"
    json_path.write_text(json.dumps(experiments, indent=2, ensure_ascii=False) + "\n")
    print(f"data    {json_path.relative_to(ROOT)}")
    print(f"worked  answer={experiments['worked_example']['answer']}")
    print(f"valid   {experiments['validation']}")
    print(f"bounds  {experiments['overflow']}")
    for row in experiments["scaling"]:
        print(
            f"scale   n={row['n']:4d}  quad={row['quadratic_median_ms']:.2f} ms"
            f"  lichao={row['lichao_median_ms']:.2f} ms"
        )

    configure_matplotlib()
    plot_worked_partition(experiments)
    plot_candidate_table(experiments)
    plot_scaling(experiments)
    plot_line_geometry(experiments)


if __name__ == "__main__":
    main()
