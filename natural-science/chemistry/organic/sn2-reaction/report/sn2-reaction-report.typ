// Inquiry report: the S_N 2 reaction.
// Leaf node: natural-science/chemistry/organic/sn2-reaction

#import "@preview/michem:0.1.0" as michem

#set document(
  title: "The S_N 2 Reaction: Mechanism, Evidence, and Historical Studies",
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
  )[The S#sub[N]2 Reaction: Mechanism, Evidence, and Historical Studies]
  #v(0.2em)
  #text(fill: gray)[Leaf: `natural-science/chemistry/organic/sn2-reaction/`]
]

= Scope and essential question

#block(
  width: 100%,
  inset: 12pt,
  fill: luma(245),
  radius: 4pt,
)[
  *Why do the rate law, the stereochemical outcome, and the steric sensitivity of
  S#sub[N]2 substitutions all point to a single bimolecular transition state
  with backside attack?*
]

The #concept[S#sub[N]2 reaction] is the #concept[bimolecular nucleophilic substitution] at a
saturated carbon. This report connects the mechanistic model, the experimental
evidence for it, and the historical studies through which that evidence was
established.

= Mechanism and stereochemistry

Hydroxide displaces bromide from $(R)$-2-bromobutane. The carbon-oxygen bond
forms on the opposite face from the departing bromide, and the product is
$(S)$-butan-2-ol:

#figure(
  michem.reaction-route(
    michem.reaction-stage(
      "substrates",
      michem.compound("CC[C@@H](C)Br", name: [(R)-2-bromobutane]),
      michem.compound("[OH-]", name: [hydroxide]),
    ),
    michem.reaction-stage(
      "products",
      michem.compound("CC[C@H](C)O", name: [(S)-butan-2-ol]),
      michem.compound("[Br-]", name: [bromide]),
    ),
  ),
  caption: [Stereochemical inversion in the S#sub[N]2 reaction of
    $(R)$-2-bromobutane with hydroxide.],
)

In the S#sub[N]2 #concept[transition state] the carbon is approximately
pentacoordinate: the incoming nucleophile and the departing halide occupy
opposite faces, and the other three substituents flatten toward a plane. Electron flow runs from
the nucleophile to carbon and from the carbon-halogen bond to the leaving
group:

#figure(
  scale(160%, reflow: true)[#michem.mechanism(
    michem.mol("oh", "[OH-]"),
    michem.mol("sub", "CCBr", at: michem.near("oh", side: "east", gap: 40pt)),
    michem.highlight("sub", bonds: ((1, 2),), color: rgb("#6aaed680")),
    michem.electron-arrow(
      michem.atom-ref("oh", 0),
      michem.atom-ref("sub", 1),
      arc-angle: 70deg,
      route: "auto",
    ),
    michem.electron-arrow(
      michem.bond-ref("sub", 1, 2),
      michem.atom-ref("sub", 2),
      arc-angle: 70deg,
      route: "auto",
    ),
    font: "Libertinus Serif",
  )],
  caption: [Electron-flow schematic for backside attack in a simple S#sub[N]2
    displacement. The cyan highlight marks the breaking C-Br bond.],
)

Because the three spectator substituents umbrella through the planar
pentacoordinate transition state, a chiral carbon inverts its configuration.
This inversion, the #concept[Walden inversion], is the stereochemical signature
of a #concept[concerted] bimolecular displacement through #concept[backside attack].

= Kinetic and steric evidence

== Rate law

Hughes and Ingold introduced the $S_N 1\/S_N 2$ classification in 1935 and
showed that substitution rates can depend on both substrate and nucleophile
concentration. For an S#sub[N]2 reaction at equal initial concentrations $c_0$,
the integrated second-order rate law is

$ 1 / ([R X]_t) - 1 / c_0 = k t, quad t_(1/2) = 1 / (k c_0) . $

Doubling the initial concentration therefore halves the half-life. The script
`../src/second_order_kinetics.py` checks this relationship numerically for an
illustrative rate constant: with $k = 0.010 "M"^(-1) "s"^(-1)$ and
$c_0 = 0.10 "M"$,

$
  t_(1/2) = 1 / ((0.010 "M"^(-1) "s"^(-1))(0.10 "M")) = 1000 "s" approx 16.7 "min" .
$

Halving $c_0$ to $0.050 "M"$ doubles the half-life to $2000 "s"$. This is
the fingerprint of a #concept[second-order reaction] rather than a first-order
solvolysis.

== Stereochemical evidence

Walden's 1896 conversion of enantiomers of chlorosuccinic and malic acid
established that substitution can invert a stereocenter. In 1935 Hughes,
Juliusburger, Masterman, Topley, and Weiss compared the rate of racemization of
an optically active halide with the rate of halide exchange using radioactive
iodide. The two rates were coupled, supporting a bimolecular displacement in
which every substitution event inverts the carbon.

== Steric and structural evidence

If the nucleophile must approach from the backside, bulky substituents on the
reacting carbon should obstruct the transition state. Dostrovsky and Hughes
(1946) measured a steep rate drop along the series methyl, ethyl, $n$-propyl,
isobutyl, and neopentyl bromides with sodium ethoxide. De la Mare (1955)
likewise found a large decrease from methyl to ethyl to isopropyl chloride with
chloride ion in acetone. These trends are explained naturally by #concept[steric hindrance]
to backside approach, not by rate-limiting ionization to a free carbocation.

== A modern caveat

The word "concerted" does not mean the gas-phase energy landscape is a single
featureless barrier. Crossed-beam imaging by Mikosch et al. (2008) resolved
transient ion-dipole complexes and a "roundabout" pathway in gas-phase
$"Cl"^- + "CH"_3 "I"$ collisions. The Hamlin-Swart-Bickelhaupt review (2018)
shows how activation strain and interaction energy explain trends across
nucleophiles, leaving groups, central atoms, substituents, and solvents. The
bimolecular one-step picture remains the organizing model for solution
chemistry, while its energy landscape is richer than the textbook sketch.

= Historical studies

== Prehistory: Williamson's ether synthesis (1850)

Alexander Williamson's *Theory of aetherification* (1850) described the
formation of ethers from an alkoxide and an alkyl halide. It is a useful
prehistory of bimolecular substitution: an oxygen nucleophile displaces a
halide from a saturated carbon. Williamson did not yet have the
electronic/mechanistic vocabulary of the twentieth century, but the reaction
belongs to the same family of nucleophilic displacements at carbon.

== Walden and the discovery of inversion (1896)

Paul Walden reported the reciprocal conversion of optically active forms of
chlorosuccinic acid and malic acid in 1896. In the classical Walden cycle,
treatment with phosphorus pentachloride replaced a hydroxyl group by chlorine
with inversion, while silver oxide in water converted chlorosuccinic acid back
to malic acid. Repeating the sequence returned the starting material,
establishing a cycle of stereochemical inversions now called the *Walden
inversion*.

Modern analysis adds a nuance: Buchanan, Diggle, Ruggiero, and Williams (2006)
revisited the cycle computationally and argued that the silver oxide step
proceeds through lactone intermediates with two inversions, yielding net
retention for that step. The historical takeaway stands: substitution at a
saturated carbon can invert configuration, and the stereochemical bookkeeping
must follow every bond-making and bond-breaking event.

== Hughes, Ingold, and the S#sub[N]1/S#sub[N]2 classification (1935)

Edward D. Hughes and Christopher K. Ingold turned nucleophilic substitution
into a systematic mechanistic theory. In 1935 they published a series of
papers on "mechanism of substitution at a saturated carbon atom":

- Gleave, Hughes, and Ingold studied the kinetics of sulphonium-salt
  degradations and introduced the notation $S_N 1$ and $S_N 2$, distinguishing
  unimolecular and bimolecular substitution.
- Hughes and Ingold's Part IV discussed constitutional and solvent effects on
  mechanism, kinetics, rate, and orientation of substitution.

Their key argument was that kinetics and stereochemistry are not independent
facts: the rate law identifies the molecularity of the rate-determining step,
while the stereochemical outcome identifies the geometry of attack. Together
they supported a concerted backside displacement for S#sub[N]2 processes.

== Direct stereochemical test with radioactive iodide (1935)

Also in 1935, Hughes, Juliusburger, Masterman, Topley, and Weiss reported
"Aliphatic substitution and the Walden inversion. Part I." They correlated the
rate of racemization of an optically active substrate with the rate of uptake of
radioactive iodide. The two processes tracked each other, which is expected if
each substitution event proceeds with inversion at the stereocenter. This was
an early and influential use of isotopic labeling to connect kinetics to
stereochemistry.

== Surface sterics and the substrate series (1946, 1955)

Dostrovsky and Hughes (1946) measured S#sub[N]2 reactions of sodium ethoxide
with methyl, ethyl, $n$-propyl, isobutyl, and neopentyl bromides in dry
ethanol. The rate fell sharply as substitution around the reacting carbon
increased. The result gave direct kinetic evidence for the importance of
backside steric accessibility in the transition state.

De la Mare (1955) examined chloride exchange with simple alkyl chlorides in
acetone and reported a large drop from methyl to ethyl to isopropyl chloride.
The trend reinforced the picture: the more crowded the backside, the larger
the activation penalty for bimolecular attack. Earlier, in 1937, Hughes,
Ingold, and Masterman had studied homogeneous hydrolysis and alcoholysis of
$beta$-$n$-octyl halides, helping to clarify the competition between first-order
and second-order substitution for secondary substrates.

== Modern frontier: gas-phase dynamics and conceptual theory

Gas-phase experiments revealed that the solution-phase textbook cartoon hides
a more complex energy landscape. Mikosch et al. (2008, *Science*) used crossed
molecular beams and ion imaging to study $"Cl"^- + "CH"_3 "I"$, resolving
transient ion-dipole complexes and an indirect "roundabout" mechanism in
addition to direct backside attack. Roland Wester's review *Fifty years of
nucleophilic substitution in the gas phase* (2021) surveys this field:
double-well potential-energy surfaces, entrance/exit complexes, and
mode-specific dynamics show that bimolecular substitution is not simply a
single barrier.

On the conceptual side, Hamlin, Swart, and Bickelhaupt (2018) reviewed S#sub[N]2
trends across nucleophile, leaving group, central atom, substituents, and
solvent. Their activation-strain/energy-decomposition analysis explains many
periodic and steric trends in terms of distortion energy and favorable
interaction energy. This is the modern frontier of the inquiry: the
Hughes-Ingold bimolecular model remains the organizing framework, while
dynamics and quantitative energy decomposition refine what happens inside the
transition-state region.

== Timeline summary

#table(
  columns: (auto, auto, 1fr),
  align: (left, left, left),
  inset: 5pt,
  [*Year*], [*Study*], [*Contribution*],
  [1850],
  [Williamson],
  [Ether formation from alkoxide + alkyl halide as early bimolecular substitution],

  [1896], [Walden], [Walden cycle: substitution can invert a stereocenter],
  [1935],
  [Gleave, Hughes, Ingold],
  [S#sub[N]1 and S#sub[N]2 classification; kinetics of sulphonium degradations],

  [1935],
  [Hughes, Ingold],
  [Constitutional and solvent effects on substitution mechanism and rate],

  [1935],
  [Hughes et al.],
  [Racemization vs. radioactive iodide uptake connects rate with inversion],

  [1937],
  [Hughes, Ingold, Masterman],
  [Kinetics and Walden inversion for secondary $beta$-$n$-octyl halides],

  [1946],
  [Dostrovsky, Hughes],
  [Steep steric rate drop across methyl to neopentyl bromides],

  [1955],
  [de la Mare],
  [Chloride exchange in acetone: methyl > ethyl > isopropyl],

  [2006],
  [Buchanan et al.],
  [Computational revisit of the Walden cycle via lactone intermediates],

  [2008],
  [Mikosch et al.],
  [Ion imaging of gas-phase S#sub[N]2 dynamics and indirect pathways],

  [2018],
  [Hamlin, Swart, Bickelhaupt],
  [Modern review and activation-strain interpretation of S#sub[N]2 trends],

  [2021], [Wester], [Fifty-year review of gas-phase nucleophilic substitution],
)

= Original literature figures

The local `ferref` library was searched for the cited works and the following
open-access PDFs were attached with the contact email supplied for Unpaywall:

- P. Walden (1896), `walden1896.pdf` - full original scan available;
- T. A. Hamlin, M. Swart, F. M. Bickelhaupt (2018), `hamlin2018.pdf` - open
  access via PubMed Central;
- R. Wester (2021/2022), `wester2021.pdf` - open access via PubMed Central.

The other historical J. Chem. Soc. papers and the 2008 *Science* paper had no
open-access PDF listed by Unpaywall. The five excerpts below are rendered from
the attached original PDFs at 200 dpi and kept locally in `figures/`. Exact
citations, licenses, and source PDF paths are recorded in `figures/source.yaml`.

#figure(
  image("figures/walden1896-p133-title.png", width: 62%),
  caption: [Walden's original 1896 title page and opening paragraph.
    Source: P. Walden, *Ber. Dtsch. Chem. Ges.* 29(1), 133-138 (1896),
    page 133, DOI: 10.1002/cber.18960290127. Local PDF from `ferref` /
    Unpaywall.],
)

#figure(
  image("figures/walden1896-p138-walden-cycle.png", width: 62%),
  caption: [Walden's own description of the inversion cycle on page 138.
    Source: P. Walden, *Ber. Dtsch. Chem. Ges.* 29(1), 133-138 (1896),
    page 138, DOI: 10.1002/cber.18960290127. Local PDF from `ferref` /
    Unpaywall.],
)

#figure(
  image("figures/hamlin2018-scheme1-general-sn2.png", width: 86%),
  caption: [General S#sub[N]2 reaction scheme, Scheme 1.
    Source: T. A. Hamlin, M. Swart, F. M. Bickelhaupt, *ChemPhysChem* 19,
    1315-1330 (2018), Scheme 1, page 1316, DOI: 10.1002/cphc.201701363.
    Open access (CC BY-NC) via `ferref` / PubMed Central.],
)

#figure(
  image("figures/hamlin2018-scheme2-energy-profile.png", width: 72%),
  caption: [Typical double-well S#sub[N]2 energy profile showing reactant
    complex RC, transition state TS, product complex PC, and products P,
    Scheme 2. Source: T. A. Hamlin, M. Swart, F. M. Bickelhaupt,
    *ChemPhysChem* 19, 1315-1330 (2018), Scheme 2, page 1316,
    DOI: 10.1002/cphc.201701363. Open access (CC BY-NC) via `ferref` /
    PubMed Central.],
)

#figure(
  image("figures/wester2021-figure1-double-well.png", width: 100%),
  caption: [Double-well potential of a typical gas-phase S#sub[N]2 reaction,
    Figure 1. Source: R. Wester, *Mass Spectrometry Reviews* 41, 627-644
    (2022; online 2021), Figure 1, page 629, DOI: 10.1002/mas.21705. Open
    access (CC BY-NC-ND) via `ferref` / PubMed Central.],
)

= Synthesis

Three lines of evidence converge on the same S#sub[N]2 model:

1. *Second-order kinetics* show that substrate and nucleophile meet in the
  rate-determining step. The rate law $op("rate") = k[R X][N u]$ is
  checked in `../src/second_order_kinetics.py`.
2. *Inversion* of a chiral substrate rules out a long-lived free carbocation
  and supports backside attack. Walden's nineteenth-century stereochemical
  observation was converted into a kinetic-stereochemical link by isotope
  experiments in 1935.
3. *Steric sensitivity* along methyl-ethyl-isopropyl and neopentyl series
  shows that the reaction is sensitive to crowding at the reacting carbon,
  consistent with a pentacoordinate transition state.

Modern gas-phase and computational work does not overturn this model; it
replaces the simple single-barrier sketch with a richer landscape of ion-dipole
complexes, indirect trajectories, and competing interaction/distortion terms.
For solution-phase organic chemistry, the useful analytical question remains
what probe would distinguish a concerted backside displacement from a stepwise
alternative in a specific substrate-nucleophile-solvent system.

= Conclusion

The S#sub[N]2 mechanism is supported by the coupling of second-order kinetics,
stereochemical inversion, and steric sensitivity at the reacting carbon. The
historical record shows this model emerging from a cumulative interplay of
kinetics (Hughes and Ingold), stereochemistry (Walden; radioactive iodide
experiments), steric substrate series (Dostrovsky, de la Mare), and modern
dynamics and energy decomposition (Mikosch; Wester; Hamlin et al.). The
bimolecular one-step model remains the organizing framework for solution
chemistry even though gas-phase and computational studies reveal a richer
transition-state landscape.

= References

- Walden, P. (1896). Ueber die gegenseitige Umwandlung optischer Antipoden.
  _Berichte der deutschen chemischen Gesellschaft_ 29(1), 133-138.
  DOI: #link("https://doi.org/10.1002/cber.18960290127")[10.1002/cber.18960290127]
- Williamson, A. (1850). Theory of aetherification. _The London, Edinburgh,
  and Dublin Philosophical Magazine and Journal of Science_ 37, 350-356.
  DOI: #link("https://doi.org/10.1080/14786445008646627")[10.1080/14786445008646627]
- Gleave, J. L.; Hughes, E. D.; Ingold, C. K. (1935). Mechanism of substitution
  at a saturated carbon atom. Part III. Kinetics of the degradations of
  sulphonium compounds. _J. Chem. Soc._ 236.
  DOI: #link("https://doi.org/10.1039/JR9350000236")[10.1039/JR9350000236]
- Hughes, E. D.; Ingold, C. K. (1935). Mechanism of substitution at a saturated
  carbon atom. Part IV. A discussion of constitutional and solvent effects on
  the mechanism, kinetics, velocity, and orientation of substitution.
  _J. Chem. Soc._ 244.
  DOI: #link("https://doi.org/10.1039/JR9350000244")[10.1039/JR9350000244]
- Hughes, E. D.; Juliusburger, F.; Masterman, S.; Topley, B.; Weiss, J. (1935).
  Aliphatic substitution and the Walden inversion. Part I. _J. Chem. Soc._
  1525-1529.
  DOI: #link("https://doi.org/10.1039/JR9350001525")[10.1039/JR9350001525]
- Hughes, E. D.; Ingold, C. K.; Masterman, S. (1937). Reaction kinetics and the
  Walden inversion. Part I. Homogeneous hydrolysis and alcoholysis of
  $beta$-$n$-octyl halides. _J. Chem. Soc._ 1196-1201.
  DOI: #link("https://doi.org/10.1039/JR9370001196")[10.1039/JR9370001196]
- Dostrovsky, I.; Hughes, E. D. (1946). Mechanism of substitution at a
  saturated carbon atom. Part XXVI. The role of steric hindrance. _J. Chem.
  Soc._ 157-161.
  DOI: #link("https://doi.org/10.1039/JR9460000157")[10.1039/JR9460000157]
- de la Mare, P. B. D. (1955). Mechanism of substitution at a saturated carbon
  atom. Part XLII. Kinetics of the interaction of chloride ions with simple
  alkyl chlorides in acetone. _J. Chem. Soc._ 3169.
  DOI: #link("https://doi.org/10.1039/JR9550003169")[10.1039/JR9550003169]
- Buchanan, J. G.; Diggle, R. A.; Ruggiero, G. D.; Williams, I. H. (2006). The
  Walden cycle revisited: a computational study of competitive ring closure to
  $alpha$- and $beta$-lactones. _Chem. Commun._ 1106-1108.
  DOI: #link("https://doi.org/10.1039/b517461a")[10.1039/b517461a]
- Mikosch, J.; Trippel, S.; Eichhorn, C.; Otto, R.; Lourderaj, U.; Zhang, J.
  X.; Hase, W. L.; Weidemüller, M.; Wester, R. (2008). Imaging nucleophilic
  substitution dynamics. _Science_ 319, 183-186.
  DOI: #link("https://doi.org/10.1126/science.1150238")[10.1126/science.1150238]
- Hamlin, T. A.; Swart, M.; Bickelhaupt, F. M. (2018). Nucleophilic
  substitution (S#sub[N]2): dependence on nucleophile, leaving group, central
  atom, substituents, and solvent. _ChemPhysChem_ 19, 1315-1330.
  DOI: #link("https://doi.org/10.1002/cphc.201701363")[10.1002/cphc.201701363]
- Wester, R. (2021). Fifty years of nucleophilic substitution in the gas
  phase. _Mass Spectrometry Reviews_ 41, 627-644.
  DOI: #link("https://doi.org/10.1002/mas.21705")[10.1002/mas.21705]
