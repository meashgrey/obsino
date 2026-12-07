mixin Talk {
  String say() => 'talk';
}

mixin Loud {
  String say() => 'LOUD';
}

// Application order defines the linearization: later entries are applied on
// top, so their members win when two mixins declare the same signature.
class X with Talk, Loud {}

class Y with Loud, Talk {}

void main() {
  // Both classes have the same members, but the winner differs.
  print(X().say());
  print(Y().say());
}
