// Japanese vocabulary index rendered from editable YAML files.
// Leaf node: language/japanese/vocabulary

#let meta = yaml("../keywords.yaml")

#set document(
  title: meta.title,
  author: "AshGrey",
)

#set text(
  font: ("Libertinus Serif", "Noto Serif CJK JP", "Noto Serif CJK SC"),
  lang: "ja",
  size: 9.5pt,
)
#set par(justify: false, leading: 0.65em)
#set heading(numbering: "1.")
#show heading: set text(font: ("Libertinus Sans", "Noto Sans CJK JP", "Noto Sans CJK SC"))
#show raw: set text(font: ("Cascadia Code", "Noto Sans Mono CJK JP"))
#show raw.where(block: true): set text(size: 0.85em)
#show raw.where(block: false): set text(fill: orange)
#show link: set text(fill: blue)
#set table(inset: 4pt, stroke: 0.4pt + luma(190))
#show table: set text(size: 8.6pt)

#let data-files = (
  "katakana.yaml",
  "family.yaml",
  "numbers.yaml",
  "verbs.yaml",
  "adjectives.yaml",
  "nouns.yaml",
  "adverbs.yaml",
)

#align(center)[
  #text(size: 1.5em, weight: "bold")[#meta.title]
  #v(0.2em)
  #text(fill: gray)[Object: #meta.object · Topic: #meta.topic]
]
#v(0.3em)

#block(
  width: 100%,
  fill: luma(246),
  inset: (x: 10pt, y: 6pt),
  radius: 2pt,
)[
  *Keywords:* #meta.keywords.join("; ")
]

= How to edit vocabulary

Each table in this report is generated directly from one YAML file under
`vocabularies/`. To add or correct a word, edit the matching YAML file:

#table(
  columns: (auto, 1fr),
  table.header([*File*], [*Content*]),
  [`katakana.yaml`], [Katakana shapes and character-based memory aids],
  [`family.yaml`], [Family terms and usage situations],
  [`numbers.yaml`], [Number readings, place values, decimals, fractions, and counters],
  [`verbs.yaml`], [Verbs and conjugation classes],
  [`adjectives.yaml`], [i-adjectives and na-adjectives],
  [`nouns.yaml`], [Nouns grouped by meaning],
  [`adverbs.yaml`], [Adverbs grouped by meaning],
)

A vocabulary file has this shape:

```yaml
title: "Katakana origins"
description: "short description"
sections:
  - title: "Katakana origins"
    columns:
      - key: "kana"
        label: "Katakana"
      - key: "romaji"
        label: "Romaji"
      - key: "origin"
        label: "Origin / memory aid"
    rows:
      - kana: "ア"
        romaji: "a"
        origin: "the left ear radical of 阿"
```

To add a new vocabulary file, create it under `vocabularies/` and append its
filename to `data-files` at the top of `report/vocabulary-report.typ`.

= Vocabulary tables

#for name in data-files [
  #let data = yaml("../vocabularies/" + name)
  == #data.title
  #if data.at("description", default: none) != none [
    #data.at("description")
  ]
  #for sec in data.sections [
    === #sec.title
    #if sec.at("note", default: none) != none [
      #block(
        width: 100%,
        fill: luma(246),
        inset: (x: 8pt, y: 5pt),
        radius: 2pt,
      )[#sec.at("note")]
    ]
    #let cols = sec.columns
    #table(
      columns: cols.enumerate().map(((i, col)) => if i == cols.len() - 1 { 1fr } else { auto }),
      table.header(..cols.map(col => col.label)),
      ..sec.rows
        .map(row => cols.map(col => [#row.at(col.key, default: "-")]))
        .flatten(),
    )
  ]
]
