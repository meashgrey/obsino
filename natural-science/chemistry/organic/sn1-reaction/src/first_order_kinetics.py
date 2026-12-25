"""First-order kinetics check for an SN1 solvolysis.

The script is an illustrative check of the integrated first-order rate law and
half-life scaling, not a fit to measured laboratory data.
"""

from __future__ import annotations

import math


def concentration(rate_constant: float, initial: float, time: float) -> float:
    """Remaining substrate concentration for A -> products."""
    return initial * math.exp(-rate_constant * time)


def half_life(rate_constant: float) -> float:
    """Half-life of a first-order reaction, independent of initial concentration."""
    return math.log(2.0) / rate_constant


def main() -> None:
    k = 0.001  # s^-1, illustrative only
    t_half = half_life(k)
    print(f"k={k:.4f} s^-1  t1/2={t_half:.1f} s")
    for c0 in (0.10, 0.05, 0.025):
        remaining = concentration(k, c0, t_half)
        print(f"c0={c0:.3f} M  [A] at t1/2={remaining:.4f} M")
        assert abs(remaining - c0 / 2) < 1e-12

    assert abs(half_life(k) - half_life(k)) < 1e-15
    assert abs(half_life(2 * k) - half_life(k) / 2) < 1e-15
    print("OK: half-life is independent of initial concentration")


if __name__ == "__main__":
    main()
