package concept

mixin: {
  content: """
    === Mixins

    A mixin is a declaration that contributes members to a class without
    establishing an inheritance relationship you wrote yourself. A class opts in
    with `with`, and may list several mixins; each contributes its members.

    \(code_part_mixin)

    Three properties distinguish a mixin from a superclass.

    + A mixin declares no constructor, so it cannot initialise state on its own;
      fields it declares must be initialised at the declaration site or be
      `late`.
    + `on` restricts where the mixin may be applied: `mixin M on Animal` may
      only be layered onto a class that already has `Animal` in its hierarchy.
      This is how a mixin calls members it does not declare.
    + Application is not free of types. The compiler rewrites
      `class Duck extends Animal with Swimmable` into a synthetic superclass
      that mixes `Swimmable` into `Animal`, and the result *is* a `Swimmable`.
      The common claim that "a mixin is not a type" describes the source model,
      not the runtime hierarchy, and the two disagree.

    The design question the construct answers is composition of *capabilities*:
    swim, fly, serialize, retry. Inheritance answers subtyping of *entities*.
    Using a mixin for an is-a relation produces the classic trap of a class that
    claims to be something it merely can do.
    """
  code_part_mixin: #"""
      #raw-block-file(
        "src/basic/mixin.dart",
        "dart"
      )
    """#
  related: [
    "concept/class-inheritance",
    "concept/mixin-linearization",
    "concept/interface-class-modifier",
  ]
}
