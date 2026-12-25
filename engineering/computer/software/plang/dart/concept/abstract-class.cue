package concept

abstract_class: {
  content: """
    === Abstract Classes

    A class declared `abstract` cannot be instantiated. It exists to carry a
    partial specification: some members have no body and force every concrete
    subclass to supply them, while other members are concrete and reused.

    \(code_part_abstract_class)

    An abstract class is not a special kind of type at runtime; it is a class
    that the compiler refuses to construct. Three consequences follow.

    + A class with at least one member that has no body must itself be abstract.
    + An abstract class may have generative constructors, which subclasses call
      through `super`; it may also have factory constructors that return a
      concrete subtype.
    + `implements` on an abstract class reimplements its whole interface,
      including the members it already had bodies for, because an interface
      carries signatures only.

    The distinction that matters in design is where the shared behaviour lives:
    `extends` reuses the superclass implementation, `implements` discards it and
    keeps only the obligation.
    """
  code_part_abstract_class: #"""
      #raw-block-file(
        "src/basic/abstract-class.dart",
        "dart"
      )
    """#
  related: [
    "concept/class-inheritance",
    "concept/implicit-interface",
    "concept/method-override",
  ]
}
