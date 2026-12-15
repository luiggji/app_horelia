import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Service and team names do not carry a gender ("Escova modelada",
/// "Corte"; a professional may be a man): the texts that put a name before
/// "pausado", "excluído" or "desativada" agree with a noun of their own.
void main() {
  test('the texts with a service name agree with "o serviço"', () {
    const name = 'Escova modelada';
    expect(
      l10n.servicePausedTitle(name),
      'O serviço Escova modelada está '
      'pausado',
    );
    expect(
      l10n.serviceDeletedTitle(name),
      'O serviço Escova modelada foi '
      'excluído',
    );
    expect(l10n.servicePausedToast(name), startsWith('Serviço $name pausado.'));
    expect(l10n.serviceDeletedToast(name), 'Serviço $name excluído.');
    expect(l10n.serviceCreatedToast(name), startsWith('Serviço $name criado.'));
  });

  test('the texts with a professional name agree with "o cadastro"', () {
    const name = 'Carlos';
    for (final text in [
      l10n.teamDeactivatedTitle(name),
      l10n.teamDeactivatedToast(name),
      l10n.staffInactiveLead(name),
      l10n.timeOffStaffInactiveOption(name),
      l10n.bookStaffInactive(name),
    ]) {
      expect(text, contains('cadastro'));
      expect(text, isNot(contains('$name está desativada')));
      expect(text, isNot(contains('$name · desativada')));
    }
  });
}
