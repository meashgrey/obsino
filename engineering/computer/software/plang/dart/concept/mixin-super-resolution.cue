package concept

mixin_super_resolution: {
  content: """
    === `super` Inside a Mixin

    `super` is resolved against the linearized chain, not against the class
    written in the `extends` clause. Inside a mixin, `super` means "the next
    entry below me in the application order", which may be another mixin, the
    superclass, or `Object`.

    \(code_part_mixin_super_resolution)

    With `class C extends Base with M1, M2`, the chain is

    \("\n  Base -> M1 -> M2 -> C\n")

    so in `M2`, `super.chain()` calls `M1.chain()`, and in `M1`, `super` reaches
    `Base`. The `on M1` clause is what makes that call legal: it guarantees that
    whatever class applies `M2` already has `M1` beneath it. Without `on`, a
    `super` call still compiles when it targets a member of `Object`, such as
    `super.toString()`, because every class has that member; a call to a member
    the chain may not have is rejected instead.

    This gives cooperative multiple inheritance with an explicit, deterministic
    chain order. It also sets the rule for correctness: every override in a
    mixin that calls `super` must document what it expects the next link to do.
    A mixin that calls `super.chain()` and expects a string fails the moment a
    class applies it above a chain whose `chain` returns something else.
    """
  code_part_mixin_super_resolution: #"""
      #raw-block-file(
        "src/basic/mixin-super-resolution.dart",
        "dart"
      )
    """#
  related: [
    "concept/mixin",
    "concept/mixin-linearization",
    "concept/method-override",
  ]
}
