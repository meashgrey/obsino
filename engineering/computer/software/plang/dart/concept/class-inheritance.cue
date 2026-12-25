package concept

class_inheritance: {
  content: """
    === Single Inheritance

    Dart has *single inheritance*: a class declares at most one superclass with
    `extends`, and that class may in turn extend another. There is no multiple
    inheritance; the construct that shares implementation across several
    unrelated types is the mixin, described separately.

    A subclass inherits the members of its superclass and may add new members.
    The `super` keyword names the superclass implementation, both in the
    constructor (`super.name` forwards an argument to the corresponding
    superclass parameter) and in method bodies (`super.sound()`).

    Inheritance models an *is-a* relation. `Dog extends Animal` states that
    every `Dog` is an `Animal`, which is why a `Dog` is assignable to a variable
    of type `Animal` and why inherited invariants constrain the subclass.

    \(code_part_class_inheritance)

    The initializer list runs before the superclass constructor body, so a
    subclass cannot read a superclass field while computing an argument for the
    superclass constructor. A generative constructor with no explicit super call
    implicitly invokes the unnamed, no-argument superclass constructor, which
    fails to compile when the superclass has none.

    === The Implicit Interface of Every Class

    Dart has no separate `interface` declaration keyword. Each class implicitly
    defines an interface consisting of its instance members, so another class
    can `implements` it. The consequence is important: adding a public member to
    a class is a breaking change for every class that implements it, because
    those classes must now provide that member.
    """
  code_part_class_inheritance: #"""
      #raw-block-file(
        "src/basic/class-inheritance.dart",
        "dart"
      )
    """#
  related: [
    "concept/method-override",
    "concept/abstract-class",
    "concept/implicit-interface",
    "concept/mixin",
  ]
}
