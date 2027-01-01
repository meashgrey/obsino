// Inquiry report: proton nuclear magnetic resonance spectroscopy.
// Leaf node: natural-science/chemistry/organic/proton-nmr-spectroscopy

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
#show table: set text(size: 8.8pt)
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
  *How do chemical shift, signal integration, multiplicity, and spin-spin
  coupling encode the structure of an organic molecule, and when does the
  first-order $n + 1$ multiplet rule break down because of strong coupling?*
]

Proton nuclear magnetic resonance (¹H NMR) is the most structurally
informative routine method in organic chemistry because every hydrogen nucleus
reports three independent pieces of information: its resonance frequency
(chemical shift), the area of its signal (number of equivalent protons), and
the fine splitting of the signal (through-bond coupling to neighbouring
spins). This report organizes the physical model, the standard empirical
rules, and a numerical experiment that compares first-order multiplet
simulation with the exact two-spin quantum Hamiltonian.

= Background and hypothesis

== Spin in a magnetic field and the chemical-shift scale

A proton has spin quantum number $I = 1 \/ 2$. In a magnetic field $B_0$
its two spin states $m_I = plus.minus 1 \/ 2$ have Zeeman energies

$
  E_(m_I) = -gamma h \/ (2 pi) B_0 m_I , quad Delta E = gamma h \/ (2 pi) B_0 ,
$

so the Larmor frequency is $nu_L = gamma B_0 \/ (2 pi)$. In a real
molecule the electrons surrounding each proton circulate in $B_0$ and produce
an induced local field that shields the nucleus:

$ nu_"eff" = nu_L (1 - sigma), $

where $sigma$ is the magnetic shielding constant. Because the absolute
frequency depends on $B_0$, NMR uses the field-independent dimensionless
#concept[chemical shift]

$ delta = (nu_"sample" - nu_"TMS") / nu_"spectrometer" times 10^6 quad "ppm" . $

Tetramethylsilane (TMS) is defined as $delta = 0$. A shift of 1 ppm means a
frequency difference of 1 Hz per MHz of spectrometer frequency: at 400 MHz,
1 ppm = 400 Hz, while at 100 MHz, 1 ppm = 100 Hz. The chemical shift is thus
a property of electronic structure rather than magnet strength.

Shielding changes systematically with chemical environment. Inductive electron
withdrawal by electronegative atoms shifts protons downfield (higher $delta$);
$pi$-electron circulation in aromatic rings produces a ring-current anisotropy
that deshields aromatic protons; carbonyl anisotropy deshields aldehydes near
$9$-$10$ ppm; hydrogen bonding and exchange deshield O-H and N-H protons and
broaden their signals. The typical ranges are summarized in Figure 1.

#figure(
  image("figures/chemical-shift-map.svg", width: 96%),
  caption: [Typical ¹H chemical-shift ranges in organic compounds compiled from
    standard reference tables. Alcohol and amine protons are variable because
    hydrogen bonding, concentration, solvent, and exchange dominate their
    shifts. Source: locally generated compilation from Silverstein, Pavia, and
    Claridge reference tables (`../src/make_figures.py`); project-local
    license.],
)

== Integration and spin-spin coupling

The area of an NMR signal is proportional to the number of nuclei giving that
resonance, provided the experimental repetition delay is long enough for
longitudinal relaxation ($T_1$). Integration therefore gives a proton count
ratio, not an absolute concentration, unless an internal standard is used for
quantitative NMR (qNMR).

#concept[Spin-spin coupling] arises because the spin of one nucleus
polarizes the bonding electrons between it and a neighbour; the neighbour then
feels a small local field $plus.minus J \/ 2$ depending on spin
orientation. The coupling constant $J$ is measured in Hz and, for an isolated
pair of spin-1/2 nuclei, is independent of $B_0$; in ppm it decreases with
higher field because $J \/ "ppm" = J \/ nu_"spectrometer"$. For a
first-order system, coupling to $n$ equivalent spin-1/2 neighbours splits a
signal into $n + 1$ lines whose intensities follow the binomial row of Pascal's
triangle:

#table(
  columns: (auto, auto, auto, auto),
  align: (left, center, center, left),
  inset: 4.5pt,
  [*n*], [*Multiplicity*], [*Relative intensities*], [*Offsets from center*],
  [0], [singlet], [1], [$0$],
  [1], [doublet], [1 : 1], [$plus.minus J \/ 2$],
  [2], [triplet], [1 : 2 : 1], [$-J, 0, +J$],
  [3], [quartet], [1 : 3 : 3 : 1], [$-3J \/ 2, -J \/ 2, +J \/ 2, +3J \/ 2$],

  [6], [septet], [1 : 6 : 15 : 20 : 15 : 6 : 1], [$-3J, dots, +3J$],
)

The spacing between adjacent lines in a first-order multiplet is $J$. Typical
coupling constants are: geminal $""^2 J_("H-H") approx 12$-$15$ Hz, vicinal
$""^3 J_("H-H") approx 6$-$8$ Hz in free rotation and up to $12$-$18$ Hz for
trans alkene protons, aromatic ortho $7$-$9$ Hz, meta $1$-$3$ Hz, and
long-range allylic or benzylic $0$-$3$ Hz. The $n + 1$ rule applies only when
the chemical-shift separation between coupled groups is much larger than $J$
and when all coupled neighbors are magnetically equivalent.

== Equivalence, exchange, and the limits of first-order analysis

Two protons are chemically equivalent when a symmetry operation or rapid
conformational/exchange process interchanges them. Chemical equivalence does
not imply magnetic equivalence: two spins with the same shift can still be
magnetically non-equivalent if they couple differently to a third spin. In
rigid chiral molecules the two hydrogens of a CH₂ group are diastereotopic and
have different shifts; in achiral media enantiotopic hydrogens are usually
equivalent. Rapid rotation averages the three methyl protons to one signal,
and rapid proton exchange (OH, NH) decouples them from neighbouring protons
and often broadens their signals; shaking with D₂O replaces exchangeable OH/NH
protons by deuterium and removes their peaks.

The first-order approximation fails when the chemical-shift difference
$Delta nu$ is comparable to $J$ (in Hz). Then the Zeeman and coupling terms in
the spin Hamiltonian do not commute effectively, eigenstates become mixtures
of product spin states, intensity leaks from outer lines to inner lines, and
the spectrum is a second-order multiplet whose apparent line positions and
intensities cannot be read by the $n + 1$ rule. The most familiar signature is
the #concept[roof effect] of an AB system: the two inner lines of the four-line
pattern become stronger than the outer lines. The ratio $Delta nu \/ J$
determines whether the spectrum is AX (first-order), AB (strongly coupled), or
an intermediate case; higher magnetic field increases $Delta nu$ in Hz for a
fixed ppm separation and therefore weakens strong coupling.

*Provisional hypothesis.* (i) Model ¹H spectra constructed from representative
shifts and coupling constants will reproduce quartets, triplets, septets, and
doublets with Pascal intensities and correct proton integrations. (ii) Exact
diagonalization of the two-spin Hamiltonian will converge to the first-order AX
pattern as $Delta nu \/ J$ becomes large, but will show a quantitative roof
effect below $Delta nu \/ J approx 20$. (iii) The failure of the $n + 1$
rule is therefore not an exception to quantum mechanics but the observable
consequence of the non-commuting Zeeman and $J$-coupling terms in the spin
Hamiltonian.

= Investigation and evidence

The investigation combines four real experimental ¹H NMR spectra from the
open cheminfo/nmrium repository with first-order model simulations and an exact
two-spin Hamiltonian calculation. The real records provide solvent, frequency,
line-width, exchange, and impurity effects that an idealized simulation omits;
the model spectra isolate the multiplicity and integration rules; the exact
Hamiltonian quantifies where the first-order approximation fails.

== Real ¹H NMR spectra

The four real spectra are processed records from open data:

- ethylbenzene in DMSO-d6 at 400.08 MHz;
- ethyl vinyl ether in DMSO-d6 at 400.11 MHz;
- aspirin (acetylsalicylic acid) in CDCl3 at 300.13 MHz;
- N-Boc-L-alanine in DMSO-d6 at 400.14 MHz.

The data are real Fourier-processed Bruker spectra from `cheminfo/nmrium`
(public/data JCAMP-DX records, MIT License). Their Bruker ppm axes were
reconstructed from the JCAMP-DX frequency grid and OFFSET/SW metadata, and the
spectra are plotted without artificial reshaping after normalization to the
strongest peak. Residual solvent and minor impurity peaks are retained rather
than deleted.

#figure(
  image("figures/real-h1-spectra.svg", width: 100%),
  caption: [Real experimental ¹H NMR spectra of ethylbenzene, ethyl vinyl
    ether, aspirin, and N-Boc-L-alanine from the cheminfo/nmrium open data
    repository. Peak labels give the observed chemical shifts and proton
    assignments; the recorded solvent and spectrometer frequency are shown in
    each panel. Source: cheminfo/nmrium public/data JCAMP-DX records (MIT
    License, Copyright (c) 2021 ChemInfo), listed in `figures/source.yaml`;
    locally parsed and plotted by `../src/parse_real_nmr.py` and
    `../src/make_figures.py`.],
)

The real spectra confirm the textbook chemical-shift regions directly:

- ethylbenzene shows the ethyl CH3 triplet at $delta = 1.19$ ppm, the CH2
  quartet at $2.60$ ppm, and the aromatic five-proton multiplet at
  $7.21$-$7.29$ ppm; the residual DMSO peak near $2.50$ ppm appears beside the
  analyte signals and the small water peak near $3.3$ ppm.
- ethyl vinyl ether shows the ethyl CH3 triplet at $1.31$ ppm and OCH2 quartet
  at $3.76$ ppm, the two diastereotopic terminal vinyl protons as
  doublet-of-doublets features at $4.01$-$4.21$ ppm, and the internal vinyl CH
  at $6.45$-$6.50$ ppm. The vinyl region is strongly deshielded relative to the
  ethyl group, as expected for sp2 C-H next to an oxygen substituent.
- aspirin shows the acetyl CH3 singlet at $2.29$ ppm and four aromatic protons
  spread between $7.08$ and $8.24$ ppm, the downfield ortho proton being
  deshielded by the ortho ester/carboxyl group. The observed acetyl shift is
  about $0.06$ ppm lower than the textbook CDCl3 value, illustrating normal
  referencing and sample-condition variation in real spectra.
- N-Boc-L-alanine shows the overlapping Boc tert-butyl (9H) and alanine CH3
  signals near $1.38$ ppm, the alanine CH at $3.79$ ppm, a broad carbamate NH
  near $6.85$ ppm, and a broad carboxylic acid COOH at $12.41$ ppm. The broad
  low-intensity NH/COOH signals and the exchange/residual solvent features
  illustrate why real ¹H NMR spectra need baseline and exchange awareness
  rather than peak-height reading alone.

These real spectra match the qualitative shift map in Figure 1 and provide
the experimental anchor for the idealized simulations that follow.

== Model compounds and first-order spectra

The quantitative simulations use model compounds with representative shifts
and $J$ values from standard organic NMR tabulations. First-order spectra are
simulated as Lorentzian sums over the binomial multiplet lines at 400 MHz;
independently, exact two-spin spectra are obtained by diagonalizing the
isotropic spin Hamiltonian. Both experiments are implemented in `../src/` with
NumPy and SciPy.

Four model systems were chosen to test different splitting patterns:
ethyl acetate (A₂X₃ ethyl group plus isolated acetyl singlet), isopropyl
acetate (A₆X septet/doublet from an isopropyl group), acetaldehyde (AX₃
doublet/quartet with a strongly deshielded aldehyde proton), and ethanol
(triplet/quartet plus an exchange-broadened OH singlet).

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, center, center, left, center),
  inset: 4.5pt,
  [*Group*], [*$delta$ (ppm)*], [*Multiplicity*], [*$J$ (Hz)*], [*Protons*],
  [ethyl acetate: acetyl CH3], [2.05], [s], [—], [3],
  [ethyl acetate: OCH2], [4.12], [q], [7.1], [2],
  [ethyl acetate: CH3], [1.26], [t], [7.1], [3],
  [isopropyl acetate: acetyl CH3], [2.04], [s], [—], [3],
  [isopropyl acetate: CH], [5.01], [septet], [6.3], [1],
  [isopropyl acetate: two CH3], [1.22], [d], [6.3], [6],
  [acetaldehyde: CH3], [2.20], [d], [2.8], [3],
  [acetaldehyde: CHO], [9.80], [q], [2.8], [1],
  [ethanol: CH3], [1.25], [t], [7.1], [3],
  [ethanol: CH2], [3.72], [q], [7.1], [2],
  [ethanol (CDCl3): OH], [2.60], [br s], [—], [1],
)

#figure(
  image("figures/simulated-h1-spectra.svg", width: 100%),
  caption: [First-order ¹H NMR model spectra simulated at 400 MHz with
    Lorentzian line shapes. Multiplets follow the $n + 1$ rule and Pascal
    intensities; the broad ethanol O-H singlet models exchange broadening.
    These are model spectra built from representative reference shifts and
    coupling constants, not raw spectrometer FIDs. Source: locally generated
    by `../src/make_figures.py` from `../src/nmr_analysis.json`; project-local
    license.],
)

The simulated spectra reproduce the expected integration ratios exactly:
ethyl acetate gives $3 : 2 : 3$ (acetyl CH3 : OCH2 : terminal CH3), isopropyl
acetate gives $3 : 1 : 6$ (acetyl CH3 : methine : two equivalent methyls),
acetaldehyde gives $3 : 1$ (CH3 : CHO), and ethanol gives $3 : 2 : 1$
(CH3 : CH2 : OH). Their multiplet structures follow the $n + 1$ rule:

- ethyl acetate: CH3 next to CH2 is a triplet ($n = 2$); CH2 next to CH3 is a
  quartet ($n = 3$); the acetyl CH3 has no vicinal H and is a singlet.
- isopropyl acetate: the methine CH sees six equivalent methyl protons, giving
  a septet with intensities $1 : 6 : 15 : 20 : 15 : 6 : 1$; each methyl sees the
  single methine proton, giving a doublet.
- acetaldehyde: the aldehyde CHO sees three methyl protons and is a quartet at
  $delta = 9.80$ ppm, while the CH3 sees one aldehyde proton and is a doublet.
- ethanol: the CH2–CH3 ethyl fragment gives the familiar quartet/triplet pair;
  the OH proton is exchange-broadened and modeled as a broad singlet.

The binomial intensity patterns used by all four simulations are shown
explicitly in Figure 4 for $n = 1$ through $6$. The intensities are the exact
quantum probabilities for coupling to $n$ equivalent spin-1/2 nuclei in the
weak-coupling limit; their normalization and symmetry explain why a quartet
looks like a pair of doublets of equal total area on each side of its center
and why a septet has its largest line at the center.

#figure(
  image("figures/pascal-multiplets.svg", width: 96%),
  caption: [Pascal-triangle intensity patterns for coupling to $n = 1$ to $6$
    equivalent spin-1/2 neighbours. These weights generate every first-order
    multiplet in Figure 3. Source: locally generated by
    `../src/make_figures.py` from binomial coefficients; project-local
    license.],
)

== Exact two-spin Hamiltonian and the roof effect

To test where the first-order picture fails, consider two coupled spin-1/2
nuclei with chemical-shift frequencies $nu_1$ and $nu_2$ and coupling $J$, all
in Hz. The spin Hamiltonian in the product basis
$|alpha alpha >, |alpha beta >, |beta alpha >, |beta beta >$
is

$
  H \/ h = nu_1 I_(z 1) + nu_2 I_(z 2) +
  J (I_(x 1) I_(x 2) + I_(y 1) I_(y 2) + I_(z 1) I_(z 2)) .
$

The Zeeman term $nu_1 I_(z 1) + nu_2 I_(z 2)$ is diagonal in the product basis
and would give two independent single lines at $nu_1$ and $nu_2$. The
isotropic coupling term contains $I_(x 1) I_(x 2) + I_(y 1) I_(y 2)$, which
flips one spin up and the other down and therefore mixes product states. In
the weak-coupling limit $|nu_1 - nu_2| >> J$ the mixing is negligible and
first-order perturbation theory gives two doublets at
$nu_1 plus.minus J \/ 2$ and $nu_2 plus.minus J \/ 2$, with equal
intensities. When $|nu_1 - nu_2| \/ J$ is small, the eigenstates are
substantially mixed; the four allowed transitions move and their intensities
become unequal.

The experiment diagonalizes $H \/ h$ numerically for
$J = 7$ Hz and varies the chemical-shift separation $Delta nu = |nu_1 - nu_2|$.
Intensities are the squared matrix elements
$|>.lr(i | I_(x, "total") | j >.r)|^2$ of the total $x$-spin operator,
which is the spectroscopic detection operator for a single-quantum
transition. The inner-to-outer line-intensity ratio is

#figure(
  table(
    columns: (auto, auto, auto),
    align: (center, center, center),
    inset: 4.5pt,
    [*$Delta nu \/ J$*],
    [*$Delta nu$ (Hz) at $J = 7$ Hz*],
    [*Inner / outer intensity*],

    [100], [700], [1.020],
    [50], [350], [1.041],
    [20], [140], [1.105],
    [10], [70], [1.221],
    [5], [35], [1.488],
    [3], [21], [1.925],
    [2], [14], [2.618],
    [1.5], [10.5], [3.491],
    [1], [7], [5.828],
    [0.5], [3.5], [17.944],
  ),
  caption: [Exact two-spin roof ratio from diagonalizing the spin Hamiltonian.
    The first-order limit requires both equal outer and inner intensities; a
    10% deviation occurs for $Delta nu \/ J < 20$ in this series.],
)

At $Delta nu \/ J = 100$ the inner/outer ratio is 1.020 (essentially
first-order), at 20 it is already 1.105, and at 5 it is 1.488: the inner lines
are nearly 50% stronger than the outer lines. At $Delta nu \/ J = 1$ the
ratio is 5.83 and at 0.5 it reaches 17.9, the extreme AB limit where the two
doublets collapse toward a single roofed pattern. Since $Delta nu$ in Hz is
$Delta delta times nu_"spectrometer"$, a 10 ppm separation at 400 MHz is
4000 Hz, so a 7 Hz coupling gives $Delta nu \/ J approx 570$ and is safely
first-order; two protons only 0.02 ppm apart at 400 MHz have $Delta nu = 8$ Hz,
$Delta nu \/ J approx 1.1$, and are strongly coupled even though their
chemical shifts are numerically different. At 100 MHz the same 0.02 ppm
separation is only 2 Hz and even more strongly coupled; raising the magnetic
field from 100 to 400 MHz is therefore a practical way to convert an AB
spectrum into an AX spectrum without changing the molecule.

#figure(
  image("figures/strong-coupling-roofing.svg", width: 100%),
  caption: [Left: exact two-spin spectra for $J = 7$ Hz at
    $Delta nu \/ J = 10$, $3$, and $1.5$, plotted in units of $J$; the
    inner lines grow at the expense of the outer lines and the two doublets
    lean toward each other. Right: inner/outer line-intensity ratio versus
    $Delta nu \/ J$ from exact diagonalization. Source: locally generated
    by `../src/make_figures.py` from the exact Hamiltonian in
    `../src/analyse_nmr.py`; project-local license.],
)

== What the model does and does not reproduce

The first-order simulations reproduce the qualitative multiplet shapes of the
four model compounds because their coupled groups are separated by much more
than $J$: the smallest $Delta nu \/ J$ among the coupled pairs is about
139 (ethanol CH3/CH2: $Delta delta = 2.47$ ppm at 400 MHz gives
$Delta nu = 988$ Hz, divided by $J = 7.1$ Hz). Ethyl acetate gives
$Delta nu \/ J approx 161$, isopropyl acetate about 241, and acetaldehyde
about 1086. All four model spectra are therefore strongly first-order by
construction. Real spectra contain additional effects that the ideal
Lorentzian model does not capture: finite $T_1$ and $T_2$ relaxation, exchange
broadening of OH/NH protons, solvent residual peaks, baseline and phase
errors, second-order ABX or ABC spin systems, accidental overlap of unrelated
multiplets, and conformational averaging. The clean quartet of an ethyl group
is a textbook first-order result, while the same ethyl group attached to a
chiral center or placed next to a nearly isochronous proton can become
diastereotopic or strongly coupled.

The exact Hamiltonian calculation also shows the analytical meaning of the
spectrum. The spin Hamiltonian is a finite-dimensional Hermitian operator; its
eigenvalues are the transition frequencies (the peak positions) and the
squared matrix elements of the detection operator are the peak intensities.
Chemical shift is the diagonal Zeeman part; $J$ coupling is the off-diagonal
spin-exchange part. The $n + 1$ rule and Pascal intensities are the
weak-coupling limit in which the off-diagonal mixing can be treated as a
small perturbation. The roof effect is the visible signature that perturbation
theory is failing. Going beyond two spins, the same logic yields ABX, ABC, and
AA'BB' spin systems, and two-dimensional experiments (COSY, HSQC, HMBC) spread
the overlapping one-dimensional information into a second frequency dimension
to resolve it.

= Discussion

The evidence supports all three parts of the hypothesis. First-order
simulation gives exact integration ratios ($3 : 2 : 3$, $3 : 1 : 6$, $3 : 1$,
$3 : 2 : 1$ for the four model compounds) and the expected multiplet
multiplicities from the $n + 1$ rule. Exact diagonalization agrees with the
first-order AX limit to within about 2% at $Delta nu \/ J = 100$ and shows a
smooth, monotonic roof effect as $Delta nu \/ J$ decreases: the inner/outer
intensity ratio crosses 1.1 near $Delta nu \/ J = 20$ and reaches 17.9 at
$Delta nu \/ J = 0.5$. Setting $J = 7$ Hz makes the distinction concrete:
at 400 MHz a 0.35 ppm separation gives $Delta nu \/ J = 20$, while a
0.02 ppm separation gives $Delta nu \/ J approx 1.1$. The strong-coupling
condition is therefore a statement about the dimensionless ratio of chemical
shift separation to coupling in Hz, not about the absolute ppm difference
alone.

The main limitation of the model is that the model compounds use
representative textbook shifts and couplings rather than a raw experimental
spectrum; the simulations are designed as controlled experiments that isolate
the quantum mechanics of multiplicity and strong coupling. Real spectra also
show relaxation line widths, exchange kinetics, temperature- and
solvent-dependent shifts, and second-order effects in larger spin systems. The
calculated roof series is exact for the two-spin Hamiltonian but treats $J$ as
an isotropic scalar coupling and ignores dipole-dipole relaxation and
chemical-shift anisotropy; it is the correct first model for high-resolution
solution NMR of rapidly tumbling small molecules, not for oriented solids.
Within those limits, the agreement between the simple $n + 1$ model and the
exact Hamiltonian is quantitatively clear.

= Conclusion

¹H NMR spectroscopy converts molecular structure into four measurable
observables. Chemical shift reports the electronic and magnetic environment
through the shielding constant $sigma$ and the field-independent ppm scale.
Integration gives the relative number of equivalent protons when relaxation
is complete. Multiplicity follows the $n + 1$ rule and Pascal intensities for
coupling to $n$ equivalent spin-1/2 neighbours in the first-order limit.
Coupling constants $J$ in Hz measure through-bond spin communication and are
independent of the applied field.

The quantitative model calculations show that first-order multiplets are the
weak-coupling limit of the exact spin Hamiltonian
$H \/ h = nu_1 I_(z 1) + nu_2 I_(z 2) + J bold(I)_1 dot.c bold(I)_2$. When
$Delta nu \/ J$ is large, the spectrum consists of symmetric doublets and
the $n + 1$ rule works; when $Delta nu \/ J$ becomes small (below roughly
20 for a 10% intensity distortion in the two-spin case), the off-diagonal
coupling mixes spin states, the inner lines gain intensity, the outer lines
lose intensity, and the spectrum becomes strongly coupled. Raising the
spectrometer frequency increases $Delta nu$ in Hz at fixed ppm separation and
suppresses this roofing. The first-order multiplet rules are therefore not
approximate guesses but a controlled perturbation limit of a finite-dimensional
quantum spin problem, whose breakdown is quantitatively predicted by the same
Hamiltonian.

= References

- Claridge, T. D. W. *High-Resolution NMR Techniques in Organic Chemistry*,
  3rd ed.; Elsevier: Amsterdam, 2016.
- Keeler, J. *Understanding NMR Spectroscopy*, 2nd ed.; John Wiley & Sons:
  Chichester, 2010.
- Pavia, D. L.; Lampman, G. M.; Kriz, G. S.; Vyvyan, J. R. *Introduction to
  Spectroscopy*, 5th ed.; Cengage Learning: Stamford, 2015.
- Silverstein, R. M.; Webster, F. X.; Kiemle, D. J.; Bryce, D. L.
  _Spectrometric Identification of Organic Compounds_, 8th ed.; John Wiley &
  Sons: Hoboken, 2014.
- Abraham, R. J.; Fisher, J.; Loftus, P. _Introduction to NMR Spectroscopy_;
  John Wiley & Sons: Chichester, 1988.
- Atkins, P.; de Paula, J.; Keeler, J. _Atkins' Physical Chemistry_, 11th ed.;
  Oxford University Press: Oxford, 2018.
