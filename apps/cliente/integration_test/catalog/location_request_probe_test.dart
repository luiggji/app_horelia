// Diagnosis, not a scenario of a spec (E26 and E27, 03/12/2026): on the
// emulator of e2e.yml no dialog of Android ever showed after "Ativar
// localização". This taps it with nothing granted and prints what the logcat
// says: whether the app sent the request, whether Android started the dialog,
// and whether Patrol sees it. It never fails; its verdict is one line that
// starts with "e2e-probe:" (the logcat after it, "e2e-probe-log:"), which
// tools/e2e/run.sh prints at the end of the run. Remove it once the cause is known (proof on the phone,
// docs/engineering/bancada-no-celular.md).
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/app.dart';
import '../support/bridge.dart';
import '../support/discover.dart';
import '../support/entry.dart';

void main() {
  patrolTest('Probe: the location request', config: e2eConfig, ($) async {
    final person = TestPerson(email: newEmail(), name: 'Sonda Local');

    await startApp($);
    await expectEntryScreen($);
    final code = await requestCode($, person.email);
    await enterCode($, code);
    await fillSignUp($, person);
    await $(l10n.locationTitle).waitUntilVisible();
    await keyboardClosed($);
    await $(l10n.locationAllow).tap();

    var patrolSaw = false;
    var screenLeft = false;
    final deadline = DateTime.now().add(const Duration(seconds: 15));
    while (DateTime.now().isBefore(deadline)) {
      if (!isShown(find.text(l10n.locationTitle))) {
        screenLeft = true;
        break;
      }
      if (await $.platform.mobile.isPermissionDialogVisible()) {
        patrolSaw = true;
        break;
      }
      await $.pump(const Duration(milliseconds: 300));
    }

    String screen;
    String log;
    try {
      screen = await Bridge.androidScreen();
      log = await Bridge.locationLog();
    } on Object catch (error) {
      screen = 'no screen: $error';
      log = '';
    }
    final verdict = patrolSaw
        ? 'Android showed the dialog and Patrol sees it'
        : screenLeft
        ? 'the screen moved on without a dialog'
        : log.contains('GrantPermissions')
        ? 'Android started the dialog, Patrol does not see it'
        : log.contains('REQUEST_PERMISSIONS')
        ? 'the app asked, Android started no dialog'
        : 'nothing in the logcat: the request did not leave the app';
    // In the logcat, which tools/e2e/run.sh copies to the log of the job:
    // the verdict and the top of the phone in one line, then the last lines
    // of the logcat about the location, one each (the logcat cuts long
    // lines).
    final lines = log.split('\n').where((line) => line.isNotEmpty).toList();
    final last = lines.length > 20 ? lines.sublist(lines.length - 20) : lines;
    // The logcat is the only way out of the app for this verdict.
    // ignore: avoid_print
    print('e2e-probe: $verdict; $screen');
    for (final line in last) {
      // The same, one line of the logcat each.
      // ignore: avoid_print
      print('e2e-probe-log: $line');
    }
    if (patrolSaw) await $.platform.mobile.denyPermission();
  });
}
