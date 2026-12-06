package principle

haloalkane_preparation: {
  content: """
    Alkyl halides are prepared by converting a C–H, C=C or C–OH position into
    C–X. The route depends on the substrate class and on whether the
    stereochemistry must be controlled.

    === From alcohols

    Alcohols react with hydrogen halides:

    $"ROH" + "HX" -> "RX" + "H"_2"O"$

    Tertiary alcohols react fastest by an SN1 pathway and can racemize. Primary
    alcohols usually need HBr or HI, or a reagent such as $"PBr"_3$, $"SOCl"_2$
    or a phosphine–halogen combination, because HCl is a poor nucleophile for an
    unactivated primary carbon. Adding $"ZnCl"_2$ to HCl (the Lucas test)
    activates the reagent for primary and secondary alcohols. Thionyl chloride
    gives gaseous $"SO"_2$ and HCl, which helps drive the reaction, and the
    substitution often proceeds with inversion at the carbinol carbon.

    === From alkanes

    Free-radical halogenation replaces C–H by C–X. Chlorination is difficult to
    stop at a single substitution and gives mixtures; bromination is much more
    selective for the most substituted carbon. The method is most useful when
    all C–H positions are equivalent, or when a statistical mixture is
    acceptable.

    === From alkenes

    Addition of HX gives the Markovnikov alkyl halide, while addition of $"X"_2$
    gives a vicinal dihalide with anti stereochemistry. Allylic and benzylic
    positions can also be halogenated by radical substitution.

    === Halide exchange

    The Finkelstein reaction converts a chloride or bromide into an iodide with
    NaI in acetone; precipitation of NaCl or NaBr drives the equilibrium. The
    reverse direction, or conversion to fluoride, needs a different reagent
    because fluoride is a poor leaving group.

    === Summary

    #table(
      columns: 3,
      align: (left, left, left),
      [Starting material], [Reagent], [Product],
      [Tertiary alcohol], [HX], [Tertiary halide, SN1],
      [Primary alcohol],
      [$"PBr"_3$, $"SOCl"_2$, HBr, HI],
      [Primary halide, often inversion],

      [Alkane], [$"X"_2$, light or heat], [Radical halogenation mixture],
      [Alkene], [HX], [Markovnikov addition],
      [Alkene], [$"X"_2$], [Vicinal dihalide, anti],
      [R–Cl or R–Br], [NaI / acetone], [R–I, Finkelstein],
    )
    """
  related: [
    "principle/finkelstein-reaction",
    "principle/alkene-halogenation",
    "principle/alkane-radical-halogenation",
    "concept/alkyl-halide",
  ]
}
