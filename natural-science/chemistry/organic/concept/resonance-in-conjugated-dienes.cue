package concept

resonance_in_conjugated_dienes: {
  content: """
    In buta-1,3-diene (1,3-丁二烯), four adjacent carbon $p$ orbitals overlap to
    form a conjugated system containing four $π$ electrons. The electrons occupy
    the two lowest-energy pi molecular orbitals.

    The principal Lewis contributor has double bonds between C1 and C2 and
    between C3 and C4. Charge-separated contributors have a double bond between
    C2 and C3, with opposite formal charges on the terminal carbons. The neutral
    contributor has greater weight because it avoids charge separation.

    Resonance contributors (共振式) describe the same electronic state. The
    central bond has partial double-bond character, and twisting around it
    reduces the overlap of adjacent $p$ orbitals.

    The four pi molecular orbitals have zero, one, two and three nodes between
    adjacent carbon atoms, respectively, in the simple four-orbital model. The
    second orbital is the HOMO and the third is the LUMO in the ground state.
    Orbital phases determine whether overlap between neighboring orbitals is
    constructive or destructive.
    #figure(
      image("figures://butadiene-pi-orbitals", width: 65%),
      caption: [Planar cis butadiene orbital model. Ben Mills, public domain.
        #link(
          "https://commons.wikimedia.org/wiki/File:Butadiene-pi-MOs-Spartan-3D-balls.png",
        )[Source].],
    )
    """
  related: ["concept/dienes-and-polyenes", "concept/sigma-and-pi-bonds"]
}
