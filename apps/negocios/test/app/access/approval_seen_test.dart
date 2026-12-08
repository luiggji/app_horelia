import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/approval_seen.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';

import '../../helpers/test_app.dart';

// Spec 010, EST-10: the owner of an approved salon sees once that it is on
// the air; the next entry, and anyone else, opens the agenda.
void main() {
  const salon = 's1';
  final home = Uri.parse('/e/$salon');

  SalonAccess access(MembershipRole role) => SalonAccess(
    role: role,
    establishmentStatus: EstablishmentStatus.approved,
  );

  test('the gate opens the first steps once, only for the owner', () {
    expect(
      gateLocation(
        access(MembershipRole.owner),
        salon,
        home,
        approvalSeen: false,
      ),
      '/e/$salon/start',
    );
    expect(
      gateLocation(access(MembershipRole.owner), salon, home),
      '/e/$salon/agenda',
    );
    expect(
      gateLocation(
        access(MembershipRole.manager),
        salon,
        home,
        approvalSeen: false,
      ),
      '/e/$salon/agenda',
    );
    // Another address of the salon is never moved.
    expect(
      gateLocation(
        access(MembershipRole.owner),
        salon,
        Uri.parse('/e/$salon/agenda'),
        approvalSeen: false,
      ),
      isNull,
    );
  });

  test('the mark is per salon, on this device', () {
    final store = ApprovalSeenStore(MemoryBrowser());
    expect(store.seen('a'), isFalse);
    store
      ..markSeen('a')
      ..markSeen('a');
    expect(store.seen('a'), isTrue);
    expect(store.seen('b'), isFalse);
  });

  testWidgets('first entry: "no ar"; the next one: the agenda', (tester) async {
    await setUpApp();
    getIt<Browser>().removeDevice('horelia.approval-seen:${DemoIds.belaFlor}');
    await getIt<SessionListenable>().start();
    useScreen(tester, wideScreen);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      gate: getIt<AccessGate>(),
      initialLocation: '/e/${DemoIds.belaFlor}',
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    expect(router.state.uri.path, '/e/${DemoIds.belaFlor}/start');
    expect(find.text('O seu salão está no ar'), findsOneWidget);
    expect(getIt<ApprovalSeenStore>().seen(DemoIds.belaFlor), isTrue);

    router.go('/e/${DemoIds.belaFlor}');
    await tester.settle();
    expect(router.state.uri.path, '/e/${DemoIds.belaFlor}/agenda');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });
}
