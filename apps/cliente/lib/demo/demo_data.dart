/// The fictitious data of the demonstration (spec 002, data-model.md): the
/// people and places of the V2 screens. Never real data, and never in a store
/// build (`tools/quality/check_no_demo.sh`).
abstract final class DemoData {
  /// The sign-in code that works in the demonstration.
  static const String signInCode = '123456';

  /// The e-mail suggested on the sign-in screen.
  static const String email = 'marina@exemplo.com';

  /// The person of the V2 screens.
  static const String fullName = 'Marina Alves';

  /// Her mobile number, in the Brazilian format.
  static const String phone = '43 99876-5432';

  /// Folder of the demonstration photos.
  static const String photos = 'assets/demo';
}
