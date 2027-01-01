"""Download the NIST WebBook gas-phase IR JCAMP-DX records used in this leaf.

Run from this directory with:

    uv run python fetch_nist.py

The NIST Chemistry WebBook (SRD 69) records are public reference spectra.
Raw records are stored under data/nist/ and are not committed to git; this
script makes the local experimental dataset reproducible.
"""

from __future__ import annotations

import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE / "data" / "nist"
OUT.mkdir(parents=True, exist_ok=True)

RECORDS = {
    "ethanol": "C64175",
    "cyclohexane": "C110827",
    "acetone": "C67641",
    "acetophenone": "C98862",
    "ethyl-acetate": "C141786",
    "acetic-acid": "C64197",
    "toluene": "C108883",
    "phenol": "C108952",
}


def main() -> None:
    for name, cas in RECORDS.items():
        target = OUT / f"{name}.txt"
        if target.exists() and target.stat().st_size > 1000:
            continue
        url = f"https://webbook.nist.gov/cgi/cbook.cgi?JCAMP={cas}&Index=0&Type=IR"
        req = urllib.request.Request(url, headers={"User-Agent": "obsino-ir-study/0.1"})
        with urllib.request.urlopen(req, timeout=30) as response:
            data = response.read()
        if b"Spectrum not found" in data or len(data) < 1000:
            raise RuntimeError(f"NIST WebBook IR record unavailable for {name} ({cas})")
        target.write_bytes(data)
        print("downloaded", target.name)
    print("Dataset ready in", OUT)


if __name__ == "__main__":
    main()
