"""A2: GF(2) linearity, Walsh bias and algebraic degree.

For 1-byte inputs (8 variables) and 2-byte inputs (16 variables) we compute
each of the 64 output bits exactly over the whole domain. This separates:
  - XOR-only: every output bit is affine (degree <= 1, linearity score 1)
  - FNV-1a: carries in the odd multiply create nonlinearity; degree grows
    with the output bit position and saturates.
"""

from __future__ import annotations

import numpy as np

from viz.core import (
    add_only,
    algebraic_degree,
    boolean_linearity_score,
    fnv1,
    fnv1a,
    fwht_boolean,
    mobius_transform,
    mul_add,
    xor_only,
)
from viz.io import save_json
from viz.style import (
    BLUE,
    FG,
    GOLD,
    GREEN,
    MUTED,
    PURPLE,
    RED,
    YELLOW,
    new_figure,
    save_svg,
    style_axes,
    styled,
)

VARIANTS = [
    ("xor-only", xor_only, BLUE),
    ("add-only", add_only, PURPLE),
    ("mul-add", mul_add, GREEN),
    ("FNV-1", fnv1, GOLD),
    ("FNV-1a", fnv1a, YELLOW),
    ("fnv1a-p33", lambda data, **kw: fnv1a(data, prime=33, **kw), RED),
]


def domain_outputs(fn, n_bytes: int) -> np.ndarray:
    n = 1 << (8 * n_bytes)
    out = np.empty(n, dtype=np.uint64)
    if n_bytes == 1:
        for b0 in range(256):
            out[b0] = fn(bytes((b0,)))
    else:
        for b0 in range(256):
            for b1 in range(256):
                out[(b0 << 8) | b1] = fn(bytes((b0, b1)))
    return out


def output_bit_truth(outputs: np.ndarray, bit: int) -> np.ndarray:
    return ((outputs >> np.uint64(bit)) & np.uint64(1)).astype(np.uint8)


def random_reference(n_vars: int, trials: int = 24, seed: int = 11) -> dict:
    rng = np.random.default_rng(seed)
    n = 1 << n_vars
    scores = []
    for _ in range(trials):
        truth = rng.integers(0, 2, size=n, dtype=np.uint8)
        scores.append(boolean_linearity_score(truth))
    return {"median": float(np.median(scores)), "q10": float(np.quantile(scores, 0.1)), "q90": float(np.quantile(scores, 0.9))}


def analyze_domain(n_bytes: int) -> dict:
    n_vars = 8 * n_bytes
    result = {"n_bytes": n_bytes, "n_vars": n_vars}
    for key, fn, _ in VARIANTS:
        outputs = domain_outputs(fn, n_bytes)
        scores = np.empty(64)
        degrees = np.empty(64, dtype=int)
        for bit in range(64):
            truth = output_bit_truth(outputs, bit)
            scores[bit] = boolean_linearity_score(truth)
            degrees[bit] = algebraic_degree(truth, n_vars)
        result[key] = {
            "linearity": scores.tolist(),
            "degree": degrees.tolist(),
            "mean_linearity": float(scores.mean()),
            "max_linearity": float(scores.max()),
            "mean_degree": float(degrees.mean()),
            "max_degree": int(degrees.max()),
        }
    result["random_reference"] = random_reference(n_vars)
    return result


def run() -> dict:
    one = analyze_domain(1)
    two = analyze_domain(2)
    out = {"one_byte": one, "two_byte": two}

    with styled():
        # ---- Figure 1: linearity score per output bit ---------------------
        fig, axs = new_figure(1, 2, figsize=(12.0, 4.4))
        for ax, domain, title, ref_label in [
            (axs[0], one, "1-byte domain ($2^8$ inputs, 8 variables)", "random Boolean $q_{10}$-$q_{90}$"),
            (axs[1], two, "2-byte domain ($2^{16}$ inputs, 16 variables)", "random Boolean $q_{10}$-$q_{90}$"),
        ]:
            style_axes(ax, "y")
            ax.set_yscale("log")
            ref = domain["random_reference"]
            ax.axhspan(ref["q10"], ref["q90"], color=MUTED, alpha=0.18, lw=0)
            ax.axhline(ref["median"], color=MUTED, lw=1.0, ls="--")
            ax.text(63.5, ref["median"] * 1.25, ref_label, ha="right", va="bottom", color=MUTED, fontsize=8.5)
            for key, fn, color in VARIANTS:
                scores = np.array(domain[key]["linearity"])
                ax.plot(np.arange(64), scores, color=color, lw=1.7, label=key)
            ax.set_ylim(5e-3 if domain["n_vars"] == 16 else 1e-2, 2.0)
            ax.set_xlim(-1, 65)
            ax.set_xlabel("output bit $j$")
            ax.set_ylabel(r"max Walsh bias $\max_a |\mathbb{E}[(-1)^{f(x)+a\cdot x}]|$")
            ax.set_title(title)
        axs[0].legend(loc="lower right", ncol=2, fontsize=8)
        fig.suptitle(
            "A2. Linearity under GF(2): XOR-only is affine; odd multiplication adds carries",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "A2_linearity")

        # ---- Figure 2: algebraic degree per output bit --------------------
        fig, axs = new_figure(1, 2, figsize=(12.0, 4.2))
        for ax, domain, title in [
            (axs[0], one, "1-byte domain: algebraic degree per output bit"),
            (axs[1], two, "2-byte domain: algebraic degree per output bit"),
        ]:
            style_axes(ax, "y")
            for key, fn, color in VARIANTS:
                deg = np.array(domain[key]["degree"])
                ax.plot(np.arange(64), deg, color=color, lw=1.6, marker="o", ms=2.2, alpha=0.9, label=key)
            ax.set_xlim(-1, 65)
            ax.set_ylim(0, domain["n_vars"] + 1)
            ax.set_xlabel("output bit $j$")
            ax.set_ylabel("algebraic degree over GF(2)")
            ax.set_title(title)
        handles, labels = axs[0].get_legend_handles_labels()
        fig.legend(
            handles,
            labels,
            loc="lower center",
            bbox_to_anchor=(0.5, -0.06),
            ncol=6,
            fontsize=8.2,
            columnspacing=1.1,
            handlelength=1.5,
        )
        fig.suptitle(
            "A2. Carry chains raise the algebraic degree; XOR/ADD alone stay degree 1",
            fontsize=13,
            y=1.02,
        )
        save_svg(fig, "A2_algebraic_degree")

    save_json("a2_linearity", out)
    return out


if __name__ == "__main__":
    run()
