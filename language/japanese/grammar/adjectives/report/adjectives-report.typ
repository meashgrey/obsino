// Japanese grammar report: adjectives and adjectival nouns.
// Leaf node: language/japanese/grammar/adjectives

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
  stroke: (left: 1.8pt + rgb("#7b4fa0")),
)[
  *Why do Japanese adjectives fall into two conjugation types, and how do their
  forms change before です, before nouns, before verbs, and in comparisons?*
]

There are two adjective classes: *i-adjectives* (い形容詞, *i-keiyōshi*), which
end in い in dictionary form, and *na-adjectives* / adjectival nouns (形容動詞,
*keiyōdōshi*), which use な before a noun and です as a predicate.

= い-adjectives

Take 高い (*takai*, high) as a model. The final い changes to express negation,
past, and connection.

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Form*], [*Pattern*], [*Example*]),
  [present affirmative], [〜いです], [この山は高いです。 *Kono yama wa takai desu.*],
  [present negative], [〜くありません / 〜くないです], [高くありません *takaku arimasen*],
  [past affirmative], [〜かったです], [高かったです *takakatta desu*],
  [past negative], [〜くありませんでした / 〜くなかったです], [高くありませんでした *takaku arimasen deshita*],
  [te-form], [〜くて], [高くて美しい *takakute utsukushii* high and beautiful],
  [adverbial], [〜く], [高くなる *takaku naru* become high],
  [attributive], [dictionary form + noun], [高い山 *takai yama* a high mountain],
)

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Use*], [*Form*], [*Example*]),
  [terminal], [高い], [この山は高い。 *Kono yama wa takai.*],
  [attributive], [高い + noun], [高い山 *takai yama*],
  [continuative], [高く], [高くなる / 高くない *takaku naru / takakunai*],
  [past continuative], [高かった], [高かったです *takakatta desu*],
  [te-form], [高くて], [高くて美しい *takakute utsukushii*],
  [adverbial], [高く], [高くしてください *takaku shite kudasai*],
)

Common i-adjectives include 温かい (*atatakai*, warm), 寒い (*samui*, cold),
暑い (*atsui*, hot), 涼しい (*suzushii*, cool), 大きい (*ōkii*, big), 小さい
(*chiisai*, small), 長い (*nagai*, long), 短い (*mijikai*, short), 楽しい
(*tanoshii*, fun), 忙しい (*isogashii*, busy), and 難しい (*muzukashii*,
difficult).

= な-adjectives

な-adjectives behave like nouns in the present affirmative and use な before a
noun. Their negative is 〜ではありません (or 〜じゃありません), and their past is
〜でした.

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Form*], [*Pattern*], [*Example*]),
  [present affirmative], [adjective + です], [この町は静かです。 *Kono machi wa shizuka desu.*],
  [present negative], [adjective + ではありません], [静かではありません *shizuka dewa arimasen*],
  [past affirmative], [adjective + でした], [静かでした *shizuka deshita*],
  [past negative], [adjective + ではありませんでした], [静かではありませんでした *shizuka dewa arimasen deshita*],
  [attributive], [adjective + な + noun], [静かな町 *shizuka na machi*],
  [continuative], [adjective + で], [静かで、きれいです *shizuka de, kirei desu*],
  [adverbial], [adjective + に], [静かにしてください *shizuka ni shite kudasai*],
  [te-form], [adjective + で], [静かで、きれいです *shizuka de, kirei desu*],
)

Common な-adjectives include 便利 (*benri*, convenient), 有名 (*yūmei*, famous),
静か (*shizuka*, quiet), にぎやか (*nigiyaka*, lively), きれい (*kirei*,
beautiful/clean), 暇 (*hima*, free), 大切 (*taisetsu*, important), 大変
(*taihen*, tough), and 無駄 (*muda*, wasteful).

= Comparison with adjectives

#table(
  columns: (auto, 1.3fr),
  table.header([*Pattern*], [*Example*]),
  [A は B より ...], [東京は大阪より大きいです。 *Tōkyō wa Ōsaka yori ōkii desu.* Tokyo is larger than Osaka.],
  [A は B ほど ... ない], [東京は大阪ほど大きくないです。 *Tōkyō wa Ōsaka hodo ōkikunai desu.* Tokyo is not as large as Osaka.],
  [A と B と どちらが ... ですか], [夏と冬とどちらが好きですか。 *Natsu to fuyu to dochira ga suki desu ka.* Which do you like, summer or winter?],
)

= Turning adjectives into verbs

An i-adjective becomes a verb meaning “become ...” with 〜くなる, and a
transitive “make ... become ...” with 〜くする:

#table(
  columns: (auto, auto, auto),
  table.header([*Adjective*], [*Intransitive change*], [*Transitive change*]),
  [高い *takai*], [高くなる *takaku naru*], [高くする *takaku suru*],
  [寒い *samui*], [寒くなる *samuku naru*], [寒くする *samuku suru*],
  [忙しい *isogashii*], [忙しくなる *isogashiku naru*], [忙しくする *isogashiku suru*],
)

A na-adjective uses 〜になる for becoming and 〜にする for making:

- 静かになる *shizuka ni naru* become quiet
- 静かにする *shizuka ni suru* make quiet

= Summary

i-adjectives conjugate by changing い into く, かった, or くて; na-adjectives
use です, で, な, and に. Both classes express states as predicates, modify
nouns, connect clauses, compare things, and can turn into verbs of change.
