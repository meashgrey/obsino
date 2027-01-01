"""Simulate first-order 1H NMR multiplets and exact two-spin spectra.

Run from this directory with:

    uv sync
    uv run python analyse_nmr.py

The model compounds use representative chemical shifts and coupling constants
from standard 1H NMR tabulations. The exact two-spin calculation diagonalizes
the isotropic spin Hamiltonian in Hz to show how first-order multiplets deform
into strongly coupled spectra as Delta nu / J decreases.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

import numpy as np
from scipy.linalg import eigh

HERE = Path(__file__).resolve().parent

# Model compounds: chemical shifts in ppm, J in Hz, n = number of equivalent
# spin-1/2 neighbours responsible for the first-order multiplicity.
MODEL_COMPOUNDS = {
    "ethyl-acetate": {
        "name": "ethyl acetate",
        "groups": [
            {
                "label": "acetyl CH3",
                "shift": 2.05,
                "n": 0,
                "J": 0.0,
                "protons": 3,
                "width_hz": 0.7,
            },
            {
                "label": "OCH2",
                "shift": 4.12,
                "n": 3,
                "J": 7.1,
                "protons": 2,
                "width_hz": 0.7,
            },
            {
                "label": "CH3",
                "shift": 1.26,
                "n": 2,
                "J": 7.1,
                "protons": 3,
                "width_hz": 0.7,
            },
        ],
        "expected_ratio": [3, 2, 3],
    },
    "isopropyl-acetate": {
        "name": "isopropyl acetate",
        "groups": [
            {
                "label": "acetyl CH3",
                "shift": 2.04,
                "n": 0,
                "J": 0.0,
                "protons": 3,
                "width_hz": 0.7,
            },
            {
                "label": "CH",
                "shift": 5.01,
                "n": 6,
                "J": 6.3,
                "protons": 1,
                "width_hz": 0.7,
            },
            {
                "label": "two CH3",
                "shift": 1.22,
                "n": 1,
                "J": 6.3,
                "protons": 6,
                "width_hz": 0.7,
            },
        ],
        "expected_ratio": [3, 1, 6],
    },
    "acetaldehyde": {
        "name": "acetaldehyde",
        "groups": [
            {
                "label": "CH3",
                "shift": 2.20,
                "n": 1,
                "J": 2.8,
                "protons": 3,
                "width_hz": 0.7,
            },
            {
                "label": "CHO",
                "shift": 9.80,
                "n": 3,
                "J": 2.8,
                "protons": 1,
                "width_hz": 0.7,
            },
        ],
        "expected_ratio": [3, 1],
    },
    "ethanol": {
        "name": "ethanol (CDCl3)",
        "groups": [
            {
                "label": "CH3",
                "shift": 1.25,
                "n": 2,
                "J": 7.1,
                "protons": 3,
                "width_hz": 0.7,
            },
            {
                "label": "CH2",
                "shift": 3.72,
                "n": 3,
                "J": 7.1,
                "protons": 2,
                "width_hz": 0.7,
            },
            {
                "label": "OH",
                "shift": 2.60,
                "n": 0,
                "J": 0.0,
                "protons": 1,
                "width_hz": 8.0,
                "broad": True,
            },
        ],
        "expected_ratio": [3, 2, 1],
    },
}

MULTIPLICITY_NAMES = {
    0: "s",
    1: "d",
    2: "t",
    3: "q",
    4: "quintet",
    5: "sextet",
    6: "septet",
}


def binomial_weights(n: int) -> list[float]:
    """Normalized Pascal-row intensities for coupling to n equivalent spin-1/2 nuclei."""
    weights = [math.comb(n, k) for k in range(n + 1)]
    total = sum(weights)
    return [w / total for w in weights]


def first_order_lines(n: int, J: float) -> list[tuple[float, float]]:
    """Return (offset in Hz, normalized intensity) for an n+1 multiplet."""
    weights = binomial_weights(n)
    # n equivalent neighbours: offsets from -nJ/2 to +nJ/2 in steps of J
    offsets = [(n / 2.0 - k) * J for k in range(n + 1)]
    return list(zip(offsets, weights))


def build_model_lines(compound: dict, observe_freq_mhz: float = 400.0) -> list[dict]:
    out = []
    for group in compound["groups"]:
        center_hz = group["shift"] * observe_freq_mhz
        for offset, weight in first_order_lines(group["n"], group["J"]):
            out.append(
                {
                    "group": group["label"],
                    "shift_ppm": group["shift"],
                    "frequency_hz": center_hz + offset,
                    "offset_hz": offset,
                    "weight": weight * group["protons"],
                    "protons": group["protons"],
                    "width_hz": group["width_hz"],
                }
            )
    return out


def group_integrals(compound: dict, observe_freq_mhz: float = 400.0) -> list[float]:
    """Analytic simulated multiplet areas (exact Lorentzian integrals)."""
    return [float(group["protons"]) for group in compound["groups"]]


# --- Exact two-spin-1/2 Hamiltonian ---------------------------------------
I2 = np.eye(2, dtype=complex)
sx = np.array([[0, 1], [1, 0]], dtype=complex) / 2.0
sy = np.array([[0, -1j], [1j, 0]], dtype=complex) / 2.0
sz = np.array([[1, 0], [0, -1]], dtype=complex) / 2.0


def exact_two_spin(
    nu1: float, nu2: float, J: float, carrier: float = 1.0e8
) -> list[dict]:
    """Diagonalize H = nu1 Iz1 + nu2 Iz2 + J I1.I2 in Hz around a carrier.

    nu1 and nu2 are offsets from the carrier in Hz. Returns single-quantum
    transitions with frequencies relative to the carrier and intensities
    proportional to |<i|Ix_total|j>|^2.
    """
    H = (
        (carrier + nu1) * np.kron(sz, I2)
        + (carrier + nu2) * np.kron(I2, sz)
        + J * (np.kron(sx, sx) + np.kron(sy, sy) + np.kron(sz, sz))
    )
    energies, vectors = eigh(H)
    Ix_total = np.kron(sx, I2) + np.kron(I2, sx)
    lines = []
    for i in range(4):
        for j in range(i + 1, 4):
            freq = float(energies[j] - energies[i])
            if freq <= 0:
                continue
            vi = vectors[:, i]
            vj = vectors[:, j]
            amp = np.vdot(vi, Ix_total @ vj)
            intensity = float(abs(amp) ** 2)
            if intensity > 1e-10:
                lines.append({"frequency_hz": freq - carrier, "intensity": intensity})
    lines.sort(key=lambda x: x["frequency_hz"])
    return lines


def strong_coupling_series(J: float = 7.0) -> list[dict]:
    """Roofing of the two-spin AB spectrum versus Delta nu / J."""
    rows = []
    for ratio in (100, 50, 20, 10, 5, 3, 2, 1.5, 1.0, 0.5):
        dnu = ratio * J
        nu1 = dnu / 2.0
        nu2 = -dnu / 2.0
        lines = exact_two_spin(nu1, nu2, J)
        freqs = [line["frequency_hz"] for line in lines]
        intensities = [line["intensity"] for line in lines]
        # central reference: average of transition frequencies weighted by intensity
        weighted_center = float(np.average(freqs, weights=intensities))
        inner = intensities[1] + intensities[2] if len(intensities) >= 4 else None
        outer = intensities[0] + intensities[-1] if len(intensities) >= 4 else None
        ratio_io = inner / outer if inner is not None and outer else None
        rows.append(
            {
                "delta_nu_over_J": ratio,
                "delta_nu_hz": dnu,
                "line_frequency_hz": freqs,
                "line_intensity": intensities,
                "center_hz": weighted_center,
                "inner_to_outer_intensity": ratio_io,
            }
        )
    return rows


def main() -> None:
    results: dict[str, object] = {
        "observe_frequency_MHz": 400.0,
        "model_compounds": {},
        "pascal": {},
        "strong_coupling": {},
    }

    for slug, compound in MODEL_COMPOUNDS.items():
        lines = build_model_lines(compound)
        results["model_compounds"][slug] = {
            "name": compound["name"],
            "groups": compound["groups"],
            "lines": lines,
            "integral_areas": group_integrals(compound),
            "expected_ratio": compound["expected_ratio"],
        }
        print(f"\n{slug}: {compound['name']}")
        for group in compound["groups"]:
            lines_group = [l for l in lines if l["group"] == group["label"]]
            print(
                f"  {group['label']:>12s}  delta={group['shift']:.2f} ppm  "
                f"{MULTIPLICITY_NAMES.get(group['n'], str(group['n']))}"
                + (f"  J={group['J']:.1f} Hz" if group["n"] else "")
                + f"  ({group['protons']}H)"
            )
        print("  integral ratios:", compound["expected_ratio"])

    for n in range(1, 7):
        results["pascal"][str(n)] = {
            "multiplicity": MULTIPLICITY_NAMES[n],
            "offsets_in_J": [round(n / 2.0 - k, 2) for k in range(n + 1)],
            "raw_combinations": [math.comb(n, k) for k in range(n + 1)],
            "normalized_weights": [round(w, 6) for w in binomial_weights(n)],
        }

    J = 7.0
    series = strong_coupling_series(J)
    results["strong_coupling"] = {
        "J_hz": J,
        "series": series,
        "exact_examples": {
            "AX_ratio_50": exact_two_spin(25.0 * J, -25.0 * J, J),
            "intermediate_ratio_5": exact_two_spin(2.5 * J, -2.5 * J, J),
            "strong_ratio_1p5": exact_two_spin(0.75 * J, -0.75 * J, J),
        },
    }

    # Estimate the first-order breakdown: roof ratio deviates by >10% at what ratio?
    ratio_values = [
        (r["delta_nu_over_J"], r["inner_to_outer_intensity"])
        for r in series
        if r["inner_to_outer_intensity"]
    ]
    threshold = None
    for ratio, value in sorted(ratio_values, reverse=True):
        if value is not None and abs(value - 1.0) > 0.10:
            threshold = ratio
            break
    results["strong_coupling"]["roof_10_percent_threshold_delta_nu_over_J"] = threshold

    print("\nStrong-coupling roof series (J = 7 Hz):")
    for row in series:
        print(
            f"  Delta nu/J={row['delta_nu_over_J']:>5g}  "
            f"inner/outer={row['inner_to_outer_intensity']:.4f}"
        )
    print("largest tested Delta nu/J with >10% roofing deviation:", threshold)

    out = HERE / "nmr_analysis.json"
    out.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print(f"\nWrote {out.name}")


if __name__ == "__main__":
    main()
