"""Second-order kinetics check for an equal-concentration SN2 reaction.

The script is an illustrative check of the integrated rate law and half-life
scaling, not a fit to measured laboratory data.
"""

from __future__ import annotations


def concentration(rate_constant: float, initial: float, time: float) -> float:
    """Remaining concentration for A + B -> products with [A]0 = [B]0."""
    return initial / (1.0 + rate_constant * initial * time)


def half_life(rate_constant: float, initial: float) -> float:
    """Half-life of a second-order reaction with equal initial concentrations."""
    return 1.0 / (rate_constant * initial)


def main() -> None:
    k = 0.010  # M^-1 s^-1, illustrative only
    for c0 in (0.10, 0.05, 0.025):
        t_half = half_life(k, c0)
        remaining = concentration(k, c0, t_half)
        print(f"c0={c0:.3f} M  t1/2={t_half:.1f} s  [A] at t1/2={remaining:.4f} M")
        assert abs(remaining - c0 / 2) < 1e-12

    base = half_life(k, 0.10)
    assert abs(half_life(k, 0.05) - 2 * base) < 1e-12
    print("OK: doubling the concentration halves the half-life")


if __name__ == "__main__":
    main()
