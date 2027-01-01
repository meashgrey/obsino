"""Analyse real MassBank EI spectra: descriptors and isotope patterns.

Run with:

    uv run python parse_massbank.py
    uv run python analyse_spectra.py

The analysis produces `analysis_results.json` used by the report tables and
figures. All spectra are experimental 70 eV EI-B records; calculations only
parse, summarise, and compare them with natural-abundance isotope models.
"""

from __future__ import annotations

import json
import re
from collections import Counter
from pathlib import Path

import numpy as np

from parse_massbank import load_records

HERE = Path(__file__).resolve().parent

DISPLAY_NAMES = {
    "MSBNK-Fac_Eng_Univ_Tokyo-JP006778": "ethanol",
    "MSBNK-Fac_Eng_Univ_Tokyo-JP007680": "acetone",
    "MSBNK-Fac_Eng_Univ_Tokyo-JP001797": "ethyl acetate",
    "MSBNK-Fac_Eng_Univ_Tokyo-JP004693": "toluene",
    "MSBNK-Fac_Eng_Univ_Tokyo-JP001821": "butyl chloride",
    "MSBNK-Fac_Eng_Univ_Tokyo-JP008922": "sec-butyl bromide",
}

# Natural isotopic abundances (IUPAC representative values).
ISOTOPES = {
    "C": [(12, 0.9893), (13, 0.0107)],
    "H": [(1, 0.999885), (2, 0.000115)],
    "O": [(16, 0.99757), (17, 0.00038), (18, 0.00205)],
    "Cl": [(35, 0.7576), (37, 0.2424)],
    "Br": [(79, 0.5069), (81, 0.4931)],
}


def parse_formula(formula: str) -> dict[str, int]:
    """Parse a Hill-like formula into element counts."""
    counts: dict[str, int] = {}
    for symbol, number in re.findall(r"([A-Z][a-z]?)(\d*)", formula):
        counts[symbol] = counts.get(symbol, 0) + (int(number) if number else 1)
    return counts


def formula_string(counts: dict[str, int]) -> str:
    order = ["C", "H", "Cl", "Br", "N", "O"]
    out = []
    for key in order + sorted(k for k in counts if k not in order):
        if counts.get(key):
            out.append(f"{key}{counts[key] if counts[key] != 1 else ''}")
    return "".join(out)


def isotope_pattern(counts: dict[str, int], max_shift: int = 4) -> dict[int, float]:
    """Theoretical nominal isotope pattern relative to the monoisotopic peak.

    Uses polynomial convolution of the isotope abundances. The result maps
    nominal mass shift -> probability divided by the probability of the all-
    lightest isotopologue, so the monoisotopic peak has value 1.
    """
    prob = np.zeros(max_shift + 1)
    prob[0] = 1.0
    for element, count in counts.items():
        element_dist = np.zeros(max_shift + 1)
        element_dist[0] = 1.0
        items = ISOTOPES[element]
        light_mass = items[0][0]
        for _ in range(count):
            new = np.zeros(max_shift + 1)
            for mass, abundance in items:
                shift = mass - light_mass
                if shift <= max_shift:
                    new[shift:] += element_dist[: max_shift + 1 - shift] * abundance
            element_dist = new
        prob = np.convolve(prob, element_dist)[: max_shift + 1]
    monoisotopic = prob[0]
    return {shift: float(prob[shift] / monoisotopic) for shift in range(max_shift + 1)}


def dbe(counts: dict[str, int]) -> float:
    c = counts.get("C", 0)
    h = counts.get("H", 0)
    n = counts.get("N", 0)
    x = (
        counts.get("Cl", 0)
        + counts.get("Br", 0)
        + counts.get("F", 0)
        + counts.get("I", 0)
    )
    return c - (h + x) / 2 + n / 2 + 1


def peaks_near(peaks: list[dict], target: int, tolerance: int = 1) -> list[dict]:
    return [p for p in peaks if abs(p["mz"] - target) <= tolerance]


def main() -> None:
    records = load_records()
    results: dict[str, object] = {"spectra": {}}
    for rec in records:
        accession = rec["ACCESSION"]
        name = DISPLAY_NAMES.get(accession, rec["names"][0])
        formula = rec["CH$FORMULA"]
        counts = parse_formula(formula)
        exact = float(rec["CH$EXACT_MASS"])
        nominal = int(round(exact))
        peaks = rec["peaks"]
        max_int = max(p["intensity"] for p in peaks)
        normalized = [
            {
                "mz": p["mz"],
                "mz_int": int(round(p["mz"])),
                "relative_percent": round(p["intensity"] / max_int * 100.0, 3),
            }
            for p in peaks
        ]
        base = max(normalized, key=lambda p: p["relative_percent"])
        mol_peaks = [p for p in normalized if p["mz_int"] == nominal]
        mol_peak = (
            max(mol_peaks, key=lambda p: p["relative_percent"]) if mol_peaks else None
        )
        # top peaks: exclude molecular ion if present
        top = sorted(
            [p for p in normalized if p["mz_int"] != nominal],
            key=lambda p: p["relative_percent"],
            reverse=True,
        )[:6]
        # neutral losses from the nominal molecular mass
        losses = []
        for p in normalized:
            if p["mz_int"] < nominal:
                losses.append(
                    {
                        "mz": p["mz"],
                        "mz_int": p["mz_int"],
                        "loss": nominal - p["mz_int"],
                        "relative_percent": p["relative_percent"],
                    }
                )
        top_losses = sorted(losses, key=lambda x: x["relative_percent"], reverse=True)[
            :6
        ]

        iso = isotope_pattern(counts)
        observed_iso = {}
        for shift in (0, 1, 2):
            m = nominal + shift
            hit = [p for p in normalized if p["mz_int"] == m]
            observed_iso[str(shift)] = max(
                (p["relative_percent"] for p in hit), default=None
            )
        if observed_iso["0"]:
            observed_ratios = {
                str(shift): (
                    observed_iso[str(shift)] / observed_iso["0"]
                    if observed_iso[str(shift)] is not None
                    else None
                )
                for shift in (1, 2)
            }
        else:
            observed_ratios = {"1": None, "2": None}

        results["spectra"][accession] = {
            "name": name,
            "formula": formula,
            "counts": counts,
            "exact_mass": exact,
            "nominal_mass": nominal,
            "dbe": dbe(counts),
            "instrument": rec["AC$INSTRUMENT"],
            "ionization_energy": rec["AC$MASS_SPECTROMETRY: IONIZATION_ENERGY"],
            "license": rec["LICENSE"],
            "authors": rec["AUTHORS"],
            "num_peaks": len(peaks),
            "base_peak": base,
            "molecular_ion": mol_peak,
            "molecular_ion_percent": mol_peak["relative_percent"] if mol_peak else 0.0,
            "top_fragments": top,
            "top_losses": top_losses,
            "theory_isotope": {str(k): v for k, v in iso.items()},
            "observed_isotope_percent": observed_iso,
            "observed_isotope_ratio_to_M": observed_ratios,
            "normalized_peaks": normalized,
        }

    # Special chlorine-fragment check in butyl chloride: 63/65 doublet.
    butyl = next(x for x in records if x.get("CH$FORMULA") == "C4H9Cl")
    peaks = butyl["peaks"]
    max_int = max(p["intensity"] for p in peaks)
    p63 = (
        max(p["intensity"] for p in peaks if int(round(p["mz"])) == 63) / max_int * 100
    )
    p65 = (
        max(p["intensity"] for p in peaks if int(round(p["mz"])) == 65) / max_int * 100
    )
    c2h4cl_theory = isotope_pattern(parse_formula("C2H4Cl"))
    results["special_isotope_checks"] = {
        "butyl_chloride_fragment_63_65": {
            "observed_63_percent": round(p63, 3),
            "observed_65_percent": round(p65, 3),
            "observed_65_to_63": round(p65 / p63, 4),
            "theoretical_C2H4Cl_Mplus2_to_M": round(c2h4cl_theory[2], 4),
            "note": "The 63/65 doublet is consistent with a chlorine-containing fragment assigned as C2H4Cl+; the molecular ion is not listed in the record.",
        }
    }

    out = HERE / "analysis_results.json"
    out.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print("Analysis complete.")
    for acc, info in results["spectra"].items():
        print(
            f"{info['name']:>18s} {info['formula']:>8s} M={info['nominal_mass']:>3d} "
            f"base={info['base_peak']['mz_int']:>3d} "
            f"M+={info['molecular_ion_percent']:6.2f}% "
            f"obs(M+1/M)={info['observed_isotope_ratio_to_M']['1']} "
            f"theory={info['theory_isotope']['1']:.4f}"
        )
    print("Special checks:", json.dumps(results["special_isotope_checks"], indent=2))
    print(f"Wrote {out.name}")


if __name__ == "__main__":
    main()
