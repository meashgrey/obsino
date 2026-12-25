package concept

interface_class_modifier: {
  content: """
    === Dart 3 Class Modifiers

    Dart 3 added class modifiers that describe what other libraries may do with
    a type. They are applicable outside the declaring library only, and they
    compose into a small matrix.

    + `abstract` — no instances, and members may lack bodies.
    + `interface` — may be implemented but not extended outside the library.
    + `final` — may be neither extended nor implemented outside the library.
    + `sealed` — implicitly abstract, cannot be extended outside the library,
      and enables exhaustive `switch` over its known subclasses.
    + `base` — must be extended, not implemented, by subclasses.
    + `mixin` — a mixin, not a class.
    + `mixin class` — usable both as a class and as a mixin.

    `abstract interface class` is the idiomatic replacement for the older
    "declare a class and rely on its implicit interface" pattern: it states the
    contract, forbids extension, and still permits `implements`.

    \(code_part_interface_class_modifier)

    The modifiers are enforced by the analyzer across library boundaries; inside
    the declaring library they do not restrict anything. Two practical
    consequences: a `final` class cannot be broken by an outside subclass, and a
    `sealed` class gives the compiler enough information to prove a `switch`
    exhaustive, so the language distinguishes "no case matched" from "a case was
    forgotten".
    """
  code_part_interface_class_modifier: #"""
      #raw-block-file(
        "src/basic/interface-class-modifier.dart",
        "dart"
      )
    """#
  related: [
    "concept/implicit-interface",
    "concept/abstract-class",
    "concept/mixin",
  ]
}
