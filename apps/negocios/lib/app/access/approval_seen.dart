import 'package:horelia_negocios/app/web/browser.dart';

/// Whether the owner already saw that her salon went on the air (EST-10,
/// "DEVE ver uma vez"): one mark per salon on this device (`localStorage`,
/// nothing of the salon but its id). Another device shows it once more.
class ApprovalSeenStore {
  ApprovalSeenStore(this._browser);

  final Browser _browser;

  static String _key(String establishmentId) =>
      'horelia.approval-seen:$establishmentId';

  bool seen(String establishmentId) =>
      _browser.readDevice(_key(establishmentId)) != null;

  void markSeen(String establishmentId) {
    if (!seen(establishmentId)) {
      _browser.writeDevice(_key(establishmentId), '1');
    }
  }
}
