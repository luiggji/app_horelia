import 'package:horelia_data/horelia_data.dart';

/// The live signals of the agenda topics (`agenda:<salão>` and
/// `agenda:<salão>:<profissional>`, ADR-0029).
abstract interface class AgendaSignals {
  Stream<void> watch(String topic);
}

/// [AgendaSignals] on the Supabase Realtime.
class RealtimeAgendaSignals implements AgendaSignals {
  RealtimeAgendaSignals(this._realtime);

  final HoreliaRealtime _realtime;

  @override
  Stream<void> watch(String topic) => _realtime.watch(topic);
}

/// The topic of the agenda of a salon, or of one professional in it.
String agendaTopic(String establishmentId, {String? staffMemberId}) =>
    staffMemberId == null
    ? 'agenda:$establishmentId'
    : 'agenda:$establishmentId:$staffMemberId';
