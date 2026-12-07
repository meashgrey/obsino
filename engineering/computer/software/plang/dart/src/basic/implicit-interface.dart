class Logger {
  void log(String message) => print('Logger: $message');
}

// `implements` takes only the interface: every member of `Logger` must be
// reimplemented here, and none of its method bodies are inherited.
class FileLogger implements Logger {
  final List<String> lines = [];

  @override
  void log(String message) => lines.add(message);
}

void main() {
  final file = FileLogger();
  // The implicit interface lets the same instance be used wherever a Logger
  // is expected, even though Logger shares no code with FileLogger.
  final loggers = <Logger>[file, FileLogger()];
  for (final logger in loggers) {
    logger.log('hello');
  }

  print(file.lines);
  print(loggers[1] is FileLogger);
}
