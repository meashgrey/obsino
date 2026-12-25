// Japanese grammar report: honorific language (keigo).
// Leaf node: language/japanese/grammar/keigo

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
  *How does Japanese use different verb forms and prefixes to raise the status
  of the listener and lower the speaker?*
]

Honorific language (敬語, *keigo*) is a grammatical system for showing
respect, social distance, and politeness. The central principle is: raise the
other person's actions with respectful language, lower your own actions with
humble language, and keep the sentence polite with です／ます.

= Three categories of keigo

#table(
  columns: (auto, auto, 1.3fr),
  table.header([*Category*], [*Japanese*], [*Function*]),
  [respectful], [尊敬語 *sonkeigo*], [raises the subject's actions or state],
  [humble], [謙譲語 *kenjōgo*], [lowers the speaker's actions toward the other person],
  [polite], [丁寧語 *teineigo*], [polite sentence endings and word forms],
)

= Respectful language (尊敬語)

Replace ordinary verbs with special respectful forms when describing a
superior's actions:

#table(
  columns: (auto, auto),
  table.header([*Ordinary*], [*Respectful*]),
  [いる *iru*], [いらっしゃる *irassharu*],
  [行く・来る *iku / kuru*], [いらっしゃる / おいでになる *irassharu / oide ni naru*],
  [言う *iu*], [おっしゃる *ossharu*],
  [食べる・飲む *taberu / nomu*], [召し上がる *meshiagaru*],
  [する *suru*], [なさる *nasaru*],
  [見る *miru*], [ご覧になる *goran ni naru*],
  [知る *shiru*], [ご存じだ *gozonji da*],
  [くれる *kureru*], [くださる *kudasaru*],
  [寝る *neru*], [お休みになる *oyasumi ni naru*],
)

Examples:

- 先生は何を召し上がりますか。 *Sensei wa nani o meshiagarimasu ka.* What
  will the teacher eat?
- 社長はもうお帰りになりました。 *Shachō wa mō okaeri ni narimashita.* The
  president has already gone home.

= Humble language (謙譲語)

Humble verbs lower the speaker's action when the action involves a superior:

#table(
  columns: (auto, auto),
  table.header([*Ordinary*], [*Humble*]),
  [いる *iru*], [おる *oru*],
  [行く・来る *iku / kuru*], [参る *mairu*],
  [言う *iu*], [申す *mōsu*],
  [食べる・飲む *taberu / nomu*], [いただく *itadaku*],
  [する *suru*], [いたす *itasu*],
  [見る *miru*], [拝見する *haiken suru*],
  [知る *shiru*], [存じる *zonjiru*],
  [あげる *ageru*], [差し上げる *sashiageru*],
  [もらう *morau*], [いただく *itadaku*],
  [聞く *kiku*], [伺う *ukagau*],
)

Examples:

- わたしは田中と申します。 *Watashi wa Tanaka to mōshimasu.* I am called
  Tanaka.
- お写真を拝見しました。 *Oshashin o haiken shimashita.* I saw the photo.

= Polite prefixes お〜 and ご〜

The prefixes お (*o*) and ご (*go*) attach to nouns and some adjectives to make
them polite. お generally attaches to native Japanese words (wago), while ご
attaches to Sino-Japanese words (kango). Loanwords usually do not take either
prefix.

#table(
  columns: (auto, auto, auto),
  table.header([*Prefix*], [*Attaches to*], [*Examples*]),
  [お], [和語 (native words)], [お名前 *onamae* name, お仕事 *oshigoto* work, お茶 *ocha* tea],
  [ご], [漢語 (Sino-Japanese words)], [ご家族 *gokazoku* family, ご住所 *gojūsho* address, ご意見 *goiken* opinion],
)

Note: おビール (*o-bīru*) is not standard because ビール is a loanword; ビール is
used directly.

= Honorific sentence patterns

#table(
  columns: (auto, auto, 1.3fr),
  table.header([*Pattern*], [*Type*], [*Example*]),
  [お + ます-stem + になる], [respectful], [先生はお書きになりました。 *Sensei wa okaki ni narimashita.* The teacher wrote it.],
  [お + ます-stem + する], [humble], [わたしがお持ちします。 *Watashi ga omochi shimasu.* I will carry it.],
  [〜ていただく], [humble], [先生に教えていただきました。 *Sensei ni oshiete itadakimashita.* I received teaching from the teacher.],
  [〜てくださる], [respectful], [先生が教えてくださいました。 *Sensei ga oshiete kudasaimashita.* The teacher taught me.],
)

= Letter example

A short formal letter combines all three categories:

> 拝啓
>
> 先生、お元気でいらっしゃいますか。先日はいろいろご指導いただき、
> ありがとうございました。おかげさまで、論文を完成することができました。
> 心よりお礼申し上げます。
>
> 敬具

= Vocabulary

#table(
  columns: (auto, auto, auto),
  table.header([*Word*], [*Reading*], [*Meaning*]),
  [無事], [ぶじ], [safe / without incident],
  [指導], [しどう], [guidance],
  [完成], [かんせい], [completion],
  [心より], [こころより], [from the heart],
  [敬具], [けいぐ], [sincerely (letter closing)],
)

= Summary

Keigo is not a separate vocabulary list but a systematic layer on top of the
ordinary grammar: respectful verbs elevate the other person, humble verbs lower
the speaker, お/ご prefixes add politeness to nouns, and です/ます keeps the
sentence formal. The three categories work together in formal speech, letters,
and service situations.
