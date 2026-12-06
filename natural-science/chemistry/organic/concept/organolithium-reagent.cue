package concept

organolithium_reagent: {
  content: """
    An *organolithium reagent* (有机锂试剂) has the form $"R–Li"$. The
    carbon–lithium bond is even more polarized than a Grignard bond, so the
    carbon is a stronger carbanion and a stronger base.

    === Preparation

    Organic halides react with lithium metal in an inert solvent:

    $"RX" + 2"Li" -> "RLi" + "LiX"$

    The reaction is usually run in dry diethyl ether or, for less reactive
    substrates, in a hydrocarbon such as hexane. It works well with alkyl
    iodides and bromides, and with aryl or vinyl bromides. *tert*-Butyllithium
    can also be made by halogen–metal exchange or by deprotonation of a suitably
    acidic C–H bond, which avoids handling the very reactive iodides directly.

    === Reactivity

    Organolithium reagents behave much like carbanions. They react with water,
    alcohols, amines, carboxylic acids and terminal alkynes even more vigorously
    than Grignard reagents, and they add to carbonyl groups, $"CO"_2$ and
    epoxides. Because the C–Li bond is more ionic, the carbon is more
    nucleophilic and more basic. In synthesis they are the reagent of choice
    when a Grignard reagent is not reactive enough, for example with hindered
    ketones or when a very strong base is needed.

    === Grignard versus organolithium

    #table(
      columns: 3,
      align: (left, left, left),
      [Property], [Grignard, R–MgX], [Organolithium, R–Li],
      [Polarity of C–M], [strongly polarized], [more strongly polarized],
      [Basicity], [strong base], [stronger base],
      [Typical solvent], [ether or THF], [ether, THF or hexane],
      [Sensitivity to air and water], [high], [very high],
      [Typical use],
      [general C–C bond formation],
      [stronger nucleophile or base],
    )

    Both reagents must be prepared and used under anhydrous, air-free
    conditions, and neither tolerates an unprotected acidic hydrogen on the
    substrate.
    """
  related: [
    "concept/grignard-reagent",
    "concept/carbanion",
    "concept/alkyl-halide",
  ]
}
