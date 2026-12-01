import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app_info.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockProfileViewModel extends MockCubit<ProfileState>
    implements ProfileViewModel;

/// Perfil inside a screen, as the tab is inside the frame of the app.
const Widget _page = Scaffold(body: ProfileView());

void main() {
  late _MockProfileViewModel viewModel;

  setUp(() {
    viewModel = _MockProfileViewModel();
    when(() => viewModel.state).thenReturn(ProfileState.success(marina));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.refresh()).thenAnswer((_) async {});
    when(() => viewModel.signOut()).thenAnswer((_) async {});
    getIt.registerFactory<ProfileViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const ProfileState.loading());
    await tester.pumpRouted(_page);

    verify(() => viewModel.load()).called(1);
    expect(find.text(l10n.tabProfile), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
  });

  group('with an account', () {
    testWidgets('shows who she is and the version of the app', (tester) async {
      await tester.pumpRouted(_page);

      expect(find.text('Marina Souza'), findsOneWidget);
      expect(find.text('marina@email.com'), findsOneWidget);
      expect(find.text(l10n.profileVersion(AppInfo.version)), findsOneWidget);
      expect(find.text(l10n.profileSignOut), findsOneWidget);
      expect(find.text(l10n.profileGuestTitle), findsNothing);
    });

    testWidgets('without a photo, shows the icon in its place', (tester) async {
      when(() => viewModel.state)
          .thenReturn(ProfileState.success(marina.copyWith(photoRef: null)));
      await tester.pumpRouted(_page);

      expect(find.byType(HAvatar), findsNothing);
      expect(
        find.descendant(
          of: find.byType(HProfileCard),
          matching: find.byIcon(HoreliaIcons.profile),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the card and "meus dados" open the account', (tester) async {
      await tester.pumpRouted(_page);

      await tester.tap(
        find.bySemanticsLabel(l10n.profileOpenAccount('Marina Souza')),
      );
      await tester.pumpAndSettle();
      expect(routeShown('account'), findsOneWidget);

      // Back from it, the profile reads the account again.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      verify(() => viewModel.refresh()).called(1);

      await tapText(tester, l10n.profileMyData);
      expect(routeShown('account'), findsOneWidget);
    });

    testWidgets('each row opens its screen', (tester) async {
      for (final (row, route) in [
        (l10n.notificationsLabel, 'notification-preferences'),
        (l10n.profilePrivacy, 'privacy'),
        (l10n.profileHelp, 'topic help'),
        (l10n.profileTerms, 'topic legal'),
        (l10n.profileBusinessTitle, 'topic business'),
      ]) {
        await tester.pumpRouted(_page);

        await tapText(tester, row);

        expect(routeShown(route), findsOneWidget, reason: row);
      }
    });

    testWidgets('"sobre a Horélia" only informs', (tester) async {
      await tester.pumpRouted(_page);

      await tapText(tester, l10n.profileAbout);

      expect(find.byType(ProfileView), findsOneWidget);
    });

    testWidgets('"sair da conta" asks the view model', (tester) async {
      await tester.pumpRouted(_page);

      await tapText(tester, l10n.profileSignOut);

      verify(() => viewModel.signOut()).called(1);
    });

    testWidgets('while signing out, the link waits', (tester) async {
      when(() => viewModel.state)
          .thenReturn(ProfileState.success(marina, signingOut: true));
      await tester.pumpRouted(_page);

      expect(find.text(l10n.profileSignOut), findsNothing);
      await tapText(tester, l10n.profileSigningOut);

      verifyNever(() => viewModel.signOut());
    });

    testWidgets('while signing out, the screen stays and nothing else opens', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(ProfileState.success(marina, signingOut: true));
      await tester.pumpRouted(_page);

      final scope = tester.widget<PopScope>(
        find.byWidgetPredicate((widget) => widget is PopScope),
      );
      expect(scope.canPop, isFalse);
      await tester.tap(find.text(l10n.profileMyData), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(routeShown('account'), findsNothing);
    });

    testWidgets('signed out, goes to the sign-in', (tester) async {
      whenListen(
        viewModel,
        Stream.fromIterable([const ProfileState.signedOut()]),
        initialState: ProfileState.success(marina),
      );
      await tester.pumpRouted(_page);
      await tester.pumpAndSettle();

      expect(routeShown('sign-in'), findsOneWidget);
    });

    testWidgets('says when signing out failed', (tester) async {
      whenListen(
        viewModel,
        Stream.fromIterable([
          ProfileState.success(marina, signOutFailure: const NetworkFailure()),
        ]),
        initialState: ProfileState.success(marina, signingOut: true),
      );
      await tester.pumpRouted(_page);
      await tester.pumpAndSettle();

      expect(find.text(l10n.profileSignOutFailed), findsOneWidget);
      expect(find.text(l10n.profileSignOut), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  group('a guest', () {
    setUp(
      () => when(() => viewModel.state).thenReturn(const ProfileState.guest()),
    );

    testWidgets('sees the invitation instead of the account', (tester) async {
      await tester.pumpRouted(_page);

      expect(find.text(l10n.profileGuestTitle), findsOneWidget);
      expect(find.text(l10n.profileGuestMessage), findsOneWidget);
      expect(find.byType(HProfileCard), findsNothing);
      expect(find.text(l10n.profileMyData), findsNothing);
      expect(find.text(l10n.profilePrivacy), findsNothing);
      expect(find.text(l10n.profileSignOut), findsNothing);
      // Help, the legal pages and the invitation to Negócios stay.
      expect(find.text(l10n.profileHelp), findsOneWidget);
      expect(find.text(l10n.profileTerms), findsOneWidget);
      expect(find.text(l10n.profileBusinessTitle), findsOneWidget);
    });

    testWidgets('opens the sign-in from the invitation', (tester) async {
      await tester.pumpRouted(_page);

      await tapText(tester, l10n.signInOrCreate);

      expect(routeShown('sign-in'), findsOneWidget);
    });
  });

  testWidgets('offers a retry when it fails', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const ProfileState.failure(ServerFailure()));
    await tester.pumpRouted(_page);

    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);
  });

  testWidgets('every topic has a placeholder with its name', (tester) async {
    final titles = {
      ProfileTopic.help: l10n.profileHelp,
      ProfileTopic.legal: l10n.profileTerms,
      ProfileTopic.terms: l10n.legalTerms,
      ProfileTopic.privacyPolicy: l10n.legalPrivacy,
      ProfileTopic.business: l10n.profileBusinessName,
      ProfileTopic.dataExport: l10n.privacyExportTitle,
      ProfileTopic.locationPermission: l10n.privacyLocationTitle,
      ProfileTopic.photosPermission: l10n.privacyPhotosTitle,
      ProfileTopic.changePhoto: l10n.accountChangePhoto,
    };
    expect(titles.keys, ProfileTopic.values);
    for (final MapEntry(key: topic, value: title) in titles.entries) {
      await tester.pumpApp(ProfileTopicView(topic: topic));

      expect(find.text(title), findsOneWidget, reason: topic.name);
      expect(find.text(l10n.comingSoonTitle), findsOneWidget);
    }
  });
}
