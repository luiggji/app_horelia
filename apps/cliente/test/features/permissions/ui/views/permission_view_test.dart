import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockPermissionViewModel extends MockCubit<PermissionState>
    implements PermissionViewModel;

void main() {
  late _MockPermissionViewModel viewModel;
  PermissionKind? asked;

  setUp(() {
    viewModel = _MockPermissionViewModel();
    when(() => viewModel.state).thenReturn(const PermissionState.initial());
    when(() => viewModel.allow()).thenAnswer((_) async {});
    getIt.registerFactoryParam<PermissionViewModel, PermissionKind, void>((
      kind,
      _,
    ) {
      asked = kind;
      return viewModel;
    });
  });

  tearDown(getIt.reset);

  testWidgets('explains the location and asks for it', (tester) async {
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.location),
    );

    expect(asked, PermissionKind.location);
    expect(find.text(l10n.locationTitle), findsOneWidget);
    expect(find.byType(HLocationIllustration), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.permissionStep(1, 2)), findsOneWidget);

    await tester.tap(find.text(l10n.locationAllow));
    verify(() => viewModel.allow()).called(1);
  });

  testWidgets('explains the notifications, and "agora não" skips', (
    tester,
  ) async {
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.notifications),
    );

    expect(find.text(l10n.notificationsTitle), findsOneWidget);
    expect(find.byType(HNotificationsIllustration), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.permissionStep(2, 2)), findsOneWidget);

    await tester.tap(find.text(l10n.notNow));
    verify(() => viewModel.skip()).called(1);
  });

  testWidgets('waits for the phone with the button turning', (tester) async {
    when(() => viewModel.state).thenReturn(const PermissionState.loading());
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.location),
    );

    final allow = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.locationAllow),
    );
    expect(allow.loading, isTrue);
    expect(
      tester
          .widget<HButton>(find.widgetWithText(HButton, l10n.notNow))
          .onPressed,
      isNull,
    );
  });

  for (final (kind, next) in [
    (PermissionKind.location, '/permissions/notifications'),
    (PermissionKind.notifications, '/home'),
  ]) {
    testWidgets('after ${kind.name}, goes to $next', (tester) async {
      whenListen(
        viewModel,
        Stream.value(const PermissionState.success()),
        initialState: const PermissionState.initial(),
      );
      final router = await tester.pumpRouted(PermissionView(kind: kind));
      await tester.pumpAndSettle();

      expect(router.uri.path, next);
    });
  }
}
