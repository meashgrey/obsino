"""Parse real 1H NMR spectra from the open cheminfo/nmrium data repository.

Run with:

    uv sync
    uv run python parse_real_nmr.py

The four raw JCAMP-DX/Bruker NTUPLES records are stored in data/nmr/.
Each record is parsed with the `jcamp` library for the compressed DIF/DUP
values; the Bruker frequency axis is converted to ppm with

    ppm = point_index * FACTOR / observe_frequency + OFFSET - SW

which is the standard linear Bruker ppm-axis reconstruction for these records.
"""

from __future__ import annotations

import json
from pathlib import Path

import numpy as np
from jcamp import parse as jcamp_parse
from scipy.signal import find_peaks, savgol_filter

HERE = Path(__file__).resolve().parent
RAW_DIR = HERE / "data" / "nmr"

RECORDS = {
    "ethylbenzene": {
        "file": "ethylbenzene-1h.jdx",
        "title": "ethylbenzene",
        "solvent": "DMSO-d6",
        "frequency_MHz": 400.082470657773,
        "origin": "cheminfo/nmrium public/data/ethylbenzene/1h.jdx",
        "expected_signals": [
            {"shift_ppm": 1.19, "assignment": "CH3 triplet (3H); J ~7 Hz"},
            {"shift_ppm": 2.61, "assignment": "CH2 quartet (2H); J ~7 Hz"},
            {"shift_ppm": 7.2, "assignment": "aromatic multiplet (5H)"},
        ],
    },
    "ethyl-vinyl-ether": {
        "file": "ethyl-vinyl-ether-1h.jdx",
        "title": "ethyl vinyl ether",
        "solvent": "DMSO-d6",
        "frequency_MHz": 400.112,
        "origin": "cheminfo/nmrium public/data/ethylvinylether/1h.jdx",
        "expected_signals": [
            {"shift_ppm": 1.31, "assignment": "CH3 triplet (3H); J ~7 Hz"},
            {"shift_ppm": 3.76, "assignment": "OCH2 quartet (2H); J ~7 Hz"},
            {"shift_ppm": 4.01, "assignment": "terminal vinyl CH2 (1H, dd)"},
            {"shift_ppm": 6.45, "assignment": "vinyl CH (1H, dd)"},
        ],
    },
    "aspirin": {
        "file": "aspirin-1h.dx",
        "title": "aspirin (acetylsalicylic acid)",
        "solvent": "CDCl3",
        "frequency_MHz": 300.132250975,
        "origin": "cheminfo/nmrium public/data/50-78-2/1h.dx (second block, NMR SPECTRUM)",
        "expected_signals": [
            {"shift_ppm": 2.29, "assignment": "acetyl CH3 singlet (3H)"},
            {
                "shift_ppm": 7.1,
                "assignment": "aromatic CH multiplets (4H) between 7.1 and 8.3 ppm",
            },
        ],
    },
    "boc-alanine": {
        "file": "boc-alanine-1h.jdx",
        "title": "N-Boc-L-alanine",
        "solvent": "DMSO-d6",
        "frequency_MHz": 400.1388,
        "origin": "cheminfo/nmrium public/data/BocAA/1h.jdx",
        "expected_signals": [
            {
                "shift_ppm": 1.38,
                "assignment": "Boc tBu (9H) + alanine CH3 (3H) overlapping",
            },
            {"shift_ppm": 3.79, "assignment": "alanine CH (1H, q-like)"},
            {"shift_ppm": 6.85, "assignment": "carbamate NH (1H, broad)"},
            {"shift_ppm": 12.41, "assignment": "carboxylic acid COOH (1H, broad)"},
        ],
    },
}


def _spectrum_block_lines(path: Path) -> list[str]:
    lines = path.read_text(encoding="utf-8", errors="ignore").splitlines()
    if path.name.endswith("aspirin-1h.dx"):
        # The linked JCAMP has an FID block followed by the processed 1H spectrum block.
        idx = next(
            i
            for i, line in enumerate(lines)
            if line.strip().startswith("##DATA TYPE= NMR SPECTRUM")
        )
        j = idx - 1
        while j >= 0 and not lines[j].startswith("##TITLE"):
            j -= 1
        lines = lines[j:]
    return lines


def parse_record(path: Path) -> dict:
    lines = _spectrum_block_lines(path)
    meta: dict[str, str] = {}
    for line in lines:
        if not line.startswith("##"):
            continue
        text = line[2:]
        if "$$" in text:
            text = text.split("$$")[0]
        if "=" in text:
            key, value = text.split("=", 1)
            meta[key.strip()] = value.strip()

    start = (
        next(
            i
            for i, line in enumerate(lines)
            if line.strip().startswith("##DATA TABLE=") and "R..R" in line
        )
        + 1
    )
    y: list[float] = []
    indices: list[int] = []
    for line in lines[start:]:
        text = line.strip()
        if "$$" in text:
            text = text.split("$$")[0].strip()
        if text.startswith("##") or not text:
            if text.startswith("##PAGE") or text.startswith("##END"):
                break
            continue
        values = jcamp_parse(text)
        x_index = int(values[0])
        new_y = values[1:] if not y else values[2:]
        indices.extend(range(x_index, x_index - len(new_y), -1))
        y.extend(new_y)

    factor = float(meta["FACTOR"].split(",")[0])
    observe = float(meta[".OBSERVE FREQUENCY"])
    sw = float(meta["$SW"])
    offset = float(meta["$OFFSET"])
    index_arr = np.asarray(indices, dtype=float)
    y_arr = np.asarray(y, dtype=float)
    ppm = index_arr * factor / observe + offset - sw
    # sort by increasing ppm
    order = np.argsort(ppm)
    ppm = ppm[order]
    y_arr = y_arr[order]
    return {
        "meta": meta,
        "ppm": ppm,
        "intensity": y_arr,
        "factor": factor,
        "observe_MHz": observe,
        "SW_ppm": sw,
        "OFFSET_ppm": offset,
        "solvent": meta.get(".SOLVENT NAME") or meta.get("$SOLVENT", ""),
    }


def peak_list(
    ppm: np.ndarray, intensity: np.ndarray, max_peaks: int = 12
) -> list[dict]:
    # resample to a fine uniform grid for smoothing and peak picking
    grid = np.linspace(ppm.min(), ppm.max(), 12000)
    y = np.interp(grid, ppm, intensity)
    y = y / np.max(y) * 100.0
    ys = savgol_filter(y, 25, 2)
    peaks, _ = find_peaks(ys, prominence=2.0, height=3.0, distance=25)
    order = peaks[np.argsort(ys[peaks])[::-1]][:max_peaks]
    return [
        {"ppm": round(float(grid[i]), 3), "intensity": round(float(ys[i]), 2)}
        for i in sorted(order)
    ]


def main() -> None:
    results: dict[str, object] = {}
    for slug, spec in RECORDS.items():
        path = RAW_DIR / spec["file"]
        if not path.exists():
            raise FileNotFoundError(f"Missing {path}")
        parsed = parse_record(path)
        peaks = peak_list(parsed["ppm"], parsed["intensity"])
        results[slug] = {
            **{k: v for k, v in spec.items() if k != "file"},
            "file": spec["file"],
            "detected_solvent": parsed["solvent"],
            "SW_ppm": parsed["SW_ppm"],
            "OFFSET_ppm": parsed["OFFSET_ppm"],
            "n_points": len(parsed["ppm"]),
            "ppm_min": round(float(parsed["ppm"].min()), 3),
            "ppm_max": round(float(parsed["ppm"].max()), 3),
            "observed_peaks": peaks,
        }
        print(
            f"{slug:>16s}: {len(parsed['ppm']):5d} pts, "
            f"ppm [{parsed['ppm'].min():.2f}, {parsed['ppm'].max():.2f}], "
            f"solvent={parsed['solvent']}"
        )
        print(
            "  top peaks:",
            ", ".join(f"{p['ppm']:.2f}({p['intensity']:.0f})" for p in peaks),
        )
    out = HERE / "real_nmr_peaks.json"
    out.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {out.name}")


if __name__ == "__main__":
    main()
