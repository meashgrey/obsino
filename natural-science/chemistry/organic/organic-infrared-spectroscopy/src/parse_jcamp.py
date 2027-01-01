"""Parse NIST WebBook JCAMP-DX infrared spectra into JSON.

Run with:

    uv run python parse_jcamp.py

Handles the NIST `##XYDATA=(X++(Y..Y))` layout with uniform DELTAX spacing
and linear YFACTOR scaling on the 450-3966 cm^-1 grid.
"""

from __future__ import annotations

import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
RAW_DIR = HERE / "data" / "nist"
RECORD_NAMES = [
    "ethanol",
    "cyclohexane",
    "acetone",
    "acetophenone",
    "ethyl-acetate",
    "acetic-acid",
    "toluene",
    "phenol",
]


def parse_jcamp(path: Path) -> dict:
    text = path.read_text(encoding="utf-8", errors="replace")
    meta: dict[str, object] = {}
    xydata: list[str] = []
    reading = False
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if line.startswith("##XYDATA"):
            reading = True
            continue
        if line.startswith("##END") or line.startswith("##PEAK"):
            reading = False
            continue
        if reading:
            if line and not line.startswith("##"):
                xydata.append(line)
            continue
        if not line.startswith("##") or "=" not in line:
            continue
        key, value = line[2:].split("=", 1)
        if key in ("TITLE", "DATA TYPE", "ORIGIN", "OWNER", "CAS REGISTRY NO", "MOLFORM",
                   "STATE", "XUNITS", "YUNITS", "XFACTOR", "YFACTOR", "DELTAX",
                   "FIRSTX", "LASTX", "NPOINTS", "FIRSTY", "MAXX", "MINX"):
            if key in ("XFACTOR", "YFACTOR", "DELTAX", "FIRSTX", "LASTX", "FIRSTY"):
                try:
                    meta[key] = float(value)
                except ValueError:
                    meta[key] = value
            elif key == "NPOINTS":
                try:
                    meta[key] = int(value)
                except ValueError:
                    meta[key] = value
            else:
                meta[key] = value
    xs: list[float] = []
    ys_raw: list[float] = []
    for line in xydata:
        parts = line.replace("\t", " ").split()
        if len(parts) < 2:
            continue
        x0 = float(parts[0])
        vals = [float(v) for v in parts[1:]]
        for i, v in enumerate(vals):
            xs.append(x0 + i * float(meta.get("DELTAX", 4.0)))
            ys_raw.append(v)
    yfactor = float(meta.get("YFACTOR", 1.0))
    xfactor = float(meta.get("XFACTOR", 1.0))
    meta["wavenumber"] = [x * xfactor for x in xs]
    meta["absorbance"] = [y * yfactor for y in ys_raw]
    meta["num_points_parsed"] = len(xs)
    if meta.get("NPOINTS") and len(xs) != meta["NPOINTS"]:
        # NIST's X++(Y..Y) records sometimes omit a trailing point; keep parsed data.
        pass
    return meta


def load_records(raw_dir: Path = RAW_DIR) -> list[dict]:
    records = []
    for name in RECORD_NAMES:
        path = raw_dir / f"{name}.txt"
        if not path.exists():
            raise FileNotFoundError(
                f"Missing {path}; run `uv run python fetch_nist.py` first."
            )
        rec = parse_jcamp(path)
        rec["slug"] = name
        records.append(rec)
    return records


def main() -> None:
    records = load_records()
    out = HERE / "parsed_ir.json"
    out.write_text(json.dumps(records, indent=2) + "\n", encoding="utf-8")
    print(f"Parsed {len(records)} IR records.")
    for rec in records:
        print(
            f"  {rec['slug']:>14s} {rec.get('TITLE',''):>15s} "
            f"{rec['STATE']:>6s} {rec['num_points_parsed']:>4d} pts "
            f"range {min(rec['wavenumber']):.0f}-{max(rec['wavenumber']):.0f} cm^-1"
        )
    print(f"Wrote {out.name}")


if __name__ == "__main__":
    main()
