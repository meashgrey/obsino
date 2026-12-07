class Base {
  String describe() => 'base';
}

class Child extends Base {
  // An override may widen the return type to a subtype (covariant return)
  // but must keep the parameter types a caller of `Base` can pass.
  @override
  String describe() => 'child';
}

// Without `@override` the method is a new member only when the name is not
// inherited; when it shadows an inherited member the annotation is checked
// by the analyzer and a typo becomes a compile-time error.
class Mistyped extends Base {
  // @override
  // String descirbe() => 'typo';
}

void main() {
  Base value = Child();
  print(value.describe());
}
