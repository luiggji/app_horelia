import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/booking/booking_di.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/views/waitlist_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _Waitlist extends MockCubit<WaitlistState> implements WaitlistViewModel;

/// The flow rules on the waitlist (CLAUDE.md, section 6, rules 13 to 15):
/// what holds while she joins, and the links that do not fit.
void main() {
  late _Waitlist viewModel;

  void show(WaitlistState state) =>
      when(() => viewModel.state).thenReturn(state);

  setUp(() {
    registerFallbackValue(november(14));
    viewModel = _Waitlist();
    show(waitlistOfSaturday);
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.join()).thenAnswer((_) async => WaitlistJoin.failed);
    getIt.registerFactoryParam<WaitlistViewModel, WaitlistArgs, void>(
      (_, _) => viewModel,
    );
  });

  tearDown(getIt.reset);

  Future<GoRouter> open(WidgetTester tester) => tester.pumpRouted(
    WaitlistView(
      slug: belaFlor.slug,
      services: const ['escova', 'manicure'],
      dayUtc: november(14).utc,
    ),
  );

  /// The waitlist over another screen, as the booking opens it.
  Future<GoRouter> openOverHome(WidgetTester tester) async {
    final router = await open(tester);
    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/start'));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('holds the screen and the choices while she joins', (
    tester,
  ) async {
    show(waitlistOfSaturday.copyWith(submitting: true));
    final router = await openOverHome(tester);

    // Neither the button nor the gesture closes it.
    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(l10n.waitlistTitle), findsOneWidget);
    expect(routeShown('home'), findsNothing);
    expect(router.canPop(), isTrue);
    for (final chip in tester.widgetList<HChip>(find.byType(HChip))) {
      expect(chip.onPressed, isNull, reason: chip.label);
    }
  });

  testWidgets('closes on back and on the gesture otherwise', (tester) async {
    await openOverHome(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(routeShown('home'), findsOneWidget);
  });
}
