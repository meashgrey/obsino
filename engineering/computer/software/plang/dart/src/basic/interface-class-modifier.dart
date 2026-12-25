// Dart 3 class modifiers constrain what other libraries may do with a type.
// `abstract interface class` says: this type is a pure contract, it cannot be
// instantiated, and it cannot be extended (only implemented).
abstract interface class Logger {
  void log(String message);
}

class ConsoleLogger implements Logger {
  @override
  void log(String message) => print('[console] $message');
}

// A plain class still exposes an implicit interface, so `implements` works
// even when the author never used the interface modifier.
class Counter {
  int value = 0;

  void increment() => value++;
}

class FrozenCounter implements Counter {
  @override
  int value = 42;

  @override
  void increment() => throw UnsupportedError('frozen');
}

void main() {
  for (final Logger logger in <Logger>[ConsoleLogger()]) {
    logger.log('hello');
  }

  final counter = FrozenCounter();
  print(counter.value);
  try {
    counter.increment();
  } on UnsupportedError catch (error) {
    print('threw: ${error.runtimeType}');
  }
}
