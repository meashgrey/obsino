"""Generate report figures from real NIST WebBook gas-phase IR spectra.

Run with:

    uv run python fetch_nist.py
    uv run python parse_jcamp.py
    uv run python analyse_ir.py
    uv run python make_figures.py

Writes SVG figures to ../report/figures/.
"""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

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

ORDER = [
    "ethanol",
    "cyclohexane",
    "acetone",
    "acetophenone",
    "ethyl-acetate",
    "acetic-acid",
    "toluene",
    "phenol",
]


def load() -> tuple[list[dict], dict]:
    parsed = json.loads((HERE / "parsed_ir.json").read_text())
    analysis = json.loads((HERE / "ir_analysis.json").read_text())
    return parsed, analysis


def figure_spectra(parsed: list[dict], analysis: dict) -> None:
    by_slug = {r["slug"]: r for r in parsed}
    fig, axes = plt.subplots(2, 4, figsize=(11.2, 5.6))
    for ax, slug in zip(axes.flat, ORDER):
        rec = by_slug[slug]
        info = analysis[slug]
        w = np.array(rec["wavenumber"])
        y = np.array(rec["absorbance"])
        y = y / y.max() * 100.0
        ax.plot(w, y, color="#1f7a6d", lw=1.1)
        ax.fill_between(w, 0, y, color="#1f7a6d", alpha=0.10)
        # annotate curated diagnostic bands
        for band in info["diagnostics"]:
            wn = band["wavenumber"]
            intensity = band["intensity"]
            ax.vlines(
                wn,
                intensity,
                min(103, intensity + 9),
                color="#b04a4a",
                lw=0.7,
                alpha=0.8,
            )
            ax.text(
                wn,
                min(105, intensity + 11),
                f"{wn:.0f}",
                ha="center",
                va="bottom",
                fontsize=6.2,
                color="#8e2f2f",
                rotation=90,
            )
        ax.set_xlim(4000, 400)
        ax.set_ylim(0, 118)
        ax.set_title(
            f"{rec['TITLE']}\n{rec.get('STATE', '')} phase · max A = {info['max_absorbance']:g}"
        )
        ax.set_xlabel(r"wavenumber / cm$^{-1}$")
        if slug in ("ethanol", "ethyl-acetate"):
            ax.set_ylabel("normalized absorbance (%)")
    fig.suptitle(
        "Real NIST WebBook gas-phase IR spectra (450-3966 cm$^{-1}$, 4 cm$^{-1}$ grid)",
        y=1.01,
    )
    fig.tight_layout()
    fig.savefig(FIGDIR / "real-ir-spectra.svg", bbox_inches="tight")
    plt.close(fig)


def find_band(info: dict, bond: str) -> dict:
    for band in info["diagnostics"]:
        if band.get("bond") == bond:
            return band
    raise KeyError(bond)


def figure_diagnostic_shifts(analysis: dict) -> None:
    fig, axes = plt.subplots(1, 2, figsize=(10.2, 3.7))

    # Carbonyl C=O comparison
    ax = axes[0]
    names = ["acetophenone", "acetone", "ethyl-acetate", "acetic-acid"]
    labels = [
        "acetophenone\n(conjugated ketone)",
        "acetone\n(ketone)",
        "ethyl acetate\n(ester)",
        "acetic acid\n(acid monomer)",
    ]
    colors = ["#8e6bb0", "#e08a3c", "#4a7fb5", "#2e8b57"]
    vals = [find_band(analysis[n], "C=O")["wavenumber"] for n in names]
    x = np.arange(len(names))
    ax.bar(x, vals, color=colors, width=0.62, alpha=0.9)
    ax.set_xticks(x)
    ax.set_xticklabels(labels, fontsize=7.2)
    ax.set_ylabel(r"C=O stretch wavenumber / cm$^{-1}$")
    ax.set_title("Carbonyl stretching frequency by functional group")
    ax.set_ylim(1650, 1850)
    ref = find_band(analysis["acetone"], "C=O")["wavenumber"]
    for xi, v in zip(x, vals):
        delta = v - ref
        text = f"{v:.0f}" if abs(delta) < 1 else f"{v:.0f}  ({delta:+.0f})"
        ax.text(xi, v + 5, text, ha="center", va="bottom", fontsize=7.2)
    ax.axhline(ref, color="0.35", lw=0.8, ls="--")
    ax.text(
        3.35,
        ref + 4,
        "acetone ref.",
        ha="right",
        va="bottom",
        fontsize=6.8,
        color="0.35",
    )

    # O-H comparison
    ax = axes[1]
    names = ["acetic-acid", "phenol", "ethanol"]
    labels = ["acetic acid", "phenol", "ethanol"]
    colors = ["#2e8b57", "#b04a4a", "#4a7fb5"]
    vals = [find_band(analysis[n], "O-H")["wavenumber"] for n in names]
    x = np.arange(len(names))
    ax.bar(x, vals, color=colors, width=0.55, alpha=0.9)
    ax.set_xticks(x)
    ax.set_xticklabels(labels)
    ax.set_ylabel(r"O-H stretch wavenumber / cm$^{-1}$")
    ax.set_title("Free O-H stretching frequency in the gas phase")
    ax.set_ylim(3500, 3720)
    for xi, v in zip(x, vals):
        ax.text(xi, v + 5, f"{v:.0f}", ha="center", va="bottom", fontsize=7.2)
    ax.axhline(
        find_band(analysis["ethanol"], "O-H")["wavenumber"],
        color="0.35",
        lw=0.8,
        ls="--",
    )

    fig.tight_layout()
    fig.savefig(FIGDIR / "diagnostic-frequency-shifts.svg", bbox_inches="tight")
    plt.close(fig)


def figure_force_constants(analysis: dict) -> None:
    rows = [
        (
            "C=O, ethyl acetate",
            find_band(analysis["ethyl-acetate"], "C=O")["force_constant_N_per_m"],
            "#4a7fb5",
        ),
        (
            "C=O, acetone",
            find_band(analysis["acetone"], "C=O")["force_constant_N_per_m"],
            "#e08a3c",
        ),
        (
            "C=C, toluene",
            find_band(analysis["toluene"], "C=C")["force_constant_N_per_m"],
            "#2e8b57",
        ),
        (
            "O-H, ethanol",
            find_band(analysis["ethanol"], "O-H")["force_constant_N_per_m"],
            "#b04a4a",
        ),
        (
            "C-O, ethyl acetate",
            find_band(analysis["ethyl-acetate"], "C-O")["force_constant_N_per_m"],
            "#8e6bb0",
        ),
        (
            "C-H, cyclohexane",
            find_band(analysis["cyclohexane"], "C-H")["force_constant_N_per_m"],
            "#7f8c8d",
        ),
    ]
    rows.sort(key=lambda r: r[1])
    fig, ax = plt.subplots(figsize=(6.6, 3.4))
    y = np.arange(len(rows))
    vals = [r[1] for r in rows]
    ax.barh(y, vals, color=[r[2] for r in rows], alpha=0.9)
    ax.set_yticks(y)
    ax.set_yticklabels([r[0] for r in rows])
    ax.set_xlabel(r"effective harmonic force constant / N m$^{-1}$")
    ax.set_title("Effective bond force constants from observed IR bands")
    for yi, r in zip(y, rows):
        ax.text(r[1] + 20, yi, f"{r[1]:.0f}", va="center", fontsize=7.5)
    ax.set_xlim(0, max(vals) * 1.18)
    ax.grid(axis="x", alpha=0.25)
    fig.tight_layout()
    fig.savefig(FIGDIR / "effective-force-constants.svg", bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    parsed, analysis = load()
    figure_spectra(parsed, analysis)
    figure_diagnostic_shifts(analysis)
    figure_force_constants(analysis)
    print("Wrote figures:")
    for p in sorted(FIGDIR.glob("*.svg")):
        print(" -", p.name)


if __name__ == "__main__":
    main()
