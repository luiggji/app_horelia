import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/booking/booking_di.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/views/waitlist_view.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_core/horelia_core.dart';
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

  testWidgets('sends to the services of the place when the link has none', (
    tester,
  ) async {
    show(WaitlistState.noServices(slug: belaFlor.slug));
    final router = await open(tester);

    expect(find.text(l10n.bookingNoServicesTitle), findsOneWidget);
    expect(find.text(l10n.bookingPlaceMissingTitle), findsNothing);
    await tester.tap(find.text(l10n.bookingSeeServices));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/places/${belaFlor.slug}');
  });

  testWidgets('sends a day off the agenda to the calendar of the booking', (
    tester,
  ) async {
    show(
      WaitlistState.dayUnavailable(
        slug: belaFlor.slug,
        services: const ['escova'],
        professionalId: 'ana',
      ),
    );
    await open(tester);

    expect(find.text(l10n.waitlistDayUnavailableTitle), findsOneWidget);
    await tester.tap(find.text(l10n.bookingSeeAllTimes));
    await tester.pumpAndSettle();

    expect(routeShown('book services=escova&professional=ana'), findsOneWidget);
  });

  group('the link of the waitlist', () {
    test('carries the professional chosen for every service', () {
      expect(
        waitlistRouteOf(
          bookingDraft(first: ana, second: ana),
          november(14),
        ).location,
        WaitlistRoute(
          slug: belaFlor.slug,
          day: november(14).utc.toIso8601String(),
          services: const ['escova', 'manicure'],
          professional: 'ana',
        ).location,
      );
    });

    test('carries no professional when the services have different ones', () {
      for (final draft in [
        bookingDraft(first: ana, second: bianca),
        bookingDraft(second: bianca),
      ]) {
        expect(waitlistRouteOf(draft, november(14)).professional, isNull);
      }
    });
  });

  group('refusals of the agenda (spec 005)', () {
    testWidgets('a sign-up still to finish goes to it over the list', (
      tester,
    ) async {
      when(() => viewModel.join())
          .thenAnswer((_) async => WaitlistJoin.needsProfile);
      await open(tester);

      await tester.ensureVisible(find.text(l10n.waitlistJoin));
      await tester.tap(find.text(l10n.waitlistJoin));
      await tester.pumpAndSettle();

      expect(routeShown('sign-up'), findsOneWidget);
    });

    testWidgets('a day that closed says so', (tester) async {
      show(
        waitlistOfSaturday.copyWith(
          failure: const ConflictFailure(
            code: ConflictCodes.waitlistDateInvalid,
          ),
        ),
      );
      await open(tester);
      final notice = find.textContaining(
        l10n.waitlistDayInvalidLead,
        findRichText: true,
      );
      await tester.scrollUntilVisible(notice, 200);

      expect(notice, findsOneWidget);
    });

    testWidgets('a place that stopped taking bookings says so', (tester) async {
      show(
        waitlistOfSaturday.copyWith(
          failure: const ConflictFailure(
            code: ConflictCodes.establishmentUnavailable,
          ),
        ),
      );
      await open(tester);
      final notice = find.textContaining(
        l10n.waitlistPlaceUnavailableLead,
        findRichText: true,
      );
      await tester.scrollUntilVisible(notice, 200);

      expect(notice, findsOneWidget);
    });
  });

  testWidgets('says the channels the notice goes by', (tester) async {
    show(
      waitlistOfSaturday.copyWith(
        channels: const NotificationChannels(email: true),
      ),
    );
    await open(tester);

    final line = l10n.waitlistChannelsOn(
      'pela lista de notificações do app e por e-mail',
    );
    await tester.scrollUntilVisible(find.text(line), 200);
    expect(find.text(line), findsOneWidget);
    expect(find.text(l10n.waitlistChannels), findsNothing);
  });

  testWidgets('the waitlist limit says the number', (tester) async {
    show(
      waitlistOfSaturday.copyWith(
        failure: const ConflictFailure(
          code: ConflictCodes.waitlistLimitReached,
          cause: BookingLimit(3),
        ),
      ),
    );
    await open(tester);
    final notice = find.textContaining(
      l10n.waitlistLimitMessage(3),
      findRichText: true,
    );
    await tester.scrollUntilVisible(notice, 200);

    expect(notice, findsOneWidget);
  });
}
