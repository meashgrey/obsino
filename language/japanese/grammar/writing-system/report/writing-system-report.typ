// Japanese grammar report: writing system and pronunciation.
// Leaf node: language/japanese/grammar/writing-system

#let meta = yaml("../keywords.yaml")

#set document(title: meta.title, author: "AshGrey")
#set text(font: ("Libertinus Serif", "Noto Serif CJK JP", "Noto Serif CJK SC"), lang: "ja", size: 10.5pt)
#set par(justify: false, leading: 0.65em)
#set heading(numbering: "1.")
#show heading: set text(font: ("Libertinus Sans", "Noto Sans CJK JP", "Noto Sans CJK SC"))
#show raw: set text(font: ("Cascadia Code", "Noto Sans Mono CJK JP"))
#show link: set text(fill: blue)
#set table(inset: 4.5pt, stroke: 0.4pt + luma(190))

#align(center)[
  #text(size: 1.5em, weight: "bold")[#meta.title]
  #v(0.2em)
  #text(fill: gray)[Object: #meta.object · Topic: #meta.topic]
]
#v(0.3em)

#block(width: 100%, fill: luma(246), inset: (x: 10pt, y: 6pt), radius: 2pt)[
  *Keywords:* #meta.keywords.join("; ")
]

= Scope and essential question

#block(
  width: 100%,
  fill: luma(246),
  inset: (x: 10pt, y: 7pt),
  radius: 2pt,
  stroke: (left: 1.8pt + rgb("#1f6fb2")),
)[
  *How do the three Japanese scripts work together, and how do the sounds of
  Japanese change when kana combine or double?*
]

Japanese uses three scripts: *hiragana* (平仮名) for grammatical endings and
native words, *katakana* (片仮名) for loanwords and emphasis, and *kanji* (漢字)
for content words. They are not three separate languages; a single sentence
normally mixes all three.

= Hiragana and katakana

Both kana sets represent the same syllable inventory. Each kana normally
represents one *mora* (拍), a timing unit. A short vowel is one mora; a long
vowel counts as two mora.

#table(
  columns: (auto, auto, auto, auto, auto),
  align: center,
  table.header(
    [*Vowel*], [*Hiragana*], [*Katakana*], [*Romaji*], [*Note*],
  ),
  [a], [あ], [ア], [a], [open],
  [i], [い], [イ], [i], [front],
  [u], [う], [ウ], [u], [unrounded],
  [e], [え], [エ], [e], [open],
  [o], [お], [オ], [o], [rounded],
)

The five base vowels combine with consonant rows to form the gojūon (五十音)
table. For example, the k-row is か き く け こ in hiragana and カ キ ク ケ コ
in katakana. Katakana shapes are often remembered through Chinese character
origins: ア comes from 阿, イ from 伊, ウ from 宇, and so on. The full list of
origins is kept in the sibling vocabulary leaf at `../../vocabulary/`.

= Dakuon and handakuon

Two small marks change the consonant of a kana:

- *Dakuon* (濁音): ゛ changes k, s, t, h rows to voiced sounds.
- *Handakuon* (半濁音): ゜ changes the h row to p sounds.

#table(
  columns: (auto, auto, auto),
  align: center,
  table.header([*Unvoiced*], [*Dakuon*], [*Handakuon*]),
  [か・サ・タ・ハ], [が・ざ・だ・ば], [ぱ],
  [カ・サ・タ・ハ], [ガ・ザ・ダ・バ], [パ],
  [e.g. か -> が], [e.g. さ -> ざ], [e.g. は -> ぱ],
)

With dakuten, the h row becomes b (は -> ば, ひ -> び, ふ -> ぶ, へ -> べ,
ほ -> ぼ) and with handakuten it becomes p (は -> ぱ, ひ -> ぴ, ふ -> ぷ,
へ -> ぺ, ほ -> ぽ).

= Sokuon, chōon, and yōon

== Sokuon (small っ / ッ)

A small つ or ツ before a consonant creates a *sokuon* (促音): a short pause
that counts as one mora. In romaji it doubles the following consonant.

#table(
  columns: (auto, auto, auto),
  table.header([*Word*], [*Romaji*], [*Meaning*]),
  [がっこう], [gakkō], [school],
  [きって], [kitte], [stamp],
  [ちょっと], [chotto], [a little],
  [サッカー], [sakkā], [soccer],
  [バッグ], [baggu], [bag],
)

== Chōon (long vowels)

A *chōon* (長音) is a vowel held for two mora. In hiragana, long o is often
written おう or おお, long u as うう; in katakana, a long vowel is marked with
the length bar ー.

#table(
  columns: (auto, auto, auto),
  table.header([*Kana*], [*Romaji*], [*Meaning*]),
  [おかあさん], [okaasan], [mother],
  [おにいさん], [oniisan], [older brother],
  [おとうさん], [otōsan], [father],
  [がっこう], [gakkō], [school],
  [コーヒー], [kōhī], [coffee],
  [コンピューター], [konpyūtā], [computer],
)

== Yōon (contracted sounds)

A small ゃ, ゅ, or ょ combines with an i-ending kana to produce a single
contracted syllable:

#table(
  columns: (auto, auto, auto),
  align: center,
  table.header([*Base*], [*Combined*], [*Romaji*]),
  [き + ゃ], [きゃ], [kya],
  [き + ゅ], [きゅ], [kyu],
  [き + ょ], [きょ], [kyo],
  [し + ゃ], [しゃ], [sha],
  [し + ゅ], [しゅ], [shu],
  [し + ょ], [しょ], [sho],
  [ち + ゃ], [ちゃ], [cha],
  [に + ょ], [にょ], [nyo],
  [リ + ュ], [リュ], [ryu],
)

= Pitch accent

Japanese word accent is based on pitch, not stress. A word is described by
which mora carries the *downstep* (where the pitch falls). A common teaching
model uses four types:

#table(
  columns: (auto, auto, 1fr),
  table.header([*Type*], [*Pitch pattern*], [*Description*]),
  [Heiban], [L-H-L-H...], [no downstep; particles stay high],
  [Atamadaka], [H-L-L...], [first mora high, then falls],
  [Nakadaka], [L-H...H-L...], [rise after first mora, then fall inside the word],
  [Odaka], [L-H...H-L], [final mora high; particle causes the fall],
)

The kana sequence and the dictionary accent pattern determine pronunciation.
When reading aloud, keep each mora the same length, treat っ and ん as full
mora, and preserve the long-vowel length in ー, う, and おう.

= Summary

Japanese writing is a layered system: kana encode mora-sized syllables,
dakuten and handakuten change consonant voicing, small っ and ゃゅょ modify
timing and syllabification, and pitch accent distinguishes words with identical
kana. These sound rules are the foundation for the conjugation rules in the
grammar reports.
