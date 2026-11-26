import 'package:horelia_negocios/app/observability/analytics.dart';

/// An [Analytics] that keeps what it was told, for tests of the events
/// (spec 003, SC-006).
class RecordingAnalytics implements Analytics {
  /// Each event, with its properties.
  final List<(String, Map<String, Object>?)> events = [];

  /// Each `identify` and `reset`, in order: `identify:<id>` or `reset`.
  final List<String> identities = [];

  /// Each event as `name {properties}`, easy to compare.
  List<String> get described => [
    for (final (name, properties) in events) '$name ${properties ?? {}}',
  ];

  /// The names of the events, in order.
  List<String> get names => [for (final (name, _) in events) name];

  @override
  Future<void> track(String event, {Map<String, Object>? properties}) async =>
      events.add((event, properties));

  @override
  Future<bool> isFeatureEnabled(String flag) async => false;

  @override
  Future<void> identify(String accountId) async =>
      identities.add('identify:$accountId');

  @override
  Future<void> reset() async => identities.add('reset');
}
