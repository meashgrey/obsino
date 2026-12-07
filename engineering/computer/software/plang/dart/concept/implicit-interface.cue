package concept

implicit_interface: {
  content: """
    === Implicit Interfaces

    Dart has no `interface` declaration. Every class defines an *implicit
    interface* containing its accessible instance members: methods, getters,
    setters and fields. A class that says `implements Logger` promises to
    provide every member in that interface and inherits none of the
    implementations.

    \(code_part_implicit_interface)

    Two rules follow from this design.

    + Redeclaring a member that already has an implementation in the
      implemented class is an error unless the implementing class supplies it
      again; there is no automatic adoption of code.
    + Adding a public member to a widely implemented class breaks every
      implementer. The recommended remedy is to declare the intended contract
      as an abstract class or an `abstract interface class` and keep concrete
      classes free to change.

    Interface members are signatures, so a field in the interface becomes a
    getter and, when mutable, a setter obligation in the implementer. This is
    why an `implements` clause can force a `value` getter *and* a `value` setter
    on a class that only wanted to read the value.

    Interface conformance is checked statically on the declared type. A value
    stored as `Logger` can only call `log`, even if the underlying object has
    more members; a cast or a pattern match is required to recover them.
    """
  code_part_implicit_interface: #"""
      #raw-block-file(
        "src/basic/implicit-interface.dart",
        "dart"
      )
    """#
  related: [
    "concept/class-inheritance",
    "concept/interface-class-modifier",
    "concept/abstract-class",
  ]
}
