// Japanese grammar report: particles.
// Leaf node: language/japanese/grammar/particles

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
  stroke: (left: 1.8pt + rgb("#2e8b57")),
)[
  *How do Japanese particles mark the roles of nouns, connect clauses, and
  express time, place, direction, cause, and comparison without changing the
  noun itself?*
]

Particles (助詞, *joshi*) are short grammatical markers attached after nouns,
verbs, or clauses. Japanese nouns do not change for case; particles do the
work that word order or prepositions do in English.

= Core case and topic particles

#table(
  columns: (auto, 1fr, 1.2fr),
  table.header([*Particle*], [*Function*], [*Example*]),
  [*は* (*wa*)], [topic marker: “as for ...”], [わたしは学生です。 *Watashi wa gakusei desu.* I am a student.],
  [*が* (*ga*)], [subject marker: new information, existence, emphasis], [銀行があります。 *Ginkō ga arimasu.* There is a bank.],
  [*を* (*o*)], [direct object of a transitive verb], [本を読みます。 *Hon o yomimasu.* I read a book.],
  [*に* (*ni*)], [time point, destination, location of existence, indirect object], [六時に起きます。 *Roku-ji ni okimasu.* I get up at six.],
  [*で* (*de*)], [place of action, means or instrument, cause], [食堂で食べます。 *Shokudō de tabemasu.* I eat in the cafeteria.],
  [*と* (*to*)], [with someone; quotation; complete listing], [友達と話します。 *Tomodachi to hanashimasu.* I talk with a friend.],
  [*の* (*no*)], [possession / attribution: “B of A”], [わたしの本 *watashi no hon* my book],
  [*へ* (*e*)], [direction: “toward”], [日本へ行きます。 *Nihon e ikimasu.* I go to Japan.],
  [*から* (*kara*)], [starting point in time or place], [九時から授業があります。 *Ku-ji kara jugyō ga arimasu.* Class starts at nine.],
  [*まで* (*made*)], [end point: “until / as far as”], [五時まで働きます。 *Go-ji made hatarakimasu.* I work until five.],
)

= Time, place, and direction

== に: point in time and existence

Use に for a specific time point and for the location where something exists.
Do not use に with relative time words such as 今日 (*kyō*, today), 明日
(*ashita*, tomorrow), 毎日 (*mainichi*, every day), or 昨日 (*kinō*, yesterday).

- 六時に起きます。 *Roku-ji ni okimasu.* I get up at six.
- 八時に授業が始まります。 *Hachi-ji ni jugyō ga hajimarimasu.* Class begins at eight.
- アメリカにいます。 *Amerika ni imasu.* I am in America.
- 冷蔵庫にあります。 *Reizōko ni arimasu.* It is in the refrigerator.

== で: action place, means, and cause

で marks where an action happens, the tool or means used, or a cause:

- 教室で勉強します。 *Kyōshitsu de benkyō shimasu.* I study in the classroom.
- バスで行きます。 *Basu de ikimasu.* I go by bus.
- 風邪で休みました。 *Kaze de yasumimashita.* I rested because of a cold.

== へ: direction

へ is read *e* when used as a particle. It marks the direction of movement and
often overlaps with に, but へ emphasizes direction rather than arrival point.

- 明日東京へ行きます。 *Ashita Tōkyō e ikimasu.* I will go to Tokyo tomorrow.
- 家へ帰ります。 *Ie e kaerimasu.* I go home.

= Listing and inclusion

*と* lists items completely; *や* lists representative items and implies there
are others. *くらい* expresses approximate amount, frequency, or degree.

#table(
  columns: (auto, 1.3fr),
  table.header([*Pattern*], [*Example*]),
  [A と B], [デパートとレストランがあります。 *Depāto to resutoran ga arimasu.* There are a department store and a restaurant.],
  [A や B], [デパートやレストランがあります。 *Depāto ya resutoran ga arimasu.* There are department stores, restaurants, and so on.],
  [quantity + くらい], [週に三回くらいジョギングをします。 *Shū ni san-kai kurai jogingu o shimasu.* I jog about three times a week.],
)

= Contrast: は versus が

*は* presents a topic that is already established or being commented on; *が*
marks the grammatical subject, especially when the subject is new information
or is emphasized.

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Sentence*], [*Nuance*], [*Natural context*]),
  [象は鼻が長いです。], [topic + subject], [Speaking of elephants, their noses are long.],
  [誰が学生ですか。], [question word as subject], [Who is the student?],
  [東京は人が多いです。], [contrastive topic], [As for Tokyo, there are many people.],
)

= Clause connection and reason

*ので* attaches to a clause and gives a reason. It is often softer and more
objective than *から*.

- 雨が降っているので、出かけません。 *Ame ga futte iru node, dekakemasen.*
  Because it is raining, I will not go out.
- 忙しいので、行けません。 *Isogashii node, ikemasen.* Because I am busy, I
  cannot go.

*と* after a clause introduces speech or thought:

- 田中さんは「明日行きます」と言いました。 *Tanaka-san wa “ashita ikimasu” to
  iimashita.* Tanaka said, “I will go tomorrow.”
- わたしは彼が来ると思います。 *Watashi wa kare ga kuru to omoimasu.* I think
  he will come.

= Comparison particles

Comparison uses the standard marker より (*yori*, “than”), the negative pattern
ほど〜ない (*hodo ~ nai*, “not as ... as”), and どちらが (*dochira ga*, “which
of two ...?”).

#table(
  columns: (auto, 1.3fr),
  table.header([*Pattern*], [*Example*]),
  [A は B より adjective], [東京は大阪より大きいです。 *Tōkyō wa Ōsaka yori ōkii desu.* Tokyo is larger than Osaka.],
  [A は B ほど adjective + negative], [東京は大阪ほど大きくないです。 *Tōkyō wa Ōsaka hodo ōkikunai desu.* Tokyo is not as large as Osaka.],
  [A と B と どちらが ... か], [夏と冬とどちらが好きですか。 *Natsu to fuyu to dochira ga suki desu ka.* Which do you like, summer or winter?],
)

= Nominalizing and quotation particles

*こと* and *の* turn a verb phrase into a noun phrase. こと is more formal and
written; の is more colloquial.

- 日本語を勉強することが好きです。 *Nihongo o benkyō suru koto ga suki
  desu.* I like studying Japanese.
- 音楽を聞くのが好きです。 *Ongaku o kiku no ga suki desu.* I like listening
  to music.

= Particle summary

Particles are the grammar's interface: が and は organize subjects and topics,
を marks objects, に and で locate time, target, and action, へ and から/まで
mark direction and boundaries, と and や list, より/ほど/くらい compare, and
ので/と connect clauses. Mastering particles means learning patterns as
complete units rather than translating each particle in isolation.
