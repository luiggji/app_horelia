import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';

import '../../helpers/test_app.dart';

/// Counts the browser's question, as `beforeunload` would ask it.
class _FakeBrowser {
  int asking = 0;

  void Function() call() {
    asking++;
    return () => asking--;
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.browser});

  final _FakeBrowser browser;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  bool _dirty = false;

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard(
    dirty: _dirty,
    beforeUnload: widget.browser.call,
    child: Scaffold(
      body: Column(
        children: [
          TextButton(
            onPressed: () => setState(() => _dirty = true),
            child: const Text('mudar'),
          ),
          TextButton(
            onPressed: () => setState(() => _dirty = false),
            child: const Text('salvar'),
          ),
          const BackButton(),
        ],
      ),
    ),
  );
}

Future<_FakeBrowser> _open(WidgetTester tester) async {
  final browser = _FakeBrowser();
  await tester.pumpApp(
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => _Form(browser: browser)),
          ),
          child: const Text('abrir'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return browser;
}

void main() {
  setUp(setUpApp);

  testWidgets('without changes it goes back without asking', (tester) async {
    final browser = await _open(tester);
    expect(browser.asking, 0);
    expect(UnsavedChangesGuard.hasUnsavedChanges, isFalse);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('with changes it asks; staying keeps the form', (tester) async {
    final browser = await _open(tester);
    await tester.tap(find.text('mudar'));
    await tester.pump();
    expect(browser.asking, 1);
    expect(UnsavedChangesGuard.hasUnsavedChanges, isTrue);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.unsavedChanges), findsOneWidget);
    await tester.tap(find.text(l10n.unsavedChangesStay));
    await tester.pumpAndSettle();
    expect(find.text('mudar'), findsOneWidget);
    expect(browser.asking, 1);
  });

  testWidgets('leaving on purpose goes back and stops the browser asking', (
    tester,
  ) async {
    final browser = await _open(tester);
    await tester.tap(find.text('mudar'));
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.unsavedChangesLeave));
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsOneWidget);
    expect(browser.asking, 0);
    expect(UnsavedChangesGuard.hasUnsavedChanges, isFalse);
  });

  testWidgets('saving stops the browser asking', (tester) async {
    final browser = await _open(tester);
    await tester.tap(find.text('mudar'));
    await tester.pump();
    await tester.tap(find.text('salvar'));
    await tester.pump();
    expect(browser.asking, 0);
  });

  testWidgets('confirmExit leaves at once without changes', (tester) async {
    late BuildContext context;
    await tester.pumpApp(
      Builder(
        builder: (inner) {
          context = inner;
          return const SizedBox();
        },
      ),
    );
    expect(await UnsavedChangesGuard.confirmExit(context), isTrue);
  });
}
