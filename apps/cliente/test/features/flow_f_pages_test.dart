import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';
import 'package:horelia_cliente/features/favorites/ui/views/favorites_view.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_view_model.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notification_preferences_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_confirmation_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_state.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/profile_view_model.dart';
import 'package:horelia_cliente/features/profile/ui/views/account_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/delete_account_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/privacy_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_view.dart';
import 'package:horelia_cliente/features/profile/ui/widgets/delete_confirmation_sheet.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/flow_f_fixtures.dart';
import '../helpers/page_golden.dart';
import '../helpers/pump_app.dart';

class _Favorites extends MockCubit<FavoritesState>
    implements FavoritesViewModel;

class _Notifications extends MockCubit<NotificationsState>
    implements NotificationsViewModel;

class _Preferences extends MockCubit<NotificationPreferencesState>
    implements NotificationPreferencesViewModel;

class _Profile extends MockCubit<ProfileState> implements ProfileViewModel;

class _Account extends MockCubit<AccountState> implements AccountViewModel;

class _Privacy extends MockCubit<PrivacyState> implements PrivacyViewModel;

class _DeleteAccount extends MockCubit<DeleteAccountState>
    implements DeleteAccountViewModel;

class _DeleteConfirmation extends MockCubit<DeleteConfirmationState>
    implements DeleteConfirmationViewModel;

/// 10:00 of a Friday in Santo Antônio da Platina.
final Clock _clock = FixedClock(nowUtc);

C _showing<C extends MockCubit<Object?>>(C cubit, Object? state) {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit;
}

Widget _provide<C extends Cubit<Object?>>(Object cubit, Widget child) =>
    BlocProvider<C>.value(value: cubit as C, child: child);

/// [sheet] at the bottom of a darkened screen, as the sheet shows it.
Widget _sheet(Widget sheet) => Scaffold(
  backgroundColor: HoreliaColors.light.scrim,
  body: Align(alignment: Alignment.bottomCenter, child: sheet),
);

Finder get _editable => find.byType(EditableText);

/// [child] above the bottom bar, as a tab of the app.
Widget _tab(AppTab tab, Widget child) => Scaffold(
  body: child,
  bottomNavigationBar: HBottomNavBar(
    items: [
      for (final item in AppTab.values)
        HNavItem(icon: item.icon, label: item.label(l10n)),
    ],
    currentIndex: tab.index,
    onSelected: (_) {},
  ),
);

/// The pages of flow F (CLI-50, CLI-51 and CLI-60 to CLI-64), compared side
/// by side with `node tools/design/render_v2.cjs V2-CLI-5` and `V2-CLI-6`
/// (spec 002, T045).
/// Spec 007: with reviews on the air, some with photos.
const AccountDeletionSummary _marinaWithReviews = AccountDeletionSummary(
  firstName: 'Marina',
  upcomingAppointments: 2,
  email: 'marina@email.com',
  liveReviews: 3,
  reviewPhotos: 2,
);

void main() {
  Widget favorites(FavoritesState state) => _tab(
    AppTab.favorites,
    _provide<FavoritesViewModel>(
      _showing(_Favorites(), state),
      FavoritesContent(clock: _clock),
    ),
  );

  Widget notificationsPage(NotificationsState state) =>
      _provide<NotificationsViewModel>(
        _showing(_Notifications(), state),
        NotificationsContent(clock: _clock),
      );

  Widget confirmation(DeleteConfirmationState state) => _sheet(
    _provide<DeleteConfirmationViewModel>(
      _showing(_DeleteConfirmation(), state),
      const DeleteConfirmationSheet(summary: marinaDeletion),
    ),
  );

  Widget profile(ProfileState state) => _tab(
    AppTab.profile,
    _provide<ProfileViewModel>(
      _showing(_Profile(), state),
      const ProfileContent(version: '1.0'),
    ),
  );

  group('flow F pages', () {
    pageGolden(
      'cli_50_favorites',
      // Also on small and large Android phones, with 1.3× text.
      devices: true,
      page: () => favorites(
        FavoritesState.success(places: savedPlaces, total: savedPlaces.length),
      ),
    );
    pageGolden(
      'cli_50_favorites_empty',
      page: () => favorites(const FavoritesState.empty()),
    );
    pageGolden(
      'cli_50_favorites_guest',
      page: () => favorites(const FavoritesState.guest()),
    );

    pageGolden(
      'cli_51_notifications',
      page: () => notificationsPage(NotificationsState.success(notifications)),
    );
    pageGolden(
      'cli_51_notifications_empty',
      page: () => notificationsPage(const NotificationsState.empty()),
    );

    pageGolden(
      'cli_60_profile',
      page: () => profile(ProfileState.success(marina)),
    );
    pageGolden(
      'cli_60_profile_guest',
      page: () => profile(const ProfileState.guest()),
    );

    pageGolden(
      'cli_61_account',
      page: () => _provide<AccountViewModel>(
        _showing(_Account(), AccountState.form(marina)),
        const AccountContent(),
      ),
    );

    pageGolden(
      'cli_62_notification_preferences',
      page: () => _provide<NotificationPreferencesViewModel>(
        _showing(
          _Preferences(),
          // Spec 006: push and e-mail turned on by Horélia, allowed here.
          const NotificationPreferencesState.success(
            NotificationPreferences(),
            showsPush: true,
            showsEmail: true,
          ),
        ),
        const NotificationPreferencesContent(),
      ),
    );

    pageGolden(
      'cli_63_privacy',
      page: () => _provide<PrivacyViewModel>(
        _showing(_Privacy(), const PrivacyState.success()),
        const PrivacyContent(),
      ),
    );

    pageGolden(
      'cli_64_delete_account',
      page: () => _provide<DeleteAccountViewModel>(
        _showing(
          _DeleteAccount(),
          const DeleteAccountState.ready(_marinaWithReviews),
        ),
        const DeleteAccountContent(understood: true),
      ),
    );

    // The final sheet of the deletion (FR-028, no board): compared with
    // CLI-64 and with the code screen (CLI-04), whose pieces it reuses.
    pageGolden(
      'cli_64_delete_confirmation',
      page: () => confirmation(
        const DeleteConfirmationState.typing(secondsToResend: 45),
      ),
    );
    pageGolden(
      'cli_64_delete_confirmation_filled',
      page: () => confirmation(
        const DeleteConfirmationState.typing(secondsToResend: 32),
      ),
      before: (tester) async {
        await tester.enterText(_editable, '123456');
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
    pageGolden(
      'cli_64_delete_confirmation_error',
      page: () => confirmation(
        const DeleteConfirmationState.wrongCode(secondsToResend: 0),
      ),
      before: (tester) async {
        await tester.enterText(_editable, '654321');
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
  });

  // The same screens on Android phones, for what sits at the bottom: the
  // tab bar, the save button and the two actions of excluir a conta.
  group('flow F pages on Android', () {
    pageGolden(
      'cli_61_account_android',
      insets: androidInsets,
      page: () => _provide<AccountViewModel>(
        _showing(_Account(), AccountState.form(marina)),
        const AccountContent(),
      ),
    );

    // Edge to edge: the tab bar and the action bar paint down to the edge
    // and keep their content above the system bar, whatever its height.
    for (final (suffix, insets) in [
      ('android', androidInsets),
      ('android_gesture', androidGestureInsets),
      ('android_buttons', androidButtonsInsets),
    ]) {
      pageGolden(
        'cli_60_profile_$suffix',
        insets: insets,
        page: () => profile(ProfileState.success(marina)),
      );
    }

    pageGolden(
      'cli_64_delete_account_android',
      insets: androidInsets,
      page: () => _provide<DeleteAccountViewModel>(
        _showing(
          _DeleteAccount(),
          const DeleteAccountState.ready(_marinaWithReviews),
        ),
        const DeleteAccountContent(understood: true),
      ),
    );

    pageGolden(
      'cli_64_delete_account_android_buttons',
      insets: androidButtonsInsets,
      page: () => _provide<DeleteAccountViewModel>(
        _showing(
          _DeleteAccount(),
          const DeleteAccountState.ready(_marinaWithReviews),
        ),
        const DeleteAccountContent(understood: true),
      ),
    );

    pageGolden(
      'cli_64_delete_account_android_gesture',
      insets: androidGestureInsets,
      page: () => _provide<DeleteAccountViewModel>(
        _showing(
          _DeleteAccount(),
          const DeleteAccountState.ready(_marinaWithReviews),
        ),
        const DeleteAccountContent(understood: true),
      ),
    );
  });
}
