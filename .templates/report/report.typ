// Obsino inquiry report template.
// Store reports in the leaf node's `report/` folder, next to `article.typ`
// and `src/`.

#set document(title: "Inquiry report")
#set text(
  font: ("Libertinus Serif", "Noto Serif CJK SC"),
  lang: "en",
  size: 11pt,
)
#set heading(numbering: "1.")
#show heading: set text(font: ("Libertinus Sans", "Noto Sans CJK SC"))
#show math.equation: set text(font: "Libertinus Math")
#show raw: set text(font: "Libertinus Mono")
#set par(justify: true)

#align(center)[
  #text(size: 1.5em, weight: "bold")[Inquiry report]
  #v(0.2em)
  #text(fill: gray)[Object: ... · Topic: ... · Date: ...]
]

= Purpose

What question or hypothesis was this report meant to test?

= Method

What was done, with which tools, data, or source code in `src/`? Include enough
detail that the investigation could be repeated.

= Results

Present observations, measurements, calculations, or generated outputs. Use
tables or figures where they clarify the result.

#table(
  columns: 3,
  align: center,
  [*Trial*], [*Input*], [*Observation*],
  [1], [...], [...],
)

= Discussion

Interpret the results against the hypothesis. Record errors, surprises, and
limitations.

= Conclusion and next step

State what the report supports, what it does not support, and the next inquiry
to run.

= References

- ...
