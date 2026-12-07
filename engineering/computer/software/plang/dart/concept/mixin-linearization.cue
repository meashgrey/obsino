package concept

mixin_linearization: {
  content: """
    === Application Order and Linearization

    Mixins are applied left to right, and each application wraps the previous
    one. The resulting *linearization* is the order in which member lookups are
    resolved: the last mixin in the list is inspected first.

    \(code_part_mixin_linearization)

    For `class X with Talk, Loud`, the synthetic hierarchy is equivalent to

    \("\n  Object -> Talk -> Loud -> X\n")

    so a call to `say()` finds `Loud.say` before `Talk.say`, and swapping the
    list swaps the winner. This is the same rule as in Scala's `with` and
    Python's MRO in spirit: the most recently applied trait has the highest
    priority.

    Two consequences worth stating precisely.

    + Order is part of the public behaviour of a class. Reordering a `with`
      clause is a semantic change, not a formatting change, and it can silently
      alter which override runs.
    + A mixin that declares a member with the same *signature* but a different
      return type creates an error rather than a silent choice; the two mixins
      must be compatible where they meet.

    Applying the same mixin twice, as in `class C with M, M`, is accepted by the
    compiler and simply applies `M` twice; it is redundant, not an error, and it
    does not duplicate fields at runtime because the second application layers
    the same members over the first.
    """
  code_part_mixin_linearization: #"""
      #raw-block-file(
        "src/basic/mixin-linearization.dart",
        "dart"
      )
    """#
  related: [
    "concept/mixin",
    "concept/mixin-super-resolution",
  ]
}
