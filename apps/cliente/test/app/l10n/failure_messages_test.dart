import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('no connection has its own wording', () {
    final message = failureMessage(l10n, const NetworkFailure());

    expect(message.icon, HoreliaIcons.offline);
    expect(message.title, 'Você está sem conexão');
  });

  test('anything else is our fault, not hers', () {
    for (final failure in const <AppFailure>[
      ServerFailure(),
      UnexpectedFailure(),
      ConflictFailure(code: 'any'),
    ]) {
      final message = failureMessage(l10n, failure);

      expect(message.icon, HoreliaIcons.error);
      expect(message.title, 'Algo deu errado do nosso lado');
    }
  });
}
