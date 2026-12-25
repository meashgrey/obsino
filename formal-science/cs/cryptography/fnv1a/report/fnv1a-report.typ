// Cryptography/hash-function report: statistical anatomy of FNV-1a.
// Leaf node: formal-science/cs/cryptography/fnv1a

#let meta = yaml("../keywords.yaml")

#set document(title: meta.title, author: "AshGrey")
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"), lang: "en", size: 10.5pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.")
#show heading: set text(font: ("Libertinus Sans", "Noto Sans CJK SC"))
#show math.equation: set text(font: "Libertinus Math")
#show math.equation.where(block: true): it => block(width: 100%, align(center, it))
#show raw: set text(font: ("Cascadia Code", "Noto Sans Mono CJK SC"))
#show raw.where(block: true): set text(size: 0.85em)
#show raw.where(block: false): set text(fill: orange)
#show link: set text(fill: blue)
#show figure: it => block(width: 100%, align(center, it))
#set table(inset: 4pt, stroke: 0.4pt + luma(190))

#let blue = rgb("#1f6fb2")
#let callout(body) = block(
  width: 100%,
  fill: luma(246),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
  body,
)

#align(center)[
  #text(size: 1.5em, weight: "bold")[#meta.title]
  #v(0.2em)
  #text(fill: gray)[Object: #meta.object · Topic: #meta.topic]
]
#v(0.3em)

#block(width: 100%, fill: luma(246), inset: (x: 10pt, y: 6pt), radius: 2pt)[
  *Keywords:* #meta.keywords.join("; ")
]

#callout[
  *Abstract.* FNV-1a is a widely used non-cryptographic 64-bit hash function
  defined by $h_0 = c$ and $h_i = p (h_(i-1) op("XOR") b_i) mod 2^64$, with a
  fixed offset basis $c$ and an odd prime $p$. Ten reproducible experiments
  isolate its statistical and algebraic mechanisms: operation ablation, Boolean
  linearity and algebraic degree, bit diffusion, multiplicative algebra, paired
  primality controls, seed ensembles, bucket uniformity, birthday collisions,
  and length saturation. The experiments show that XOR supplies GF(2)-linear
  input mixing; multiplication by an odd constant is a triangular automorphism
  of $ZZ / 2^64 ZZ$ whose carries create nonlinearity and upward diffusion;
  XOR-before-multiply is essential for final-byte diffusion; the FNV prime is a
  sparse 41-bit multiplier; primality is not required modulo $2^64$; and the
  offset basis only needs to be non-zero.
]

= Definition and scope

For a byte string $m = (b_1, ..., b_L) in {0, ..., 255}^L$, FNV-1a keeps a
64-bit state initialized to $c$ and processes each byte with

$ h_0 = c, quad h_i = p dot (h_(i-1) op("XOR") b_i) mod 2^64, quad H(m) = h_L . $

The standard 64-bit constants are

$ c = op("0xcbf29ce484222325") = op("14695981039346656037"), $
$ p = op("0x100000001b3") = 2^40 + 2^8 + 179 = op("1099511628211"). $

This report asks three questions:

+ *Why these operations?* What statistically distinguishes XOR and
  multiplication, and why apply XOR before multiplication rather than after?
+ *Why these constants?* Which properties of the multiplier and offset basis
  follow from algebra, and which are conventions or cost-diffusion trade-offs?
+ *What are the statistical consequences?* Where does FNV-1a deviate from a
  uniform random function, and how does bucket extraction interact with those
  deviations?

#callout[
  *Reproducibility.* All experiments are implemented in `src/viz/` and are
  deterministic. The Python model is checked against five known-answer vectors
  before any experiment runs, including
  $op("FNV-1a")("abc") = op("0xe71fa2190541574b")$. Run
  `uv run --directory src python -m viz.run_experiments` from the leaf root to
  regenerate every figure and JSON file.
]

= Why XOR and multiply: operation ablation

The first experiment compares variants that keep only one or both operations:

#table(
  columns: (auto, auto, auto),
  align: center,
  table.header([*Variant*], [*Mean avalanche*], [*Order-collision rate*]),
  [`xor-only`], [0.016], [1.000],
  [`add-only`], [0.031], [1.000],
  [`mul-add`], [0.362], [0.000],
  [`FNV-1`], [0.343], [0.000],
  [`FNV-1a`], [0.399], [0.000],
  [`fnv1a-p33`], [0.184], [0.000],
)

#figure(
  image("figures/fnv1a/A1_ablation_heatmaps.svg", width: 100%),
  caption: [A1: avalanche matrices for operation-ablation variants.],
)

#figure(
  image("figures/fnv1a/A1_operation_summary.svg", width: 92%),
  caption: [A1: overall avalanche and order-collision rate.],
)

XOR-only and add-only have order-collision rate 1.000: both operations are
commutative at the byte level, so $H(a, b) = H(b, a)$ is an identity and messages
with reordered bytes collide. Their heatmaps show almost no diffusion. Inserting
multiplication breaks commutativity and introduces carries. FNV-1 (multiply
then XOR) and FNV-1a (XOR then multiply) reach similar overall avalanche
($0.343$ versus $0.399$), but the order matters for the final byte, as shown in
Section 3. The small multiplier 33 gives only $0.184$, showing that the shape of
the multiplier also controls diffusion.

= Boolean linearity and algebraic degree

A Boolean function over 64 output bits can be analyzed on complete 8-bit and
16-bit input domains. *Linearity* measures how close each output bit is to an
affine function over GF(2); *algebraic degree* measures the highest degree of
its algebraic normal form.

#table(
  columns: (auto, auto, auto, auto, auto),
  align: center,
  table.header([*Variant*], [*1-byte linearity*], [*1-byte degree*], [*2-byte linearity*], [*2-byte degree*]),
  [`xor-only`], [1.000], [0.12], [1.000], [0.12],
  [`add-only`], [0.955], [0.83], [0.917], [1.33],
  [`mul-add`], [0.961], [0.95], [0.821], [3.44],
  [`FNV-1`], [1.000], [0.12], [0.837], [2.31],
  [`FNV-1a`], [0.846], [2.00], [0.574], [8.56],
  [`fnv1a-p33`], [0.953], [0.73], [0.880], [2.66],
)

Random Boolean references: 8-variable median linearity is $0.180$; 16-variable
median is $0.018$.

#figure(
  image("figures/fnv1a/A2_linearity.svg", width: 96%),
  caption: [A2: linearity scores across output bits for 1-byte and 2-byte inputs.],
)

#figure(
  image("figures/fnv1a/A2_algebraic_degree.svg", width: 96%),
  caption: [A2: algebraic degree across output bits.],
)

XOR-only and 1-byte FNV-1 have linearity 1.0 and degree 1: they are affine
over GF(2). FNV-1a has degree up to 8 for 1-byte inputs and 16 for 2-byte inputs
because XOR-before-multiply lets carries propagate through multiplication. Even
2-byte FNV-1a linearity ($0.574$) is still far above a random function
($0.0175$), so short inputs do not behave like a random oracle.

= Diffusion, final-byte weakness, and order

For 8-byte messages, flipping a bit in the first byte changes on average
$30.74$ output bits, while flipping a bit in the final byte changes only $9.25$
of 64 bits (ideal $32$). FNV-1a with a SplitMix64-style finalizer reaches
avalanche $0.501$.

#figure(
  image("figures/fnv1a/A3_last_byte_weakness.svg", width: 96%),
  caption: [A3: output-bit change distributions for first-byte and final-byte flips.],
)

#figure(
  image("figures/fnv1a/A3_multiply_diffusion.svg", width: 96%),
  caption: [A3: diffusion cone of multiplication and the effect of operation order.],
)

The final-byte weakness is structural: in FNV-1 the last byte is only XORed
after the final multiplication, while FNV-1a XORs it before multiplication so it
enters the carry chain. A finalizer adds another mixing step and closes the gap
to $0.5$.

= Algebra of the multiplier and offset basis

== Odd multiplier

Modulo $2^64$, a multiplication by $p$ is a bijection exactly when $p$ is odd.
For odd $p = op("0x100000001b3")$, $gcd(p, 2^64) = 1$ and the inverse exists:
$p^(-1) = 14886173955864302971$. For even $p - 1$, the kernel has size 2:
$x$ and $x + 2^63$ map to the same output, and output bit 0 is always 0.

#figure(
  image("figures/fnv1a/B1_odd_multiplier.svg", width: 88%),
  caption: [B1: odd multipliers are bijections; even multipliers pin the least significant bit.],
)

== Multiplier bit length and popcount

The FNV prime has bit length 41 and Hamming weight 7. A random 41-bit odd integer
has mean popcount about 21.6, so FNV's prime is a *sparse* multiplier: cheap to
implement with shifts and additions, but weaker per-round diffusion than a
dense odd constant.

#table(
  columns: (auto, auto, auto, auto, auto),
  align: center,
  table.header([*Multiplier*], [*Popcount*], [*Bits*], [*2-byte avalanche*], [*8-byte avalanche*]),
  [33], [2], [6], [0.064], [0.186],
  [65599], [7], [17], [0.129], [0.352],
  [$2^32+1$], [2], [33], [0.041], [0.042],
  [$2^40+1$], [2], [41], [0.038], [0.043],
  [$2^40 + "0xb3"$], [6], [41], [0.184], [0.386],
  [FNV $p$], [7], [41], [0.206], [0.401],
  [Random 41-bit odd mean], [21.6], [41], [0.414], [0.460],
  [Random 64-bit odd mean], [30.6], [64], [0.470], [0.471],
)

#figure(
  image("figures/fnv1a/B2_multiplier_avalanche_by_length.svg", width: 96%),
  caption: [B2: avalanche versus multiplier bit-length and popcount.],
)

#figure(
  image("figures/fnv1a/B2_multiplier_cost_vs_diffusion.svg", width: 96%),
  caption: [B2: cost versus per-round diffusion for candidate multipliers.],
)

Extremely sparse multipliers such as $2^32+1$ and $2^40+1$ have avalanche near
$0.04$. FNV-1a compensates for the sparse prime with repeated per-byte rounds;
short keys remain the weak point, and a finalizer raises avalanche to about
$0.5$.

== Is primality required?

Twenty-four paired 41-bit, weight-7 odd multipliers were compared after matching
their low 12 bits exactly. Their four-byte avalanche means are $0.342$ for
primes and $0.336$ for composites; a paired Wilcoxon test gives $p = 0.188$,
showing no significant primality effect. Low-10-bit bucket chi-square
differences are exactly zero because low bits depend only on $p mod 2^10$.
The necessary algebraic constraint modulo $2^64$ is *oddness*, not primality.

#figure(
  image("figures/fnv1a/B3_prime_vs_composite.svg", width: 88%),
  caption: [B3: paired prime/composite comparison with matched low-bit structure.],
)

== Offset basis

The offset basis only needs to be non-zero. With seed $0$, $H(0) = 0$ and any
number of leading 0x00 bytes leaves the state at 0; the leading-zero collision
rate is $1.000$. Seed 1 and the FNV offset basis both have collision rate
$0.000$. Among 34 non-zero seeds, the four-byte avalanche median is $0.318$
(q10-q90 $0.316$-$0.319$); the FNV offset basis ($0.317$) is an ordinary value.
Its specific value is a published convention, not a statistically optimized
constant.

#figure(
  image("figures/fnv1a/B4_offset_basis.svg", width: 92%),
  caption: [B4: offset-basis comparisons and leading-zero behavior.],
)

= Low-bit structure and bucket reduction

== Exact low-bit parity

On the complete two-byte input domain, output bit 0 equals the XOR of the seed's
LSB and the parity of all input-byte LSBs with probability 1.000. Among 64 input
bits, only the 8 byte LSBs can toggle output bit 0 (rate 1.000); the other 56
bits toggling rate 0.000. A random input-bit flip toggles output bit 0 with
probability $8/64 = 0.125$. Output bits 0-7 have mean avalanche about $0.349$
while higher bits approach $0.4$-$0.5$.

#figure(
  image("figures/fnv1a/C1_low_bit_structure.svg", width: 88%),
  caption: [C1: exact parity law and output-bit avalanche by bit position.],
)

== Buckets and birthday collisions

The same 64-bit output behaves very differently depending on which bits are used
as a bucket index. Sequential keys mapped with the low 10 bits have
$chi^2 / "df" = 0.384$ (overly uniform) and birthday collision probability
$0.113$ at $n = 64, m = 1024$; using prime modulus 1009 improves uniformity,
while using high 10 bits collapses to 875 empty buckets, maximum load 180, and
$chi^2 / "df" = 79.44$. Adding SplitMix64 finalization restores random-key
statistics ($0.855$ collision probability versus $0.866$ model).

#table(
  columns: (auto, auto, auto, auto, auto),
  align: center,
  table.header([*Key family*], [*Strategy*], [*chi^2/df*], [*Max load*], [*Empty*]),
  [sequential], [`low10`], [0.384], [16], [0],
  [sequential], [`high10`], [79.440], [180], [875],
  [sequential], [`prime 1009`], [0.803], [19], [0],
  [sequential], [`finalizer + low10`], [1.019], [21], [0],
  [random 8-byte], [`low10`], [1.051], [24], [0],
  [random 8-byte], [`high10`], [0.996], [20], [0],
  [random 8-byte], [`prime 1009`], [1.035], [20], [0],
  [random 8-byte], [`finalizer + low10`], [0.952], [22], [0],
)

#figure(
  image("figures/fnv1a/C2_bucket_strategies.svg", width: 96%),
  caption: [C2: bucket uniformity across key families and reduction strategies.],
)

#figure(
  image("figures/fnv1a/C2_birthday_collision.svg", width: 88%),
  caption: [C2: birthday collision curves for sequential and random keys.],
)

== Avalanche versus key length

FNV-1a avalanche rises from $0.143$ at 1 byte to $0.399$ at 8 bytes and about
$0.470$ for long messages; it remains structurally below $0.5$. Adding the
finalizer gives $0.497$-$0.500$ from length 1 onward.

#figure(
  image("figures/fnv1a/C3_avalanche_vs_length.svg", width: 90%),
  caption: [C3: avalanche saturation as key length grows.],
)

= Conclusion

FNV-1a is built from two operations with complementary roles. XOR mixes input
bits linearly over GF(2) without carries or bit movement; an odd multiplication
modulo $2^64$ is invertible and its carries provide nonlinearity and upward
diffusion. Applying XOR before multiplication is necessary for final-byte
diffusion. The multiplier must be odd, not prime; its sparsity (weight 7)
trades per-round diffusion for implementation cost; the offset basis only needs
to be non-zero. Low output bits retain an exact parity law, the final byte is
a diffusion bottleneck, and bucket extraction can turn the same output into
overdispersed, underdispersed, or collapsed statistics. A finalizer or a stronger
mixer is needed when random-looking behavior or adversarial robustness matters.

= References and code

- FNV Hash, Fowler-Noll-Vo hash function reference:
  https://isthe.com/chongo/tech/comp/fnv/
- Statistical experiments and metrics:
  `src/viz/core.py`, `src/viz/experiments/`, and `src/results/fnv1a/`.
- Regenerate all figures and results:
  `uv run --directory src python -m viz.run_experiments`.
