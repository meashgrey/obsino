// Inquiry report: the E2 reaction.
// Leaf node: natural-science/chemistry/organic/e2-reaction

#import "@preview/michem:0.1.0" as michem

#let meta = yaml("../keywords.yaml")

#set document(
  title: "The E2 Reaction: Concerted Anti-Periplanar Elimination",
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
  )[The E2 Reaction: Concerted Anti-Periplanar Elimination]
  #v(0.2em)
  #text(fill: gray)[Leaf: `natural-science/chemistry/organic/e2-reaction/`]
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
  *Why do second-order kinetics, the requirement for an anti-periplanar
  H-C-C-X arrangement, and the sensitivity to base strength and steric bulk
  together identify the E2 elimination as a concerted bimolecular process?*
]

The #concept[E2 reaction] is a bimolecular elimination at saturated carbon: a
base removes a proton from the carbon adjacent to a leaving group while the
leaving group departs and a carbon-carbon double bond forms. The name means
"elimination, bimolecular": the rate-determining step involves both the
substrate and the base. This report develops the mechanism, the kinetic and
stereochemical evidence for it, and its place alongside E1 and E1cB elimination.

= Mechanism and stereochemistry

== Concerted proton removal and leaving-group departure

In the ethoxide-promoted elimination of 2-bromobutane, ethoxide removes a
$beta$-hydrogen from the carbon next to the carbon-bromine bond. As the C-H
bond breaks, those electrons form the alkene $pi$ bond while bromide departs:

#figure(
  michem.reaction-route(
    michem.reaction-stage(
      "substrates",
      michem.compound("CC[C@@H](C)Br", name: [2-bromobutane]),
      michem.compound("CC[O-]", name: [ethoxide]),
    ),
    michem.reaction-stage(
      "products",
      michem.compound("C/C=C/C", name: [(E)-but-2-ene]),
      michem.compound("CCO", name: [ethanol]),
      michem.compound("[Br-]", name: [bromide]),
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
        "substrates",
        "products",
        above: [concerted],
        below: [NaOEt, heat],
      ),
    ),
  ),
  caption: [Concerted E2 elimination of 2-bromobutane. The $beta$-hydrogen and
    the departing bromide must be anti-periplanar in the reactive
    conformation, so the E alkene predominates.],
)

The #concept[transition state] is #concept[concerted]: no carbocation
intermediate is formed. Electron flow runs from the base to the $beta$-H, from
the C-H bond into the developing $pi$ bond, and from the C-X bond to the
leaving group. This three-centre electron movement is the defining feature that
separates E2 from the stepwise E1 and E1cB mechanisms:

#figure(
  image("figures/clayden-e2-general-mechanism.png", width: 94%),
  caption: [General mechanism and rate equation for E2 elimination. Source:
    J. Clayden, N. Greeves, S. Warren, *Organic Chemistry*, 2nd ed., Oxford
    University Press (2012), Chapter 17, p. 386, ISBN 978-0-19-927029-3
    (no DOI). Copyright Oxford University Press; local reference excerpt.],
)

== The anti-periplanar requirement

The new $pi$ bond is built from the old C-H $sigma$ bond and the C-X
$sigma^*$ antibonding orbital. Those orbitals overlap best when the H-C-C-X
dihedral angle is $180 degree$, the #concept[anti-periplanar] arrangement.
The alternative syn-periplanar arrangement is eclipsed and its orbitals are
less parallel, so it is higher in energy:

#figure(
  image("figures/clayden-e2-anti-periplanar.png", width: 92%),
  caption: [Orbital overlap in the anti-periplanar and syn-periplanar
    arrangements. Source: J. Clayden, N. Greeves, S. Warren, *Organic
    Chemistry*, 2nd ed., Oxford University Press (2012), Chapter 17, p. 395,
    ISBN 978-0-19-927029-3 (no DOI). Copyright Oxford University Press; local
    reference excerpt.],
)

This geometric demand explains several observations that a simple "base removes
a proton" picture misses:

- A given diastereoisomer can react only through conformers in which H and X
  are anti-periplanar. E2 is therefore #concept[stereospecific]: each
  diastereoisomer of the starting material gives a different alkene geometry,
  as the two diastereoisomers below give the E and Z alkenes respectively.
- In cyclohexanes, both the C-H and C-X bonds must be axial to be
  anti-periplanar. An equatorial leaving group is anti-periplanar only to C-C
  bonds and cannot undergo E2 until ring inversion places it axial.
- Vinyl bromides eliminate to alkynes fastest when Br and the $beta$-H are
  trans, again because that is the anti-periplanar arrangement.

#figure(
  image("figures/clayden-e2-stereospecific.png", width: 94%),
  caption: [Stereospecific E2 elimination: two diastereoisomers give different
    alkene geometries through their anti-periplanar conformers. Source:
    J. Clayden, N. Greeves, S. Warren, *Organic Chemistry*, 2nd ed., Oxford
    University Press (2012), Chapter 17, p. 396, ISBN 978-0-19-927029-3
    (no DOI). Copyright Oxford University Press; local reference excerpt.],
)

The reaction is #concept[stereoselective] when more than one product is
accessible and the pathway of lower activation energy predominates. It is
stereospecific when the stereochemistry of the substrate fixes the product
without a choice. E2 eliminations are often both: the anti-periplanar
conformer is selected by conformation, and the less hindered conformer usually
leads to the E alkene.

= Kinetic and selectivity evidence

== Second-order rate law

Because both the alkyl halide and the base appear in the rate-determining
step, the E2 rate law is second order overall:

$ op("rate") = k [R X][B] . $

For equal initial concentrations $c_0$ of substrate and base, the integrated
rate law and half-life are

$ 1 / ([R X]_t) - 1 / c_0 = k t, quad t_(1/2) = 1 / (k c_0) . $

The script `../src/second_order_kinetics.py` checks this relation numerically
for an illustrative rate constant $k = 0.010 "M"^(-1) "s"^(-1)$:

#figure(
  table(
    columns: (auto, auto, auto),
    align: center,
    inset: 6pt,
    [*Initial concentration*], [*Rate constant*], [*Half-life*],
    [$0.10 "M"$], [$0.010 "M"^(-1) "s"^(-1)$], [$1000 "s"$],
    [$0.05 "M"$], [$0.010 "M"^(-1) "s"^(-1)$], [$2000 "s"$],
    [$0.025 "M"$], [$0.010 "M"^(-1) "s"^(-1)$], [$4000 "s"$],
  ),
  caption: [Illustrative second-order check: halving the initial concentration
    of substrate and base doubles the half-life, as expected for an E2 rate
    law.],
)

Doubling the base concentration at fixed substrate concentration doubles the
rate, and doubling the substrate concentration at fixed base concentration does
the same. This is the operational distinction from E1, whose rate is first
order in substrate alone and independent of base concentration. It also shows
why E2 is favoured at high base concentration: only the E2 rate responds to
$[B]$.

== Base strength, steric bulk, and temperature

Three factors push an alkyl halide toward elimination:

1. *Basicity.* Strong bases attack the exposed $beta$-proton rather than the
  carbon bearing the leaving group. Weak bases such as ethanol favour
  substitution, whereas ethoxide or hydroxide promotes elimination.
2. *Steric bulk.* Bulky bases cannot easily reach the hindered carbon centre
  but can still remove a peripheral proton. Potassium *tert*-butoxide, DBU,
  and hindered alkoxides are therefore effective E2 reagents, even with
  primary substrates that would otherwise undergo S#sub[N]2.
3. *Temperature.* An elimination converts two molecules into three, so $Delta S$
  is positive. Since $Delta G = Delta H - T Delta S$, higher temperature
  makes the free energy of elimination more favourable. Most eliminations are
  run at room temperature or above.

The substrate structure determines which mechanism is available. Primary
alkyl halides eliminate only by E2 because a primary carbocation is too
unstable for E1. Tertiary halides can eliminate by E1 with weak bases or by E2
with strong bases. Secondary halides may use either, while methyl halides have
no $beta$-hydrogen and cannot eliminate at all.

== Regioselectivity: more versus less substituted alkenes

Small, unhindered bases usually remove the proton that leads to the more
substituted alkene, which is the more stable product and often has the lower
transition state. Hindered bases change this preference: they attack the least
hindered, least substituted $beta$-carbon, giving the less substituted alkene.
This is the mechanistic content behind the traditional labels
#concept[Saytzeff's rule] (more substituted alkene) and #concept[Hofmann's rule]
(less substituted alkene). The names matter less than the reason: E1 gives the
more substituted alkene because the carbocation pathway favours the more
stabilized partial double bond in the transition state, whereas E2 with a bulky
base gives the less substituted alkene because the fastest deprotonation occurs
at the least hindered site (DePuy and Froemsdorf, 1957; Cristol and Stermitz,
1960; Biale et al., 1970). Unlike E1, E2 eliminations are not reversible under
the reaction conditions, so kinetic control determines the product.

== Contrast with E1cB

A third elimination mechanism appears when the proton being removed is acidic
because it is adjacent to an anion-stabilizing group such as a carbonyl. In
the #concept[E1cB] mechanism (elimination, unimolecular, conjugate base),
deprotonation occurs first and reversibly to form a resonance-stabilized
carbanion; loss of the leaving group from that anion is then the
rate-determining step. The overall rate still contains $[B]$ because the
concentration of the conjugate-base intermediate is set by the deprotonation
equilibrium. E1cB is therefore stepwise like E1 but deprotonation precedes
leaving-group departure; it commonly gives alkenes conjugated with a carbonyl
group. The sequence of events across the three mechanisms can be summarized as
E1 (leaving group first), E2 (both events simultaneous), and E1cB
(deprotonation first).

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

The kinetic classification of elimination reactions developed alongside the
Hughes-Ingold S#sub[N]1/S#sub[N]2 programme. Hughes and Ingold (1941) set out
the mechanism and kinetics of elimination reactions, distinguishing
unimolecular and bimolecular pathways by their rate laws. The substitution
notation itself was introduced in 1935 (Hughes and Ingold, 1935), and the E1/E2
labels use the same logic of molecularity for the rate-determining step.

The stereochemical and steric course of E2 elimination was then established
through systematic studies of diastereoisomeric substrates. Hughes, Ingold,
and Pasternak (1953) measured the kinetics and steric course of elimination
from isomeric benzene hexachlorides, and Hughes, Ingold, and Rose (1953) did the
same for isomeric menthyl chlorides. These studies connected the configuration
of the starting material to the geometry of the alkene product. Skell and
McNamara (1957) demonstrated stereospecificity in the
2-benzenesulfonyl-3-iodobutane system, while Banthorpe, Hughes, and Ingold
(1960) examined the role of steric strain in bimolecular olefin elimination.
DePuy and Froemsdorf (1957) analysed electronic effects in the E2 reaction, and
Cristol and Stermitz (1960) studied cis- and trans-2-phenylcyclohexyl
derivatives in the Hofmann elimination. Bunnett's (1962) review synthesized the
evidence for bimolecular $beta$-elimination into a general mechanistic picture.

Later work refined the boundary between E2 and neighbouring mechanisms.
Crowell, Kemp, Lutz, and Wall (1968) reported an elimination with the kinetic
signature of the E1cB mechanism, and Biale, Parker, Smith, Stevens, and Winstein
(1970) compared Saytzeff versus Hofmann tendencies and anti versus syn
eliminations in the context of the E2C mechanism. Alunni et al. (2005) combined
experiment and theory to identify a borderline region between E1cb and E2 for
systems activated by a pyridine ring. Wu, Shaik, and Saunders (2010) used
valence-bond self-consistent-field calculations to examine the nature of the
E2 transition state. Two broader references provide additional context: Keeler
and Wothers, *Why Chemical Reactions Happen* (Chapter 11), and Carey and
Sundberg, *Advanced Organic Chemistry, Part A* (5th edition, Chapter 5).

= Synthesis and conclusion

Three lines of evidence converge on the E2 model:

1. *Second-order kinetics.* The rate depends on both substrate and base
  concentration, and the half-life scales inversely with initial concentration
  when they are equal. This is checked numerically in
  `../src/second_order_kinetics.py` and contrasts with first-order E1
  solvolysis.
2. *Anti-periplanar stereoelectronic control.* E2 is stereospecific, axial
  C-H and C-X bonds are required in cyclohexanes, and vinyl bromides eliminate
  fastest when H and Br are trans. All three observations follow from overlap
  of the C-H $sigma$ bond with the C-X $sigma^*$ orbital.
3. *Base and steric selectivity.* Strong and bulky bases promote E2 over
  substitution, and hindered bases switch regioselectivity toward the less
  substituted alkene. High temperature reinforces elimination through the
  positive entropy change.

The E2 mechanism is therefore a concerted bimolecular elimination with an
anti-periplanar transition state. It is not the only elimination pathway:
E1 proceeds through a carbocation, and E1cB through a stabilized carbanion.
These three mechanisms form a continuum of timing between proton removal and
leaving-group departure, with E2 occupying the synchronous middle ground.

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
- DePuy, C. H.; Froemsdorf, D. H. (1957). Electronic effects in elimination
  reactions. II. The E2 reaction. _J. Am. Chem. Soc._ 79(14), 3710-3711.
  DOI: #link("https://doi.org/10.1021/ja01571a029")[10.1021/ja01571a029]
- Skell, P. S.; McNamara, J. H. (1957). Mechanism of E2 elimination reactions.
  Stereospecificity of elimination reactions in the
  2-benzenesulfonyl-3-iodobutane system. _J. Am. Chem. Soc._ 79(1), 85-87.
  DOI: #link("https://doi.org/10.1021/ja01558a022")[10.1021/ja01558a022]
- Banthorpe, D. V.; Hughes, E. D.; Ingold, C. K. (1960). Mechanism of
  elimination reactions. Part XX. The inessentiality of steric strain in
  bimolecular olefin elimination. _J. Chem. Soc._ 4054.
  DOI: #link("https://doi.org/10.1039/JR9600004054")[10.1039/JR9600004054]
- Cristol, S. J.; Stermitz, F. R. (1960). Mechanisms of elimination reactions.
  XXII. Some cis- and trans-2-phenylcyclohexyl derivatives. The Hofmann
  elimination. _J. Am. Chem. Soc._ 82(17), 4692-4699.
  DOI: #link("https://doi.org/10.1021/ja01502a060")[10.1021/ja01502a060]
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
- Wu, W.; Shaik, S.; Saunders, W. H. (2010). VBSCF calculations on the
  bimolecular (E2) elimination reaction. The nature of the transition state.
  _J. Org. Chem._ 75(11), 3722-3729.
  DOI: #link("https://doi.org/10.1021/jo100465j")[10.1021/jo100465j]
- Clayden, J.; Greeves, N.; Warren, S. *Organic Chemistry*, 2nd ed.; Oxford
  University Press: Oxford, 2012; Chapter 17, "Elimination reactions",
  pp. 382-406. ISBN 978-0-19-927029-3.
- Keeler, J.; Wothers, P. *Why Chemical Reactions Happen*; Oxford University
  Press: Oxford, 2003; Chapter 11.
- Carey, F. A.; Sundberg, R. J. *Advanced Organic Chemistry, Part A: Structure
  and Mechanisms*, 5th ed.; Springer: New York, 2007; Chapter 5.
