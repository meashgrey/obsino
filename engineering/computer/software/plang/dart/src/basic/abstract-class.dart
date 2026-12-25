abstract class Shape {
  // Declared without a body: every concrete subclass must supply it.
  double area();

  // An abstract class may still carry concrete members that subclasses reuse.
  String describe() => 'area=${area().toStringAsFixed(2)}';
}

class Square extends Shape {
  Square(this.side);

  final double side;

  @override
  double area() => side * side;
}

class Circle extends Shape {
  Circle(this.radius);

  final double radius;

  @override
  double area() => 3.141592653589793 * radius * radius;
}

void main() {
  // Cannot write `Shape()`: the class has unimplemented members and no
  // generative constructor of its own.
  for (final shape in <Shape>[Square(3), Circle(1)]) {
    print(shape.describe());
  }
}
