package concept

grignard_reagent: {
  content: """
    A *Grignard reagent* (格氏试剂) has the form $"R–MgX"$, where R is an alkyl,
    allyl, benzyl, vinyl or aryl group and X is a halogen, usually Br or Cl.
    Magnesium and carbon share the bond unequally: the carbon is
    carbanion-like ($"C"^(delta-)$) and the magnesium is Lewis acidic. In
    practice the reagent exists in ether solution as a Schlenk equilibrium
    between $"RMgX"$, $"R"_2"Mg"$ and $"MgX"_2$, often stabilized by
    solvation.

    === Preparation

    Organic halides insert magnesium in anhydrous ether, usually diethyl
    ether or THF:

    $"RX" + "Mg" -> "RMgX"$

    The ether is not a spectator: it coordinates magnesium and keeps the
    reagent in solution. The main practical conditions are:

    - strictly dry glassware and solvent, because water destroys the reagent;
    - an inert atmosphere, because $"O"_2$ and $"CO"_2$ also react with it;
    - a reactive halide (iodide or bromide better than chloride) and a
      clean, activated magnesium surface;
    - no acidic or protic functional groups on the halide, since they would
      quench the reagent as it forms.

    === Structure and reactivity

    The carbanion-like carbon attacks electrophilic carbon. With a carbonyl
    compound it forms a new C–C bond and an alkoxide, which is protonated on
    work-up:

    - formaldehyde gives a primary alcohol;
    - an aldehyde gives a secondary alcohol;
    - a ketone gives a tertiary alcohol;
    - an ester or acid chloride can react twice, giving a tertiary alcohol
      after the second addition;
    - $"CO"_2$ gives a carboxylic acid;
    - an epoxide gives an alcohol with the chain extended by two carbons.

    This is one of the most important C–C bond-forming reactions in organic
    synthesis, and it is why the organometallic chapter precedes the study of
    alcohols and carbonyl addition.

    === Side reactions to avoid

    Grignard reagents are strong bases. They deprotonate water, alcohols,
    amines, terminal alkynes and carboxylic acids, and they add to
    $"CO"_2$, esters and nitriles. A substrate for Grignard formation therefore
    must not carry an unprotected acidic hydrogen. If a functional group is
    incompatible, protect it first.
  """
  related: [
    "concept/alkyl-halide",
    "concept/carbanion",
    "concept/electrophile",
  ]
}
