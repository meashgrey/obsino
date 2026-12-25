"""Shared plotting style: white paper canvas, serif text, Computer Modern math.

Only SVG figures are emitted. Text is drawn as vector paths so the SVGs look the
same on machines without DejaVu Serif; math uses matplotlib's built-in
Computer Modern fontset (no external LaTeX needed).
"""

from __future__ import annotations

from contextlib import contextmanager
import os
from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
from matplotlib.colors import LinearSegmentedColormap

ROOT = Path(__file__).resolve().parents[2]
FIG_ROOT = ROOT / "report" / "figures"
RESULT_ROOT = ROOT / "src" / "results"
RESULT_DIR = RESULT_ROOT / "fnv1a"

BLACK = "#000000"
BG = "#ffffff"
FG = "#1a1a1a"
MUTED = "#555555"
DIM = "#888888"
GRID = "#d8d8d8"

BLUE = "#1f6fb2"
TEAL = "#0f7b6c"
GREEN = "#2e8b57"
YELLOW = "#b58900"
GOLD = "#b8860b"
ORANGE = "#d97706"
RED = "#c0392b"
PURPLE = "#7b4fa0"

SERIF = "DejaVu Serif"

COLORMAP = LinearSegmentedColormap.from_list(
    "paper_heat", ["#f7fbff", "#c6dbef", "#6baed6", "#2171b5", "#08306b"]
)
COLORMAP_AVALANCHE = LinearSegmentedColormap.from_list(
    "paper_avalanche", ["#ffffff", "#c6dbef", "#6baed6", "#2171b5", "#08306b"]
)


def apply_style() -> None:
    plt.rcParams.update(
        {
            "figure.facecolor": BG,
            "savefig.facecolor": BG,
            "axes.facecolor": BG,
            "axes.edgecolor": DIM,
            "axes.labelcolor": FG,
            "axes.titlecolor": FG,
            "axes.linewidth": 1.1,
            "axes.grid": False,
            "grid.color": GRID,
            "grid.linewidth": 0.8,
            "xtick.color": MUTED,
            "ytick.color": MUTED,
            "xtick.labelcolor": FG,
            "ytick.labelcolor": FG,
            "text.color": FG,
            "font.family": "serif",
            "font.serif": [SERIF, "DejaVu Serif", "STIXGeneral"],
            "font.size": 11,
            "mathtext.fontset": "cm",
            "legend.frameon": False,
            "legend.labelcolor": FG,
            "figure.dpi": 110,
            "savefig.dpi": 110,
            "svg.fonttype": "path",
            "svg.hashsalt": "viz",
            "axes.titlesize": 13,
            "axes.titleweight": "normal",
            "axes.labelsize": 11,
            "xtick.labelsize": 9.5,
            "ytick.labelsize": 9.5,
            "legend.fontsize": 9.5,
            "lines.linewidth": 1.8,
            "lines.markersize": 4.5,
        }
    )


@contextmanager
def styled():
    apply_style()
    try:
        yield
    finally:
        plt.close("all")


def new_figure(nrows: int = 1, ncols: int = 1, figsize=(9.0, 5.0), **kwargs):
    apply_style()
    fig, axs = plt.subplots(nrows, ncols, figsize=figsize, **kwargs)
    return fig, axs


def style_axes(ax, grid_axis: str | None = None) -> None:
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.tick_params(length=3, width=0.9)
    if grid_axis:
        ax.grid(True, axis=grid_axis, color=GRID, linewidth=0.8, alpha=0.9)
        ax.set_axisbelow(True)


def save_svg(fig, name: str, extra_artists=None, algorithm: str = "fnv1a") -> Path:
    fig_dir = FIG_ROOT / algorithm
    fig_dir.mkdir(parents=True, exist_ok=True)
    path = fig_dir / (name if name.endswith(".svg") else f"{name}.svg")
    fig.savefig(
        path,
        format="svg",
        bbox_inches="tight",
        pad_inches=0.18,
        facecolor=BG,
        edgecolor="none",
        metadata={"Date": None, "Creator": "viz"},
    )
    if os.environ.get("VIZ_PNG"):
        prev_dir = Path("/tmp/opencode/preview")
        prev_dir.mkdir(parents=True, exist_ok=True)
        fig.savefig(
            prev_dir / (f"{algorithm}-{path.stem}.png"),
            format="png",
            dpi=100,
            bbox_inches="tight",
            pad_inches=0.18,
            facecolor=BG,
        )
    plt.close(fig)
    print(f"figure  {path.relative_to(ROOT)}")
    return path
