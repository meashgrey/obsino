class Animal {
  Animal(this.name);

  final String name;
}

// A mixin is a bundle of members that can be layered onto any class without
// writing an is-a relationship by hand.
mixin Swimmable {
  void swim() => print('swimming');
}

mixin Flyable {
  void fly() => print('flying');
}

// `with` may list several mixins; their members join the class's own API.
class Duck extends Animal with Swimmable, Flyable {
  Duck(super.name);
}

void main() {
  final duck = Duck('Donald');
  duck.swim();
  duck.fly();

  print(duck is Animal);
  // A mixin application is compiled to a synthetic superclass chain, so the
  // result is a subtype of every applied mixin. This is not the textbook
  // "mixin is not a type" model found in some other languages.
  print(duck is Swimmable);
  print(duck is Flyable);
  print(duck.runtimeType);
}
