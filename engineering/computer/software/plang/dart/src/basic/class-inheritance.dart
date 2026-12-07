class Animal {
  Animal(this.name);

  final String name;

  String sound() => '...';

  @override
  String toString() => 'Animal($name)';
}

class Dog extends Animal {
  // `super.name` forwards the argument to `Animal.Animal` without restating
  // the field, so `name` is initialised exactly once.
  Dog(super.name);

  @override
  String sound() => 'woof';
}

void main() {
  final dog = Dog('Rex');
  print(dog.sound());
  print(dog);
  print(dog is Animal);
}
