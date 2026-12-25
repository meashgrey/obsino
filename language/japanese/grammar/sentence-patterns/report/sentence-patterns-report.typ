// Japanese grammar report: sentence patterns and expressions.
// Leaf node: language/japanese/grammar/sentence-patterns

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
  stroke: (left: 1.8pt + rgb("#c0392b")),
)[
  *How do Japanese verbs combine with auxiliary verbs and particles to express
  ongoing action, requests, plans, ability, conjecture, and giving and
  receiving?*
]

This report groups the common sentence patterns that appear in the vocabulary
notes and classroom lessons. Each pattern is a fixed combination of a verb form
and an auxiliary word. Learning the pattern as a unit is faster than translating
word by word.

= Ongoing action, state, and habit

*〜ています* attaches to the て-form of a verb. It can express an action in
progress, a resulting state, or a habit.

#table(
  columns: (auto, 1.2fr, 1fr),
  table.header([*Use*], [*Example*], [*Meaning*]),
  [action in progress], [今、本を読んでいます。 *Ima, hon o yonde imasu.*], [is reading now],
  [resulting state], [東京に住んでいます。 *Tōkyō ni sunde imasu.*], [lives in Tokyo],
  [habit], [毎朝ジョギングをしています。 *Maiasa jogingu o shite imasu.*], [jogs every morning],
)

Compare an intransitive state and a transitive action:

- 窓が開いています。 *Mado ga aite imasu.* The window is open.
- 彼は窓を開けています。 *Kare wa mado o akete imasu.* He is opening the window.

= Requests, sequence, and topics

#table(
  columns: (auto, 1.3fr, 1fr),
  table.header([*Pattern*], [*Example*], [*Meaning*]),
  [〜てください], [ちょっと待ってください。 *Chotto matte kudasai.*], [Please wait a moment.],
  [〜てくださいませんか], [教えてくださいませんか。 *Oshiete kudasaimasen ka.*], [Could you please tell me?],
  [〜てから], [ご飯を食べてから、勉強します。 *Gohan o tabete kara, benkyō shimasu.*], [After eating, I study.],
  [〜について], [日本の文化について話します。 *Nihon no bunka ni tsuite hanashimasu.*], [talk about Japanese culture],
  [決して〜ない], [決して忘れません。 *Kesshite wasuremasen.*], [I will never forget.],
)

Another useful pattern is 手を洗ってから、食べてください (*te o aratte kara,
tabete kudasai*): after washing your hands, please eat.

= Desire and plans

#table(
  columns: (auto, 1.2fr, 1fr),
  table.header([*Pattern*], [*Example*], [*Meaning*]),
  [verb ます-stem + たい], [日本へ行きたいです。 *Nihon e ikitai desu.*], [I want to go to Japan.],
  [〜たくありません], [行きたくありません。 *Ikitaku arimasen.*], [do not want to go],
  [noun + がほしい], [新しい車がほしいです。 *Atarashii kuruma ga hoshii desu.*], [I want a new car.],
  [verb + つもりです], [日本へ行くつもりです。 *Nihon e iku tsumori desu.*], [I intend to go to Japan.],
  [ない + つもりです], [行かないつもりです。 *Ikanai tsumori desu.*], [I intend not to go.],
  [つもりはありません], [行くつもりはありません。 *Iku tsumori wa arimasen.*], [I have no intention of going.],
)

たい behaves like an i-adjective: 行きたい / 行きたくない. ほしい is used for
things, while たい is used for actions.

= Ability and possibility

#table(
  columns: (auto, 1.3fr),
  table.header([*Pattern*], [*Example*]),
  [verb + ことができます], [日本語を話すことができます。 *Nihongo o hanasu koto ga dekimasu.* I can speak Japanese.],
  [potential verb], [日本語が話せます。 *Nihongo ga hanasemasu.* I can speak Japanese.],
  [potential question], [ここで写真を撮ることができますか。 *Koko de shashin o toru koto ga dekimasu ka.* Can I take photos here?],
)

= Listing actions and concession

*〜たり〜たりします* lists representative actions; each verb takes its た-form
plus り, and the sentence ends with します.

- 日曜日は映画を見たり、買い物をしたりします。 *Nichiyōbi wa eiga o mitari,
  kaimono o shitari shimasu.* On Sundays I do things like watch movies and go
  shopping.

*〜ても / 〜でも* means “even if ...” or “even though ...” and is made by
attaching も to the て-form.

- 雨が降っても、行きます。 *Ame ga futte mo, ikimasu.* Even if it rains, I
  will go.
- 高くても、買いたいです。 *Takakute mo, kaitai desu.* Even if it is
  expensive, I want to buy it.
- でも、私は行きません。 *Demo, watashi wa ikimasen.* But I will not go.

= Degree and excess

*〜すぎる* attaches to verb stems and adjectives to mean “too much / overly”:

#table(
  columns: (auto, auto),
  table.header([*Base*], [*すぎる form*]),
  [食べる *taberu*], [食べすぎる *tabesugiru* eat too much],
  [飲む *nomu*], [飲みすぎる *nomisugiru* drink too much],
  [高い *takai*], [高すぎる *takasugiru* too expensive],
  [静か *shizuka*], [静かすぎる *shizukasugiru* too quiet],
)

#table(
  columns: (auto, 1.3fr, 1fr),
  table.header([*Pattern*], [*Example*], [*Meaning*]),
  [〜でしょう], [明日は雨が降るでしょう。 *Ashita wa ame ga furu deshō.*], [It will probably rain tomorrow.],
  [〜かもしれません], [明日は雨が降るかもしれません。 *Ashita wa ame ga furu kamo shiremasen.*], [It might rain tomorrow.],
  [〜に違いない], [彼は来るに違いありません。 *Kare wa kuru ni chigai arimasen.*], [He must be coming.],
  [〜ほうがいい], [早く寝たほうがいいです。 *Hayaku neta hō ga ii desu.*], [You had better sleep early.],
  [〜だけ], [一つだけください。 *Hitotsu dake kudasai.*], [Please give me just one.],
)

= Giving and receiving

The three main giving/receiving verbs encode direction relative to the speaker:

#table(
  columns: (auto, auto, 1.3fr),
  table.header([*Verb*], [*Direction*], [*Example*]),
  [あげる *ageru*], [speaker or third party -> other], [わたしは友だちに本をあげました。 *Watashi wa tomodachi ni hon o agemashita.* I gave a friend a book.],
  [くれる *kureru*], [other -> speaker], [友だちが本をくれました。 *Tomodachi ga hon o kuremashita.* A friend gave me a book.],
  [もらう *morau*], [receive from other], [わたしは友だちに本をもらいました。 *Watashi wa tomodachi ni hon o moraimashita.* I received a book from a friend.],
)

With て-forms they become helping verbs:

#table(
  columns: (auto, 1.2fr, 1fr),
  table.header([*Pattern*], [*Example*], [*Meaning*]),
  [〜てあげる], [友だちに本を貸してあげました。 *Tomodachi ni hon o kashite agemashita.*], [I lent a friend a book],
  [〜てくれる], [友だちが手伝ってくれました。 *Tomodachi ga tetsudatte kuremashita.*], [A friend helped me],
  [〜てもらう], [友だちに手伝ってもらいました。 *Tomodachi ni tetsudatte moraimashita.*], [I had a friend help me],
)

For superiors, avoid 〜てあげる; use a humble expression such as お持ちしましょうか
(*omochi shimashō ka*, Shall I carry it?) instead.

= Evaluative and standpoint expressions

#table(
  columns: (auto, 1.3fr, 1fr),
  table.header([*Pattern*], [*Example*], [*Meaning*]),
  [〜にとって], [わたしにとって、家族は大切です。 *Watashi ni totte, kazoku wa taisetsu desu.*], [For me, family is important.],
  [言うまでもない], [言うまでもなく、健康は大切です。 *Iu made mo naku, kenkō wa taisetsu desu.*], [Needless to say, health is important.],
)

= Summary of patterns

These patterns are the practical bridge between conjugation and conversation:
て-form patterns (ています, てください, てから, ても), stem patterns (たい,
すぎる), noun/attributive patterns (つもり, ことができる, ほうがいい), modal
endings (でしょう, かもしれません, に違いない), and giving-receiving verbs
(あげる, くれる, もらう). Each can be studied as a template and reused with new
verbs and nouns.
