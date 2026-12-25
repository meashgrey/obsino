"""Run every FNV-1a statistical experiment and refresh figures and results.

Run from the leaf root with uv:

    uv run --directory src python -m viz.run_experiments
"""

from __future__ import annotations

from .core import verify_vectors
from .experiments import (
    a1_ablation,
    a2_linearity,
    a3_diffusion,
    b1_odd_multiplier,
    b2_multiplier_shape,
    b3_primality,
    b4_offset_basis,
    c1_low_bits,
    c2_buckets,
    c3_length_avalanche,
)


def main() -> None:
    verify_vectors()
    mods = [
        ("a1", a1_ablation),
        ("a2", a2_linearity),
        ("a3", a3_diffusion),
        ("b1", b1_odd_multiplier),
        ("b2", b2_multiplier_shape),
        ("b3", b3_primality),
        ("b4", b4_offset_basis),
        ("c1", c1_low_bits),
        ("c2", c2_buckets),
        ("c3", c3_length_avalanche),
    ]
    for key, mod in mods:
        print(f"running {key}: {mod.__name__}")
        mod.run()
    print("OK: FNV-1a known-answer vectors verified and experiments regenerated")


if __name__ == "__main__":
    main()
