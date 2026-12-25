// Obsino inquiry-based learning article template.
// Copy this file to a leaf node folder as `article.typ`, then fill in the
// metadata and replace the guiding prompts with your own inquiry.

#set document(
  title: "Object title",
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
#show raw: set text(font: "Libertinus Mono")
#show raw.where(block: true): set text(size: 0.85em)
#show raw.where(block: false): set text(fill: orange)
#show link: set text(fill: blue)
#show figure: it => block(width: 100%, align(center, it))

#let object-meta(
  topic: [Topic],
  object: [Object],
  domain: [Domain / branch],
  sources: (),
) = {
  table(
    columns: (auto, 1fr),
    stroke: none,
    inset: (x: 0pt, y: 4pt),
    [*Topic:*], topic,
    [*Object:*], object,
    [*Domain:*], domain,
    [*Sources:*], if sources.len() == 0 { [—] } else { sources.join(", ") },
  )
  v(1em)
}

#align(center)[
  #set text(size: 11pt)
  #text(fill: gray)[_Inquiry-based learning article_]

  #v(0.2em)
  #text(size: 1.6em, weight: "bold")[Object title]
  #v(0.2em)
  #text(fill: gray)[One-sentence description of the object of inquiry]
]

#v(0.6em)

#object-meta(
  topic: [Topic],
  object: [Object],
  domain: [Natural science / Chemistry / Organic],
  sources: (),
)

= Essential question

#block(
  width: 100%,
  inset: 12pt,
  fill: luma(245),
  radius: 4pt,
)[
  *What question drives this inquiry?* Write one open, testable question that
  cannot be answered by a single recall step. Example: _Why does an alkyl
  halide prefer substitution under one set of conditions and elimination under
  another?_
]

= What I already know

List the prior ideas, observations, or textbook claims you bring into this
inquiry. Mark which ones you can justify and which ones are assumptions.

- Prior idea 1: ...
- Prior idea 2: ...

= Observe and wonder

Describe the concrete phenomenon, structure, reaction, or data that prompted
the question. Include a figure, a table, or a small calculation when useful.

#figure(
  rect(width: 70%, height: 3cm, stroke: 0.5pt + gray)[Figure placeholder],
  caption: [Caption explaining what the figure shows and what to notice],
)

= Hypothesize

State a provisional answer and the prediction it makes. A useful hypothesis
explains *why* and predicts *what would change if the mechanism or model were
different*.

#block(
  width: 100%,
  inset: 12pt,
  fill: luma(245),
  radius: 4pt,
)[
  *Hypothesis:* ...

  *Prediction:* If ... then ...
]

= Investigate

Work through the evidence: derivations, mechanistic steps, comparisons, source
code in `src/`, or data collected in a report under `report/`. Show the chain
of reasoning rather than only the conclusion.

== Evidence from the model or source

...

#for item in ([First observation], [Second observation]) [
  - #item
]

= Template rendering test

#quote(block: true)[
  This block is a font and math rendering check using Libertinus Serif,
  Libertinus Sans, Libertinus Mono, and Libertinus Math. Replace it with real
  inquiry content when authoring an article.
]

The frame-aligned point error, the structure-prediction objective introduced
with AlphaFold2 and carried into AlphaFold3, exercises fractions, summations,
subscripts, operators, norms, and blackboard-bold symbols:

$ cal(L)_"FAPE" = 1 / (|cal(T)|) sum_(t in cal(T)) 1 / (|P_t|) sum_(p in P_t) min_(R in "SO"(3), thin t' in RR^3) ||t' + R bold(x)_p - bold(y)_p|| $

Inline math check: $delta^+ "C" - "X" delta^-$, $integral_0^infinity e^(-x^2) dif x = sqrt(pi) / 2$,
and $mat(1, 2; 3, 4) in RR^(2 times 2)$.

== A worked check

Include at least one concrete check: a numeric example, a limiting case, a
counterexample, or a comparison with experiment.

$ "example" = ... $

= Explain

Build the answer to the essential question. Define new terms in your own words,
connect the evidence to the model, and state any assumptions or open conflicts.

#block(
  width: 100%,
  inset: 12pt,
  fill: luma(245),
  radius: 4pt,
)[
  *Answer:* ...
]

= Evaluate and extend

Test your explanation against a new case. Then transfer the idea to a related
object or design a small experiment or script that would falsify it.

*New case:* ...

*Possible falsification:* ...

*Transfer:* ...

= Reflect

Record what changed in your understanding, one remaining confusion, and the
next question you want to investigate.

- I used to think ..., now I understand ...
- Still unclear: ...
- Next question: ...

= References and sources

- Source 1: ...
- Source 2: ...
