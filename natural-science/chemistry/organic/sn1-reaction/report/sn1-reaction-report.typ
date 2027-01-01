// Inquiry report: the S_N1 reaction.
// Leaf node: natural-science/chemistry/organic/sn1-reaction

#import "@preview/michem:0.1.0" as michem

#set document(
  title: "The S_N1 Reaction: Carbocation Mechanism, Solvolysis Evidence, and Historical Studies",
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
#show math.equation.where(block: true): it => block(width: 100%, align(
  center,
  it,
))
#show raw: set text(font: ("Cascadia Code", "Noto Sans Mono CJK SC"))
#show raw.where(block: true): set text(size: 0.85em)
#show raw.where(block: false): set text(fill: orange)
#show link: set text(fill: blue)
#show figure: it => block(width: 100%, align(center, it))

#let concept(body) = highlight(
  fill: rgb("#d7f5e5"),
  extent: 2pt,
  text(fill: rgb("#145a3a"), weight: "semibold", body),
)

#align(center)[
  #text(
    size: 1.5em,
    weight: "bold",
  )[The S#sub[N]1 Reaction: Carbocation Mechanism, Solvolysis Evidence, and Historical Studies]
  #v(0.2em)
  #text(fill: gray)[Leaf: `natural-science/chemistry/organic/sn1-reaction/`]
]

= Scope and essential question

#block(
  width: 100%,
  inset: 12pt,
  fill: luma(245),
  radius: 4pt,
)[
  *Why do first-order solvolysis kinetics, carbocation-like stereochemistry, and
  solvent dependence support rate-limiting ionization as the S#sub[N]1 mechanism,
  and where does the S#sub[N]1-S#sub[N]2 boundary lie?*
]

The #concept[S#sub[N]1 reaction] is a stepwise nucleophilic substitution at
saturated carbon. The substrate ionizes to a #concept[carbocation] intermediate
in the #concept[rate-determining step], and a nucleophile captures that
intermediate in a fast subsequent step. This report connects the mechanism, the kinetic and
stereochemical evidence, the modern view of ion pairs and solvent dynamics, and
the historical studies that established the model.

= Mechanism and stereochemistry

In the solvolysis of tert-butyl bromide in a polar protic solvent, bromide
departs first to give a tert-butyl cation. Water then captures the carbocation
in a separate fast step:

#figure(
  michem.reaction-route(
    michem.reaction-stage("substrate", michem.compound(
      "CC(C)(C)Br",
      name: [tert-butyl bromide],
    )),
    michem.reaction-stage(
      "cation",
      michem.compound("C[C+](C)C", name: [tert-butyl cation]),
      michem.compound("[Br-]", name: [bromide]),
    ),
    michem.reaction-stage("product", michem.compound(
      "CC(C)(C)O",
      name: [tert-butanol],
    )),
    direction: "right",
    max-width: none,
    label-size: 9pt,
    bond-length: 16pt,
    atom-size: 8.5pt,
    compound-gap: 5pt,
    gap: 10pt,
    arrow-length: 26pt,
    label-gap: 2pt,
    name-gap: 4pt,
    steps: (
      michem.reaction-step(
        "substrate",
        "cation",
        above: [slow],
        below: [polar protic],
      ),
      michem.reaction-step(
        "cation",
        "product",
        above: [fast],
        below: [H#sub[2]O],
      ),
    ),
  ),
  caption: [Stepwise solvolysis of tert-butyl bromide via a carbocation
    intermediate.],
)

Because the carbocation is trigonal planar at the cationic carbon, a nucleophile
can attack from either face:

#figure(
  scale(88%, reflow: true)[
    #michem.reaction-route(
      michem.reaction-stage("substrate", michem.compound(
        "CC[C@@H](C)Br",
        name: [(R)-2-bromobutane],
      )),
      michem.reaction-stage(
        "cation",
        michem.compound("CC[CH+]C", name: [2-butyl cation]),
        michem.compound("[Br-]", name: [bromide]),
      ),
      michem.reaction-stage(
        "products",
        michem.compound("CC[C@H](C)O", name: [(S)-butan-2-ol]),
        michem.compound("CC[C@@H](C)O", name: [(R)-butan-2-ol]),
      ),
      direction: "right",
      max-width: none,
      label-size: 9pt,
      bond-length: 16pt,
      atom-size: 8.5pt,
      compound-gap: 5pt,
      gap: 10pt,
      arrow-length: 26pt,
      label-gap: 2pt,
      name-gap: 4pt,
      steps: (
        michem.reaction-step(
          "substrate",
          "cation",
          above: [slow],
          below: [polar protic],
        ),
        michem.reaction-step(
          "cation",
          "products",
          above: [fast],
          below: [H#sub[2]O],
        ),
      ),
    )
  ],
  caption: [Loss of configuration through a planar carbocation intermediate
    gives racemic butan-2-ol from an enantiopure substrate.],
)

A free carbocation should therefore give racemic product, and carbocation
rearrangements can change the carbon skeleton before capture. The simple
#concept[S#sub[N]1] scheme is a limiting model: #concept[ion pairs] and solvent
cages can retain some stereochemical memory, so real solvolyses may show partial
racemization rather than complete racemization.

= Kinetic and solvent evidence

== First-order rate law

If ionization is the rate-determining step and the nucleophile participates only
after that step, the #concept[first-order rate law] depends on the substrate
concentration alone:

$
  op("rate") = k [R X], quad [R X]_t = [R X]_0 e^(-k t), quad t_(1/2) = ln 2 / k .
$

The half-life of a first-order reaction is independent of initial substrate
concentration. The script `../src/first_order_kinetics.py` checks this behavior
numerically: with an illustrative $k = 0.001 "s"^(-1)$, $t_(1/2) = 693.1 "s"$
and the substrate concentration falls to half its initial value at that time
for $c_0 = 0.10$, $0.05$, and $0.025 "M"$.

#figure(
  table(
    columns: (auto, auto, auto),
    align: center,
    inset: 6pt,
    [*Initial concentration*], [*Rate constant*], [*Half-life*],
    [$0.10 "M"$], [$0.001 "s"^(-1)$], [$693.1 "s"$],
    [$0.05 "M"$], [$0.001 "s"^(-1)$], [$693.1 "s"$],
    [$0.025 "M"$], [$0.001 "s"^(-1)$], [$693.1 "s"$],
  ),
  caption: [First-order half-life is independent of initial concentration in
    the illustrative check.],
)

This contrasts with the S#sub[N]2 rate law $op("rate") = k[R X][N u]$, where the
nucleophile concentration enters the rate-determining step. In the hydrolysis of
tert-butyl chloride, the rate is first order in the alkyl halide and independent
of hydroxide concentration over the relevant range; this kinetic pattern is the
operational basis of the S#sub[N]1 assignment.

== Solvent ionizing power

A polar protic solvent stabilizes the developing positive charge on carbon and
the departing halide. Grunwald and Winstein (1948) introduced a correlation of
solvolysis rates with solvent ionizing power:

$ log_(10)(k / k_0) = m Y , $

where $Y$ measures the ionizing power of the solvent and $m$ is a substrate
sensitivity parameter. Fainberg and Winstein (1956) extended this analysis to
tert-butyl chloride across a wide range of solvent mixtures, showing that
S#sub[N]1 rates are strongly controlled by the solvent's ability to support ion
separation.

== Ion pairs and salt effects

Hughes, Ingold, and Masterman (1937) examined silver-salt reactions in
hydroxylic solvents and compared substrates in which S#sub[N]1 and S#sub[N]2
pathways compete. Winstein's group later studied salt effects in acetolysis.
Winstein, Clippinger, Fainberg, Heck, and Robinson (1956) reported common-ion
rate depression together with exchange of anions during acetolysis. These
observations require #concept[ion pairs] and #concept[reversible ionization]:

$ R X <=> R^+ X^- <=> R^+ "||" X^- <=> R^+ + X^- , $

with contact and solvent-separated ion pairs before the fully separated ions.
The ion-pair picture explains why solvolysis products can show partial
retention, why added salts can depress the rate, and why some substitutions
escape complete racemization.

== Partial racemization and internal return

Doering and Zeiss (1953) studied the methanolysis of optically active hydrogen
2,4-dimethylhexyl-4-phthalate and found an S#sub[N]1 reaction without full
racemization. This showed that ionization does not always proceed to a freely
equilibrated carbocation: #concept[internal return], ion pairing, or differential
solvent-cage capture can preserve a fraction of the substrate's configuration.
The result is an important correction to the idealized racemic S#sub[N]1 picture.

== Rearrangement and competition with substitution

Dostrovsky and Hughes (1946) found that neopentyl bromide in aqueous ethanol
gives rearranged tert-amyl products rather than only direct substitution. The
rearrangement is characteristic of a carbocation intermediate that can undergo
a 1,2 shift before nucleophilic capture.

Hawdon, Hughes, and Ingold (1952) studied the effect of temperature on the
competition between unimolecular solvolytic substitution and non-solvolytic
substitution of di-p-tolylmethyl chloride. The work separated the fast ion-pair
capture step from the slower ionization step and made explicit that S#sub[N]1
is a kinetic and mechanistic description rather than a single product outcome.

= Historical studies

== Hughes, Ingold, and the emergence of S#sub[N]1 (1935-1940)

The mechanistic classification of nucleophilic substitution grew out of the
Hughes-Ingold program at University College London:

- Hughes (1935) reported the hydrolysis of tert-butyl chloride, establishing
  the first-order kinetic behavior that became the canonical S#sub[N]1 example.
- Gleave, Hughes, and Ingold (1935) introduced the S#sub[N]1 and S#sub[N]2
  notation in their kinetic study of sulphonium-salt degradations.
- Hughes and Ingold (1935, Part IV) analyzed constitutional and solvent effects
  on substitution mechanism, rate, and orientation.
- Bateman, Church, Hughes, Ingold, and Taher (1940) gave a general kinetic
  demonstration of the unimolecular solvolysis of alkyl halides.

The central logic was that a first-order rate law with a non-participating
nucleophile identifies ionization as the slow step, while carbocation-derived
stereochemistry and rearrangements identify the intermediate.

== Hughes, Ingold, and Masterman (1937)

In "Reaction kinetics and the Walden inversion. Part I" Hughes, Ingold, and
Masterman studied homogeneous hydrolysis and alcoholysis of $beta$-$n$-octyl
halides. In Part IV they examined the action of silver salts in hydroxylic
solvents on $beta$-$n$-octyl bromide and $alpha$-phenylethyl chloride. These
papers mapped how substrate structure, leaving group, silver-ion assistance,
and solvent could shift the competition between first-order solvolysis and
bimolecular displacement.

== Grunwald and Winstein (1948): solvent correlation

Grunwald and Winstein's *The Correlation of Solvolysis Rates* introduced an
empirical scale of solvent ionizing power. The relation $log_(10)(k / k_0) = m Y$
made solvent effects quantitative and provided a diagnostic tool for
distinguishing S#sub[N]1 from S#sub[N]2 reactions. Solvolysis in a strongly
ionizing solvent such as aqueous ethanol or aqueous acetone is favored for
S#sub[N]1 substrates, while a weakly ionizing solvent suppresses ionization.

== Winstein's ion-pair program (1956)

Winstein, Clippinger, Fainberg, Heck, and Robinson (1956) demonstrated common-ion
rate depression and anion exchange in acetolysis. The observation that added
common ion can lower the solvolysis rate while isotopic exchange occurs is hard
to reconcile with a single irreversible ionization step; it requires reversible
formation of ion pairs. Winstein's scheme distinguishes intimate ion pairs,
solvent-separated ion pairs, and dissociated ions, and remains the standard
refinement of the S#sub[N]1 mechanism.

== Dynamics of carbocation reactions (2007)

Kevin S. Peters reviewed the dynamic processes associated with the S#sub[N]1
mechanism in *Chemical Reviews* (2007). Time-resolved spectroscopic studies
show that carbocations are extremely short-lived in solution and that the
rate and stereochemistry of capture depend on solvent relaxation, ion-pair
structure, and competing return to starting material. The modern picture is
therefore a hierarchy of intermediates rather than a single free carbocation.

== Borderline S#sub[N]1-S#sub[N]2 mechanisms (2024)

De Andrade, Peixoto, Carneiro, and Fiorot (2024) investigated the hydrolysis
of isopropyl chloride with explicit-solvation density functional calculations.
Using Monte Carlo and microsolvation configurations, they found a loose,
S#sub[N]2-like concerted transition state with substantial carbocation
character. Their More O'Ferrall-Jencks plot places the transition states
between the dissociative S#sub[N]1 limit and the associative S#sub[N]2 limit.
The computed barriers converge to about $21 "kcal mol"^(-1)$ with sufficient
explicit water, and the activation strain analysis attributes the barrier
mostly to solvent-substrate interactions and leaving-group stabilization.

== Timeline summary

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  inset: 5pt,
  [*Year*], [*Study*], [*Contribution*],
  [1935], [Hughes], [First-order hydrolysis of tert-butyl chloride],
  [1935], [Gleave, Hughes, Ingold], [S#sub[N]1 and S#sub[N]2 classification],
  [1935],
  [Hughes, Ingold],
  [Constitutional and solvent effects on substitution],

  [1937],
  [Hughes, Ingold, Masterman],
  [Walden inversion and silver-salt substitution pathways],

  [1940],
  [Bateman et al.],
  [General kinetic demonstration of unimolecular solvolysis],

  [1946],
  [Dostrovsky, Hughes],
  [Neopentyl bromide rearrangement through a carbocation],

  [1948],
  [Grunwald, Winstein],
  [Solvolysis rate-solvent ionizing power correlation],

  [1952],
  [Hawdon, Hughes, Ingold],
  [Temperature dependence of solvolytic competition],

  [1953],
  [Doering, Zeiss],
  [S#sub[N]1 methanolysis without complete racemization],

  [1956],
  [Fainberg, Winstein],
  [tert-Butyl chloride solvolysis across solvent mixtures],

  [1956],
  [Winstein et al.],
  [Common-ion depression, anion exchange, and ion pairs],

  [2007], [Peters], [Dynamic and ultrafast view of the S#sub[N]1 mechanism],
  [2024],
  [de Andrade et al.],
  [Borderline S#sub[N]1-S#sub[N]2 DFT with explicit solvation],
)

= Original literature figures

The local `ferref` library was searched for the cited works. Open-access PDFs
were attached with the contact email supplied for Unpaywall:

- K. N. de Andrade et al. (2024), `deandrade2024.pdf` - open access via PubMed
  Central.

The historical J. Chem. Soc., J. Am. Chem. Soc., and Chemical Reviews papers had
no open-access PDF listed by Unpaywall. The two excerpts below are rendered from
the attached original PDF at 200 dpi and kept locally in `figures/`. Exact
citations, licenses, and source PDF paths are recorded in `figures/source.yaml`.

#figure(
  image("figures/deandrade2024-title.png", width: 100%),
  caption: [Title and author header of the 2024 borderline S#sub[N]1-S#sub[N]2
    study. Source: K. N. de Andrade, B. P. Peixoto, J. W. M. Carneiro,
    R. G. Fiorot, *RSC Advances* 14(7), 4692-4701 (2024), page 4692,
    DOI: 10.1039/d4ra00066h. Open access (CC BY-NC 3.0) via `ferref` /
    PubMed Central.],
)

#figure(
  image("figures/deandrade2024-figure8-oferrall-jencks.png", width: 72%),
  caption: [More O'Ferrall-Jencks diagram for isopropyl chloride hydrolysis,
    Figure 8. Source: K. N. de Andrade, B. P. Peixoto, J. W. M. Carneiro,
    R. G. Fiorot, *RSC Advances* 14(7), 4692-4701 (2024), Figure 8,
    page 4698, DOI: 10.1039/d4ra00066h. Open access (CC BY-NC 3.0) via
    `ferref` / PubMed Central.],
)

= Synthesis and conclusion

The S#sub[N]1 mechanism is supported by three coupled observations:

1. *First-order kinetics* in the substrate and independence from added
  nucleophile identify ionization as the rate-determining step.
2. *Planar carbocation stereochemistry* and skeletal rearrangements explain
  racemization and rearranged products, although ion pairing and internal
  return can leave partial stereochemical memory.
3. *Solvent and salt effects* show that ionization is stabilized by polar
  protic media and that ion pairs are discrete intermediates on the path from
  covalent substrate to free ions.

The historical studies trace a progression from the kinetic classification of
Hughes and Ingold (1935-1940), through Grunwald-Winstein solvent correlations
and Winstein's ion-pair program (1948-1956), to modern time-resolved dynamics
(Peters 2007) and explicit-solvation calculations of borderline mechanisms
(de Andrade et al. 2024). The S#sub[N]1 and S#sub[N]2 labels are limiting
descriptions of a mechanistic continuum: the balance between ionization and
nucleophilic assistance depends on substrate, leaving group, solvent, and
nucleophile.

= References

- Hughes, E. D. (1935). Mechanism of substitution at a saturated carbon atom.
  Part V. Hydrolysis of tert.-butyl chloride. _J. Chem. Soc._ 255.
  DOI: #link("https://doi.org/10.1039/JR9350000255")[10.1039/JR9350000255]
- Gleave, J. L.; Hughes, E. D.; Ingold, C. K. (1935). Mechanism of substitution
  at a saturated carbon atom. Part III. Kinetics of the degradations of
  sulphonium compounds. _J. Chem. Soc._ 236.
  DOI: #link("https://doi.org/10.1039/JR9350000236")[10.1039/JR9350000236]
- Hughes, E. D.; Ingold, C. K. (1935). Mechanism of substitution at a saturated
  carbon atom. Part IV. A discussion of constitutional and solvent effects on
  the mechanism, kinetics, velocity, and orientation of substitution.
  _J. Chem. Soc._ 244.
  DOI: #link("https://doi.org/10.1039/JR9350000244")[10.1039/JR9350000244]
- Hughes, E. D.; Ingold, C. K.; Masterman, S. (1937). Reaction kinetics and the
  Walden inversion. Part I. Homogeneous hydrolysis and alcoholysis of
  $beta$-$n$-octyl halides. _J. Chem. Soc._ 1196-1201.
  DOI: #link("https://doi.org/10.1039/JR9370001196")[10.1039/JR9370001196]
- Hughes, E. D.; Ingold, C. K.; Masterman, S. (1937). Reaction kinetics and the
  Walden inversion. Part IV. Action of silver salts in hydroxylic solvents on
  $beta$-$n$-octyl bromide and $alpha$-phenylethyl chloride. _J. Chem. Soc._
  1236-1243.
  DOI: #link("https://doi.org/10.1039/JR9370001236")[10.1039/JR9370001236]
- Bateman, L. C.; Church, M. G.; Hughes, E. D.; Ingold, C. K.; Taher, N. A.
  (1940). Mechanism of substitution at a saturated carbon atom. Part XXIII. A
  kinetic demonstration of the unimolecular solvolysis of alkyl halides.
  _J. Chem. Soc._ 979.
  DOI: #link("https://doi.org/10.1039/JR9400000979")[10.1039/JR9400000979]
- Dostrovsky, I.; Hughes, E. D. (1946). Mechanism of substitution at a saturated
  carbon atom. Part XXIX. The role of steric hindrance. Section D. The
  mechanism of the reaction of neopentyl bromide with aqueous ethyl alcohol.
  _J. Chem. Soc._ 166-169.
  DOI: #link("https://doi.org/10.1039/JR9460000166")[10.1039/JR9460000166]
- Grunwald, E.; Winstein, S. (1948). The correlation of solvolysis rates.
  _J. Am. Chem. Soc._ 70(2), 846-854.
  DOI: #link("https://doi.org/10.1021/ja01182a117")[10.1021/ja01182a117]
- Hawdon, A. R.; Hughes, E. D.; Ingold, C. K. (1952). Mechanism of substitution
  at a saturated carbon atom. Part XXXV. Effect of temperature on the
  competition between unimolecular solvolytic and non-solvolytic substitutions
  of di-p-tolylmethyl chloride. _J. Chem. Soc._ 2499-2503.
  DOI: #link("https://doi.org/10.1039/JR9520002499")[10.1039/JR9520002499]
- Doering, W. von E.; Zeiss, H. H. (1953). Methanolysis of optically active
  hydrogen 2,4-dimethylhexyl-4-phthalate. _J. Am. Chem. Soc._ 75(19),
  4733-4738.
  DOI: #link("https://doi.org/10.1021/ja01115a035")[10.1021/ja01115a035]
- Fainberg, A. H.; Winstein, S. (1956). Correlation of solvolysis rates. III.
  tert-Butyl chloride in a wide range of solvent mixtures. _J. Am. Chem. Soc._
  78(12), 2770-2777.
  DOI: #link("https://doi.org/10.1021/ja01593a033")[10.1021/ja01593a033]
- Winstein, S.; Clippinger, E.; Fainberg, A. H.; Heck, R.; Robinson, G. C.
  (1956). Salt effects and ion pairs in solvolysis and related reactions. III.
  Common ion rate depression and exchange of anions during acetolysis.
  _J. Am. Chem. Soc._ 78(2), 328-335.
  DOI: #link("https://doi.org/10.1021/ja01583a022")[10.1021/ja01583a022]
- Peters, K. S. (2007). Nature of dynamic processes associated with the S#sub[N]1
  reaction mechanism. _Chemical Reviews_ 107(3), 859-873.
  DOI: #link("https://doi.org/10.1021/cr068021k")[10.1021/cr068021k]
- de Andrade, K. N.; Peixoto, B. P.; Carneiro, J. W. M.; Fiorot, R. G. (2024).
  Exploring borderline S#sub[N]1-S#sub[N]2 mechanisms: the role of explicit
  solvation protocols in the DFT investigation of isopropyl chloride.
  _RSC Advances_ 14(7), 4692-4701.
  DOI: #link("https://doi.org/10.1039/d4ra00066h")[10.1039/d4ra00066h]
