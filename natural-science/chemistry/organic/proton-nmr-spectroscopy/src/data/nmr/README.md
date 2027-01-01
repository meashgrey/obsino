# Real 1H NMR records

These four processed 1H NMR records are copied from the open `cheminfo/nmrium`
repository (MIT License, Copyright (c) 2021 ChemInfo):

- `ethylbenzene-1h.jdx` — public/data/ethylbenzene/1h.jdx (400 MHz, DMSO-d6)
- `ethyl-vinyl-ether-1h.jdx` — public/data/ethylvinylether/1h.jdx (400 MHz, DMSO-d6)
- `aspirin-1h.dx` — public/data/50-78-2/1h.dx, spectrum block (300 MHz, CDCl3)
- `boc-alanine-1h.jdx` — public/data/BocAA/1h.jdx (400 MHz, DMSO-d6)

Source: https://github.com/cheminfo/nmrium (main branch).
The raw files are included for offline reproducibility; `parse_real_nmr.py`
reconstructs the Bruker ppm axis and `make_figures.py` plots the spectra.
