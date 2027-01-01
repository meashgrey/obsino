// Inquiry report: organic infrared spectroscopy.
// Leaf node: natural-science/chemistry/organic/organic-infrared-spectroscopy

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
#show table: set text(size: 8.6pt)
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
  *How do real infrared spectra encode functional groups through vibrational
  frequencies and band intensities, and how do conjugation, bonding, and the
  harmonic-oscillator relation between force constant and reduced mass explain
  the observed shifts?*
]

Infrared spectroscopy measures the absorption of vibrational transitions in
the $4000$-$400 "cm"^(-1)$ range. Unlike mass spectrometry, it does not
break molecules into fragments: it probes the mechanical stiffness and dipole
change of bonds and functional groups. This report connects the quantum
mechanical selection rules and harmonic-oscillator model with eight real
gas-phase infrared spectra from the NIST Chemistry WebBook, testing how the
observed O-H, C-H, C=O, C=C, C-O, and fingerprint bands respond to molecular
structure.

= Background and hypothesis

== Vibrational energy and the dipole selection rule

A molecular vibration is infrared-active only when the oscillation changes the
molecular dipole moment. In the harmonic approximation the transition
frequency is

$ tilde(nu) = 1 / (2 pi c) sqrt(k / mu), quad mu = (m_A m_B) / (m_A + m_B), $

where $tilde(nu)$ is the wavenumber in $"cm"^(-1)$, $c$ is the speed of light,
$k$ is the bond force constant in $"N m"^(-1)$, and $mu$ is the reduced mass
of the vibrating pair. The formula has two immediate consequences:

- A stiffer bond (larger $k$) absorbs at higher wavenumber: triple bonds appear
  higher than double bonds, and double bonds higher than single bonds.
- A lighter atom pair (smaller $mu$) absorbs at higher wavenumber: an O-H bond
  has a large frequency even though its force constant is lower than that of a
  C=O bond.

The intensity of an IR band is proportional to the square of the derivative of
the dipole moment with respect to the normal coordinate,
$((partial mu) / (partial Q))^2$, so a very stiff but nearly nonpolar mode can be
weak. Symmetric stretches of symmetric groups are weak or absent, whereas
asymmetric stretches and polar carbonyl stretches are strong. Anharmonicity
makes the potential Morse-like, changes level spacings at high vibrational
quantum numbers, and allows weak overtones and combination bands. A nonlinear
molecule with $N$ atoms has $3N - 6$ normal modes; a linear molecule has
$3N - 5$. Modes above roughly $1500 "cm"^(-1)$ are relatively local stretching
or bending motions and are useful as
#concept[group frequencies], while the region below $1500 "cm"^(-1)$ is the
#concept[fingerprint region], where coupled skeletal motions give a
compound-specific pattern.

The conventional functional-group expectations are:

- O-H stretch: $3650$-$3200 "cm"^(-1)$, broad when hydrogen bonded, sharp near
  $3650 "cm"^(-1)$ for free gas-phase O-H;
- $s p_3$ C-H stretch: $3000$-$2850 "cm"^(-1)$; $s p_2$/aromatic C-H above
  $3000 "cm"^(-1)$;
- C=O stretch: $1850$-$1650 "cm"^(-1)$, sensitive to ketone, ester, acid,
  conjugation, and ring strain;
- aromatic C=C stretch: near $1600$ and $1500 "cm"^(-1)$; aromatic out-of-plane
  C-H bending near $900$-$690 "cm"^(-1)$;
- C-O stretch: $1300$-$1000 "cm"^(-1)$.

*Provisional hypothesis.* In real gas-phase spectra, (i) each functional group
will appear in its diagnostic window with a characteristic relative intensity;
(ii) the carbonyl stretch will follow the ordering
acetophenone (conjugated ketone) < acetone (ketone) < ethyl acetate (ester)
< gas-phase acetic acid monomer, with conjugation lowering $tilde(nu)$ and
resonance/inductive effects differentiating the carbonyl types; (iii) the free
O-H stretch will decrease from ethanol to phenol to acetic acid; and (iv)
effective harmonic force constants calculated from the observed bands will be
largest for C=O and C=C double-bond stretching and smaller for C-O and C-H
single bonds, while the high O-H frequency is explained largely by its small
reduced mass.

= Investigation and evidence

== Data provenance and spectral descriptors

The experimental dataset consists of eight real gas-phase infrared absorption
spectra from the NIST Chemistry WebBook (NIST Standard Reference Database 69,
DOI: #link("https://doi.org/10.18434/T4D303")[10.18434/T4D303]), originally
recorded by Sadtler Research Labs under a US-EPA contract. Each record covers
$450$-$3966 "cm"^(-1)$ on a $4 "cm"^(-1)$ grid with 880 absorbance points.
The raw JCAMP-DX records were retrieved directly from the NIST WebBook; the
plotting and analysis normalize each absorbance spectrum to 100 at its
strongest peak, pick local maxima with SciPy, and match the diagnostic windows
listed in the report tables. Because these are low-resolution gas-phase
records, band positions are read to the nearest grid point (roughly
$± 2 "cm"^(-1)$) and band shapes are treated qualitatively.

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, left, auto, center, center),
  inset: 4.5pt,
  [*Compound*], [*Formula*], [*CAS*], [*State*], [*Max absorbance*],
  [ethanol], [$"C"_2 "H"_6 "O"$], [64-17-5], [gas], [1.121],
  [cyclohexane], [$"C"_6 "H"_(12)$], [110-82-7], [gas], [0.494],
  [acetone], [$"C"_3 "H"_6 "O"$], [67-64-1], [gas], [0.787],
  [acetophenone], [$"C"_8 "H"_8 "O"$], [98-86-2], [gas], [0.638],
  [ethyl acetate], [$"C"_4 "H"_8 "O"_2$], [141-78-6], [gas], [1.799],
  [acetic acid], [$"C"_2 "H"_4 "O"_2$], [64-19-7], [gas], [1.397],
  [toluene], [$"C"_7 "H"_8$], [108-88-3], [gas], [0.867],
  [phenol], [$"C"_6 "H"_6 "O"$], [108-95-2], [gas], [0.938],
)

#figure(
  image("figures/real-ir-spectra.svg", width: 100%),
  caption: [Real NIST WebBook gas-phase infrared spectra of the eight organic
    compounds. Absorbance is normalized to 100 at the strongest band of each
    spectrum; red labels mark the diagnostic bands discussed in the text and
    tables. Source: NIST Chemistry WebBook, NIST Standard Reference Database
    Number 69, DOI: #link("https://doi.org/10.18434/T4D303")[10.18434/T4D303],
    Sadler Research Labs / US-EPA records, gas phase; locally plotted from the
    public records. NIST Standard Reference Data Program, all rights reserved;
    raw records are not redistributed.],
)

== Functional-group bands in the eight real spectra

The normalized spectra in Figure 1 show the expected separation between the
high-wavenumber functional-group region and the fingerprint region. Table 2
collects the diagnostic bands matched to each compound, with relative
intensity normalized to the strongest peak and the assignment used in the
analysis.

#table(
  columns: (auto, 1fr),
  align: (left, left),
  inset: 4pt,
  [*Compound*],
  [*Observed diagnostic bands: wavenumber ($"cm"^(-1)$) and relative intensity (%)*],

  [ethanol],
  [3674 (19%) free O-H stretch; 2978 (89%) sp3 C-H stretch; 1394 (40%)
    CH3/CH2 deformation; 1066 (100%) C-O stretch],

  [cyclohexane],
  [2934 (100%) sp3 C-H stretch; 2862 (32%) symmetric C-H stretch; 1458 (7%)
    CH2 scissoring],

  [acetone],
  [1738 (100%) C=O stretch of a ketone; 1366 (61%) CH3 symmetric bending;
    1218 (61%) C-C / CH3 rock region],

  [acetophenone],
  [1710 (92%) conjugated aryl ketone C=O stretch; 3074 (16%) aromatic C-H
    stretch; 1598 (9%) aromatic C=C stretch; 1262 (100%) aryl-C(=O) skeletal
    stretch; 690 (28%) aromatic out-of-plane C-H bending],

  [ethyl acetate],
  [1770 (67%) ester C=O stretch, observed as a 1758/1770 doublet; 1374 (22%)
    CH3 bending; 1238 (100%) ester C-O-C stretch; 1054 (31%) C-O stretch],

  [acetic acid],
  [1798 (100%) gas-phase monomer C=O stretch; 3582 (24%) free O-H stretch;
    1178 (56%) C-O stretch; 534 (30%) O=C-O bending region],

  [toluene],
  [3078/3042 (58%) aromatic C-H stretch; 2934 (32%) methyl C-H stretch; 1606
    (13%) aromatic C=C stretch; 726 (100%) and 694 (40%) aromatic
    out-of-plane bending],

  [phenol],
  [3650 (44%) free O-H stretch; 3058 (22%) aromatic C-H stretch; 1602 (70%)
    aromatic C=C stretch; 1258 (60%) C-O stretch; 750 (64%) aromatic
    out-of-plane C-H bending],
)

Several assignments are directly diagnostic. Ethanol and phenol both have a
sharp O-H stretch near $3650 "cm"^(-1)$, but their C-O stretches differ:
$1066 "cm"^(-1)$ in ethanol versus $1258 "cm"^(-1)$ in phenol, reflecting the
partial double-bond character of the phenolic C-O bond conjugated with the
benzene ring. Cyclohexane shows no bands above $3000 "cm"^(-1)$, confirming
that it contains only sp3 C-H bonds, whereas toluene has strong aromatic C-H
bands at $3078$ and $3042 "cm"^(-1)$ above $3000 "cm"^(-1)$ alongside the
methyl C-H band at $2934 "cm"^(-1)$. Toluene and phenol both show the
aromatic out-of-plane C-H bending pattern near $750$-$690 "cm"^(-1)$, a
fingerprint of mono- or substituted aromatic rings.

The intensity pattern also carries structural information. The carbonyl
stretch is the strongest band in acetone (100%) and acetic acid (100%) and is
strong in acetophenone (92%) and ethyl acetate (67%), because the C=O dipole
derivative is large. The O-H stretch is comparatively weak in ethanol (19%)
and acetic acid (24%) but stronger in phenol (44%) on this normalized scale;
the phenolic O-H dipole change is enhanced by the conjugated ring. The C-O
stretches in esters and ethers are also very strong: $1238 "cm"^(-1)$ is the
base peak of ethyl acetate and $1066 "cm"^(-1)$ is the base peak of ethanol.
Cyclohexane's symmetric C-H stretch at $2862 "cm"^(-1)$ is only 32% as intense
as the asymmetric stretch at $2934 "cm"^(-1)$, consistent with the smaller
dipole change of a more symmetric motion.

== Carbonyl frequency shifts: conjugation and functional group

The four carbonyl compounds in the dataset provide a clean test of electronic
and structural effects on the C=O stretch:

#figure(
  image("figures/diagnostic-frequency-shifts.svg", width: 100%),
  caption: [Left: C=O stretching wavenumbers for acetophenone, acetone, ethyl
    acetate, and gas-phase acetic acid; numbers in parentheses are shifts
    relative to acetone. Right: free O-H stretching wavenumbers for acetic
    acid, phenol, and ethanol. Source: NIST Chemistry WebBook SRD 69, DOI:
    #link("https://doi.org/10.18434/T4D303")[10.18434/T4D303]; records listed in
    `figures/source.yaml`; locally analyzed from the real gas-phase spectra.],
)

The observed carbonyl frequencies are:

- acetophenone: $1710 "cm"^(-1)$ (conjugated aryl ketone);
- acetone: $1738 "cm"^(-1)$ (ketone reference);
- ethyl acetate: $1770 "cm"^(-1)$ (ester, with a $1758 slash 1770$ doublet);
- acetic acid: $1798 "cm"^(-1)$ (gas-phase monomer).

The conjugated acetophenone absorbs $28 "cm"^(-1)$ below acetone. Delocalization
of the aryl $pi$ electrons into the carbonyl group increases the single-bond
character of C=O and reduces its force constant from $1221 "N m"^(-1)$ for
acetone to $1182 "N m"^(-1)$ for acetophenone. The ester and acid carbonyls
appear above acetone because the electronegative oxygen substituent exerts an
inductive electron-withdrawing effect, while the ester C=O also mixes with the
adjacent C-O stretching coordinate and appears as a $1758 slash 1770$
doublet (Fermi/rotational-vibrational structure in the gas-phase record). The
$1798 "cm"^(-1)$ band of acetic acid is the gas-phase monomer; hydrogen-bonded
carboxylic acid dimers in condensed phases shift this band down toward
$1710$-$1730 "cm"^(-1)$ and broaden it, a reminder that phase and intermolecular
association are part of the interpretive context.

The free O-H stretches follow a different ordering: ethanol $3674 "cm"^(-1)$,
phenol $3650 "cm"^(-1)$, acetic acid $3582 "cm"^(-1)$. The small decrease from
ethanol to phenol reflects the sp2 carbon-oxygen bond and the electron-withdrawing
phenyl ring; the larger decrease in acetic acid reflects the weaker, more
delocalized O-H bond of the carboxylic acid and possibly a contribution from
gas-phase dimer formation at the experimental pressure. Because these spectra
are gas phase, the broad $3300 "cm"^(-1)$ hydrogen-bonded O-H band familiar
from liquid films and KBr pellets is largely absent; the sharp bands here are
the free O-H stretches.

== Effective harmonic force constants

Converting each diagnostic stretching frequency through
$k = mu (2 pi c tilde(nu))^2$ gives an effective bond force constant. These are
not bond dissociation energies, and they include mode coupling and
anharmonicity, but they quantify the mechanical stiffness encoded in the band
position:

#figure(
  image("figures/effective-force-constants.svg", width: 86%),
  caption: [Effective harmonic force constants calculated from observed
    gas-phase IR stretching bands using the reduced mass of the specified atom
    pair. C=O and C=C double-bond stretches are stiffer than C-O and C-H single
    bonds; the high O-H frequency is driven by its very small reduced mass.
    Source: NIST WebBook SRD 69 records, DOI:
    #link("https://doi.org/10.18434/T4D303")[10.18434/T4D303]; calculation
    described in the text.],
)

The representative values are:

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, center, center),
  inset: 4.5pt,
  [*Vibration*],
  [*Observed band ($"cm"^(-1)$)*],
  [*Reduced mass ($u$)*],
  [*$k$ ($"N m"^(-1)$)*],

  [C=O, ethyl acetate], [1770], [6.857], [1266],
  [C=O, acetone], [1738], [6.857], [1221],
  [C=C, toluene], [1606], [6.000], [913],
  [O-H, ethanol], [3674], [0.941], [754],
  [C-O, ethyl acetate], [1238], [6.857], [620],
  [C-H, cyclohexane], [2934], [0.923], [472],
)

The table separates two physical effects that a beginner often conflates.
Force constant and frequency are not in one-to-one order: the O-H stretch at
$3674 "cm"^(-1)$ is higher than the ester C=O stretch at $1770 "cm"^(-1)$ even
though its force constant is only $754 "N m"^(-1)$ versus $1266 "N m"^(-1)$,
because the reduced mass of O-H ($0.941 u$) is about seven times smaller than
that of C=O ($6.857 u$). Similarly, the C-H stretch lies near
$2934 "cm"^(-1)$ despite a modest force constant because the reduced mass is
$0.923 u$. Within bonds of similar reduced mass, force constant controls the
ordering: ester C=O $>$ acetone C=O $>$ aromatic C=C $>$ ester C-O. The
C-O frequencies in ethanol ($1066 "cm"^(-1)$, $k = 459 "N m"^(-1)$), phenol
($1258 "cm"^(-1)$, $k = 640 "N m"^(-1)$), and acetic acid ($1178 "cm"^(-1)$,
$k = 561 "N m"^(-1)$) show that an effective C-O force constant also depends on
the hybridization and conjugation of the carbon atom, not on a universal
single-bond value.

== The fingerprint region and molecular symmetry

Below $1500 "cm"^(-1)$ the spectrum is dominated by coupled skeletal
stretches and bends rather than isolated bond stretches. Toluene's strong
$726$ and $694 "cm"^(-1)$ bands are aromatic out-of-plane C-H bending modes;
phenol shifts this pattern to $750 "cm"^(-1)$ because the oxygen substituent
changes the aromatic substitution pattern. Cyclohexane shows only weak
CH2 scissoring at $1458 "cm"^(-1)$ in this gas-phase record, whereas ethanol
and acetone show strong C-C/C-O skeletal features near $1066$ and
$1218 "cm"^(-1)$. The presence or absence of these fingerprint bands, rather
than a single peak, identifies a compound; the group-frequency region narrows
the functional-group hypothesis, and the fingerprint completes the structural
assignment.

= Discussion

The experimental spectra support the main hypotheses. The diagnostic windows
are respected: O-H appears near $3650$-$3674 "cm"^(-1)$ when free, sp3 C-H
near $2930$-$3000 "cm"^(-1)$, aromatic C-H above $3000 "cm"^(-1)$, C=O in the
$1710$-$1798 "cm"^(-1)$ range, C-O near $1000$-$1300 "cm"^(-1)$, and aromatic
out-of-plane bending near $690$-$750 "cm"^(-1)$. The carbonyl ordering is
exactly the observed acetophenone $1710$ < acetone $1738$ < ethyl acetate
$1770$ < acetic acid $1798 "cm"^(-1)$, with conjugation lowering the ketone
stretch and the ester/acid oxygen substituents shifting it upward. The free
O-H order ethanol $3674$ > phenol $3650$ > acetic acid $3582 "cm"^(-1)$ is
consistent with the increasing acidity and weaker O-H bond along that series.

The force-constant analysis also passes its quantitative test. The effective
$k$ values reproduce the observed wavenumbers through the harmonic relation,
and they show the expected double-bond versus single-bond stiffness
$k("C=O") > k("C=C") > k("C-O")$ and $k("C=O") > k("C-H")$, while the
anomalously high O-H and C-H frequencies are explained by their small reduced
masses. Equally important, the C-O force constants vary from $459$ to
$640 "N m"^(-1)$ among ethanol, phenol, and acetic acid, showing the limits of
the diatomic harmonic model: real normal modes mix C-O stretch with O-H bend,
C-C stretch, and ring motions, and the effective $k$ is a normal-mode
projection rather than an isolated bond property.

The study has clear limitations. The records are gas phase, so hydrogen-bonded
condensed-phase O-H bands are missing; the $4 "cm"^(-1)$ grid is coarse and
band centers are uncertain by a few wavenumbers; the spectra are absorbance
curves normalized to their own maxima, so relative intensities between
different compounds are not comparable; and no quantitative concentration or
path-length calibration is available. The acetic acid monomer band at
$1798 "cm"^(-1)$ would shift substantially in a hydrogen-bonded dimer or
solid, and Fermi resonance or rotational structure can split gas-phase bands
such as the $1758 slash 1770 "cm"^(-1)$ ester carbonyl. These limitations do
not invalidate the functional-group assignments; they define the conditions
under which gas-phase reference spectra can be compared with condensed-phase
laboratory spectra.

= Conclusion

The eight real gas-phase infrared spectra provide a coherent picture of organic
infrared spectroscopy. Functional groups absorb at characteristic wavenumbers
determined by bond force constant and reduced mass, with O-H near
$3650$-$3674 "cm"^(-1)$, sp3 C-H near $2930$-$3000 "cm"^(-1)$, aromatic C-H
above $3000 "cm"^(-1)$, C=O from $1710$ to $1798 "cm"^(-1)$, C-O from $1066$
to $1258 "cm"^(-1)$, and aromatic out-of-plane bending near $690$-$750
"cm"^(-1)$. Conjugation lowers the carbonyl frequency (acetophenone versus
acetone), ester and acid substituents raise it in the gas-phase monomer
(ethyl acetate and acetic acid versus acetone), and the free O-H stretch
decreases from ethanol to phenol to acetic acid. Effective harmonic force
constants derived from the observed bands are largest for C=O and C=C and
smaller for C-O and C-H, while the very light O-H oscillator produces the
highest frequency despite a modest force constant. The spectra thus illustrate
the central analytic meaning of infrared spectroscopy: frequency reports bond
stiffness weighted by reduced mass, intensity reports dipole change, and the
fingerprint region reports the coupled molecular framework that distinguishes
individual organic compounds.

= References

- NIST Chemistry WebBook, NIST Standard Reference Database Number 69;
  National Institute of Standards and Technology: Gaithersburg, MD, 1997.
  DOI: #link("https://doi.org/10.18434/T4D303")[10.18434/T4D303]
- Silverstein, R. M.; Webster, F. X.; Kiemle, D. J.; Bryce, D. L.
  _Spectrometric Identification of Organic Compounds_, 8th ed.; John Wiley &
  Sons: Hoboken, 2014.
- Pavia, D. L.; Lampman, G. M.; Kriz, G. S.; Vyvyan, J. R. _Introduction to
  Spectroscopy_, 5th ed.; Cengage Learning: Stamford, 2015.
- Stuart, B. H. _Infrared Spectroscopy: Fundamentals and Applications_; John
  Wiley & Sons: Chichester, 2004.
- Herzberg, G. _Molecular Spectra and Molecular Structure II. Infrared and
  Raman Spectra of Polyatomic Molecules_; Van Nostrand Reinhold: New York,
  1945 (Dover reprint, 1991).
- Wilson, E. B.; Decius, J. C.; Cross, P. C. _Molecular Vibrations: The Theory
  of Infrared and Raman Vibrational Spectra_; McGraw-Hill: New York, 1955
  (Dover reprint, 1980).
- Atkins, P.; de Paula, J.; Keeler, J. _Atkins' Physical Chemistry_, 11th ed.;
  Oxford University Press: Oxford, 2018.
