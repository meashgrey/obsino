// Inquiry report: the E1 reaction.
// Leaf node: natural-science/chemistry/organic/e1-reaction

#import "@preview/michem:0.1.0" as michem

#let meta = yaml("../keywords.yaml")

#set document(
  title: "The E1 Reaction: Carbocation-Mediated Unimolecular Elimination",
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
  )[The E1 Reaction: Carbocation-Mediated Unimolecular Elimination]
  #v(0.2em)
  #text(fill: gray)[Leaf: `natural-science/chemistry/organic/e1-reaction/`]
]

#v(0.4em)

#block(
  width: 100%,
  fill: luma(246),
  inset: (x: 10pt, y: 6pt),
  radius: 2pt,
)[
  *Keywords:* #meta.keywords.join("; ")
]

= Scope and essential question

#block(
  width: 100%,
  inset: 12pt,
  fill: luma(245),
  radius: 4pt,
)[
  *Why does E1 elimination follow first-order kinetics, require a stabilized
  carbocation, and give stereoselective and regioselective alkene products, and
  how does it differ from E2?*
]

The #concept[E1 reaction] is a unimolecular elimination: the substrate loses a
leaving group in a rate-determining step to form a carbocation, and a weak base
then removes a $beta$-proton in a fast second step to form the alkene. The name
means "elimination, unimolecular". This report develops the mechanism, the
kinetic and stereochemical evidence for it, and its relationship to E2 and E1cB.

= Mechanism and stereochemistry

== Rate-determining ionization, then proton loss

In the acid-catalysed dehydration of *tert*-butanol in sulfuric acid, the
hydroxyl group is first protonated and then leaves as water. The slow,
rate-determining ionization gives a *tert*-butyl cation; a weak base such as
$"HSO"_4^-$ removes a $beta$-proton in a separate fast step:

#figure(
  michem.reaction-route(
    michem.reaction-stage("substrate", michem.compound(
      "CC(C)(C)O",
      name: [tert-butanol],
    )),
    michem.reaction-stage(
      "cation",
      michem.compound("C[C+](C)C", name: [tert-butyl cation]),
      michem.compound("O", name: [water]),
    ),
    michem.reaction-stage("product", michem.compound(
      "CC(C)=C",
      name: [2-methylpropene],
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
        below: [$"H"_2 "SO"_4$, $Delta$],
      ),
      michem.reaction-step(
        "cation",
        "product",
        above: [fast],
        below: [weak base],
      ),
    ),
  ),
  caption: [Acid-catalysed E1 elimination of *tert*-butanol through a *tert*-butyl
    cation. Ionization is the rate-determining step; the weak base
    $"HSO"_4^-$ captures the proton only after the carbocation has formed.],
)

The #concept[carbocation] is the key intermediate. Because the carbocation is
planar at the cationic carbon, any of the $beta$-protons can be removed once
the empty p orbital is aligned with the breaking C-H bond. The base does not
appear in the rate law because it acts after the rate-determining step. This
is why E1 is unimolecular: the rate depends on the substrate alone.

#figure(
  image("figures/clayden-e1-general-mechanism.png", width: 94%),
  caption: [General mechanism and rate equation for E1 elimination. Source:
    J. Clayden, N. Greeves, S. Warren, *Organic Chemistry*, 2nd ed., Oxford
    University Press (2012), Chapter 17, p. 386, ISBN 978-0-19-927029-3
    (no DOI). Copyright Oxford University Press; local reference excerpt.],
)

== Which substrates can ionize?

E1 requires a carbocation stable enough to form in the rate-determining step.
The eligible substrate classes are:

- *Tertiary, allylic, benzylic, and $alpha$-heteroatom-substituted* substrates
  readily eliminate by E1 because they give resonance-stabilized or
  hyperconjugation-stabilized cations. These substrates may also eliminate by
  E2 under strongly basic conditions.
- *Secondary* substrates may eliminate by E1, but their cations are less stable
  and the reaction is slower.
- *Primary* substrates never eliminate by E1 because a primary carbocation is
  too unstable; only E2 is available to them.

Methyl halides ($"CH"_3 "X"$) and phenyl halides ($"Ph-X"$) have no hydrogens on
a carbon adjacent to the leaving group and therefore cannot eliminate by either
mechanism.
In cyclohexanes and bicyclic systems, ionization is also blocked when the
bridgehead carbon cannot become planar, which is the structural origin of
#concept[Bredt's rule]. E1 eliminations are especially useful for alcohols:
acid catalysis converts the poor hydroxyl leaving group into a good one
($"ROH"_2^+$) and a polar protic solvent stabilizes the developing cation.
Cyclohexanol with phosphoric acid at $165 degree "C"$ gives cyclohexene, and
tertiary alcohols are the best E1 substrates.

== Stereoselectivity and regioselectivity

Even though a free carbocation can in principle lose any aligned $beta$-proton,
E1 reactions are usually #concept[stereoselective] and #concept[regioselective].
For stereoselectivity, the geometry of the alkene is decided when the proton is
lost from the carbocation conformer in which the breaking C-H bond is parallel
to the vacant p orbital. The transition state leading to the less hindered E
alkene is lower in energy, so the E alkene predominates:

#figure(
  image("figures/clayden-e1-stereoselective.png", width: 96%),
  caption: [Stereoselective formation of an E alkene by E1 elimination: two
    aligned carbocation conformers lead to competing transition states, with
    the less hindered one favouring the E alkene. Source: J. Clayden,
    N. Greeves, S. Warren, *Organic Chemistry*, 2nd ed., Oxford University
    Press (2012), Chapter 17, p. 393, ISBN 978-0-19-927029-3 (no DOI).
    Copyright Oxford University Press; local reference excerpt.],
)

A classic example is the elimination from 1,2-diphenylpropan-1-ol with
sulfuric acid, which gives 95% E alkene and 5% Z alkene. The same logic applies
to tamoxifen: an E1 elimination introduces the tetrasubstituted double bond
without ambiguity about its position, although the E and Z isomers form in
about a 1:1 ratio.

Regioselectivity follows the stability of the alkene: E1 gives predominantly
the #concept[more substituted alkene]. The transition state leading to the
trisubstituted alkene is lower in energy than the one leading to the
monosubstituted alkene because the developing $pi$ bond is stabilized by more
parallel C-H and C-C $sigma$ bonds. Some E1 eliminations are reversible—the
alkene can be protonated by acid to re-form the carbocation—so the more stable
alkene can also be favoured under thermodynamic control. E2 reactions, by
contrast, are not reversible under ordinary conditions and therefore report
kinetic control.

= Kinetic and competition evidence

== First-order rate law

If ionization is rate-determining and the base acts only afterwards, the rate
depends on the substrate concentration alone:

$
  op("rate") = k [R X], quad [R X]_t = [R X]_0 e^(-k t), quad t_(1/2) = ln 2 / k .
$

The script `../src/first_order_kinetics.py` checks this behavior numerically
with an illustrative $k = 0.001 "s"^(-1)$:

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
  caption: [Illustrative first-order check: the E1 half-life is independent of
    initial substrate concentration and of the concentration of a base that is
    not involved in the rate-determining step.],
)

This is the operational contrast with E2, whose rate is
$k[R X][B]$ and whose half-life depends on initial concentration when substrate
and base are present at equal concentrations. In E1, changing the base or its
concentration does not change the rate; what matters is the substrate's ability
to ionize and the ionizing power of the solvent.

== E1 versus E2: base strength, concentration, and temperature

The choice between E1 and E2 does not follow the same substrate rules as the
choice between S#sub[N]1 and S#sub[N]2. *tert*-Butyl bromide can eliminate by
E1 or by E2 depending on conditions: with a weak base such as water or an
alcohol, slow ionization followed by proton loss gives E1; with concentrated
hydroxide, a second-order E2 reaction dominates because both substrate and base
appear in the rate law. Three conclusions follow for elimination versus
substitution:

1. *Strong bases favour elimination over substitution*, and also shift the
  mechanism from E1 toward E2 because only E2 contains $[B]$ in its rate law.
2. *Bulky bases favour elimination* and, in E2, bias deprotonation toward the
  least hindered $beta$-carbon.
3. *High temperature favours elimination* over substitution because elimination
  has a positive $Delta S$ and $Delta G = Delta H - T Delta S$ becomes more
  favourable as $T$ rises.

For E1 specifically, polar protic solvents stabilize the carbocation and the
departing anion, and acid catalysis keeps the concentration of good nucleophiles
low enough that substitution does not compete. A strong base is therefore not
required for E1; a weak base in a polar ionizing medium is sufficient, provided
the substrate can form a stabilized carbocation. The leaving group also matters:
protonated hydroxyl groups, quaternary ammonium groups, and sulfonate esters
(tosylates, mesylates) are common leaving groups in elimination chemistry.
Hydroxide itself is never a leaving group in E2 because the base would
deprotonate the O-H group instead, but it can leave from an already formed
alkoxide in an E1cB reaction.

#figure(
  image("figures/clayden-elimination-vs-substitution.png", width: 96%),
  caption: [Elimination versus substitution summary across substrate classes
    and nucleophile/bases. Source: J. Clayden, N. Greeves, S. Warren,
    *Organic Chemistry*, 2nd ed., Oxford University Press (2012), Chapter 17,
    p. 404, ISBN 978-0-19-927029-3 (no DOI). Copyright Oxford University
    Press; local reference excerpt.],
)

== Contrast with E1cB and E2

E1 and E2 are two limiting timings of leaving-group departure and proton
removal. In E1 the leaving group departs first and the proton is removed in a
second step; in E2 both events are concerted. The third mechanism, E1cB, puts
deprotonation first: a base removes an acidic proton adjacent to a
carbonyl or other anion-stabilizing group, and the resulting stabilized carbanion
(an enolate in the carbonyl case) then loses the leaving group in the
rate-determining step. E1cB is therefore stepwise like E1, but its
rate depends on base concentration through the pre-equilibrium, and it typically
produces an alkene conjugated with the stabilizing group.

#figure(
  table(
    columns: (auto, 1fr),
    align: (left, left),
    inset: 5pt,
    [*Mechanism*], [*Distinguishing features*],
    [E1],
    [Rate $= k[R X]$; carbocation intermediate; weak base or acid catalysis; more substituted alkene; stereoselective and regioselective],

    [E2],
    [Rate $= k[R X][B]$; concerted anti-periplanar transition state; strong or bulky base; stereospecific; bulky base can give the less substituted alkene],

    [E1cB],
    [Rate contains $[B]$ through a pre-equilibrium; anionic intermediate stabilized by carbonyl or other EWG; conjugated alkene; deprotonation precedes leaving-group loss],
  ),
  caption: [Kinetic and mechanistic comparison of E1, E2, and E1cB
    elimination.],
)

= Historical and mechanistic studies

The kinetic framework for elimination was developed by Hughes and Ingold. In
1941 they set out the mechanism and kinetics of elimination reactions,
distinguishing unimolecular and bimolecular pathways by their rate laws. Their
substitution classification of 1935 supplied the S#sub[N]1/S#sub[N]2
nomenclature that the E1/E2 labels parallel, with molecularity again referring
to the rate-determining step.

Unimolecular elimination was examined directly in the stereochemical and steric
studies of the 1950s. Hughes, Ingold, and Shiner (1953) investigated the
comparative unimportance of steric strain in unimolecular olefin elimination,
while Hughes, Ingold, and Pasternak (1953) and Hughes, Ingold, and Rose (1953)
measured the kinetics and steric course of elimination from isomeric benzene
hexachlorides and isomeric menthyl chlorides, respectively. These papers tied
the stereochemistry of elimination to the conformation of the starting
material. Bunnett's (1962) review of bimolecular $beta$-elimination placed E2
alongside the unimolecular pathway and clarified the mechanistic contrasts.

Subsequent work mapped the boundaries between E1, E2, and E1cB. Crowell, Kemp,
Lutz, and Wall (1968) reported an elimination with kinetics characteristic of
the E1cB mechanism, showing that a stepwise anion pathway can be distinguished
by rate measurements. Biale, Parker, Smith, Stevens, and Winstein (1970)
compared Saytzeff versus Hofmann tendencies and anti versus syn eliminations in
the context of the E2C mechanism. Alunni et al. (2005) combined experiment and
theory to identify a borderline region between E1cb and E2 for systems
activated by a pyridine ring. For broader context, Keeler and Wothers, *Why
Chemical Reactions Happen* (Chapter 11), and Carey and Sundberg, *Advanced
Organic Chemistry, Part A* (5th edition, Chapter 5), treat the competition
between substitution and elimination in more detail.

= Synthesis and conclusion

Three lines of evidence support the E1 model:

1. *First-order kinetics.* The rate depends only on the substrate
  concentration, and the half-life is independent of initial concentration and
  of added base. This is checked numerically in `../src/first_order_kinetics.py`
  and contrasts with the second-order E2 rate law.
2. *Carbocation chemistry.* E1 occurs only for substrates that can form
  stabilized carbocations (tertiary, allylic, benzylic, $alpha$-heteroatom),
  and bridgehead carbons that cannot become planar block ionization, consistent
  with a planar carbocation intermediate.
3. *Stereoselectivity and regioselectivity.* The alkene geometry is decided at
  the proton-loss step by alignment of the breaking C-H bond with the empty p
  orbital, favouring the less hindered E alkene; the more substituted alkene
  predominates because its forming $pi$ bond is better stabilized. Some E1
  reactions can be reversible, allowing thermodynamic control to reinforce the
  more stable product.

The E1 mechanism is therefore a stepwise unimolecular elimination through a
carbocation intermediate. It is not the whole of elimination chemistry: E2 is
the concerted bimolecular alternative favoured by strong or bulky bases, and
E1cB is the anion-mediated alternative for substrates with acidic, stabilized
$beta$-protons. These mechanisms form a continuum of timing between proton
removal and leaving-group departure, with E1 at the leaving-group-first
extreme.

= References

- Hughes, E. D.; Ingold, C. K. (1935). Mechanism of substitution at a saturated
  carbon atom. Part IV. A discussion of constitutional and solvent effects on
  the mechanism, kinetics, velocity, and orientation of substitution.
  _J. Chem. Soc._ 244.
  DOI: #link("https://doi.org/10.1039/JR9350000244")[10.1039/JR9350000244]
- Hughes, E. D.; Ingold, C. K. (1941). The mechanism and kinetics of elimination
  reactions. _Trans. Faraday Soc._ 37, 657.
  DOI: #link("https://doi.org/10.1039/TF9413700657")[10.1039/TF9413700657]
- Hughes, E. D.; Ingold, C. K.; Shiner, V. J. (1953). Mechanism of elimination
  reactions. Part XVII. The comparative unimportance of steric strain in
  unimolecular olefin elimination. _J. Chem. Soc._ 3827.
  DOI: #link("https://doi.org/10.1039/JR9530003827")[10.1039/JR9530003827]
- Hughes, E. D.; Ingold, C. K.; Pasternak, R. (1953). Mechanism of elimination
  reactions. Part XVIII. Kinetics and steric course of elimination from isomeric
  benzene hexachlorides. _J. Chem. Soc._ 3832.
  DOI: #link("https://doi.org/10.1039/JR9530003832")[10.1039/JR9530003832]
- Hughes, E. D.; Ingold, C. K.; Rose, J. B. (1953). Mechanism of elimination
  reactions. Part XIX. Kinetics and steric course of elimination from isomeric
  menthyl chlorides. _J. Chem. Soc._ 3839.
  DOI: #link("https://doi.org/10.1039/JR9530003839")[10.1039/JR9530003839]
- Bunnett, J. F. (1962). The mechanism of bimolecular $beta$-elimination
  reactions. _Angew. Chem. Int. Ed. Engl._ 1(5), 225-235.
  DOI: #link("https://doi.org/10.1002/anie.196202251")[10.1002/anie.196202251]
- Crowell, T. I.; Kemp, R. T.; Lutz, R. E.; Wall, A. A. (1968). An elimination
  reaction with kinetics characteristic of the E1cB mechanism. _J. Am. Chem.
  Soc._ 90(17), 4638-4643.
  DOI: #link("https://doi.org/10.1021/ja01019a022")[10.1021/ja01019a022]
- Biale, G.; Parker, A. J.; Smith, S. G.; Stevens, I. D. R.; Winstein, S.
  (1970). E2C mechanism in elimination reactions. Absence of an extreme form of
  merged mechanism for elimination and substitution. Comparison of Saytzeff vs.
  Hofmann tendencies and of anti vs. syn eliminations. _J. Am. Chem. Soc._
  92(1), 115-122.
  DOI: #link("https://doi.org/10.1021/ja00704a019")[10.1021/ja00704a019]
- Alunni, S.; De Angelis, F.; Ottavi, L.; Papavasileiou, M.; Tarantelli, F.
  (2005). Evidence of a borderline region between E1cb and E2 elimination
  reaction mechanisms: a combined experimental and theoretical study of systems
  activated by the pyridine ring. _J. Am. Chem. Soc._ 127(43), 15151-15160.
  DOI: #link("https://doi.org/10.1021/ja0539138")[10.1021/ja0539138]
- Clayden, J.; Greeves, N.; Warren, S. *Organic Chemistry*, 2nd ed.; Oxford
  University Press: Oxford, 2012; Chapter 17, "Elimination reactions",
  pp. 382-406. ISBN 978-0-19-927029-3.
- Keeler, J.; Wothers, P. *Why Chemical Reactions Happen*; Oxford University
  Press: Oxford, 2003; Chapter 11.
- Carey, F. A.; Sundberg, R. J. *Advanced Organic Chemistry, Part A: Structure
  and Mechanisms*, 5th ed.; Springer: New York, 2007; Chapter 5.
