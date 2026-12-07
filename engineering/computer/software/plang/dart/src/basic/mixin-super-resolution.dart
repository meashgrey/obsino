mixin M1 {
  String who() => 'M1';

  String chain() => 'M1->base';
}

// `on M1` constrains where M2 may be applied and lets `super` reach M1.
mixin M2 on M1 {
  @override
  String who() => 'M2(M1=${super.who()})';

  @override
  String chain() => 'M2->${super.chain()}';
}

class Base {
  String who() => 'Base';
}

class C extends Base with M1, M2 {}

void main() {
  final c = C();
  // super inside M2 is the previous link in the chain, not Base.
  print(c.who());
  print(c.chain());
}
