package concept

method_override: {
  content: """
    === Overriding Inherited Members

    A subclass replaces an inherited instance method by declaring a method with
    the same name and a compatible signature. `@override` is an annotation, not
    a keyword: it is checked by the analyzer, which reports an error when the
    annotated member does not override anything. Without it a typo silently
    creates a new member, so the annotation is required on every override in
    this module.

    Overriding is *covariant* in the return type and in parameter types when the
    parameter is declared with the built-in `covariant` modifier. The rule that
    must hold is substitutability: a caller holding the superclass type must be
    able to use the override without a runtime type error. Returning a subtype
    is safe; accepting fewer argument types is not, because such a caller may
    pass a value the override cannot accept.

    \(code_part_method_override)

    A field is not virtual in the same sense: a subclass may not override a
    field with a getter of an incompatible type, and a `final` field simply
    cannot be reassigned. When an override only forwards to the superclass
    implementation, keep `super` explicit rather than duplicating the body.

    `Object.toString`, `Object.hashCode` and `operator ==` are ordinary members
    of `Object`; every override of them is an override of the root class and
    carries the usual contract: equal objects must have equal hash codes.
    """
  code_part_method_override: #"""
      #raw-block-file(
        "src/basic/method-override.dart",
        "dart"
      )
    """#
  related: [
    "concept/class-inheritance",
    "concept/abstract-class",
  ]
}
