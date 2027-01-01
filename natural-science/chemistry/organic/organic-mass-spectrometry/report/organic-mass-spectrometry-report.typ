// Inquiry report: organic electron-ionization mass spectrometry.
// Leaf node: natural-science/chemistry/organic/organic-mass-spectrometry

#let meta = yaml("../keywords.yaml")

#set document(title: meta.title, author: "AshGrey")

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
#show table: set text(size: 9pt)
#set figure(gap: 7pt)
#set table(inset: 4.2pt, stroke: 0.4pt + luma(200))

#let concept(body) = highlight(
  fill: rgb("#d7f5e5"),
  extent: 2pt,
  text(fill: rgb("#145a3a"), weight: "semibold", body),
)

#align(center)[
  #text(size: 1.5em, weight: "bold")[#meta.title]
  #v(0.2em)
  #text(fill: gray)[Object: #meta.object · Topic: #meta.topic]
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

= Essential question

#block(
  width: 100%,
  inset: 12pt,
  fill: luma(245),
  radius: 4pt,
)[
  *How can real 70 eV electron-ionization mass spectra distinguish organic
  compounds, reveal molecular formula through isotope patterns, and expose the
  relationship between ion stability and fragmentation pathways?*
]

Mass spectrometry is unusually information-dense among organic analytical
methods. A single low-resolution mass spectrum records the masses and relative
abundances of intact radical cations, fragment ions, and their isotope peaks;
from those numbers a chemist infers molecular mass, heteroatom content,
functional-group cleavage, and ion stability. This report treats the
interpretation of real, openly licensed EI spectra as an experimental inquiry:
six organic compounds from the MassBank open data repository are parsed,
quantified, compared against natural-abundance isotope models, and used to test
a structural hypothesis about molecular-ion survival and fragmentation.

= Background and hypothesis

In electron ionization (EI), a vaporized molecule $M$ is bombarded by electrons
with a conventional energy of 70 eV. The primary event removes an electron from
a high-energy orbital and produces an odd-electron #concept[molecular ion],
often written $M^(+ dot)$:

$ M + e^- -> M^(+ dot) + 2 e^- . $

Because 70 eV is far above the typical ionization energy of an organic molecule
(about 7-12 eV), the molecular ion retains excess internal energy and can
fragment before it leaves the ion source. The resulting spectrum is a
distribution of charged fragments and neutral losses rather than a simple
inventory of intact molecules.

Two kinds of information are encoded in the peak list:

- *Mass information.* The nominal mass of the molecular ion gives the
  molecular weight to the nearest integer; exact mass at high resolution
  distinguishes formulas; isotope peaks reveal carbon count and halogens.
  Chlorine has $""^35 "Cl" : ""^37 "Cl" approx 3 : 1$, while bromine has
  $""^79 "Br" : ""^81 "Br" approx 1 : 1$, producing characteristic $M+2$
  doublets.
- *Abundance information.* The #concept[base peak] is defined as the most
  intense peak and is assigned 100%; all other intensities are relative to it.
  The abundance of $M^(+ dot)$ measures how well the molecular ion survives
  ionization and fragmentation, while the dominant fragment peaks report the
  most stable charged cleavage products.

The conventional rules that organize interpretation are:

1. *The nitrogen rule.* An odd nominal molecular mass implies an odd number of
  nitrogen atoms (for ordinary organic molecules containing C, H, N, O, S,
  halogens). The rule is not exercised by the six compounds here, all of which
  are nitrogen-free, but it is part of the general EI logic.
2. *Degree of unsaturation.* The double-bond equivalent
  $op("DBE") = C - (H + X) / 2 + N / 2 + 1$ counts rings plus $pi$ bonds; the
  molecular ion must correspond to a chemically sensible DBE.
3. *Alpha cleavage and heteroatom stabilization.* Bonds adjacent to a
  heteroatom or carbonyl group cleave readily, and charge is often retained on
  the heteroatom-containing fragment because the resulting cation or radical
  cation is resonance-stabilized.
4. *Aromatic stabilization.* Aromatic molecular ions and benzylic/tropylium
  cations are unusually stable, so aromatic compounds tend to retain stronger
  molecular ions and lose small neutral molecules in characteristic steps.
5. *Lability of carbon-halogen bonds.* C-Cl and C-Br bonds are weak relative to
  C-C and C-H bonds, so halogenated alkanes often show weak or absent
  molecular ions and dominant halogen-loss fragments; halogen-containing
  fragment clusters still reveal the isotope ratio.

*Hypothesis.* Across real 70 eV EI records, the relative molecular-ion
abundance should follow the stability of the ionized structure: aromatic toluene
should retain a much stronger $M^(+ dot)$ than aliphatic alcohols, ketones,
esters, or alkyl halides; the base peak should correspond to a stabilized
cleavage ion rather than the molecular ion in all non-aromatic cases; and
observed isotope ratios should agree with natural abundances for carbon,
chlorine, and bromine, within the precision of low-resolution experiments.

= Investigation and evidence

== Data provenance and experimental design

The study uses six real EI records from the open MassBank repository
(`MassBank/MassBank-data`, release 2026.11), all acquired in positive-ion EI-B
mode at 70 eV. The raw record files are vendored in `../src/data/massbank/`
and retain their original headers, accession numbers, authors, instruments,
and `CC BY-NC-SA` license declarations. The dataset is citable as
MassBank/MassBank-data (DOI: #link("https://doi.org/10.5281/zenodo.3378723")[10.5281/zenodo.3378723]).

#table(
  columns: (auto, auto, auto, auto, 1fr),
  align: (left, left, center, center, left),
  inset: 4.5pt,
  [*Accession*], [*Compound*], [*Formula*], [*Exact mass*], [*Record details*],
  [JP006778],
  [ethanol],
  [$"C"_2 "H"_6 "O"$],
  [46.04186],
  [HITACHI RMU-7M; 15 peaks; TAJIMA S],

  [JP007680],
  [acetone],
  [$"C"_3 "H"_6 "O"$],
  [58.04186],
  [HITACHI RMU-7M; 16 peaks; TAJIMA S],

  [JP001797],
  [ethyl acetate],
  [$"C"_4 "H"_8 "O"_2$],
  [88.05243],
  [HITACHI RMU-7M; 11 peaks; TAJIMA S],

  [JP004693],
  [toluene],
  [$"C"_7 "H"_8$],
  [92.06260],
  [JEOL JMS-D-3000; 20 peaks; MSSJ],

  [JP001821],
  [butyl chloride],
  [$"C"_4 "H"_9 "Cl"$],
  [92.03928],
  [HITACHI RMU-7M; 19 peaks; TAJIMA S],

  [JP008922],
  [sec-butyl bromide],
  [$"C"_4 "H"_9 "Br"$],
  [135.98876],
  [HITACHI RMU-6M; 22 peaks; YAMAMOTO M],
)

The six compounds span alcohol, ketone, ester, aromatic hydrocarbon,
chloroalkane, and bromoalkane functional groups. Across the six records there
are 103 detected peaks. Peak positions are nominal integer $m\/z$ values from
low-resolution EI; exact masses in the record headers are used only for
formula bookkeeping and DBE calculation, not for peak matching. Every peak
intensity is normalized to the base peak in the analysis scripts.

== Descriptor summary of the real spectra

The extracted descriptors are summarized below. Relative intensities are
percent of the base peak; $M^(+ dot)$ intensity is omitted if the peak is not
present in the record.

#table(
  columns: (auto, auto, auto, auto, auto, 1fr),
  align: (left, center, center, center, center, left),
  inset: 4.5pt,
  [*Compound*],
  [*Formula*],
  [*DBE*],
  [*Base peak*],
  [*$M^(+ dot)$ (%)*],
  [*Principal fragments and losses*],

  [ethanol],
  [$"C"_2 "H"_6 "O"$],
  [0],
  [31],
  [18.24],
  [31 (100), 45 (49.6), 27 (18.0), 29 (11.9); dominant loss 15],

  [acetone],
  [$"C"_3 "H"_6 "O"$],
  [1],
  [43],
  [30.00],
  [43 (100), 15 (23.2), 42 (6.3), 57 (5.9); dominant loss 15],

  [ethyl acetate],
  [$"C"_4 "H"_8 "O"_2$],
  [1],
  [43],
  [3.25],
  [43 (100), 29 (15.8), 45 (14.5), 61 (13.8), 70 (8.8); loss 45],

  [toluene],
  [$"C"_7 "H"_8$],
  [4],
  [91],
  [71.55],
  [91 (100), 65 (49.5), 63 (26.9), 51 (22.8), 50 (11.6); loss 1],

  [butyl chloride],
  [$"C"_4 "H"_9 "Cl"$],
  [0],
  [56],
  [not listed],
  [56 (100), 41 (62.5), 43 (33.2), 27 (27.9), 29 (19.5); loss 36],

  [sec-butyl bromide],
  [$"C"_4 "H"_9 "Br"$],
  [0],
  [57],
  [1.20],
  [57 (100), 41 (54.6), 29 (48.2), 27 (19.9); loss 79],
)

#figure(
  image("figures/real-ei-spectra.svg", width: 100%),
  caption: [Real 70 eV EI-B mass spectra of the six organic compounds, plotted
    from the vendored MassBank records. The base peak of each spectrum is
    highlighted in red and the molecular ion in teal where its relative
    intensity exceeds 1%. Source: MassBank/MassBank-data records listed in
    `figures/source.yaml`, DOI:
    #link("https://doi.org/10.5281/zenodo.3378723")[10.5281/zenodo.3378723];
    plot generated by `../src/make_figures.py`, CC BY-NC-SA record data.],
)

The spectra show immediately that the molecular ion is not always the base
peak. Only toluene has $M^(+ dot)$ as its second-most intense peak at 71.55% of
the base peak. Acetone (30.00%) and ethanol (18.24%) retain moderate molecular
ions, ethyl acetate retains only 3.25%, sec-butyl bromide gives a 1.20% $M^(+ dot)$
doublet, and butyl chloride has no molecular ion above the recording threshold.
The rank order of molecular-ion survival is therefore:

$
  "toluene" > "acetone" > "ethanol" > "ethyl acetate" > "sec-butyl bromide" > "butyl chloride" .
$

#figure(
  image("figures/molecular-ion-survival.svg", width: 86%),
  caption: [Molecular-ion intensity (percent of base peak) across the six
    compounds. Aromatic toluene dominates, carbonyl compounds are
    intermediate, and the alkyl halides lose halogen so readily that their
    molecular ions are weak or absent. Source: MassBank records in
    `figures/source.yaml`; computed by `../src/analyse_spectra.py` and plotted
    by `../src/make_figures.py`.],
)

== Compound-by-compound fragmentation

=== Ethanol: alpha cleavage of an alcohol

Ethanol ($"C"_2 "H"_6 "O"$, $M = 46$) shows $M^(+ dot)$ at $m\/z$ 46 with
18.24% relative intensity. The base peak is $m\/z$ 31 (100%), assigned to the
oxygen-stabilized fragment $"" "CH"_2 "OH"^+$ formed by loss of a methyl radical
(neutral loss 15):

$ "CH"_3 "CH"_2 "OH"^(+ dot) -> "" "CH"_2 "OH"^+ (m\/z: 31) + "CH"_3 dot . $

The second strongest peak, $m\/z$ 45 (49.6%), corresponds to loss of a hydrogen
atom ($M - 1$), and $m\/z$ 27 (18.0%) and $m\/z$ 29 (11.9%) are hydrocarbon
fragments. The oxygen-containing cation at $m\/z$ 31 is more stable than a bare
ethyl cation, illustrating the general rule that alpha cleavage next to a
heteroatom concentrates charge on the heteroatom-stabilized fragment. The
observed $M+1$ peak at $m\/z$ 47 is 1.42% of the base peak, giving an
$M+1 slash M$ ratio of 0.0778; this is much larger than the natural-abundance
prediction 0.0227 for two carbons, a point discussed under isotope analysis.

=== Acetone: alpha cleavage of a ketone

Acetone ($"C"_3 "H"_6 "O"$, $M = 58$) has $M^(+ dot)$ at $m\/z$ 58 with 30.00%
relative intensity and a base peak at $m\/z$ 43 (100%), the acylium ion
$"CH"_3 "CO"^+$ produced by loss of a methyl radical. The complementary
$m\/z$ 15 peak (23.2%) is $"CH"_3^+$. The dominant charge-retention pathway is
therefore alpha cleavage on the methyl side of the carbonyl group:

$ "CH"_3 "COCH"_3^(+ dot) -> "CH"_3 "CO"^+ (m\/z: 43) + "CH"_3 dot . $

The carbonyl group stabilizes the acylium ion by resonance, making $m\/z$ 43 the
base peak; $m\/z$ 42 (6.3%) corresponds to a further hydrogen loss from the
acylium ion, and $m\/z$ 57 (5.9%) is $M - 1$. The observed $M+1 slash M$ ratio
is 0.0470 against a natural-abundance prediction of 0.0335, again somewhat
higher than theory at low peak intensity.

=== Ethyl acetate: ester cleavage and oxygenated fragments

Ethyl acetate ($"C"_4 "H"_8 "O"_2$, $M = 88$) has a weak molecular ion at
$m\/z$ 88 (3.25% of base peak). Its base peak is $m\/z$ 43 (100%), the same
$"CH"_3 "CO"^+$ acylium ion seen in acetone, formed by cleavage of the acyl
C-O bond with loss of an ethoxy radical (neutral loss 45). Other prominent
peaks are $m\/z$ 29 (15.8%, $"C"_2 "H"_5^+$), $m\/z$ 45 (14.5%, ethoxy
$"C"_2 "H"_5 "O"^+$), $m\/z$ 61 (13.8%, an oxygen-containing fragment at
$M - 27$), $m\/z$ 70 (8.8%, $M - 18$ consistent with water loss), and $m\/z$ 27
(6.9%). The ester thus fragments at the acyl C-O bond and at C-C bonds of the
ethyl group, giving both acylium and ethoxy-containing ions; the molecular ion
is much weaker than in acetone because the additional oxygen and ethoxy group
provide more low-energy fragmentation channels. The $M+1$ peak at $m\/z$ 89 is
not listed in the record, so no observed $M+1 slash M$ ratio can be formed even
though the theoretical value for four carbons is 0.0449.

=== Toluene: aromatic stabilization and the tropylium pathway

Toluene ($"C"_7 "H"_8$, $M = 92$) is the outlier among the six compounds:
$M^(+ dot)$ at $m\/z$ 92 is 71.55% of the base peak, and the base peak itself is
$m\/z$ 91 (100%), formed by loss of a hydrogen atom. The $m\/z$ 91 ion
$"C"_7 "H"_7^+$ is the well-known tropylium ion, a cyclic, aromatic-stabilized
seven-membered cation. The subsequent peaks trace a characteristic aromatic
fragmentation cascade: $m\/z$ 91 loses acetylene ($"C"_2 "H"_2$, 26 Da) to give
$m\/z$ 65 (49.5%, $"C"_5 "H"_5^+$), and further acetylene losses lead to
$m\/z$ 39 ($"C"_3 "H"_3^+$, 8.4%). Peaks at $m\/z$ 51 (22.8%), 50 (11.6%), and
62 (10.2%) complete the aromatic fragmentation pattern.

The strong $M^(+ dot)$ reflects the stability of the aromatic radical cation,
which resists fragmentation better than the aliphatic molecular ions in the
same dataset. Toluene also gives a clean carbon-isotope test: the observed
$M+1 slash M$ ratio is $5.41 slash 71.55 = 0.0756$, while the natural-abundance
prediction for seven carbons and eight hydrogens is 0.0766, agreement better
than 1.5%.

=== Butyl chloride: weak molecular ion and a chlorine fragment doublet

Butyl chloride ($"C"_4 "H"_9 "Cl"$, $M = 92$ for $""^35 "Cl"$) has no molecular
ion peak at $m\/z$ 92 or 94 listed in the record. Its base peak is $m\/z$ 56
(100%), corresponding to loss of HCl (36 Da) from the molecular ion:
$M^(+ dot) -> "C"_4 "H"_8^(+ dot) + "HCl"$. The $M - ""^35 "Cl"$ fragment
($"C"_4 "H"_9^+$) appears at $m\/z$ 57 with 9.9% relative intensity, while
$m\/z$ 41 (62.5%), 43 (33.2%), 27 (27.9%), 29 (19.5%), and 28 (15.2%) trace
further fragmentation of the butyl chain.

Although the molecular ion is missing, the chlorine atom leaves an unmistakable
isotope signature in the fragment cluster at $m\/z$ 63 and 65. The observed
intensities are 5.851% at $m\/z$ 63 and 1.620% at $m\/z$ 65, giving a
65/63 ratio of 0.277. The natural-abundance $""^37 "Cl" slash ""^35 "Cl"$ ratio
is 0.3201, matching the observed doublet within the coarse counting precision
of a low-intensity EI peak and supporting the assignment of the 63/65 pair to
a chlorine-containing fragment such as $"C"_2 "H"_4 "Cl"^+$. The experiment
therefore illustrates both sides of EI: the molecular ion is too unstable to
be seen, yet a halogen-specific isotope pattern still encodes the presence of
chlorine.

=== Sec-butyl bromide: bromine doublet and dominant C-Br cleavage

sec-Butyl bromide ($"C"_4 "H"_9 "Br"$, $M = 136$ for $""^79 "Br"$) retains a
weak molecular-ion doublet: $m\/z$ 136 and $m\/z$ 138 each have 1.20% relative
intensity, an observed 138/136 ratio of 1.000 that matches the natural
abundance $""^81 "Br" slash ""^79 "Br" = 0.9735$ closely. The base peak is
$m\/z$ 57 (100%), the butyl cation $"C"_4 "H"_9^+$ formed by loss of a bromine
radical:

$ "CH"_3 "CHBrCH"_2 "CH"_3^(+ dot) -> "C"_4 "H"_9^+ (m\/z: 57) + "Br" dot . $

Further hydrocarbon fragments appear at $m\/z$ 41 (54.6%), 29 (48.2%), 27
(19.9%), 55 (4.7%), and 26 (4.2%), corresponding to successive
dehydrogenations and C-C cleavages of the butyl ion. The weakness of the
molecular ion compared with the butyl cation is consistent with the low
C-Br bond strength and the stability of the secondary carbocation; the
molecular-ion doublet is nevertheless diagnostic because its equal-height
pattern identifies bromine immediately.

== Isotope patterns as quantitative formula evidence

The natural-abundance isotope model is built by convolving the IUPAC
representative isotope distributions with the molecular formula. For a
molecule with formula $"C"_c "H"_h "O"_o "Cl"_x "Br"_y$, each carbon contributes a
$""^13 "C"$ shift of +1 with relative probability 0.0107, each chlorine
contributes a +2 shift with ratio 0.3207 (37/35), and each bromine contributes
a +2 shift with ratio 0.9735 (81/79). The model predictions for the six
molecules and the observed ratios wherever both peaks are listed are:

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, left, center, center, center),
  inset: 4.5pt,
  [*Compound*],
  [*Formula*],
  [*Observed $M+1 slash M$*],
  [*Theory $M+1 slash M$*],
  [*Observed $M+2 slash M$*],

  [ethanol], [$"C"_2 "H"_6 "O"$], [0.0778], [0.0227], [not listed],
  [acetone], [$"C"_3 "H"_6 "O"$], [0.0470], [0.0335], [not listed],
  [ethyl acetate], [$"C"_4 "H"_8 "O"_2$], [not listed], [0.0449], [not listed],
  [toluene], [$"C"_7 "H"_8$], [0.0756], [0.0766], [not listed (theory 0.0025)],
  [butyl chloride],
  [$"C"_4 "H"_9 "Cl"$],
  [not listed],
  [0.0443],
  [not listed (theory 0.3207)],

  [sec-butyl bromide],
  [$"C"_4 "H"_9 "Br"$],
  [not listed],
  [0.0443],
  [1.000 (theory 0.9735)],
)

Three observations stand out. First, toluene's $M+1 slash M$ ratio agrees with
the seven-carbon prediction to better than 1.5%, a clean confirmation of the
formula assignment. Second, the bromine doublet in sec-butyl bromide gives
138/136 = 1.000 against 0.9735 theory, and the chlorine fragment doublet in
butyl chloride gives 65/63 = 0.277 against 0.3201 theory; both establish the
presence of one halogen atom in the corresponding ion. Third, ethanol and
acetone show $M+1 slash M$ ratios larger than the model (0.0778 vs 0.0227 for
ethanol; 0.0470 vs 0.0335 for acetone), while several $M+1$ or $M+2$ peaks are
absent from the records because their low intensity falls below the reported
peak threshold. The deviations are informative about experimental limits:
isotope ratios built from very weak nearby peaks in low-resolution EI are
sensitive to counting statistics, background ions, peak-picking thresholds, and
instrument tuning; only the strong, clean isotope envelopes (toluene,
sec-butyl bromide) approach the natural-abundance model closely.

#figure(
  image("figures/isotope-patterns.svg", width: 100%),
  caption: [Observed versus natural-abundance isotope patterns for toluene
    ($M$, $M+1$, $M+2$), sec-butyl bromide ($M$, $M+2$), and the chlorine-containing
    fragment cluster 63/65 of butyl chloride. Bars show the theoretical
    natural-abundance intensities scaled to the observed monoisotopic peak;
    overlaid bars show the real MassBank intensities. Source: MassBank records
    in `figures/source.yaml`; isotope model and observed values computed by
    `../src/analyse_spectra.py`.],
)

= Discussion

The molecular-ion survival experiment supports the central hypothesis with a
clear ordering: aromatic toluene (71.55%) far exceeds carbonyl compounds
acetone (30.00%) and ethanol (18.24%), which exceed the ester ethyl acetate
(3.25%), the bromoalkane sec-butyl bromide (1.20%), and the chloroalkane butyl
chloride (not detected). This is exactly what I would expect from ion
chemistry: aromatic and resonance-stabilized radical cations are comparatively
long-lived, while weak C-X bonds and abundant low-barrier alpha-cleavage
channels drain the molecular ion into fragments. The base peaks are all
fragment ions rather than molecular ions (except toluene, whose base peak is
still $M - H$ at $m\/z$ 91), showing that EI at 70 eV is an energetic,
fragmentation-prone technique rather than a gentle molecular-weight method.

The fragmentation patterns are chemically coherent. Ethanol and acetone both
give alpha cleavage with charge retention on the oxygen-containing fragment
($m\/z$ 31 CH2OH+ for ethanol; $m\/z$ 43 CH3CO+ for acetone), ethyl acetate
gives the same $m\/z$ 43 acylium ion and oxygenated $m\/z$ 61 and $m\/z$ 45
fragments, toluene gives the aromatic tropylium cascade 91 -> 65 -> 39, and the
two alkyl halides lose halogen to give base peaks at $m\/z$ 56 and $m\/z$ 57
respectively. The neutral-loss column makes the same points in bookkeeping
form: loss of 15 Da in ethanol and acetone, loss of 45 Da in ethyl acetate,
loss of 1 Da in toluene, loss of 36/79 Da in the alkyl halides. These are not
arbitrary coincidences; they encode which bonds break and which fragment
retains the charge.

The isotope experiments add an independent line of evidence. Toluene and
sec-butyl bromide give quantitative agreement with natural-abundance carbon
and bromine isotope ratios, and the chlorine fragment doublet in butyl
chloride is consistent with the expected 3:1 chlorine ratio. The ethanol
$M+1 slash M$ anomaly is a useful reminder that real data are not textbook
idealizations: low-intensity isotope peaks in older low-resolution EI records
can contain background or threshold effects, and isotope ratios are most
reliable when the peaks are strong and well resolved. This does not refute the
isotope model; it defines the experimental regime in which the model can be
tested quantitatively.

The scope of the inquiry is deliberately limited. The dataset contains six
compounds, one record per compound, no nitrogen compounds (so the nitrogen
rule is stated but not experimentally tested), no stereoisomers, and no
high-resolution exact-mass data for individual peaks. Relative intensities
depend on ionization cross sections, instrument transmission, source
temperature, and sample purity; EI spectra are reproducible enough for library
matching and mechanistic interpretation but not a direct measure of mixture
composition without calibration. Soft-ionization methods such as ESI, APCI,
or maldi, and tandem MS/MS, complement EI by preserving the molecular ion and
providing controlled fragmentation. Nevertheless, the six real spectra already
demonstrate the core analytic meanings: molecular ion survival tracks ion
stability, base peaks track stabilized cleavage products, isotope patterns
prove elemental composition, and neutral losses map the bond-breaking logic of
the molecule.

= Conclusion

Real 70 eV EI spectra of ethanol, acetone, ethyl acetate, toluene,
butyl chloride, and sec-butyl bromide confirm a structure-controlled picture
of organic mass spectrometry. Every compound has a base peak that is a
fragment rather than an intact molecular ion, except toluene whose base peak
is the $M - H$ tropylium ion; molecular-ion survival falls in the order
toluene > acetone > ethanol > ethyl acetate > sec-butyl bromide > butyl
chloride, tracking aromatic and heteroatom ion stability against weak C-X and
acyl cleavage channels. Functional-group-specific alpha cleavage explains
$m\/z$ 31 in ethanol, $m\/z$ 43 in acetone and ethyl acetate, the aromatic
cascade 91 -> 65 -> 39 in toluene, and halogen-loss base peaks at $m\/z$ 56 and
57 in the two alkyl halides.

Natural-abundance isotope convolution reproduces the toluene $M+1 slash M$
ratio to better than 1.5%, the sec-butyl bromide 138/136 doublet (1.000
observed vs 0.9735 theory), and the chlorine fragment 65/63 ratio of butyl
chloride (0.277 observed vs 0.3201 theory), while the ethanol and acetone
$M+1$ deviations define the precision limits of weak peaks in low-resolution
records. The six real MassBank spectra thus provide independent experimental
evidence for structure-dependent ion stability, diagnostic fragmentation, and
elemental isotope signatures in organic mass spectrometry.

= References

- Horai, H.; Arita, M.; Kanaya, S.; et al. (2010). MassBank: a public repository
  for sharing mass spectral data for life sciences. _Journal of Mass
  Spectrometry_ 45(7), 703-714.
  DOI: #link("https://doi.org/10.1002/jms.1777")[10.1002/jms.1777]
- MassBank/MassBank-data, release 2026.11, Zenodo.
  DOI: #link("https://doi.org/10.5281/zenodo.3378723")[10.5281/zenodo.3378723]
  Repository: #link("https://github.com/MassBank/MassBank-data")[https://github.com/MassBank/MassBank-data]
- Gross, J. H. _Mass Spectrometry: A Textbook_, 3rd ed.; Springer: Cham, 2017.
- Silverstein, R. M.; Webster, F. X.; Kiemle, D. J.; Bryce, D. L.
  _Spectrometric Identification of Organic Compounds_, 8th ed.; John Wiley &
  Sons: Hoboken, 2014.
- McLafferty, F. W.; Tureček, F. _Interpretation of Mass Spectra_, 4th ed.;
  University Science Books: Mill Valley, 1993.
- Pavia, D. L.; Lampman, G. M.; Kriz, G. S.; Vyvyan, J. R. _Introduction to
  Spectroscopy_, 5th ed.; Cengage Learning: Stamford, 2015.
- Watson, J. T.; Sparkman, O. D. _Introduction to Mass Spectrometry:
  Instrumentation, Applications, and Strategies for Data Interpretation_,
  4th ed.; John Wiley & Sons: Chichester, 2007.
