// Inquiry report: from bits and logic gates to a 1-bit full adder.
// Leaf node: engineering/computer/architecture/full-adder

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
#set table(inset: 4pt, stroke: 0.4pt + luma(190))
#show table: set text(size: 9.5pt)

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
#v(0.4em)

#block(
  width: 100%,
  fill: luma(246),
  inset: (x: 10pt, y: 6pt),
  radius: 2pt,
)[
  *Keywords:* #meta.keywords.join("; ")
]

= Scope and essential question

#callout[
  *How can a computer add two bits using only simple on/off decisions, and how
  does a one-bit adder become a building block for adding larger numbers?*
]

This report starts from the smallest idea in a computer: a bit that is either
0 or 1. It introduces logic gates one at a time, combines them into a half
adder and then a full adder, and chains full adders into a multi-bit adder.
No prior knowledge of computer architecture is assumed. The only prerequisite
is ordinary binary arithmetic: $1 + 1 = 10$ in base two.

= Starting point: what is a bit?

A *bit* is a value with exactly two possibilities, written 0 and 1. In a real
digital circuit these values are represented by two voltage ranges: a low
voltage is interpreted as 0 and a high voltage as 1. The exact voltage does
not matter at the logic level; the circuit only needs to distinguish the two
ranges reliably.

Two conventions make binary arithmetic easy to connect to circuits:

- *Boolean algebra* treats 0 as false and 1 as true. An operation such as AND
  returns 1 only when both inputs are 1.
- *Binary place value* means a multi-bit number is a sequence of bits, each
  carrying a weight that doubles as we move left. For example,
  $1010_2 = 1 dot 2^3 + 0 dot 2^2 + 1 dot 2^1 + 0 dot 2^0 = 10$.

The key architectural idea is *abstraction*: we describe a circuit by what its
inputs and outputs mean, not by the transistors inside it.

= Logic gates as tiny decision makers

A *logic gate* is a small circuit that takes one or two input bits and
produces one output bit according to a fixed rule. We can describe every gate
completely by its *truth table*, a list of the output for every possible input
combination.

The three gates used in this report are:

- *NOT*: one input; the output is the opposite bit. $op("NOT")(0) = 1$ and
  $op("NOT")(1) = 0$.
- *AND*: two inputs; the output is 1 only when both inputs are 1.
- *OR*: two inputs; the output is 1 when at least one input is 1.
- *XOR* (exclusive OR): two inputs; the output is 1 when the inputs are
  different.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: center,
    table.header(
      [*A*], [*B*], [*A AND B*], [*A OR B*], [*A XOR B*],
    ),
    [0], [0], [0], [0], [0],
    [0], [1], [0], [1], [1],
    [1], [0], [0], [1], [1],
    [1], [1], [1], [1], [0],
  ),
  caption: [Truth tables for the two-input gates used to build an adder.],
)

Notice that XOR behaves like binary addition *without the carry*:

$ 0 + 0 = 0, quad 0 + 1 = 1, quad 1 + 0 = 1, quad 1 + 1 = 0 "with carry" 1. $

The sum bit of a one-bit addition is therefore exactly XOR. The missing piece
is the carry bit.

= Building a half adder

Adding two one-bit numbers produces two outputs: a *sum* bit and a *carry*
bit. A circuit that does this is called a *half adder*. From the truth table
above:

$ op("sum") = A op("XOR") B, quad op("carry") = A op("AND") B. $

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: center,
    table.header([*A*], [*B*], [*sum*], [*carry*]),
    [0], [0], [0], [0],
    [0], [1], [1], [0],
    [1], [0], [1], [0],
    [1], [1], [0], [1],
  ),
  caption: [Half adder: XOR gives the sum and AND gives the carry.],
)

A half adder is enough for the rightmost bit of a multi-bit addition, where
there is no incoming carry. Every other bit position also has to accept a
carry from the position to its right. We need one more input.

= The full adder

A *full adder* adds three bits: two operands $A$ and $B$, and an incoming carry
$C_"in"$. It produces a sum bit $S$ and an outgoing carry $C_"out"$.

The three inputs represent the arithmetic total $A + B + C_"in"$, which can be
0, 1, 2, or 3. The pair $(C_"out", S)$ is the two-bit binary representation of
that total:

- total 0: $C_"out" S = 00$
- total 1: $C_"out" S = 01$
- total 2: $C_"out" S = 10$
- total 3: $C_"out" S = 11$

== Deriving the equations

We first add $A$ and $B$ with a half adder, producing an intermediate bit
$p = A op("XOR") B$ and a first carry $g = A op("AND") B$. Then we add the incoming carry:

$ S = p op("XOR") C_"in" = A op("XOR") B op("XOR") C_"in". $

A carry is produced in either of two situations:

- $A$ and $B$ are both 1, so $g = A op("AND") B = 1$; or
- $A op("XOR") B = 1$ and $C_"in" = 1$, so $p op("AND") C_"in" = 1$.

Combining those cases with OR gives:

$ C_"out" = (A op("AND") B) op("OR") ((A op("XOR") B) op("AND") C_"in"). $

The wiring is shown in Figure 1. Two XOR gates compute the sum, two AND gates
find the two carry conditions, and one OR gate combines them.

#figure(
  image("figures/full-adder-wiring.svg", width: 100%),
  caption: [A 1-bit full adder made from two half adders. The intermediate
    signal $p = A op("XOR") B$ is reused by both the sum path and the second carry
    condition.],
)

== Checking every input

A truth table lists all eight input combinations, so it proves that the
expressions match binary addition for every possible input of one bit.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    align: center,
    table.header(
      [*A*], [*B*], [$C_"in"$], [$p = A xor B$], [*S*], [$C_"out"$],
    ),
    [0], [0], [0], [0], [0], [0],
    [0], [0], [1], [0], [1], [0],
    [0], [1], [0], [1], [1], [0],
    [0], [1], [1], [1], [0], [1],
    [1], [0], [0], [1], [1], [0],
    [1], [0], [1], [1], [0], [1],
    [1], [1], [0], [0], [0], [1],
    [1], [1], [1], [0], [1], [1],
  ),
  caption: [Full adder truth table. The script `src/full_adder.py` checks
    every row against ordinary binary addition.],
)

For example, the row $(A, B, C_"in") = (1, 1, 1)$ gives $S = 1$ and
$C_"out" = 1$, which is the binary result 11, equal to decimal 3. The row
$(1, 1, 0)$ gives $S = 0$, $C_"out" = 1$, which is binary 10, equal to decimal 2.

#callout[
  *Check by script.* `src/full_adder.py` evaluates all four half-adder rows
  and all eight full-adder rows, asserts that $S = (A + B + C_"in") mod 2$ and
  $C_"out" = floor((A + B + C_"in") / 2)$, and saves the result to
  `src/full_adder_results.json`.
]

= From one bit to multi-bit addition

A full adder handles one column of binary addition. To add two 4-bit numbers,
we place four full adders side by side:

- the rightmost full adder receives carry $C_0 = 0$ and produces sum bit $S_0$
  and carry $C_1$;
- the next full adder consumes $C_1$ and produces $S_1$ and $C_2$;
- the pattern continues through $S_3$, ending with final carry $C_4$.

This arrangement is called a *ripple-carry adder* because each carry
"ripples" from right to left until it reaches the next stage.

#figure(
  image("figures/ripple-carry-4bit.svg", width: 100%),
  caption: [A 4-bit ripple-carry adder made by chaining four 1-bit
    full adders. The inputs $A_i$ and $B_i$ enter each stage, and $C_i$ is the
    carry passed to the next stage on the left.],
)

A worked example with $A = 1011_2$ (11) and $B = 0110_2$ (6):

#table(
  columns: (auto, auto, auto, auto, auto, auto, auto),
  align: center,
  table.header([*Bit*], [*3*], [*2*], [*1*], [*0*]),
  [$A$], [1], [0], [1], [1],
  [$B$], [0], [1], [1], [0],
  [$A + B$], [1], [0], [0], [0], [1],
)

Reading the final carry and the sum bits gives $C_4 = 1$ and
$S_3 S_2 S_1 S_0 = 0001$, so the result is $10001_2 = 17$, which matches
$11 + 6$.

The ripple-carry design works for any bit width, but it has a timing issue:
the leftmost sum cannot be final until every carry has passed through all
earlier stages. The delay therefore grows with the number of bits. This is a
first glimpse of why computer architecture is more than Boolean logic: the
same correct function can have very different speed depending on how the
blocks are arranged.

= Why this matters for computer architecture

A full adder is small, but it already contains the essential pattern of a
processor:

- *Data* is represented by bits and processed by gates.
- *Reusable blocks* such as the full adder hide circuit details behind a
  clear input-output contract.
- *Composition* builds a larger function, multi-bit addition, from identical
  smaller blocks.
- *Timing* becomes a real design constraint as soon as blocks are chained.

In a complete processor, an arithmetic logic unit (ALU) contains adder
circuits and selects an operation such as add, subtract, or compare. Registers
store bits, and a clock tells the processor when to move values from one
stage to the next. Those topics come later; the full adder is the first
building block on which they rest.

= Conclusion

Starting only from the idea of a bit and two-input Boolean gates, we built a
circuit that computes the complete addition of three one-bit inputs. The XOR
gate produces the sum bit, the AND and OR gates combine the carry conditions,
and the resulting full adder is verified by its eight-row truth table.
Chaining full adders produces a ripple-carry adder that adds arbitrarily wide
binary numbers. The design is simple and correct, and its carry chain already
exposes the central architectural trade-off between functionality and delay.

= References

- Claude E. Shannon, "A symbolic analysis of relay and switching circuits,"
  *Transactions of the American Institute of Electrical Engineers*, vol. 57,
  no. 12, pp. 713-723, 1938.
  DOI: [10.1109/T-AIEE.1938.5057767](https://doi.org/10.1109/T-AIEE.1938.5057767).
- Truth-table verification and generated figures: `src/full_adder.py`.
