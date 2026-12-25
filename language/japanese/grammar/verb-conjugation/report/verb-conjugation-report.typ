// Japanese grammar report: verb classes and conjugation.
// Leaf node: language/japanese/grammar/verb-conjugation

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
  stroke: (left: 1.8pt + rgb("#b8860b")),
)[
  *How does a Japanese verb change its ending to express politeness, tense,
  negation, connection, ability, and mood, and how can all verbs be sorted into
  four conjugation classes?*
]

Japanese verbs are dictionary-form words ending in a *u*-row kana. Once the
class is known, almost every form is produced by a regular sound change. The
main exception patterns are memorized separately: 帰る (*kaeru*) and 入る
(*hairu*) are godan despite ending in る, and 行く (*iku*) has an irregular
te-form 行って.

= The four verb classes

#table(
  columns: (auto, auto, 1.3fr),
  table.header([*Class*], [*Shape*], [*Examples*]),
  [五段 (godan)], [final kana moves among a/i/u/e/o rows], [書く、読む、話す、待つ、死ぬ、遊ぶ、泳ぐ],
  [一段 (ichidan)], [ends in る; preceding kana is i/e row], [食べる、見る、起きる、寝る],
  [サ変 (sa-hen)], [する and noun + する], [する、勉強する、予習する],
  [カ変 (ka-hen)], [only 来る], [来る],
)

Transitivity matters because を marks the object of a transitive verb:
本を読む (*hon o yomu*, read a book), while an intransitive verb such as
学校に行く (*gakkō ni iku*, go to school) does not take を for its subject.

= The polite ます form

For godan verbs, move the final kana from the u-row to the i-row and add ます.
For ichidan verbs, remove る and add ます. する becomes します; 来る becomes
来ます (きます).

#table(
  columns: (auto, auto, auto),
  table.header([*Class*], [*Rule*], [*Example*]),
  [Godan], [u-row -> i-row + ます], [書く -> 書きます、読む -> 読みます],
  [Ichidan], [drop る + ます], [食べる -> 食べます、見る -> 見ます],
  [サ変], [する -> します], [勉強する -> 勉強します],
  [カ変], [来る -> 来ます], [来ます (きます)],
)

#table(
  columns: (auto, auto, 1fr),
  table.header([*Tense / polarity*], [*Form*], [*Example*]),
  [present affirmative], [ます], [行きます *ikimasu* go / will go],
  [present negative], [ません], [行きません *ikimasen* do / will not go],
  [past affirmative], [ました], [行きました *ikimashita* went],
  [past negative], [ませんでした], [行きませんでした *ikimasen deshita* did not go],
)

= The て-form and た-form

The *te-form* (て形, *te-kei*) connects clauses and expresses sequence, cause,
manner, or state. The *ta-form* (た形) is the plain past and is formed from the
same sound changes with て -> た and で -> だ.

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Final kana*], [*Rule*], [*Examples*]),
  [う・つ・る], [-> って], [買う -> 買って、待つ -> 待って、帰る -> 帰って],
  [む・ぶ・ぬ], [-> んで], [読む -> 読んで、遊ぶ -> 遊んで、死ぬ -> 死んで],
  [く], [-> いて], [書く -> 書いて、働く -> 働いて],
  [ぐ], [-> いで], [泳ぐ -> 泳いで],
  [す], [-> して], [話す -> 話して],
)

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Class*], [*Rule*], [*Examples*]),
  [Ichidan], [drop る + て], [食べる -> 食べて、見る -> 見て、寝る -> 寝て],
  [サ変], [する -> して], [勉強する -> 勉強して],
  [カ変], [来る -> 来て], [来て (きて)],
  [Exception], [行く -> 行って], [行って (itte), not 行いて],
)

The た-form simply uses the same table: 読んで (*yonde*) becomes 読んだ (*yonda*),
食べて (*tabete*) becomes 食べた (*tabeta*), and 来て (*kite*) becomes 来た
(*kita*).

= The ない-form and mizenkei

The *mizenkei* (未然形) is the stem before the negative auxiliary ない. Godan
verbs change the final kana to the a-row; verbs ending in う use わ. Ichidan
verbs drop る; する becomes し; 来る becomes 来 (こ).

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Class*], [*Rule*], [*Examples*]),
  [Godan], [u-row -> a-row; う -> わ], [書く -> 書かない、読む -> 読まない、買う -> 買わない],
  [Ichidan], [drop る], [食べる -> 食べない、見る -> 見ない],
  [サ変], [する -> しない], [勉強する -> 勉強しない],
  [カ変], [来る -> 来ない], [来ない (こない)],
)

#table(
  columns: (auto, auto, 1fr),
  table.header([*Form*], [*Example*], [*Meaning*]),
  [plain negative], [行かない *ikanai*], [do / will not go],
  [polite negative], [行きません *ikimasen*], [do / will not go (polite)],
  [plain past negative], [行かなかった *ikanakatta*], [did not go],
)

= Potential, passive, causative, and other forms

The potential form expresses “can do”. Ichidan verbs add られる; godan verbs
move the final kana to the e-row and add る; する becomes できる; 来る becomes
来られる.

#table(
  columns: (auto, auto),
  table.header([*Dictionary form*], [*Potential form*]),
  [書く *kaku*], [書ける *kakeru*],
  [読む *yomu*], [読める *yomeru*],
  [食べる *taberu*], [食べられる *taberareru*],
  [する *suru*], [できる *dekiru*],
  [来る *kuru*], [来られる *korareru*],
)

Other important derived forms follow the same stems:

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Form*], [*Formation*], [*Example*]),
  [potential], [e-row + る / られる], [日本語が話せます。 *Nihongo ga hanasemasu.* I can speak Japanese.],
  [passive], [a-row + れる / られる], [食べられる *taberareru* is eaten],
  [causative], [a-row + せる / させる], [食べさせる *tabesaseru* make someone eat],
  [causative-passive], [causative + passive], [食べさせられる *tabesaserareru* be made to eat],
  [volitional], [o-row + う / よう], [行こう *ikō* let's go],
  [imperative], [e-row / ろ], [行け *ike* go!],
  [conditional], [e-row + ば], [行けば *ikeba* if ... go],
)

= Compound and noun-modifying forms

The *rentaikei* (連体形, attributive form) lets a verb modify a noun directly:

#table(
  columns: (auto, auto, 1fr),
  table.header([*Tense*], [*Pattern*], [*Example*]),
  [future / present], [dictionary form + noun], [読む本 *yomu hon* a book to read],
  [past], [ta-form + noun], [読んだ本 *yonda hon* a book read],
  [ongoing], [te-form + いる + noun], [読んでいる本 *yonde iru hon* a book being read],
)

Nominalization uses こと or の after the verb: 日本語を勉強することが好きです
(*Nihongo o benkyō suru koto ga suki desu*, I like studying Japanese).

= Summary

Verb conjugation in Japanese is a small set of stem transformations applied
systematically across four classes. The i-row stem produces the polite ます
form, sound changes produce て/た, the a-row stem produces negatives and
passives, the e-row stem produces potential and conditional forms, and the o-row
stem produces the volitional. The apparent irregularity of 行く, する, and 来る
is small compared with the regularity of the rest.
