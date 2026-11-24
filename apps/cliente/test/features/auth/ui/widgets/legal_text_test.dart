import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/config/account_config.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/ui/widgets/legal_text.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

void main() {
  tearDown(getIt.reset);

  Widget legal({LegalPageOpenerStub? opener}) => Scaffold(
    body: Center(
      child: LegalText(lead: l10n.legalContinue, opener: opener?.call),
    ),
  );

  testWidgets('without an address, each name opens "Em breve"', (tester) async {
    await tester.pumpRouted(legal());

    await tester.tapOnText(find.textRange.ofSubstring(l10n.legalTerms));
    await tester.pumpAndSettle();
    expect(routeShown('topic terms'), findsOneWidget);
  });

  testWidgets('the Policy opens its own "Em breve"', (tester) async {
    await tester.pumpRouted(legal());

    await tester.tapOnText(find.textRange.ofSubstring(l10n.legalPrivacy));
    await tester.pumpAndSettle();
    expect(routeShown('topic privacy-policy'), findsOneWidget);
  });

  testWidgets('with an address, opens it in the browser of the app', (
    tester,
  ) async {
    getIt.registerSingleton<AccountConfig>(
      AccountConfig.fromValues(
        termsUrl: 'https://horelia.example/termos',
        privacyUrl: 'https://horelia.example/privacidade',
      ),
    );
    final opener = LegalPageOpenerStub(answer: true);
    await tester.pumpRouted(legal(opener: opener));

    await tester.tapOnText(find.textRange.ofSubstring(l10n.legalTerms));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring(l10n.legalPrivacy));
    await tester.pumpAndSettle();

    expect(opener.opened, [
      Uri.parse('https://horelia.example/termos'),
      Uri.parse('https://horelia.example/privacidade'),
    ]);
    expect(find.text(l10n.legalOpenFailed), findsNothing);
  });

  testWidgets('says so when the browser does not open', (tester) async {
    getIt.registerSingleton<AccountConfig>(
      AccountConfig.fromValues(termsUrl: 'https://horelia.example/termos'),
    );
    await tester.pumpRouted(legal(opener: LegalPageOpenerStub(answer: false)));

    await tester.tapOnText(find.textRange.ofSubstring(l10n.legalTerms));
    await tester.pump();

    expect(find.text(l10n.legalOpenFailed), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('a browser that throws counts as not opened', (tester) async {
    getIt.registerSingleton<AccountConfig>(
      AccountConfig.fromValues(privacyUrl: 'https://horelia.example/p'),
    );
    await tester.pumpRouted(
      legal(opener: LegalPageOpenerStub(answer: true, throws: true)),
    );

    await tester.tapOnText(find.textRange.ofSubstring(l10n.legalPrivacy));
    await tester.pump();

    expect(find.text(l10n.legalOpenFailed), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}

/// Records the pages it was asked to open.
class LegalPageOpenerStub {
  LegalPageOpenerStub({required this.answer, this.throws = false});

  final bool answer;
  final bool throws;
  final List<Uri> opened = [];

  Future<bool> call(Uri url) async {
    if (throws) throw StateError('no browser');
    opened.add(url);
    return answer;
  }
}
