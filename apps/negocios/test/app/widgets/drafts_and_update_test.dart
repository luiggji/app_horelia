import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/app/widgets/update_view.dart';

import '../../helpers/test_app.dart';

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
    dirty: _name.text.isNotEmpty,
    beforeUnload: () => () {},
    draft: () => {'name': _name.text},
    onRestore: (fields) => setState(() => _name.text = fields['name'] ?? ''),
    child: Scaffold(
      body: TextField(controller: _name, onChanged: (_) => setState(() {})),
    ),
  );
}

// Spec 010, T067: a new build reloads keeping what she typed, given back on
// the same address (FR-040).
void main() {
  late MemoryBrowser browser;

  setUp(() async {
    await setUpApp();
    browser = MemoryBrowser();
    getIt
      ..unregister<DraftStore>()
      ..registerSingleton<DraftStore>(DraftStore(browser));
  });

  GoRouter router() => GoRouter(
    initialLocation: '/e/s1/registration',
    routes: [
      GoRoute(path: '/e/:id/registration', builder: (_, _) => const _Form()),
    ],
  );

  testWidgets('keeps the draft and gives it back on the same address', (
    tester,
  ) async {
    await tester.pumpRouter(router());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Studio Bela Flor');
    await tester.pump();
    UnsavedChangesGuard.keepDrafts(getIt<DraftStore>());
    expect(browser.tab.keys, ['horelia.draft:/e/s1/registration']);

    // The reload: the same address opens the form with the draft back.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpRouter(router());
    await tester.pumpAndSettle();
    expect(find.text('Studio Bela Flor'), findsOneWidget);
    expect(browser.tab, isEmpty);
  });

  testWidgets('a clean form keeps nothing', (tester) async {
    await tester.pumpRouter(router());
    await tester.pumpAndSettle();
    UnsavedChangesGuard.keepDrafts(getIt<DraftStore>());
    expect(browser.tab, isEmpty);
  });

  testWidgets('"Atualizando antes de continuar" reloads where she was going', (
    tester,
  ) async {
    final watch = VersionWatch(build: 3, browser: browser);
    getIt
      ..unregister<VersionWatch>()
      ..registerSingleton<VersionWatch>(watch);
    await tester.pumpApp(const UpdateView(from: '/e/s1/agenda'));
    await tester.pump();
    expect(find.text(l10n.panelUpdatingTitle), findsOneWidget);
    expect(find.text(l10n.panelUpdatingMessage), findsOneWidget);
    expect(browser.reloadedAt, '/e/s1/agenda');
    expect(browser.reloads, 1);
    // Updating already: the button does not reload twice.
    await tester.tap(find.text(l10n.panelUpdateNow));
    await tester.pump();
    expect(browser.reloads, 1);
    await watch.close();
  });
}
