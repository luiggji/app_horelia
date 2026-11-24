import 'package:flutter/foundation.dart';
import 'package:horelia_cliente/app/flavor.dart';

/// Switches of the build that choose real data or the demonstration (spec 004,
/// contracts/app.md, Q12). One switch only, `HORELIA_REAL_DATA`, for the real
/// catalog now and the real agenda when spec 005 arrives: each
/// `<feature>_di.dart` registers the real or the demonstration implementation
/// by it.
@immutable
class AppFeatures {
  const AppFeatures({this.realData = false});

  /// Reads `HORELIA_REAL_DATA` from the build defines
  /// (`--dart-define-from-file=config/<flavor>.json`). Without the field, the
  /// default of the [flavor] applies: on in `dev` and `stg`, off in `prod`.
  factory AppFeatures.fromEnvironment(AppFlavor flavor) =>
      AppFeatures.resolve(flavor, const String.fromEnvironment(realDataKey));

  /// The switch for [flavor] with the [value] of the define, as text: `true`
  /// or `false`; anything else (or nothing) falls back to the flavor.
  factory AppFeatures.resolve(AppFlavor flavor, String value) {
    final realData = switch (value.trim().toLowerCase()) {
      'true' => true,
      'false' => false,
      _ => defaultRealData(flavor),
    };
    return AppFeatures(realData: realData);
  }

  static const String realDataKey = 'HORELIA_REAL_DATA';

  /// On in `dev` and `stg`, off in `prod` until spec 005 is done (Q12a).
  static bool defaultRealData(AppFlavor flavor) => switch (flavor) {
    AppFlavor.dev || AppFlavor.stg => true,
    AppFlavor.prod => false,
  };

  /// Real catalog (and, with spec 005, real agenda). Off: the app is the one
  /// of spec 002, all demonstration.
  final bool realData;

  @override
  bool operator ==(Object other) =>
      other is AppFeatures && other.realData == realData;

  @override
  int get hashCode => realData.hashCode;

  @override
  String toString() => 'AppFeatures(realData: $realData)';
}
