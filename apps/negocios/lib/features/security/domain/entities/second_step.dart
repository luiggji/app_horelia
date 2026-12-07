import 'package:meta/meta.dart';

/// The second step of the account (ADR-0038): the authenticator app, if
/// any, and since when.
@immutable
class SecondStepStatus {
  const SecondStepStatus({required this.enabled, this.since});

  /// An authenticator app is confirmed for the account.
  final bool enabled;

  /// When it was confirmed (UTC).
  final DateTime? since;

  @override
  bool operator ==(Object other) =>
      other is SecondStepStatus &&
      other.enabled == enabled &&
      other.since == since;

  @override
  int get hashCode => Object.hash(enabled, since);
}

/// The 10 recovery codes, shown once (FR-024).
@immutable
class RecoveryCodes {
  const RecoveryCodes(this.codes);

  final List<String> codes;

  /// The codes one per line, for "Copiar" and "Baixar".
  String asText() => codes.join('\n');

  @override
  bool operator ==(Object other) =>
      other is RecoveryCodes &&
      other.codes.length == codes.length &&
      [for (var i = 0; i < codes.length; i++) other.codes[i] == codes[i]]
          .every((same) => same);

  @override
  int get hashCode => Object.hashAll(codes);

  /// Never prints the codes.
  @override
  String toString() => 'RecoveryCodes(${codes.length})';
}
