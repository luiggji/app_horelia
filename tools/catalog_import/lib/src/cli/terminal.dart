import 'dart:io';

/// Where the tool talks to the admin: lines out, answers in.
abstract interface class Terminal {
  /// Shows [line].
  void say(String line);

  /// Shows [line] as a problem.
  void warn(String line);

  /// Asks [prompt] and returns the answer, trimmed.
  Future<String> ask(String prompt);
}

/// The [Terminal] of the process.
class StdTerminal implements Terminal {
  /// The terminal of `stdin` and `stdout`.
  const StdTerminal();

  @override
  void say(String line) => stdout.writeln(line);

  @override
  void warn(String line) => stderr.writeln(line);

  @override
  Future<String> ask(String prompt) async {
    stdout.write('$prompt ');
    return (stdin.readLineSync() ?? '').trim();
  }
}
