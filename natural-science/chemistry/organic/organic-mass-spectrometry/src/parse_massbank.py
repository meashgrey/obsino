"""Parse raw MassBank text records into structured JSON.

Run from this directory with:

    uv run python parse_massbank.py

Reads every `*.txt` record under `data/massbank/` and writes
`parsed_spectra.json` with metadata and peak lists. No external service is
required; the raw records are vendored in this leaf.
"""

from __future__ import annotations

import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
RAW_DIR = HERE / "data" / "massbank"


def parse_record(path: Path) -> dict:
    """Parse one MassBank record with a small, explicit line parser."""
    lines = path.read_text(encoding="utf-8").splitlines()
    meta: dict[str, object] = {
        "file": path.name,
        "names": [],
        "links": {},
    }
    peaks: list[dict[str, float]] = []
    in_peaks = False
    for line in lines:
        line = line.rstrip()
        if line.startswith("PK$PEAK:"):
            in_peaks = True
            continue
        if in_peaks:
            if line.startswith("//") or not line.strip():
                if line.startswith("//"):
                    in_peaks = False
                continue
            parts = line.split()
            if len(parts) >= 3:
                peaks.append(
                    {
                        "mz": float(parts[0]),
                        "intensity": float(parts[1]),
                        "rel_int": float(parts[2]),
                    }
                )
            continue
        if line.startswith("//"):
            continue
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        key = key.strip()
        value = value.strip()
        if key == "CH$NAME":
            meta["names"].append(value)
        elif key == "AC$MASS_SPECTROMETRY":
            subkey, rest = value.split(None, 1)
            meta["AC$MASS_SPECTROMETRY: " + subkey] = rest
        elif key.startswith("CH$LINK:"):
            parts = value.split(None, 1)
            if len(parts) == 2:
                meta["links"][parts[0]] = parts[1]
        elif key in ("PK$SPLASH", "PK$NUM_PEAK"):
            meta[key] = value
        elif key not in meta:
            meta[key] = value
    meta["peaks"] = peaks
    meta["nominal_mz"] = [int(round(p["mz"])) for p in peaks]
    return meta


def load_records(raw_dir: Path = RAW_DIR) -> list[dict]:
    paths = sorted(raw_dir.glob("*.txt"))
    if not paths:
        raise FileNotFoundError(f"No MassBank records found in {raw_dir}")
    return [parse_record(path) for path in paths]


def main() -> None:
    records = load_records()
    short = []
    for rec in records:
        short.append(
            {
                "accession": rec.get("ACCESSION"),
                "title": rec.get("RECORD_TITLE"),
                "names": rec["names"],
                "formula": rec.get("CH$FORMULA"),
                "exact_mass": float(rec.get("CH$EXACT_MASS", "nan")),
                "smiles": rec.get("CH$SMILES"),
                "inchi": rec.get("CH$IUPAC"),
                "instrument": rec.get("AC$INSTRUMENT"),
                "instrument_type": rec.get("AC$INSTRUMENT_TYPE"),
                "ionization_energy": rec.get("AC$MASS_SPECTROMETRY: IONIZATION_ENERGY"),
                "ion_mode": rec.get("AC$MASS_SPECTROMETRY: ION_MODE"),
                "authors": rec.get("AUTHORS"),
                "license": rec.get("LICENSE"),
                "splash": rec.get("PK$SPLASH"),
                "num_peaks": len(rec["peaks"]),
                "peaks": rec["peaks"],
            }
        )
    out = HERE / "parsed_spectra.json"
    out.write_text(json.dumps(short, indent=2) + "\n", encoding="utf-8")
    print(
        f"Parsed {len(records)} records with {sum(x['num_peaks'] for x in short)} peaks."
    )
    print(f"Wrote {out.name}")


if __name__ == "__main__":
    main()
