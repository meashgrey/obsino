// Medicinal chemistry report: amantadine and the influenza A M2 proton channel.
// Leaf node: healthcare/pharmacy/medicinal-chemistry/amantadine

#import "@preview/michem:0.1.0" as michem

#let meta = yaml("../keywords.yaml")

#set document(title: meta.title, author: "AshGrey")
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"), lang: "en", size: 10.5pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.")
#show heading: set text(font: ("Libertinus Sans", "Noto Sans CJK SC"))
#show math.equation: set text(font: "Libertinus Math")
#show math.equation.where(block: true): it => block(width: 100%, align(center, it))
#show raw: set text(font: ("Cascadia Code", "Noto Sans Mono CJK SC"))
#show raw.where(block: true): set text(size: 0.85em)
#show raw.where(block: false): set text(fill: orange)
#show link: set text(fill: blue)
#show figure: it => block(width: 100%, align(center, it))
#set table(inset: 4pt, stroke: 0.4pt + luma(190))

#let blue = rgb("#1f6fb2")
#let callout(body) = block(
  width: 100%,
  fill: luma(246),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
  body,
)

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

#callout[
  *How does a small adamantane derivative recognize and block the influenza A
  M2 proton channel, and why does a single S31N mutation in the channel erase
  its clinical utility?*
]

Medicinal chemistry connects molecular structure to biological function:
a molecule must bind a defined target, adopt the right ionization and
solubility state, reach the target in the body, and retain activity against
evolving target variants. Amantadine is a compact case study in which a rigid
hydrophobic cage, a single basic amine, a viral proton channel, and a
resistance mutation explain nearly the whole drug-discovery story.

= Medicinal chemistry context

Amantadine (1-adamantanamine; PubChem CID 2130) is an adamantane-class
antiviral and a historically important inhibitor of the influenza A virus M2
proton channel. Its neutral molecular formula is $"C"_("10")"H"_("17")"N"$.
Its structure combines a compact, rigid, hydrophobic tricyclic adamantane cage
with a primary amine at a bridgehead carbon.

#figure(
  michem.smiles(
    "NC12CC3CC(CC(C3)C1)C2",
    style: michem.style(font: "Libertinus Serif"),
    width: 32%,
  ),
  caption: [Amantadine skeletal structure drawn from SMILES with michem.],
)

The amine is basic and is protonated to a substantial extent under
physiological conditions; medicinal formulations commonly use the hydrochloride
salt. The cage supplies a hydrophobic surface suited to the transmembrane
channel environment, while the amine contributes a polar, ionizable center. This
combination illustrates the balance among scaffold shape, hydrophobicity, and
ionization in drug design.

= The influenza A M2 proton channel

Influenza A M2 is a proton-selective channel in the viral envelope. During
entry into a host cell, endosomal acidification activates M2-mediated proton
conductance into the virion. The channel is a homotetramer; its transmembrane
domain forms a water-filled pore with His37 as the key selectivity-filter
residue and Trp41 contributing to gating. Proton movement through a
hydrogen-bonded water network is required for the acidification-dependent
uncoating step of viral replication.

#table(
  columns: (auto, 1.3fr),
  table.header([*Feature*], [*Role in M2 function*]),
  [Tetrameric transmembrane bundle], [forms the proton-conducting pore],
  [His37 selectivity filter], [protonation/deprotonation cycle governs proton transfer],
  [Trp41 gate], [helps control channel opening and closing],
  [Pore water network], [supports proton relay through the channel],
  [Amantadine binding site], [lumen of the pore, blocking proton permeation],
)

Amantadine binds within the channel pore and blocks proton conductance,
disrupting acidification-dependent uncoating and thereby inhibiting viral
replication. Its antiviral spectrum is narrow: it acts against susceptible
influenza A viruses and does not inhibit influenza B through the same target,
whose BM2 channel is distinct.

= Structural basis of inhibition

High-resolution X-ray structures of amantadine bound to wild-type M2 showed
that the drug sits in the channel lumen and engages the water network lining
the pore rather than making only a simple direct contact with one amino-acid
side chain. In the wild-type M2 pore, the protonated amine of amantadine is
positioned to form water-mediated hydrogen bonds with two waters in the Ala30
layer. The crystallographic model also resolves surrounding pore waters near
Gly34, showing how the inhibitor engages a structured solvent network and
occupies the channel lumen. This interaction is water-mediated; the published
structure does not establish a direct amantadine-Ala30 hydrogen bond.

#figure(
  image("figures/amantadine-wt-water-network.jpg", width: 70%),
  caption: [Wild-type M2 bound to amantadine (PDB 6BKK): simulated water
    positions and crystallographic water density around Ala30, Gly34, and
    His37. Source: Thomaston et al., 2018, Figure 5,
    DOI: #link("https://doi.org/10.1021/jacs.8b06741")[10.1021/jacs.8b06741].],
)

The structural lesson is that a small, relatively rigid hydrophobic molecule
can achieve specificity by fitting a water-filled cavity and organizing its
hydration shell. The adamantane cage occupies the pore, but the protonated
amine and the ordered waters supply the polar recognition that the binding site
lacks in the protein backbone itself.

= Resistance: the S31N mutation

Resistance is the key limitation of this mechanism. Single amino-acid
substitutions in the M2 transmembrane region can greatly reduce drug
susceptibility; the S31N substitution is a well-known resistance marker.

In the S31N mutant, the Asn31 side chains point into the pore and form a
cyclic inter-subunit hydrogen-bond network bridged by a central water. The
substitution also introduces additional polar bulk into the adamantane-binding
region and narrows the site. The structure below is the apo S31N channel (PDB
5C02), not an amantadine-bound mutant complex; it therefore depicts the
mutation-associated network and structural basis for reduced adamantane
susceptibility rather than direct drug contacts.

Later crystallographic work comparing wild-type and S31N M2 in different
conformational states refined this picture: the S31N mutant stabilizes open and
closed states with altered pore hydration, helping explain why adamantane
inhibitors lose potency despite preserving the overall four-helix bundle
architecture.

= Clinical status and medicinal-chemistry lessons

Because adamantane resistance is widespread among circulating seasonal
influenza A viruses, the CDC states that amantadine and rimantadine are not
currently recommended for influenza treatment or chemoprophylaxis in the
United States. Its classification here as an antiviral describes its
pharmacological class and historical mechanism, not a current treatment
recommendation. Amantadine is also used for non-antiviral indications, but
those are outside this antiviral case study.

#table(
  columns: (auto, 1.3fr),
  table.header([*Lesson*], [*Amantadine example*]),
  [Scaffold shape matters], [the rigid adamantane cage fills the channel pore],
  [Ionization matters], [the basic amine is protonated near physiological pH],
  [Water can be part of the binding site], [ordered pore waters mediate polar contacts],
  [Target evolution limits durability], [S31N remodels the pore and reduces drug binding],
  [Clinical guidance changes], [widespread resistance made older adamantanes obsolete for influenza],
)

The case illustrates a central medicinal-chemistry principle: high affinity for
a defined molecular target does not guarantee durable clinical utility when the
target can evolve under selection pressure.

= Conclusion

Amantadine is a small, rigid, ionizable molecule whose antiviral activity
comes from blocking the influenza A M2 proton channel pore. Structural studies
revealed that the drug engages a water network in the channel lumen, while the
S31N mutation reorganizes that pore and undermines binding. The example links
molecular structure, water-mediated recognition, resistance, and clinical
obsolescence in one concrete case.

= References

- J. L. Thomaston, N. F. Polizzi, A. Konstantinidi, J. Wang, A. Kolocouris,
  W. F. DeGrado, "Inhibitors of the M2 Proton Channel Engage and Disrupt
  Transmembrane Networks of Hydrogen-Bonded Waters," *J. Am. Chem. Soc.* 140(45),
  15219-15226 (2018). DOI: #link("https://doi.org/10.1021/jacs.8b06741")[10.1021/jacs.8b06741].
- J. L. Thomaston, W. F. DeGrado, "Crystal structure of the drug-resistant S31N
  influenza M2 proton channel," *Protein Science* 25, 1551-1554 (2016).
  DOI: #link("https://doi.org/10.1002/pro.2937")[10.1002/pro.2937].
- J. R. Schnell, J. J. Chou, "Structure and mechanism of the M2 proton channel
  of influenza A virus," *Nature* 451, 591-595 (2008).
  DOI: #link("https://doi.org/10.1038/nature06531")[10.1038/nature06531].
- J. L. Thomaston, M. Alfonso-Prieto, R. A. Woldeyes, J. S. Fraser, M. L.
  Klein, G. Fiorin, W. F. DeGrado, "High-resolution structures of the M2 channel
  from influenza A virus reveal dynamic pathways for proton stabilization and
  transduction," *PNAS* 112, 14260-14265 (2015).
  DOI: #link("https://doi.org/10.1073/pnas.1518493112")[10.1073/pnas.1518493112].
- J. L. Thomaston, Y. Wu, N. F. Polizzi, L. Liu, J. Wang, W. F. DeGrado,
  "X-ray Crystal Structure of the Influenza A M2 Proton Channel S31N Mutant in
  Two Conformational States: An Open and Shut Case," *J. Am. Chem. Soc.* 141,
  11481-11488 (2019).
  DOI: #link("https://doi.org/10.1021/jacs.9b02196")[10.1021/jacs.9b02196].
- CDC, *Influenza Antiviral Medications: Summary for Clinicians - Antiviral
  Resistance*: #link("https://www.cdc.gov/flu/treatment/antiviralresistance.html")[cdc.gov/flu].
- PubChem CID 2130: #link("https://pubchem.ncbi.nlm.nih.gov/compound/2130")[Amantadine].
- References and DOIs are also recorded in the local ferref library under the
  `amantadine` tag and collection `healthcare/pharmacy/medicinal-chemistry/amantadine`.
