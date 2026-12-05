package principle

alkane_radical_halogenation: {
  content: """
    Halogenation of an alkane is a radical chain reaction. Initiation
    generates halogen atoms from $"X"_2$ by light or heat. In propagation, a
    halogen atom abstracts a hydrogen atom to give HX and an alkyl radical;
    the alkyl radical then reacts with $"X"_2$ to give RX and regenerate the
    halogen atom. Termination combines two radicals.

    === Selectivity

    Hydrogen abstraction follows radical stability:
    tertiary > secondary > primary > methyl. Chlorination is poorly selective
    because its hydrogen-abstraction step is exothermic and early, so the
    transition state has little radical character. At room temperature the
    relative rates per hydrogen are roughly $5 : 4 : 1$ for
    $3 degree : 2 degree : 1 degree$. Bromination is much more selective
    (roughly $1600 : 80 : 1$) because hydrogen abstraction by Br· is
    endothermic and late, so the transition state resembles the alkyl
    radical and stability differences matter more.

    === Practical limits

    Fluorination is too violent to control selectively. Iodination is
    reversible and usually lies toward the starting materials; an oxidizing
    agent or a different iodine source is needed to drive it. Chlorination
    and bromination are therefore the useful laboratory reactions, and even
    bromination is normally used only when the substrate has one distinctly
    preferred C–H position.
  """
  related: [
    "concept/radical-chain-reaction",
    "concept/homolysis",
    "concept/alkyl-halide",
  ]
}
