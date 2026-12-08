import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The merge functions the app of the client calls (spec 008,
/// contracts/rpc-cliente.md, "Pedido de junção"). It only wraps them; the
/// repository reads the answers and turns the errors into failures.
class MergeRequestService {
  /// The service over [_rpc]; tests pass a fake server.
  MergeRequestService(
    this._rpc, {
    required this._accountId,
    String Function(String path)? mediaUrl,
  }) : _mediaUrl = mediaUrl ?? _noMedia;

  /// The service over the Supabase client.
  factory MergeRequestService.supabase(SupabaseClient client) =>
      MergeRequestService(
        (function, params) => client.rpc<Object?>(function, params: params),
        accountId: () => client.auth.currentUser?.id,
        mediaUrl: (path) => client.storage
            .from(AgendaService.mediaBucket)
            .getPublicUrl(path.trim()),
      );

  final AgendaRpc _rpc;
  final String? Function() _accountId;
  final String Function(String path) _mediaUrl;

  static String _noMedia(String path) => path;

  /// The account of the session; null for a guest.
  String? get accountId => _accountId();

  /// The public address of [path] in the bucket of the catalog (the logo of
  /// the salon).
  String mediaUrl(String path) => _mediaUrl(path);

  /// `get_merge_request`.
  Future<Object?> get(String requestId) =>
      _rpc('get_merge_request', {'p_request_id': requestId});

  /// `answer_merge_request`.
  Future<Object?> answer(String requestId, {required bool accept}) => _rpc(
    'answer_merge_request',
    {'p_request_id': requestId, 'p_accept': accept},
  );
}
