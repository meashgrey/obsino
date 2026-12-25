"""Run every FNV-1a statistical experiment and refresh report/REPORT.md."""

from __future__ import annotations

from pathlib import Path

from .core import FNV_PRIME, OFFSET_BASIS, popcount, verify_vectors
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

ROOT = Path(__file__).resolve().parents[2]
FIG = "../figures/fnv1a"


def f(x, n=3):
    return f"{float(x):.{n}f}"


def run_all() -> dict:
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
    return {key: mod.run() for key, mod in mods}


def build_markdown(r: dict) -> str:
    a1, a2, a3 = r["a1"], r["a2"], r["a3"]
    b1, b2, b3, b4 = r["b1"], r["b2"], r["b3"], r["b4"]
    c1, c2, c3 = r["c1"], r["c2"], r["c3"]
    L = []
    L.append("# FNV-1a statistical report (Markdown companion)\n")
    L.append(
        "The primary formatted report is `report/hash-function-fnv1a.pdf` "
        "(Typst, English, black background). Figures are under "
        "`figures/fnv1a/`; raw metrics under `results/fnv1a/`. The Python model "
        "is checked against the five known-answer vectors before running.\n"
    )
    L.append(
        f"`offset basis = {hex(OFFSET_BASIS)}`, `FNV prime = {hex(FNV_PRIME)}`, "
        f"`bit_length(p) = {FNV_PRIME.bit_length()}`, `popcount(p) = {popcount(FNV_PRIME)}`.\n"
    )

    def img(name, caption):
        L.append(f"![{caption}]({FIG}/{name}.svg)\n")

    L.append("## A1. Operation ablation\n")
    img("A1_ablation_heatmaps", "A1 avalanche matrices")
    img("A1_operation_summary", "A1 summary")
    L.append("| Variant | mean avalanche | order-collision rate |")
    L.append("| --- | ---: | ---: |")
    for key in a1["variant_order"]:
        s = a1["variants"][key]
        L.append(f"| {key} | {f(s['overall'])} | {f(s['order_collision_rate'])} |")
    L.append(
        "\nXOR-only and Add-only are commutative, with order-collision rate "
        "`1.000`, affine/low-diffusion matrices; inserting multiplication "
        "breaks commutativity and introduces carries.\n"
    )

    L.append("## A2. GF(2) linearity and algebraic degree\n")
    img("A2_linearity", "A2 linearity")
    img("A2_algebraic_degree", "A2 algebraic degree")
    L.append("| Variant | 1B linearity | 1B degree | 2B linearity | 2B degree |")
    L.append("| --- | ---: | ---: | ---: | ---: |")
    for key in ["xor-only", "add-only", "mul-add", "FNV-1", "FNV-1a", "fnv1a-p33"]:
        o, t = a2["one_byte"][key], a2["two_byte"][key]
        L.append(
            f"| {key} | {f(o['mean_linearity'])} | {f(o['mean_degree'],2)} | "
            f"{f(t['mean_linearity'])} | {f(t['mean_degree'],2)} |"
        )
    L.append(
        f"\nRandom Boolean references: 8-variable median linearity "
        f"`{f(a2['one_byte']['random_reference']['median'])}`, "
        f"16-variable median `{f(a2['two_byte']['random_reference']['median'])}`.\n"
    )

    L.append("## A3. Diffusion, final-byte weakness, order\n")
    img("A3_last_byte_weakness", "A3 last byte weakness")
    img("A3_multiply_diffusion", "A3 multiply diffusion")
    L.append(
        f"- FNV-1a first-byte bit flips change on average "
        f"`{f(a3['fnv1a_diff_popcount']['first_mean'],2)}` output bits; final-byte "
        f"flips only `{f(a3['fnv1a_diff_popcount']['last_mean'],2)}` (ideal 32).\n"
        f"- Overall avalanche: FNV-1 `{f(a3['variants']['FNV-1']['overall'])}`, "
        f"FNV-1a `{f(a3['variants']['FNV-1a']['overall'])}`, with splitmix64 "
        f"finalizer `{f(a3['variants']['FNV-1a + finalizer']['overall'])}`.\n"
    )

    L.append("## B1. Odd multiplier constraint\n")
    img("B1_odd_multiplier", "B1 odd multiplier")
    L.append(
        f"- `gcd(p, 2^64) = {b1['gcd_odd']}`, inverse `{b1['inverse_odd']}`, "
        f"verifies: `{b1['inverse_odd_verifies']}`.\n"
        f"- Even `p-1` has kernel `{b1['gcd_even']}` and pins output bit 0 to 0 "
        f"(maximum bit bias `{f(b1['max_bias_even'])}`).\n"
    )

    L.append("## B2. Multiplier bit length and popcount\n")
    img("B2_multiplier_avalanche_by_length", "B2 multiplier avalanche by length")
    img("B2_multiplier_cost_vs_diffusion", "B2 multiplier cost vs diffusion")
    L.append("| Multiplier | popcount | bits | 2-byte avalanche | 8-byte avalanche |")
    L.append("| --- | ---: | ---: | ---: | ---: |")
    for row in b2["params"]:
        L.append(
            f"| {row['label']} | {row['popcount']} | {row['bit_length']} | "
            f"{f(row['avalanche_len2'])} | {f(row['avalanche_len8'])} |"
        )
    L.append(
        "\nFNV prime has popcount 7 and is sparse compared with random 41-bit "
        "odd integers (mean popcount 21.6); it is cheap but has weaker "
        "per-round diffusion.\n"
    )

    L.append("## B3. Primality: matched prime/composite pairs\n")
    img("B3_prime_vs_composite", "B3 prime vs composite")
    L.append(
        f"- 24 pairs, same low 12 bits, weight 7, 41 bits.\n"
        f"- 4-byte avalanche: prime `{f(b3['mean_prime_avalanche'])}` vs composite "
        f"`{f(b3['mean_composite_avalanche'])}`, paired Wilcoxon "
        f"`p = {f(b3['paired_wilcoxon_p_avalanche'])}`.\n"
        f"- Low-10-bit bucket chi-square paired differences all zero: "
        f"`{b3['chi2_identical_for_matched_low10']}`.\n"
    )

    L.append("## B4. Offset basis\n")
    img("B4_offset_basis", "B4 offset basis")
    pr = b4["prefix_zero_collision_rate"]
    L.append(
        f"- Leading-zero collision rate: seed 0 = `{f(pr['seed = 0'])}`, "
        f"seed 1 = `{f(pr['seed = 1'])}`, FNV offset basis = "
        f"`{f(pr['offset basis'])}`.\n"
        f"- Across 34 non-zero seeds, 4-byte avalanche median "
        f"`{f(b4['avalanche_quantiles']['median'])}` (q10-q90 "
        f"`{f(b4['avalanche_quantiles']['q10'])}`-"
        f"`{f(b4['avalanche_quantiles']['q90'])}`); FNV basis "
        f"`{f(b4['offset_basis']['avalanche_len4'])}` is ordinary.\n"
    )

    L.append("## C1. Low-bit structure\n")
    img("C1_low_bit_structure", "C1 low bit structure")
    L.append(
        f"- Exact LSB parity law verified on all 2-byte inputs: "
        f"`{f(c1['parity_law_fraction_two_byte_domain'])}`.\n"
        f"- Flipping a byte LSB toggles output bit 0 with probability "
        f"`{f(c1['lsb_flip_toggles_bit0'])}`; any other input bit: "
        f"`{f(c1['non_lsb_flip_toggles_bit0'])}`; random input-bit flip rate "
        f"`{f(c1['bit0_rate_random_input_flip'])} = 8/64`.\n"
    )

    L.append("## C2. Bucket reduction and birthday collisions\n")
    img("C2_bucket_strategies", "C2 bucket strategies")
    img("C2_birthday_collision", "C2 birthday collision")
    L.append("| Family | Strategy | chi2/df | max load | empty |")
    L.append("| --- | --- | ---: | ---: | ---: |")
    for fam, row in c2["families"].items():
        for strat in ["low10", "high10", "prime 1009", "finalizer + low10"]:
            s = row[strat]
            L.append(
                f"| {fam} | {strat} | {f(s['chi2_per_df'])} | {s['max_load']} | {s['empty_buckets']} |"
            )
    bd = c2["birthday"]
    L.append(
        f"\nAt n=64, m=1024: birthday `{f(bd['sequential_low10']['exact'][-1])}`; "
        f"sequential low10 `{f(bd['sequential_low10']['empirical'][-1])}`, "
        f"finalized `{f(bd['sequential_finalized']['empirical'][-1])}`, "
        f"random keys `{f(bd['random_keys_low10']['empirical'][-1])}`.\n"
    )

    L.append("## C3. Avalanche vs message length\n")
    img("C3_avalanche_vs_length", "C3 avalanche vs length")
    lens = c3["lengths"]
    for key in ["FNV-1", "FNV-1a", "FNV-1a + finalizer"]:
        picks = {l: v for l, v in zip(lens, c3["variants"][key]["mean"])}
        L.append(
            f"- {key}: len 1 = `{f(picks[1])}`, len 4 = `{f(picks[4])}`, "
            f"len 8 = `{f(picks[8])}`, len 64 = `{f(picks[64])}`."
        )
    L.append(
        "\nSee `report/hash-function-fnv1a.pdf` for the full typographic report, "
        "definitions, proofs, and analysis.\n"
    )
    return "\n".join(L)


def main() -> None:
    results = run_all()
    path = ROOT / "report" / "REPORT.md"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(build_markdown(results))
    print(f"wrote {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
