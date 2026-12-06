package specific

cyclohexane_e2_stereochemistry: {
  content: """
    E2 of a cyclohexyl halide requires an axial leaving group and an anti axial
    beta hydrogen in the usual chair pathway. For
    trans-1-bromo-2-methylcyclohexane, the diaxial conformer has axial methyl at
    C2, so elimination uses the axial hydrogen at C6 and gives
    3-methylcyclohexene.

    #figure(
      image("figures://cyclohexane-trans-diaxial-elimination", width: 90%),
      caption: [Cyclohexane elimination depends on the availability of
        trans-diaxial bonds. Cleanthis. Public domain. #link(
          "https://commons.wikimedia.org/wiki/File:E2_14tBuchexCl.png",
        )[Source]. Unmodified.],
    )
    """
  related: ["concept/e2", "concept/axial-equatorial-bonds"]
}
