"""Generate figures from the vendored real MassBank EI spectra.

Run with:

    uv run python parse_massbank.py
    uv run python analyse_spectra.py
    uv run python make_figures.py

Writes PNG figures to ../report/figures/.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.ticker import MultipleLocator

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
    "MSBNK-Fac_Eng_Univ_Tokyo-JP006778",  # ethanol
    "MSBNK-Fac_Eng_Univ_Tokyo-JP007680",  # acetone
    "MSBNK-Fac_Eng_Univ_Tokyo-JP001797",  # ethyl acetate
    "MSBNK-Fac_Eng_Univ_Tokyo-JP004693",  # toluene
    "MSBNK-Fac_Eng_Univ_Tokyo-JP001821",  # butyl chloride
    "MSBNK-Fac_Eng_Univ_Tokyo-JP008922",  # sec-butyl bromide
]


def load() -> tuple[dict, dict]:
    parsed = json.loads((HERE / "parsed_spectra.json").read_text())
    analysis = json.loads((HERE / "analysis_results.json").read_text())
    return {r["accession"]: r for r in parsed}, analysis


def figure_real_spectra(parsed: dict, analysis: dict) -> None:
    fig, axes = plt.subplots(2, 3, figsize=(10.6, 6.4))
    for ax, accession in zip(axes.flat, ORDER):
        info = analysis["spectra"][accession]
        rec = parsed[accession]
        peaks = info["normalized_peaks"]
        mz = [p["mz_int"] for p in peaks]
        intensity = [p["relative_percent"] for p in peaks]
        max_mz = max(mz)
        base = info["base_peak"]["mz_int"]
        mol_mz = info["nominal_mass"]
        mol_percent = info["molecular_ion_percent"]
        colors = []
        for m, v in zip(mz, intensity):
            if m == base:
                colors.append("#c0392b")
            elif m == mol_mz and v > 1.0:
                colors.append("#1f7a6d")
            else:
                colors.append("#34495e")
        ax.vlines(mz, 0, intensity, color=colors, lw=1.6)
        ax.scatter(mz, intensity, s=8, color=colors, zorder=3)
        # annotate base peak and molecular ion if visible
        ax.annotate(
            f"{base}",
            xy=(base, info["base_peak"]["relative_percent"]),
            xytext=(0, 4),
            textcoords="offset points",
            ha="center",
            fontsize=7,
            color="#c0392b",
        )
        if mol_percent > 1.0:
            ax.annotate(
                f"M {mol_mz}",
                xy=(mol_mz, mol_percent),
                xytext=(0, 4),
                textcoords="offset points",
                ha="center",
                fontsize=7,
                color="#1f7a6d",
            )
        ax.set_xlim(0, max_mz * 1.12)
        ax.set_ylim(0, 112)
        ax.set_title(
            f"{info['name'].title()}\n{info['formula']}  ·  DBE {info['dbe']:g}"
        )
        ax.set_xlabel(r"$m/z$")
        ax.set_ylabel("relative intensity (%)")
        step = 20 if max_mz > 100 else 10
        ax.xaxis.set_major_locator(MultipleLocator(step))
    fig.suptitle("Real 70 eV EI mass spectra (MassBank, EI-B records)", y=1.0)
    fig.tight_layout()
    fig.savefig(FIGDIR / "real-ei-spectra.svg", bbox_inches="tight")
    plt.close(fig)


def figure_isotopes(parsed: dict, analysis: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(10.8, 3.6))

    # panel A: toluene C7H8 M, M+1, M+2
    ax = axes[0]
    info = analysis["spectra"]["MSBNK-Fac_Eng_Univ_Tokyo-JP004693"]
    M = info["molecular_ion_percent"]
    shifts = [0, 1, 2]
    obs = [
        M,
        info["observed_isotope_percent"]["1"],
        info["observed_isotope_percent"]["2"],
    ]
    theory = [info["theory_isotope"][str(s)] * M for s in shifts]
    ax.bar(
        [s - 0.15 for s in shifts],
        theory,
        width=0.3,
        color="#95a5a6",
        label="natural abundance",
    )
    ax.bar(
        [s + 0.15 for s in shifts],
        [0 if v is None else v for v in obs],
        width=0.3,
        color="#1f7a6d",
        label="observed",
    )
    ax.set_xticks(shifts)
    ax.set_xticklabels(["M", "M+1", "M+2"])
    ax.set_title(
        r"Toluene $\mathrm{C_7H_8}$"
        + f"\nobs M+1/M = {info['observed_isotope_ratio_to_M']['1']:.4f}; "
        + f"theory = {info['theory_isotope']['1']:.4f}"
    )
    ax.set_ylabel("intensity (% base peak)")
    ax.set_xlabel("nominal mass shift")
    ax.set_ylim(0, max(v for v in obs + theory if v is not None) * 1.35)
    ax.legend(frameon=True, loc="upper right")

    # panel B: sec-butyl bromide C4H9Br M, M+2
    ax = axes[1]
    info = analysis["spectra"]["MSBNK-Fac_Eng_Univ_Tokyo-JP008922"]
    M = info["molecular_ion_percent"]
    obs = [M, info["observed_isotope_percent"]["2"]]
    theory = [M, info["theory_isotope"]["2"] * M]
    x = np.arange(2)
    ax.bar(x - 0.16, theory, width=0.32, color="#95a5a6", label="natural abundance")
    ax.bar(x + 0.16, obs, width=0.32, color="#1f7a6d", label="observed")
    ax.set_xticks(x)
    ax.set_xticklabels(["M (136)", "M+2 (138)"])
    ax.set_title(
        r"sec-Butyl bromide $\mathrm{C_4H_9Br}$"
        + f"\nobs 138/136 = {obs[1] / obs[0]:.3f}; "
        + f"theory = {info['theory_isotope']['2']:.3f}"
    )
    ax.set_xlabel("bromine isotope doublet")
    ax.set_ylabel("intensity (% base peak)")
    ax.set_ylim(0, max(obs + theory) * 1.8)
    ax.legend(frameon=True, loc="upper right")

    # panel C: butyl chloride fragment 63/65 vs C2H4Cl theory
    ax = axes[2]
    check = analysis["special_isotope_checks"]["butyl_chloride_fragment_63_65"]
    obs = [check["observed_63_percent"], check["observed_65_percent"]]
    theory = [
        check["observed_63_percent"],
        check["observed_63_percent"] * check["theoretical_C2H4Cl_Mplus2_to_M"],
    ]
    x = np.arange(2)
    ax.bar(x - 0.16, theory, width=0.32, color="#95a5a6", label="C2H4Cl model")
    ax.bar(x + 0.16, obs, width=0.32, color="#1f7a6d", label="observed")
    ax.set_xticks(x)
    ax.set_xticklabels(["63 (35Cl)", "65 (37Cl)"])
    ax.set_title(
        r"Butyl chloride fragment $\mathrm{C_2H_4Cl^+}$"
        + f"\nobs 65/63 = {check['observed_65_to_63']:.3f}; "
        + f"theory = {check['theoretical_C2H4Cl_Mplus2_to_M']:.3f}"
    )
    ax.set_xlabel("chlorine isotope doublet")
    ax.set_ylabel("intensity (% base peak)")
    ax.set_ylim(0, max(obs + theory) * 1.8)
    ax.legend(frameon=True, loc="upper right")

    fig.tight_layout()
    fig.savefig(FIGDIR / "isotope-patterns.svg", bbox_inches="tight")
    plt.close(fig)


def figure_molecular_ion_survival(analysis: dict) -> None:
    rows = []
    color_map = {
        "ethanol": "#4a7fb5",
        "acetone": "#e08a3c",
        "ethyl acetate": "#8e6bb0",
        "toluene": "#2e8b57",
        "butyl chloride": "#7f8c8d",
        "sec-butyl bromide": "#b04a4a",
    }
    for accession in ORDER:
        info = analysis["spectra"][accession]
        rows.append(
            (
                info["name"].title(),
                info["molecular_ion_percent"],
                info["formula"],
                info["dbe"],
            )
        )
    rows.sort(key=lambda x: x[1])
    fig, ax = plt.subplots(figsize=(6.8, 3.5))
    y = np.arange(len(rows))
    vals = [r[1] for r in rows]
    colors = [color_map.get(r[0].lower(), "#444444") for r in rows]
    ax.barh(y, vals, color=colors, alpha=0.88)
    ax.set_yticks(y)
    ax.set_yticklabels([f"{r[0]}  ({r[2]})" for r in rows])
    ax.set_xlabel("molecular ion intensity (% of base peak)")
    ax.set_title("Molecular-ion survival across functional groups (70 eV EI)")
    for yi, r in zip(y, rows):
        ax.text(r[1] + 1.0, yi, f"{r[1]:.2f}%", va="center", fontsize=7.5)
    ax.set_xlim(0, 82)
    ax.grid(axis="x", alpha=0.25)
    fig.tight_layout()
    fig.savefig(FIGDIR / "molecular-ion-survival.svg", bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    parsed, analysis = load()
    figure_real_spectra(parsed, analysis)
    figure_isotopes(parsed, analysis)
    figure_molecular_ion_survival(analysis)
    print("Wrote figures:")
    for p in sorted(FIGDIR.glob("*.svg")):
        print(" -", p.name)


if __name__ == "__main__":
    main()
