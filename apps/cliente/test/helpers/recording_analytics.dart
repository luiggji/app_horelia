import 'package:horelia_cliente/app/observability/analytics.dart';

/// An [Analytics] that keeps what it was told, for tests of the events
/// (spec 003, SC-006).
class RecordingAnalytics implements Analytics {
  /// Each event, with its properties.
  final List<(String, Map<String, Object>?)> events = [];

  /// Each `identify` and `reset`, in order: `identify:<id>` or `reset`.
  final List<String> identities = [];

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
