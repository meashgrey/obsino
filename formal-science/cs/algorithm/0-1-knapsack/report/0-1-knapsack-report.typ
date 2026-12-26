// Inquiry report: 0/1 knapsack dynamic programming.
// Leaf node: formal-science/cs/algorithm/0-1-knapsack

#import "@preview/lovelace:0.3.1": *

#let meta = yaml("../keywords.yaml")

#set document(
  title: meta.title,
  author: "AshGrey",
)

#set text(
  font: ("Libertinus Serif", "Noto Serif CJK SC"),
  lang: "en",
  size: 11pt,
)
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
#show table: set text(size: 9pt)
#set figure(gap: 7pt)
#set table(inset: 4.2pt, stroke: 0.4pt + luma(200))

#let blue = rgb("#1f6fb2")
#let gold = rgb("#b8860b")
#let green = rgb("#2e8b57")
#let muted = rgb("#666666")
#let fg = rgb("#1a1a1a")

#let concept(body) = text(fill: rgb("#8b4513"), weight: "semibold", body)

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
  stroke: (left: 1.8pt + gold),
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

#let note(title, body) = block(
  width: 100%,
  fill: luma(246),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + muted),
)[
  *#title.* #body
]

#let fig(path, caption) = figure(image(path, width: 100%), caption: caption)

#align(center)[
  #text(size: 1.5em, weight: "bold")[#meta.title]
  #v(0.2em)
  #text(fill: gray)[Object: #meta.object · Topic: #meta.topic]
]
#v(0.4em)

#block(
  width: 100%,
  fill: luma(246),
  inset: 11pt,
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
)[
  *Abstract.* The #concept[0/1 knapsack problem] asks for a maximum-value subset of
  items whose total weight does not exceed a capacity $W$. This report develops
  the exact dynamic programming (DP) solution from first principles: the
  two-dimensional recurrence, its correctness proof by induction, the rolling
  array optimization, traceback reconstruction, and the complexity boundary
  between pseudo-polynomial DP and exponential exact methods. Computational
  experiments complement the proofs: a worked DP table with traceback, a
  scaling comparison of brute force, #concept[meet-in-the-middle], and DP, a
  1920-instance validation against brute force, a 1200-instance study of the
  #concept[density greedy heuristic], and a study of how item-weight
  distributions affect #concept[reachable subset sums] and active DP cells. All
  figures are vector SVG and all numerical results are reproducible from
  `src/knapsack.py`.
]

#block(
  fill: luma(246),
  width: 100%,
  inset: (x: 10pt, y: 7pt),
  radius: 2pt,
)[
  *Keywords:* #meta.keywords.join("; ")
]

#pagebreak()

= Introduction

The 0/1 knapsack problem is the canonical entry point to dynamic programming.
Given $n$ items with positive integer weights $w_i$ and values $v_i$, and a
knapsack of capacity $W$, we choose a subset of items to maximize total value
subject to total weight at most $W$. Each item is selected at most once - the
"0/1" rule. The problem is simple to state yet captures a genuine computational
dichotomy: it is NP-hard in the input bit length, but admits an exact
pseudo-polynomial dynamic program running in $O(n W)$ time.

This report answers four questions:

+ How is the DP recurrence derived and why is it correct?
+ How do we reconstruct the chosen subset and reduce memory from $O(n W)$ to
  $O(W)$?
+ When is pseudo-polynomial DP preferable to exponential exact methods such as
  brute force and meet-in-the-middle?
+ What do empirical experiments reveal about greedy approximation quality and
  the effect of weight distributions on the DP state space?

#callout[
  *Reproducibility.* All experiments run with fixed random seed `20261220` in
  `src/knapsack.py`; raw metrics are stored in `src/knapsack_experiments.json`
  and figures in `report/figures/`. Run `python3 src/knapsack.py` from the leaf
  root.
]

= Problem Definition and Recurrence

#defn[0/1 knapsack instance][
  An instance is a triple $(I, W)$ where $I = {(w_1, v_1), ..., (w_n, v_n)}$
  with $w_i in ZZ_(>0)$, $v_i in ZZ_(>=0)$, and $W in ZZ_(>= 0)$. A subset
  $S subset.eq {1, ..., n}$ is feasible if
  $
    sum_(i in S) w_i <= W,
  $
  and its value is $sum_(i in S) v_i$. The optimum is
  $
    op("OPT")(I, W) = max {sum_(i in S) v_i : S subset.eq {1, ..., n}, sum_(i in S) w_i <= W}.
  $
]

#defn[DP state and recurrence][
  For $i in {0, ..., n}$ and $w in {0, ..., W}$, let $F[i, w]$ be the maximum
  value achievable using only the first $i$ items with capacity $w$. The base
  case is $F[0, w] = 0$ for all $w$. For $i >= 1$, with $(w_i, v_i)$:
  $
    F[i, w] =
      cases(
        F[i - 1, w] space.en & w < w_i,
        max(F[i - 1, w], F[i - 1, w - w_i] + v_i) space.en & w >= w_i.
      )
  $
  The answer is $F[n, W]$.
]

#block(width: 100%, breakable: false)[
  #pseudocode-list(
    stroke: 0.5pt + luma(180),
    line-numbering: "1",
    line-gap: 0.55em,
    title: [*Algorithm 1.* 2D DP tabulation and traceback reconstruction],
  )[
    + *input* items $(w_1, v_1), ..., (w_n, v_n)$ and capacity $W$
    + initialize $F[0, w] <- 0$ for all $w in {0, ..., W}$
    + *for* $i <- 1$ *to* $n$
      + *for* $w <- 0$ *to* $W$
        + $F[i, w] <- F[i - 1, w]$
        + *if* $w >= w_i$ *then*
          + $F[i, w] <- max(F[i, w], F[i - 1, w - w_i] + v_i)$
        + *end*
      + *end*
    + *end*
    + *return* $F[n, W]$
  ]
]

#defn[Traceback reconstruction][
  Starting from $(i, w) = (n, W)$, walk backwards. If $w >= w_i$ and
  $F[i, w] > F[i - 1, w]$, item $i$ belongs to the chosen subset: record $i$
  and set $(i, w) <- (i - 1, w - w_i)$. Otherwise item $i$ was not chosen:
  set $i <- i - 1$ while keeping $w$. Stop at $i = 0$. The resulting subset
  achieves value $F[n, W]$ and weight at most $W$.
]

#prop[Optimality of the DP recurrence][
  For every $i in {0, ..., n}$ and every $w in {0, ..., W}$, $F[i, w]$ equals
  the maximum value of a feasible subset of the first $i$ items with capacity
  $w$.
]

#callout[
  *Proof by induction on $i$.* Base $i = 0$: only the empty subset is
  available, value $0 = F[0, w]$. Inductive step: consider an optimal subset
  $S^*$ of the first $i$ items with capacity $w$. If $w < w_i$, item $i$ does
  not fit, so $S^*$ uses only the first $i - 1$ items and has value at most
  $F[i - 1, w]$; the recurrence returns $F[i - 1, w]$, and feasibility gives
  equality. If $w >= w_i$, there are two exhaustive cases: $i in.not S^*$, then
  the value is at most $F[i - 1, w]$; or $i in S^*$, then
  $S^* without {i}$ is feasible for the first $i - 1$ items with capacity $w - w_i$,
  so its value is at most $F[i - 1, w - w_i] + v_i$. Conversely, both
  candidate subsets are feasible, so the maximum in the recurrence is attainable
  and equals the optimum.
]

#prop[Correctness of traceback][
  The traceback procedure returns a feasible subset $S$ with
  $sum_(i in S) v_i = F[n, W]$ and $sum_(i in S) w_i <= W$.
]

#callout[
  *Proof.* At state $(i, w)$ the procedure only subtracts $w_i$ from $w$ and
  adds $v_i$ when $F[i, w] = F[i - 1, w - w_i] + v_i$ and $w >= w_i$;
  otherwise it keeps the same $w$ and moves to $F[i - 1, w] = F[i, w]$. Thus
  the invariant "recorded value + $F[i, w]$ equals $F[n, W]$" and "$w >= 0$,
  total weight of recorded items equals $W - w$" is preserved. At $i = 0$,
  $F[0, w] = 0$, so recorded value is $F[n, W]$ and total weight is
  $W - w <= W$.
]

#note[Ordering matters][Capacity must be iterated downwards in the 1D rolling array; see the invariant below Algorithm 2.]
#block(width: 100%, breakable: false)[
  #pseudocode-list(
    stroke: 0.5pt + luma(180),
    line-numbering: "1",
    line-gap: 0.55em,
    title: [*Algorithm 2.* #concept[Rolling array] in-place DP: $O(W)$ memory],
  )[
    + initialize $op("dp")[w] <- 0$ for all $w in {0, ..., W}$
    + *for* $i <- 1$ *to* $n$
      + *for* $w <- W$ *down to* $w_i$
        + $op("dp")[w] <- max(op("dp")[w], op("dp")[w - w_i] + v_i)$
      + *end*
    + *end*
    + *return* $op("dp")[W]$
  ]
]

In Algorithm 2, before processing item $i$, $op("dp")[w] = F[i - 1, w]$ by
induction. Descending order is essential: when updating $op("dp")[w]$, the entry
$op("dp")[w - w_i]$ has not yet been modified by item $i$ (since $w - w_i < w$ and
the loop runs from high to low), so it equals $F[i - 1, w - w_i]$ and item $i$
cannot be used twice. If the loop ran upwards, $op("dp")[w - w_i]$ could already be
an item-$i$ state and the algorithm would solve the *unbounded* knapsack
problem instead. Memory is $O(W)$ and time is $O(n W)$.

= Complexity and Pseudo-Polynomial Behavior

#defn[Pseudo-polynomial time][
  An algorithm for a problem with numeric input $W$ runs in
  #concept[pseudo-polynomial time] if its running time is polynomial in the
  numeric value $W$ rather than in the number of bits $log_2 W$. The DP has
  time $O(n W)$ and space $O(n W)$ for the 2D table, or $O(W)$ for the rolling
  array.
]

The problem is #concept[weakly NP-hard]: the DP is polynomial in $n W$, which
is efficient when $W$ is moderate, but the input size includes $log W$ bits,
so the algorithm is exponential in the bit length of $W$. This is why the
knapsack problem is not known to contradict $P != op("NP")$; the hardness arises
from the numeric capacity, not from a super-polynomial dependence on $n$
alone.

#fig(
  "figures/K2_complexity_scaling.svg",
  [K2. State/operation count scaling for brute force $O(2^n)$, meet-in-the-middle $O(n 2^(n/2))$, and 1D DP $O(n W)$ at fixed $W = 1000$ (logarithmic vertical axis).],
)

The crossing points are informative:

- brute force versus DP: for $W = 1000$, $n W < 2^n$ already for $n >= 16$;
- DP versus meet-in-the-middle: roughly when $W < 2^(n/2)$, i.e. $n > 2 log_2 W approx 20$ for $W = 1000$;
- for large $n$ and moderate $W$, pseudo-polynomial DP is dramatically smaller than exponential exact methods;
- for small $n$ and huge $W$ (e.g. $W = 10^18$), DP is impossible and meet-in-the-middle is the appropriate exact method.

#defn[Meet-in-the-middle exact algorithm][
  Split the items into two halves. Enumerate all subset pairs of (weight, value)
  in each half (at most $2^(n/2)$ each), filter the right half to its Pareto
  frontier (increasing value with increasing weight), and for each left subset
  binary-search the best right subset whose weight fits the remaining capacity.
  Time and space are $O(2^(n/2))$ after sorting (often written as
  $O(n 2^(n/2))$ with the usual sorting factor).
]

#block(width: 100%, breakable: false)[
  #pseudocode-list(
    stroke: 0.5pt + luma(180),
    line-numbering: "1",
    line-gap: 0.55em,
    title: [*Algorithm 3.* Meet-in-the-middle exact 0/1 knapsack],
  )[
    + *input* items $(w_1, v_1), ..., (w_n, v_n)$ and capacity $W$
    + split the item indices into $L$ (first $floor(n\/2)$ items) and $R$ (remaining items)
    + $P_R <-$ enumerate all subset pairs $(w, v)$ from $R$ with $w <= W$
    + sort $P_R$ by weight in ascending order
    + $F <- ()$ #h(0.4em) and #h(0.4em) $op("best"_v) <- -1$
    + *for* each $(w, v) in P_R$ *do*
      + *if* $v > op("best"_v)$ *then*
        + append $(w, v)$ to the Pareto frontier $F$
        + $op("best"_v) <- v$
      + *end*
    + *end*
    + $op("best") <- 0$
    + $P_L <-$ enumerate all subset pairs $(w, v)$ from $L$ with $w <= W$
    + *for* each $(w_L, v_L) in P_L$ *do*
      + $op("rem") <- W - w_L$
      + binary-search $F$ for the largest weight index $j$ with $F[j].w <= op("rem")$
      + *if* such a $j$ exists *then*
        + $op("best") <- max(op("best"), v_L + F[j].v)$
      + *end*
    + *end*
    + *return* $op("best")$
  ]
]

Subset enumeration can use recursion or bit masks: extend a prefix with the
next item only when the resulting weight is at most $W$. On the right half,
sorting by weight and keeping only pairs with a strictly larger value leaves the
Pareto frontier; its weights are increasing and its values are strictly
increasing. Each binary search then takes $O(log 2^(n\/2)) = O(n)$ time. The
memory and time bounds include the $2^(n\/2)$ subset enumeration; sorting and
the left-half scans give the $O(n 2^(n\/2))$ bound with the usual sorting and
search factors.

#fig(
  "figures/algorithm-3-meet-in-the-middle.svg",
  [Algorithm 3 visualized on the worked example with items $(2,3), (3,4), (4,5), (5,8)$ and $W = 8$. Left: the items split into $L = {1, 2}$ and $R = {3, 4}$, with all subset pairs. Middle: right-half pairs sorted and reduced to the Pareto frontier $F = {(0,0), (4,5), (5,8)}$; the pair $(9,13)$ exceeds $W$. Right: each left subset searches $F$ for the best partner under its remaining capacity; the best total is 12 from left item 2 and right pair $(5,8)$.],
)

#fig(
  "figures/K1_dp_table.svg",
  [K1. Worked 0/1 knapsack instance: items $(w, v) = (2,3), (3,4), (4,5), (5,8)$ and $W = 8$. Cells $(i, w)$ show $F[i, w]$; the gold path is the traceback from $(4, 8)$ to $(0, 0)$. Chosen items are 2 and 4 (total weight 8, value 12). Gold arrows mark "take" decisions; dashed grey arrows mark "skip" decisions.],
)

= Experiments

All experiments are implemented in `src/knapsack.py` and executed
deterministically with seed `20261220`. Each table and histogram is computed
from exact integer arithmetic except for the timing probe, which is an
illustrative single-process Python measurement.

== Experiment K1: worked DP table and traceback

For the instance in Figure K1, $F[4, 8] = 12$. The traceback path visits:

#table(
  columns: (auto, auto, auto, auto),
  align: (center, center, center, left),
  table.header([*State $(i, w)$*], [*$F[i, w]$*], [*Decision*], [*Reason*]),
  [$(4, 8)$], [12], [take item 4], [$F[4,8] = F[3,3] + 8 = 4 + 8 = 12$],
  [$(3, 3)$], [4], [skip item 3], [$F[3,3] = F[2,3] = 4$],
  [$(2, 3)$], [4], [take item 2], [$F[2,3] = F[1,0] + 4 = 0 + 4 = 4$],
  [$(1, 0)$], [0], [skip item 1], [$w = 0 < 2$],
  [$(0, 0)$], [0], [stop], [base case],
)

The selected subset is ${2, 4}$: weights $3 + 5 = 8 <= 8$, values $4 + 8 = 12$.
This example also shows why the DP table is useful beyond the scalar answer:
the reconstruction path reveals which item improved each state.

== Experiment K2: validation on random small instances

We generated 1920 random instances for $n = 1, ..., 12$ (160 per $n$), weights
uniform in $[1, 30]$, values uniform in $[1, 100]$, and random capacities. For
each instance we compared four exact implementations:

- 2D tabulation `dp_table`;
- 1D rolling array `dp_1d`;
- meet-in-the-middle `meet_in_the_middle`;
- exhaustive brute force `brute_force`.

All four produced the same optimal value on *1920 / 1920* instances
(`all_match = true`), and every reconstructed subset was feasible with value
equal to the brute-force optimum. This is a finite but broad correctness
regression suite: 1920 exact comparisons, zero discrepancies.

== Experiment K3: density greedy heuristic is not exact

A natural fast heuristic sorts items by value density $v_i / w_i$ and adds
each item greedily if it fits (the #concept[density greedy heuristic]). It is
exact for the *fractional* knapsack problem, but not for 0/1 knapsack.

#block(width: 100%, breakable: false)[
  #pseudocode-list(
    stroke: 0.5pt + luma(180),
    line-numbering: "1",
    line-gap: 0.55em,
    title: [*Algorithm 4.* Density greedy heuristic for 0/1 knapsack],
  )[
    + *input* items $(w_1, v_1), ..., (w_n, v_n)$ and capacity $W$
    + $op("remaining") <- W$ #h(0.4em) and #h(0.4em) $S <- emptyset$
    + sort item indices by non-increasing value density $v_i \/ w_i$
    + *for* each item $i$ in the sorted order *do*
      + *if* $w_i <= op("remaining")$ *then*
        + $S <- S union {i}$
        + $op("remaining") <- op("remaining") - w_i$
      + *end*
    + *end*
    + *return* $sum_(i in S) v_i$
  ]
]

The greedy scan takes $O(n log n)$ time for sorting and $O(n)$ space. Unlike
the fractional knapsack relaxation, a 0/1 item that does not fit is skipped
rather than partially taken, so a locally high-density choice can block a better
combination later. Over 1200 random instances ($n = 24$, weights in $[1, 60]$,
values in $[1, 100]$, capacity uniform in $[60, 360]$):

#table(
  columns: (auto, auto),
  align: (left, right),
  table.header([*Statistic of greedy / optimal*], [*Value*]),
  [exactly optimal instances], [49.58%],
  [mean ratio], [0.9892],
  [median ratio], [0.9988],
  [minimum ratio], [0.8407],
)

#fig(
  "figures/K3_greedy_ratio.svg",
  [K3. Distribution of greedy value / optimal value over 1200 random instances. A density-greedy heuristic is optimal about half the time here, but can lose more than 15% of value, so it cannot replace exact DP when optimality is required.],
)

The distribution is sharply concentrated near 1 because random densities often
leave only small room for improvement, but the left tail and minimum ratio
0.8407 show that the heuristic is not exact. On adversarial instances the gap
can be substantially larger (the fractional relaxation upper bound is not
achievable by the integral greedy choice), so density greedy can be used as a
fast baseline or warm start but not as a replacement for exact DP when
optimality is required.

== Experiment K4: weight distribution and state structure

Finally, we fix $n <= 80$ and $W = 2000$ and draw weights from four
distributions: small weights in $[1, 10]$, medium in $[1, 50]$, wide in
$[1, 200]$, and all weights equal to $17$. Values are uniform in $[1, 100]$;
for every prefix of $n$ items we measure:

1. the number of distinct #concept[reachable subset sums] at most $W$ (via a
   bitset reachability computation);
2. the fraction of 2D DP cells where taking the item strictly improves the
   value over skipping it.

#fig(
  "figures/K4_state_structure.svg",
  [K4. Left: number of distinct reachable subset sums for four weight distributions ($W = 2000$). Right: fraction of DP cells strictly improved by taking the current item. Reachability saturates quickly for wide/medium weights, while small weights and equal weights cover far fewer sum values; active-cell fractions also differ by distribution.],
)

Three observations stand out:

- *Sparse reachability does not reduce tabulation cost.* With all weights
  equal to 17, only 81 distinct sums (multiples of 17 up to 2000) are reachable
  even at $n = 80$, while the DP still processes all $n(W+1)$ cells. With wide
  weights $[1, 200]$, reachable sums approach 1994 out of 2001 by $n approx 60$.
  State-space sparsity is therefore an algorithmic opportunity (bitsets,
  frontier DP, meet-in-the-middle), not something the full table exploits.
- *Small weights make almost every cell active:* for weights in $[1, 10]$, the
  fraction of improved cells stays about 95-99%, because many small items
  progressively improve capacity states.
- *Wide weights activate fewer DP cells:* for weights in $[1, 200]$, the
  improved-cell fraction drops to about 47% by $n = 80$, since many items are
  too heavy for most capacities or are dominated by earlier choices.

= Implementation Notes and Engineering Trade-offs

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  table.header([*Variant*], [*Time*], [*Memory*], [*Reconstruction*]),
  [2D table], [$O(n W)$], [$O(n W)$], [backtrack from $F[n, W]$],
  [1D rolling array], [$O(n W)$], [$O(W)$], [not directly; need decisions / divide-and-conquer],
  [memoized recursion], [$O(n W)$ states worst case], [$O(n W)$], [pass chosen items or parent links],
  [meet-in-the-middle], [$O(n 2^(n/2))$], [$O(2^(n/2))$], [enumerate chosen subsets],
  [brute force], [$O(2^n)$], [$O(1)$ extra], [mask enumeration],
)

- *Reconstruction versus memory.* The 1D array gives the optimal value but
  discards the decisions needed to recover the subset. Options are: store the
  2D table when memory permits; keep one bit per cell (take/skip) using a
  bitset; or use Hirschberg-style divide-and-conquer recomputation to recover
  the subset with $O(W)$ memory at extra log-factor time.
- *Integer types.* Values can grow up to $n dot max v_i$; in C/C++ use
  `long long` when the sum can exceed 32-bit range. Python integers do not
  overflow, which is why the reference implementation uses plain `int`.
- *Zero capacity and empty items.* The base row $F[0, w] = 0$ and empty item
  list give answer 0; the recurrence handles $w_i > W$ naturally by skipping.
- *Measured pure-Python probe.* For reference, the rolling-array Python
  implementation averaged 0.00179 s for $(n, W) = (40, 500)$, 0.00433 s for
  $(40, 1000)$, 0.00938 s for $(40, 2000)$, and 0.01876 s for $(80, 2000)$
  across five runs; the near-linear growth in $n W$ matches the complexity
  analysis (absolute times are machine-dependent).

= Limitations and Scope

- The DP requires positive integer weights and $W$ small enough that $n W$ is
  tractable. For huge $W$ and small $n$, meet-in-the-middle is preferable; for
  huge $n$ and huge $W$, exact 0/1 knapsack is practically intractable in
  general (weak NP-hardness) and approximation algorithms or branch-and-bound
  are needed.
- Values were assumed non-negative; negative values are harmless (the base
  values remain 0 and such items are never beneficial) but are not the typical
  formulation.
- The greedy experiment uses one natural density-sorting rule; other
  heuristics (value sorting, weight sorting, local search, FPTAS scaling) may
  perform differently. The report's claim is only that density greedy is not
  exact for 0/1 knapsack.
- Validation covers $n <= 12$ exhaustively against brute force and 1920
  instances; the DP correctness proof covers all valid instances, so the
  experiment serves as implementation verification rather than a proof
  substitute.

= Conclusion

0/1 knapsack is the cleanest demonstration of the power and the limits of
dynamic programming. The recurrence $F[i, w] = max(F[i-1, w],
F[i-1, w-w_i] + v_i)$ follows from the binary decision on the last item, and
induction proves both the optimal value and the traceback reconstruction. The
same recurrence can be compressed in place to a single capacity array by
iterating $w$ downwards, reducing memory from $O(n W)$ to $O(W)$ without
changing the $O(n W)$ time bound. The complexity is pseudo-polynomial: the
table is polynomial in the numeric capacity $W$, not in its bit length, which
explains both why the algorithm is fast for moderate capacities and why the
problem remains weakly NP-hard. Empirically, a one-dimensional DP, a
two-dimensional DP, meet-in-the-middle, and brute force agree on all 1920
tested small instances; density-greedy is exact only about half the time and
can lose over 15% of value; and weight distributions dramatically change the
sparsity of reachable subset sums while the full DP still scans every cell.
Choosing between tabulation, rolling arrays, meet-in-the-middle, and
heuristics is therefore a quantitative engineering decision driven by
$n$, $W$, memory, and the required exactness.

= References

#set par(justify: false, leading: 0.45em)
#set text(size: 9.2pt)

#block[
  [1] R. Bellman, *Dynamic Programming.* Princeton University Press, 1957.
]

#block[
  [2] H. Kellerer, U. Pferschy, and D. Pisinger, *Knapsack Problems.*
  Springer, 2004.
]

#block[
  [3] E. Horowitz and S. Sahni, "Computing partitions with applications to the
  subset sum problem," *Journal of the ACM,* vol. 21, no. 2, pp. 277-292, 1974.
]

#block[
  [4] T. H. Cormen, C. E. Leiserson, R. L. Rivest, and C. Stein, *Introduction
  to Algorithms,* 4th ed., MIT Press, 2022.
]

#block[
  [5] J. Kleinberg and E. Tardos, *Algorithm Design.* Pearson, 2006.
]

#block[
  [6] V. V. Vazirani, *Approximation Algorithms.* Springer, 2001.
]
