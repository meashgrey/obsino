"""Analyse real NIST gas-phase IR spectra: peak picking and force constants.

Run with:

    uv run python fetch_nist.py
    uv run python parse_jcamp.py
    uv run python analyse_ir.py

The script normalizes each experimental absorbance spectrum to 100 (relative
to its strongest band), picks significant peaks with SciPy, and matches the
curated diagnostic bands used in the report. Effective harmonic force
constants are computed from the observed band wavenumbers through

    wavenumber = (1 / (2 pi c)) sqrt(k / mu)

with the reduced mass of the assigned bond in kg and k in N/m.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from scipy.signal import find_peaks, savgol_filter

from parse_jcamp import load_records

HERE = Path(__file__).resolve().parent

# Atomic masses (u) and reduced masses (kg) for assigned bond types.
ATOMIC_MASS_U = {"H": 1.00794, "C": 12.011, "O": 15.999}
AMU_KG = 1.66053906660e-27
C_CM_S = 2.99792458e10
BOND_PARTNERS = {
    "O-H": ("O", "H"),
    "C-H": ("C", "H"),
    "C=O": ("C", "O"),
    "C=C": ("C", "C"),
    "C-O": ("C", "O"),
}


def reduced_mass_kg(bond: str) -> float:
    a, b = BOND_PARTNERS[bond]
    ma = ATOMIC_MASS_U[a]
    mb = ATOMIC_MASS_U[b]
    return (ma * mb / (ma + mb)) * AMU_KG


def force_constant(wavenumber: float, bond: str) -> float:
    """Effective harmonic force constant in N/m."""
    mu = reduced_mass_kg(bond)
    omega = 2.0 * math.pi * C_CM_S * wavenumber
    return mu * omega**2


# Curated diagnostic bands: (target or interval cm^-1, assignment, bond type or None).
DIAGNOSTICS = {
    "ethanol": [
        (3674, "O-H stretch (free alcohol, gas phase)", "O-H"),
        (2974, "C-H stretch (sp3 CH3/CH2)", "C-H"),
        (1066, "C-O stretch", "C-O"),
        (1394, "CH3/CH2 deformation", None),
    ],
    "cyclohexane": [
        (2934, "C-H stretch (sp3)", "C-H"),
        (2862, "C-H symmetric stretch", "C-H"),
        (1454, "CH2 scissoring", None),
    ],
    "acetone": [
        (1738, "C=O stretch (ketone)", "C=O"),
        (1370, "CH3 symmetric bending", None),
        (1214, "C-C / CH3 rock region", None),
    ],
    "acetophenone": [
        (1710, "C=O stretch (conjugated aryl ketone)", "C=O"),
        (3078, "aromatic C-H stretch", "C-H"),
        (1598, "aromatic C=C stretch (conjugated)", "C=C"),
        (1262, "aryl-C(=O) skeletal stretch", None),
        (690, "aromatic C-H out-of-plane bending", None),
    ],
    "ethyl-acetate": [
        (1764, "C=O stretch (ester; observed 1758/1770 doublet)", "C=O"),
        (1242, "C-O stretch (ester C-O-C)", "C-O"),
        (1054, "C-O stretch (ethyl)", "C-O"),
        (1374, "CH3 bending", None),
    ],
    "acetic-acid": [
        (1802, "C=O stretch (carboxylic acid, gas-phase monomer)", "C=O"),
        (3582, "O-H stretch (free acid)", "O-H"),
        (1178, "C-O stretch", "C-O"),
        (534, "O=C-O bending region", None),
    ],
    "toluene": [
        (3042, "aromatic C-H stretch", "C-H"),
        (2938, "methyl C-H stretch", "C-H"),
        (1606, "aromatic C=C stretch", "C=C"),
        (726, "aromatic C-H out-of-plane bending", None),
        (694, "aromatic ring out-of-plane bending", None),
    ],
    "phenol": [
        (3650, "O-H stretch (free phenol, gas phase)", "O-H"),
        (3058, "aromatic C-H stretch", "C-H"),
        (1602, "aromatic C=C stretch", "C=C"),
        (1258, "C-O stretch (phenol)", "C-O"),
        (750, "aromatic C-H out-of-plane bending", None),
    ],
}


def nearest_grid_peak(
    wavenumbers: np.ndarray, absorbance: np.ndarray, target: float
) -> tuple[float, float]:
    """Find the closest local maximum to target (within +-32 cm^-1)."""
    mask = np.abs(wavenumbers - target) <= 32
    local_idx = np.where(mask)[0]
    if len(local_idx) == 0:
        raise ValueError(f"No grid points near {target}")
    i = local_idx[np.argmax(absorbance[local_idx])]
    return float(wavenumbers[i]), float(absorbance[i])


def main() -> None:
    records = load_records()
    results: dict[str, object] = {}
    for rec in records:
        slug = rec["slug"]
        w = np.array(rec["wavenumber"], dtype=float)
        y = np.array(rec["absorbance"], dtype=float)
        y_norm = y / y.max() * 100.0
        y_smooth = savgol_filter(y_norm, 5, 2)
        peaks, _ = find_peaks(y_smooth, prominence=1.2, height=2.0, distance=3)
        order = peaks[np.argsort(y_smooth[peaks])[::-1]][:12]
        picked = [
            {
                "wavenumber": round(float(w[i]), 1),
                "intensity": round(float(y_smooth[i]), 3),
            }
            for i in order
        ]

        diagnostics = []
        for target, assignment, bond in DIAGNOSTICS[slug]:
            wn, intensity = nearest_grid_peak(w, y_norm, target)
            item = {
                "target": target,
                "wavenumber": round(wn, 1),
                "intensity": round(intensity, 3),
                "assignment": assignment,
                "bond": bond,
            }
            if bond is not None:
                item["force_constant_N_per_m"] = round(force_constant(wn, bond), 1)
                item["reduced_mass_kg"] = reduced_mass_kg(bond)
            diagnostics.append(item)

        results[slug] = {
            "title": rec.get("TITLE"),
            "state": rec.get("STATE"),
            "origin": rec.get("ORIGIN"),
            "owner": rec.get("OWNER"),
            "cas": rec.get("CAS REGISTRY NO"),
            "formula": rec.get("MOLFORM"),
            "yunits": rec.get("YUNITS"),
            "npoints": rec["num_points_parsed"],
            "max_absorbance": round(float(y.max()), 4),
            "picked_peaks": picked,
            "diagnostics": diagnostics,
        }

    # Carbonyl comparison and force-constant summary.
    carbonyl = {}
    for slug in ("acetone", "acetophenone", "ethyl-acetate", "acetic-acid"):
        for band in results[slug]["diagnostics"]:
            if band["bond"] == "C=O":
                carbonyl[slug] = {
                    "wavenumber": band["wavenumber"],
                    "assignment": band["assignment"],
                    "force_constant_N_per_m": band["force_constant_N_per_m"],
                }
                break
    results["summary"] = {
        "carbonyl_ordering": carbonyl,
        "carbonyl_shift_vs_acetone": {
            slug: round(info["wavenumber"] - carbonyl["acetone"]["wavenumber"], 1)
            for slug, info in carbonyl.items()
        },
    }

    out = HERE / "ir_analysis.json"
    out.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print("IR analysis complete.")
    for slug in rec_slugs(records):
        info = results[slug]
        print(
            f"\n{slug}: {info['title']} ({info['state']}, max A={info['max_absorbance']})"
        )
        for band in info["diagnostics"]:
            extra = ""
            if "force_constant_N_per_m" in band:
                extra = f"; k={band['force_constant_N_per_m']:.0f} N/m"
            print(
                f"  {band['wavenumber']:6.0f} cm^-1  {band['intensity']:5.1f}%  "
                f"{band['assignment']}{extra}"
            )
    print("\nCarbonyl ordering:", json.dumps(carbonyl, indent=2))
    print(f"Wrote {out.name}")


def rec_slugs(records: list[dict]) -> list[str]:
    return [r["slug"] for r in records]


if __name__ == "__main__":
    main()
