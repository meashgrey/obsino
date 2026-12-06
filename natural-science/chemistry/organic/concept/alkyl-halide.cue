package concept

alkyl_halide: {
  content: """
    An *alkyl halide* (卤代烃), also called a *haloalkane*, has one or more
    halogen atoms (F, Cl, Br, I) bonded to an $"sp"^3$ carbon. The
    carbon–halogen bond is polarized toward the halogen, so the carbon is
    electrophilic and can be displaced by a nucleophile. Alkyl halides are
    therefore the central substrates for nucleophilic substitution and
    elimination.

    === Classification

    A halide is *primary* (第一), *secondary* (第二) or *tertiary* (第三)
    according to the number of carbon substituents on the halogen-bearing
    carbon. *Allylic* (烯丙位) and *benzylic* (苄位) halides have the halogen on
    a carbon next to a C=C bond or an arene. *Vinylic* (乙烯基) and *aryl*
    (芳基) halides have the halogen directly on an $"sp"^2$ carbon; their C–X
    bond is stronger and they are much less reactive toward SN1 and SN2.

    === Nomenclature

    In IUPAC names the halogen is a prefix: fluoro-, chloro-, bromo-, iodo-.
    Number the longest chain to give the substituents the lowest locants. Thus
    $"CH"_3"CH"_2"Cl"$ is chloroethane (氯乙烷), $"CH"_3"CHBrCH"_3$ is
    2-bromopropane (2-溴丙烷), and $"CCl"_4$ is tetrachloromethane (四氯化碳).
    Common names such as ethyl chloride are still used for simple halides.

    === Bond polarity and leaving-group ability

    The C–X bond is polarized as $"C"^(delta+)–"X"^(delta-)$. Down the group the
    bond becomes longer and weaker, while the halide anion becomes more stable,
    so the halide becomes a better leaving group:

    #table(
      columns: 4,
      align: (center, center, center, center),
      [Halide],
      [Bond],
      [Bond enthalpy / $upright("kJ mol")^(-1)$],
      [Leaving-group ability],

      [F], [C–F], [485], [very poor],
      [Cl], [C–Cl], [339], [poor],
      [Br], [C–Br], [288], [good],
      [I], [C–I], [213], [excellent],
    )

    The usual reactivity order is $"R–I" > "R–Br" > "R–Cl" > "R–F"$. Iodide is
    also a good nucleophile, so an iodo product can be displaced again unless
    the reaction is chosen to avoid it.

    === Physical properties

    Alkyl halides are polar but cannot donate hydrogen bonds. Their boiling
    points rise with molecular size and with the polarizability of the halogen:
    for the methyl halides, $"CH"_3"F"$ boils near $-78 degree$C, $"CH"_3"Cl"$
    near $-24 degree$C, $"CH"_3"Br"$ near $4 degree$C, and $"CH"_3"I"$ near
    $42 degree$C. They are only sparingly soluble in water and dissolve readily
    in organic solvents.
    """
  related: [
    "concept/leaving-group",
    "concept/sn2",
    "concept/sn1",
    "concept/e2",
    "concept/e1",
  ]
}
