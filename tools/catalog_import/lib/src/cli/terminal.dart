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

/// [text] without what a terminal would obey instead of show: the C0
/// controls (but tab and line break), DEL, the C1 controls, and the marks
/// that reorder text on the screen. A carriage return becomes a line break.
/// Accents and emoji stay. Text from the database (a review, the note of a
/// salon, a name, a refusal) may carry ESC or OSC sequences written by a
/// client or a salon: without this they would clear lines, forge output or
/// plant a link in the admin's terminal (finding 2.1 of the second-wave
/// review of spec 007).
String printable(String text) => text
    .replaceAll('\r\n', '\n')
    .replaceAll('\r', '\n')
    .replaceAll(_unprintable, '');

final RegExp _unprintable = RegExp(
  '[\u0000-\u0008\u000b-\u001f\u007f-\u009f'
  '\u061c\u200e\u200f\u202a-\u202e\u2066-\u2069]',
);

/// A [Terminal] that passes every line through [printable] first. The tool
/// talks only through it, so no command can print a control by mistake.
class PrintableTerminal implements Terminal {
  /// Cleans what goes to [inner].
  const PrintableTerminal(this.inner);

  /// Where the clean lines go.
  final Terminal inner;

  @override
  void say(String line) => inner.say(printable(line));

  @override
  void warn(String line) => inner.warn(printable(line));

  @override
  Future<String> ask(String prompt) => inner.ask(printable(prompt));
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
