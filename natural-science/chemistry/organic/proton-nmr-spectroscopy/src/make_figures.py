"""Generate SVG figures for the proton NMR spectroscopy report.

Run with:

    uv run python analyse_nmr.py
    uv run python make_figures.py

Writes SVG figures to ../report/figures/.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

from analyse_nmr import MODEL_COMPOUNDS, binomial_weights, exact_two_spin
from parse_real_nmr import RECORDS as REAL_RECORDS, parse_record

HERE = Path(__file__).resolve().parent
FIGDIR = HERE.parent / "report" / "figures"
FIGDIR.mkdir(parents=True, exist_ok=True)

plt.rcParams.update(
    {
        "font.family": "DejaVu Serif",
        "mathtext.fontset": "stix",
        "font.size": 8.5,
        "axes.titlesize": 9,
        "axes.labelsize": 8.5,
        "legend.fontsize": 7.5,
        "xtick.labelsize": 7.5,
        "ytick.labelsize": 7.5,
        "figure.dpi": 160,
        "savefig.dpi": 200,
        "axes.grid": True,
        "grid.alpha": 0.22,
        "grid.linewidth": 0.45,
    }
)


def load_analysis() -> dict:
    return json.loads((HERE / "nmr_analysis.json").read_text())


def lorentzian(x: np.ndarray, x0: float, gamma: float) -> np.ndarray:
    return (gamma / math.pi) / ((x - x0) ** 2 + gamma**2)


def spectrum_grid(
    lines: list[dict], observe_mhz: float = 400.0
) -> tuple[np.ndarray, np.ndarray]:
    ppm = np.linspace(0.0, 10.8, 2500)
    hz = ppm * observe_mhz
    y = np.zeros_like(ppm)
    for line in lines:
        gamma = max(line["width_hz"] / 2.0, 0.25)
        y += line["weight"] * lorentzian(hz, line["frequency_hz"], gamma)
    return ppm, y


def figure_shift_map() -> None:
    ranges = [
        ("alkane C-H", 0.8, 1.5, "#4a7fb5"),
        ("allylic / alpha-carbonyl C-H", 1.6, 2.7, "#e08a3c"),
        ("terminal alkyne C-H", 2.0, 3.1, "#2e8b57"),
        ("alkene C-H", 4.5, 6.5, "#8e6bb0"),
        ("aromatic C-H", 6.5, 8.5, "#b04a4a"),
        ("aldehyde C-H", 9.0, 10.5, "#7f8c8d"),
        ("carboxylic acid O-H", 10.0, 13.0, "#c0392b"),
        ("alcohol / phenol O-H", 1.0, 5.0, "#1f7a6d"),
        ("amine / amide N-H", 0.5, 5.0, "#8e6bb0"),
    ]
    fig, ax = plt.subplots(figsize=(8.4, 4.1))
    for i, (name, lo, hi, color) in enumerate(ranges):
        y = len(ranges) - 1 - i
        ax.barh(y, hi - lo, left=lo, height=0.52, color=color, alpha=0.80)
        label = f"{lo:g}-{hi:g}"
        ax.text(min(hi + 0.18, 13.6), y, label, ha="left", va="center", fontsize=7.4)
    ax.set_yticks([len(ranges) - 1 - i for i in range(len(ranges))])
    ax.set_yticklabels([r[0] for r in ranges], fontsize=8)
    ax.set_xlim(0, 14.7)
    ax.set_ylim(-0.7, len(ranges) - 0.3)
    ax.set_xlabel(r"chemical shift $\delta$ / ppm")
    ax.set_title("Typical 1H chemical-shift ranges in organic compounds")
    ax.grid(axis="x", alpha=0.25)
    fig.tight_layout()
    fig.savefig(FIGDIR / "chemical-shift-map.svg", bbox_inches="tight")
    plt.close(fig)


def figure_simulated_spectra(analysis: dict) -> None:
    order = ["ethyl-acetate", "isopropyl-acetate", "acetaldehyde", "ethanol"]
    fig, axes = plt.subplots(2, 2, figsize=(10.2, 5.9))
    for ax, slug in zip(axes.flat, order):
        info = analysis["model_compounds"][slug]
        ppm, y = spectrum_grid(info["lines"])
        y = y / y.max() * 100.0
        ax.plot(ppm, y, color="#1f7a6d", lw=1.0)
        ax.fill_between(ppm, 0, y, color="#1f7a6d", alpha=0.10)
        ax.set_xlim(10.6, 0.0)
        ax.set_ylim(0, 112)
        ax.set_title(info["name"])
        ax.set_xlabel(r"chemical shift $\delta$ / ppm (400 MHz)")
        ax.set_ylabel("relative intensity (%)")
    fig.suptitle("First-order 1H NMR model spectra simulated at 400 MHz", y=1.0)
    fig.tight_layout()
    fig.savefig(FIGDIR / "simulated-h1-spectra.svg", bbox_inches="tight")
    plt.close(fig)


def figure_pascal(analysis: dict) -> None:
    fig, axes = plt.subplots(2, 3, figsize=(9.8, 4.2))
    for ax, n in zip(axes.flat, range(1, 7)):
        weights = binomial_weights(n)
        offsets = [(n / 2.0 - k) for k in range(n + 1)]
        ax.vlines(offsets, 0, weights, color="#1f7a6d", lw=1.5)
        ax.scatter(offsets, weights, color="#b04a4a", s=12, zorder=3)
        ratios = ":".join(str(math.comb(n, k)) for k in range(n + 1))
        mult = {
            1: "doublet",
            2: "triplet",
            3: "quartet",
            4: "quintet",
            5: "sextet",
            6: "septet",
        }[n]
        ax.set_title(f"{mult} (n={n})\nintensity {ratios}")
        ax.set_xlim(-n / 2 - 0.5, n / 2 + 0.5)
        ax.set_ylim(0, 1.08)
        ax.set_xlabel(r"offset / $J$")
        ax.set_ylabel("normalized intensity")
    fig.suptitle(
        "Pascal-triangle intensity pattern for coupling to n equivalent spin-1/2 nuclei",
        y=1.02,
    )
    fig.tight_layout()
    fig.savefig(FIGDIR / "pascal-multiplets.svg", bbox_inches="tight")
    plt.close(fig)


def figure_strong_coupling(analysis: dict) -> None:
    J = analysis["strong_coupling"]["J_hz"]
    rows = {
        row["delta_nu_over_J"]: row for row in analysis["strong_coupling"]["series"]
    }
    traces = [10, 3, 1.5]
    fig, axes = plt.subplots(1, 2, figsize=(10.2, 3.8))

    ax = axes[0]
    x = np.linspace(-8.0, 8.0, 5000)
    colors = ["#4a7fb5", "#e08a3c", "#b04a4a"]
    for idx, ratio in enumerate(traces):
        row = rows[ratio]
        y = np.zeros_like(x)
        gamma = 0.22
        for f, inten in zip(row["line_frequency_hz"], row["line_intensity"]):
            y += inten * lorentzian(x, f / J, gamma)
        y = y / y.max() * 0.9 + idx * 1.15
        ax.plot(x, y, color=colors[idx], lw=1.1)
        ax.text(
            -7.8,
            idx * 1.15 + 0.95,
            rf"$\Delta\nu/J$ = {ratio:g}",
            fontsize=7.5,
            color=colors[idx],
            va="top",
        )
    ax.set_xlim(-8, 8)
    ax.set_ylim(0, 3.45)
    ax.set_yticks([])
    ax.set_xlabel(r"offset from doublet center / $J$")
    ax.set_title("Exact two-spin spectra: first-order splitting deforms into roofing")
    ax.grid(axis="x", alpha=0.22)

    ax = axes[1]
    ratios = [row["delta_nu_over_J"] for row in analysis["strong_coupling"]["series"]]
    values = [
        row["inner_to_outer_intensity"] for row in analysis["strong_coupling"]["series"]
    ]
    ax.plot(ratios, values, "o-", color="#1f7a6d", lw=1.3, ms=4)
    ax.axhline(1.0, color="0.4", lw=0.8, ls="--")
    ax.axhline(1.1, color="#b04a4a", lw=0.8, ls=":")
    ax.set_xscale("log")
    ax.set_xlabel(r"$\Delta\nu / J$")
    ax.set_ylabel("inner / outer line intensity")
    ax.set_title("AB roof effect from exact spin Hamiltonian")
    ax.set_ylim(0.95, 20)
    ax.grid(True, which="both", alpha=0.2)
    ax.text(
        0.05, 0.86, r"first-order limit $\to 1$", transform=ax.transAxes, fontsize=7.2
    )
    ax.text(
        0.05,
        0.74,
        r"roofing $>10\%$ for $\Delta\nu/J \lesssim 20$",
        transform=ax.transAxes,
        fontsize=7.2,
        color="#b04a4a",
    )
    fig.tight_layout()
    fig.savefig(FIGDIR / "strong-coupling-roofing.svg", bbox_inches="tight")
    plt.close(fig)


def figure_real_spectra() -> None:
    order = ["ethylbenzene", "ethyl-vinyl-ether", "aspirin", "boc-alanine"]
    short_labels = {
        "ethylbenzene": [("CH3 t (3H)", 1.19), ("CH2 q (2H)", 2.61), ("Ar-H m (5H)", 7.22)],
        "ethyl-vinyl-ether": [("CH3 t", 1.31), ("OCH2 q", 3.76), ("=CH2", 4.10), ("=CH", 6.45)],
        "aspirin": [("COCH3 s", 2.29), ("Ar-H 4H", 7.55)],
        "boc-alanine": [("tBu + CH3", 1.38), ("CH", 3.79), ("COOH", 12.41)],
    }
    view = {
        "ethylbenzene": (8.2, 0.5),
        "ethyl-vinyl-ether": (7.5, 0.4),
        "aspirin": (9.0, 1.4),
        "boc-alanine": (13.5, 0.3),
    }
    fig, axes = plt.subplots(2, 2, figsize=(10.2, 5.8))
    for ax, slug in zip(axes.flat, order):
        spec = REAL_RECORDS[slug]
        parsed = parse_record(HERE / "data" / "nmr" / spec["file"])
        ppm = parsed["ppm"]
        y = parsed["intensity"]
        y = y / np.max(y) * 100.0
        view_hi, view_lo = view[slug]
        mask = (ppm >= view_lo) & (ppm <= view_hi)
        ppm_view = ppm[mask]
        y_view = y[mask]
        # decimate uniformly for a compact SVG while preserving the curve shape
        target = 1800
        if len(ppm_view) > target:
            keep = np.linspace(0, len(ppm_view) - 1, target).astype(int)
            ppm = ppm_view[keep]
            y = y_view[keep]
        else:
            ppm, y = ppm_view, y_view
        ax.plot(ppm, y, color="#1f7a6d", lw=0.8)
        ax.fill_between(ppm, 0, y, color="#1f7a6d", alpha=0.08)
        hi, lo = view[slug]
        ax.set_xlim(hi, lo)
        ax.set_ylim(0, 125)
        ax.set_title(f"{spec['title']} ({spec['solvent']}, {spec['frequency_MHz']/1e6:.0f} MHz)")
        ax.set_xlabel(r"chemical shift $\delta$ / ppm")
        ax.set_ylabel("relative intensity (%)")
        for label, approx in short_labels[slug]:
            # nearest observed point near the expected shift
            mask = (ppm >= approx - 0.10) & (ppm <= approx + 0.10)
            if mask.any():
                i = np.argmax(y[mask])
                x_text = ppm[mask][i]
                y_text = 108 if label != "COOH" else 108
            else:
                x_text, y_text = approx, 108
            ax.annotate(
                label,
                xy=(approx, 95),
                xytext=(x_text, y_text),
                ha="center",
                va="bottom",
                fontsize=6.5,
                color="#333333",
                arrowprops={"arrowstyle": "-", "color": "0.55", "lw": 0.5},
            )
    fig.suptitle("Real 1H NMR spectra (cheminfo/nmrium open data records)", y=1.01)
    fig.tight_layout()
    fig.savefig(FIGDIR / "real-h1-spectra.svg", bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    analysis = load_analysis()
    figure_shift_map()
    figure_real_spectra()
    figure_simulated_spectra(analysis)
    figure_pascal(analysis)
    figure_strong_coupling(analysis)
    print("Wrote figures:")
    for p in sorted(FIGDIR.glob("*.svg")):
        print(" -", p.name)


if __name__ == "__main__":
    main()
