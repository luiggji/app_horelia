import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The merge functions the app of the client calls (spec 008,
/// contracts/rpc-cliente.md, "Pedido de junção"). It only wraps them; the
/// repository reads the answers and turns the errors into failures.
class MergeRequestService {
  /// The service over [_rpc]; tests pass a fake server.
  MergeRequestService(this._rpc, {required this._accountId});

  /// The service over the Supabase client.
  factory MergeRequestService.supabase(SupabaseClient client) =>
      MergeRequestService(
        (function, params) => client.rpc<Object?>(function, params: params),
        accountId: () => client.auth.currentUser?.id,
      );

  final AgendaRpc _rpc;
  final String? Function() _accountId;

  /// The account of the session; null for a guest.
  String? get accountId => _accountId();

  /// `get_merge_request`.
  Future<Object?> get(String requestId) =>
      _rpc('get_merge_request', {'p_request_id': requestId});

  /// `answer_merge_request`.
  Future<Object?> answer(String requestId, {required bool accept}) => _rpc(
    'answer_merge_request',
    {'p_request_id': requestId, 'p_accept': accept},
  );
}
