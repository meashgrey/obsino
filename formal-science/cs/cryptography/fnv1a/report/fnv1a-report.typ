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
#let green = rgb("#2e8b57")
#let callout(body) = block(
  width: 100%,
  fill: luma(246),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
  body,
)
#let defn(title, body) = block(
  width: 100%,
  fill: luma(246),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
)[
  *Definition (#title).* #body
]
#let prop(title, body) = block(
  width: 100%,
  fill: luma(248),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + green),
)[
  *Proposition (#title).* #body
]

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

= Algebraic and statistical preliminaries

== The recurrence family and its two algebras

#defn[FNV-1a over 64-bit words][
  Let $R_n = ZZ \/ 2^n ZZ$ and let $m = (b_1, ..., b_L) in {0, ..., 255}^L$ be
  a byte string. For a seed $c in R_64$ and multiplier $p in R_64$, define
  $h_0 = c$ and, for $i = 1, ..., L$,
  $
    h_i = p dot (h_(i-1) op("XOR") b_i) mod 2^64,
  $
  where $op("XOR")$ is bitwise exclusive-OR on 64-bit words and $b_i$ is
  embedded as an unsigned 64-bit word. FNV-1a uses the standard constants
  $c = op("0xcbf29ce484222325")$ and $p = op("0x100000001b3")$.
]

#defn[Ablation recurrence family][
  With common initial state $h_0 = c$, the compared recurrences are:
  $
    h_i^("xor") &= h_(i-1) op("XOR") b_i, \
    h_i^("add") &= (h_(i-1) + b_i) mod 2^64, \
    h_i^("madd") &= (p h_(i-1) + b_i) mod 2^64, \
    h_i^("fnv1") &= (p h_(i-1)) op("XOR") b_i, \
    h_i^("fnv1a") &= p (h_(i-1) op("XOR") b_i) mod 2^64, \
    h_i^("fnv1a-p33") &= 33 (h_(i-1) op("XOR") b_i) mod 2^64.
  $
]

The ring $R_64$ is a finite local ring with non-invertible elements exactly
those divisible by 2. XOR is addition in the vector space
$FF_2^64 = (ZZ / 2 ZZ)^64$. The two structures interact through carries: this
is the source of both FNV-1a's diffusion and its structural weaknesses.

== Sampling estimators

#defn[Avalanche matrix estimator][
  Fix input length $L$ bytes, hence $N = 8L$ input bits. Let $M$ be uniform over
  ${0, 1}^(8L)$. For output bit $j$ and input bit $k in {0, ..., N - 1}$, define
  the conditional flip probability
  $
    A_(j, k) = op("Pr")_M [(H(M op("XOR") e_k) op("XOR") H(M))_j = 1],
  $
  where $e_k$ has only bit $k$ set. The $64 times N$ matrix
  $A = (A_(j, k))$ is the avalanche matrix. For an ideal random function,
  $A_(j, k) = 1/2$ for every $j, k$, and the overall mean is
  $
    overline(A) = 1 / (64 N) sum_(j, k) A_(j, k).
  $
  With sample size $S$, the Monte Carlo estimator is
  $
    hat(A)_(j, k) = 1/S sum_(s=1)^S bold(1)[(H(M_s op("XOR") e_k) op("XOR") H(M_s))_j = 1].
  $
  Each cell is a binomial proportion with standard error at most
  $1 / (2 sqrt(S))$.
]

#defn[Order-sensitivity statistic][
  For independent uniform bytes $a, b in {0, ..., 255}$, condition on $a != b$
  and set
  $
    theta = op("Pr")[H(a, b) = H(b, a) | a != b].
  $
  With $T$ distinct-byte trials, $hat(theta) = N_"hits" / T$; for
  $theta approx 1/2$, its standard error is at most $0.5 / sqrt(T)$.
]

== Boolean functions over $FF_2$: ANF, Möbius, and Walsh-Hadamard

Let $n = 8L$ and fix output bit $j$. Define the Boolean function
$f_j : FF_2^n -> FF_2$ by $f_j(x) = H(x)_j$, where the bit vector
$x = (x_0, ..., x_(n-1))$ encodes the integer
$m = sum_(i=0)^(n-1) x_i 2^i$. The complete truth table is
$T_j = (f_j(0), ..., f_j(2^n - 1))$.

#defn[Algebraic normal form and algebraic degree][
  Every Boolean function $f : FF_2^n -> FF_2$ has a unique representation
  over $FF_2$ called its algebraic normal form (ANF):
  $
    f(x) = op("XOR")_S a_S product_(i in S) x_i, quad a_S in FF_2,
  $
  where the empty product is 1. The algebraic degree is
  $
    deg(f) = max {|S| : a_S = 1}, quad deg(f) = 0 "for a constant" f.
  $
]

The representation is unique because on the Boolean cube $x_i^2 = x_i$, the
quotient ring
$
  FF_2[x_0, ..., x_(n-1)] / (x_0^2 - x_0, ..., x_(n-1)^2 - x_(n-1))
$
has dimension $2^n$ with basis the square-free monomials.

#prop[Möbius inversion on the Boolean lattice][
  For every $f : FF_2^n -> FF_2$, the ANF coefficients satisfy
  $
    a_S = op("XOR")_(T subset.eq S) f(1_T),
  $
  where $1_T in {0, 1}^n$ is the indicator vector of $T subset.eq {0, ..., n - 1}$.
]

#callout[
  *Proof.* Evaluating the ANF at $1_T$ keeps precisely monomials with support
  $S subset.eq T$, so $f(1_T) = op("XOR")_(R subset.eq T) a_R$. Substituting
  and exchanging summation gives
  $
    op("XOR")_(T subset.eq S) f(1_T)
      = op("XOR")_(T subset.eq S) op("XOR")_(R subset.eq T) a_R
      = op("XOR")_(R subset.eq S) a_R dot 2^(|S \\ R|) mod 2.
  $
  The multiplicity is odd only when $S = R$ and even otherwise, so every other
  term cancels in GF(2) and the sum equals $a_S$.
]

The in-place Möbius transform applies $A["mask"] <- A["mask"] op("XOR") A["mask" op("XOR") 2^i]$
for every mask with bit $i$ set, for $i = 0, ..., n - 1$. It uses
$n 2^(n-1)$ XORs and $O(2^n)$ bits of memory. For example, the truth table of
$f(x_0, x_1) = x_0 op("OR") x_1$ is $(0, 1, 1, 1)$; after the two stages the
coefficient vector is also $(0, 1, 1, 1)$ in mask order, giving
$f = x_0 op("XOR") x_1 op("XOR") x_0 x_1$ with degree 2. The AND table
$(0, 0, 0, 1)$ similarly leaves only $a_(11) = 1$ with degree 2.

#defn[Walsh-Hadamard transform and linearity score][
  Write $g(x) = (-1)^(f(x)) in {-1, +1}$. For $a in FF_2^n$, the character
  $chi_a(x) = (-1)^(a dot x)$ defines the Walsh-Hadamard transform
  $
    hat(g)(a) = sum_(x in FF_2^n) g(x) chi_a(x)
      = sum_(x in FF_2^n) (-1)^(f(x) + a dot x).
  $
  The linearity score is
  $
    lambda(f) = 2^(-n) max_(a in FF_2^n) |hat(g)(a)| in [0, 1],
  $
  and the nonlinearity is the Hamming distance to the nearest affine function:
  $
    N(f) = min_(a, b) |{x : f(x) != a dot x + b}|
      = 2^(n-1)(1 - lambda(f)).
  $
]

#prop[Spectral basic facts][
  The transform satisfies:
  + $lambda(f) = 1$ if and only if $f(x) = a_0 dot x + b$ is affine.
  + *Parseval:* $sum_(a in FF_2^n) hat(g)(a)^2 = 2^(2n)$, hence
    $lambda(f) >= 2^(-n/2)$ for every Boolean $f$.
  + The transform is its own inverse up to the factor $2^n$:
    $(op("FWHT") compose op("FWHT"))(A) = 2^n A$.
]

#callout[
  *Proof.* If $f(x) = a_0 dot x + b$, then
  $(-1)^(f(x) + a dot x) = (-1)^b (-1)^((a_0 + a) dot x)$. The character sum
  vanishes unless $a = a_0$, where it is $(-1)^b 2^n$, so $lambda(f) = 1$.
  Conversely, if a Walsh coefficient has magnitude $2^n$, equality in the
  triangle inequality forces $(-1)^(f(x)) = plus.minus chi_a(x)$ for every $x$,
  hence $f$ is affine. Parseval follows by expanding
  $|hat(g)(a)|^2$ and using $sum_(a in FF_2^n) (-1)^(a dot (x + y)) = 2^n bold(1)[x = y]$
  and $g(x)^2 = 1$. The inverse identity is the corresponding orthogonality of
  the rows of the Hadamard matrix
  $(H_n)_(a, x) = (-1)^(a dot x)$, built recursively as
  $
    H_1 = mat(1, 1; 1, -1), quad
    H_k = mat(H_(k-1), H_(k-1); H_(k-1), -H_(k-1)).
  $
]

Applying FWHT costs $n 2^(n-1)$ butterflies, hence $O(n 2^n)$ arithmetic.
Möbius inversion works over $FF_2$ and exposes monomial interactions; FWHT is
the Fourier transform on $(FF_2^n, op("XOR"))$ and exposes distance to affine
functions. Both are exact integer transforms, not approximations.

== Multiplicative algebra modulo $2^64$

#prop[Bijectivity and kernel of multiplication][
  For $n >= 1$ and $p in ZZ$, the map $T_p : R_n -> R_n$, $T_p(x) = p x mod 2^n$,
  has kernel size $gcd(p, 2^n) = 2^(min(v_2(p), n))$. Consequently:
  + $T_p$ is an automorphism of the additive group $R_n$ if and only if $p$ is odd;
  + if $p$ is even with $t = v_2(p) >= 1$, every reachable output has $2^t$
    preimages, the image has size $2^(n-t)$, and $x$ and $x + 2^(n-t)$ collide.
]

#callout[
  *Proof.* $p x equiv 0 (mod 2^n)$ iff $2^n divides p x$. Write
  $p = 2^t q$ with $q$ odd; then $2^(n-t)$ divides $x$, giving $2^t$ residues
  modulo $2^n$. For a linear map between finite groups, the kernel size equals
  the number of preimages of every image point, so injectivity is equivalent to
  a trivial kernel, which is equivalent to $t = 0$, i.e. $p$ odd. For odd $p$,
  Bézout's identity gives $u p + v 2^n = 1$, so $u = p^(-1) mod 2^n$.
]

For the FNV prime, $gcd(p, 2^64) = 1$ with inverse
$p^(-1) = 14,886,173,955,864,302,971$ and $p dot p^(-1) mod 2^64 = 1$.
Oddness, not primality, is the necessary algebraic constraint.

#prop[Low-bit projection depends only on the multiplier residue][
  For every $k in {1, ..., 8}$, every seed $c$, every message $m$, and every
  pair $p, q$ with $p equiv q (mod 2^k)$,
  $
    H_(c, p)(m) mod 2^k = H_(c, q)(m) mod 2^k.
  $
  In particular $p equiv q (mod 2^12)$ gives identical low-10-bit buckets for
  every message.
]

#callout[
  *Proof.* On residues modulo $2^k$ with $k <= 8$, a byte $b_i < 2^8$ affects
  only bits below $k$, so $(h op("XOR") b_i) mod 2^k = (h mod 2^k) op("XOR") b_i$.
  Multiplication modulo $2^k$ depends only on the two residues. By induction on
  $i$, $h_i mod 2^k$ is computed by the same recurrence using only
  $c mod 2^k$, $p mod 2^k$, and the byte sequence. Equality for $k = 12$
  implies equality for $k = 10$, hence identical low-10-bit bucket histograms.
]

#prop[Least-significant-bit parity law][
  Let $c = h_0$. For every message $m = (b_1, ..., b_L)$,
  $
    H_(c, p)(m)_0 = c_0 op("XOR") (b_1)_0 op("XOR") dots.c op("XOR") (b_L)_0,
  $
  where $c_0$ and $(b_i)_0$ are least-significant bits.
]

#callout[
  *Proof.* Reduction modulo 2 is a ring homomorphism from $ZZ$ to $FF_2$.
  Since $p$ is odd, $p equiv 1 (mod 2)$, so the recurrence becomes
  $h_i mod 2 = (h_(i-1) mod 2) op("XOR") (b_i mod 2)$ in $FF_2$. Iterating
  gives the stated parity formula; higher output bits receive carry
  contributions from lower bits.
]

== Collision and bucket statistics

#defn[Birthday collision probability in $m$ buckets][
  If $n$ keys are hashed independently and uniformly into $m$ buckets, the
  exact probability of at least one collision is
  $
    P_"coll"(n, m) = 1 - product_(i=0)^(n-1) (1 - i/m)
      = 1 - exp(-(n(n-1))/(2m) + O(n^3/m^2)).
  $
  For $n = 64$ and $m = 1024$, $P_"coll"(64, 1024) = 0.86611257...$.
]

#defn[Chi-square uniformity statistic][
  Let $O_1, ..., O_m$ be bucket counts after placing $N$ keys into $m$ buckets
  and $E = N/m$. The Pearson statistic is
  $
    chi^2 = sum_(i=1)^m ((O_i - E)^2)/E, quad "df" = m - 1, quad R = chi^2 / "df".
  $
  For independent uniform hashing, $chi^2 approx chi^2_(m-1)$ asymptotically,
  so $E[R] approx 1$. Values $R << 1$ indicate underdispersion (too regular);
  values $R >> 1$ indicate overdispersion or bucket collapse.
]

#defn[Finalizer used as a repair control][
  The SplitMix64 finalizer $F : R_64 -> R_64$ is
  $
    z_1 &= (x + op("0x9e3779b97f4a7c15")) mod 2^64, \
    z_2 &= ((z_1 op("XOR") (z_1 >> 30)) dot op("0xbf58476d1ce4e5b9")) mod 2^64, \
    z_3 &= ((z_2 op("XOR") (z_2 >> 27)) dot op("0x94d049bb133111eb")) mod 2^64, \
    F(x) &= z_3 op("XOR") (z_3 >> 31),
  $
  where $>>$ is logical right shift. The finalized FNV-1a variant is $F(H(m))$,
  used as a repair control in A3, C2, and C3.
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
