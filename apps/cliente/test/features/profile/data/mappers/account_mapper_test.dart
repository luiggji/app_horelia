import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/profile/data/mappers/account_mapper.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helpers/fake_account_services.dart';
import '../../../../helpers/fake_supabase.dart';

void main() {
  group('ProfileRowMapper', () {
    test('a complete line is a profile and a filled draft', () {
      expect(ProfileRowMapper.isComplete(completeRow), isTrue);
      expect(
        ProfileRowMapper.toProfile(completeRow)?.phone.formatted,
        '(43) 99999-8888',
      );
      expect(
        ProfileRowMapper.toDraft(completeRow),
        const ClientProfileDraft(name: 'Ana Souza', phone: '(43) 99999-8888'),
      );
    });

    test('a missing line, a single word or no mobile is not complete', () {
      for (final row in <Map<String, dynamic>?>[
        null,
        {'full_name': 'Ana', 'phone_e164': '+5543999998888'},
        {'full_name': 'Ana Souza', 'phone_e164': null},
        {'full_name': 7, 'phone_e164': '+55'},
      ]) {
        expect(ProfileRowMapper.isComplete(row), isFalse, reason: '$row');
      }
      expect(ProfileRowMapper.toDraft(null), ClientProfileDraft.empty);
      expect(
        ProfileRowMapper.toDraft({'full_name': 'Ana', 'phone_e164': '+55'}),
        const ClientProfileDraft(name: 'Ana'),
      );
    });
  });

  group('AccountMapper', () {
    test('reads the ways in from the identities', () {
      final user = User.fromJson(
        userJson(providers: ['email', 'google', 'apple', 'github']),
      )!;

      expect(AccountMapper.signInMethodsOf(user), {
        SignInMethod.emailCode,
        SignInMethod.google,
        SignInMethod.apple,
      });
    });

    test('without identities, the providers of the metadata', () {
      final json = userJson(providers: ['google'])..remove('identities');

      expect(AccountMapper.signInMethodsOf(User.fromJson(json)!), {
        SignInMethod.google,
      });
    });

    test('an account only with a complete sign-up', () {
      final user = User.fromJson(userJson())!;

      expect(AccountMapper.toAccount(completeRow, user)?.email, fakeEmail);
      expect(AccountMapper.toAccount({'full_name': 'Ana'}, user), isNull);
    });

    test('reads the summary as an object or a single row', () {
      const json = {
        'first_name': 'Ana',
        'upcoming_appointments': 2,
        'blocking_establishments': [' Studio Bela ', '', 3],
        'drafts_to_close': ['Rascunho'],
        'push_devices': 2,
        'live_reviews': 3,
        'review_photos': 1,
      };
      const expected = AccountDeletionSummary(
        firstName: 'Ana',
        upcomingAppointments: 2,
        email: fakeEmail,
        blockingEstablishments: ['Studio Bela'],
        draftsToClose: ['Rascunho'],
        pushDevices: 2,
        liveReviews: 3,
        reviewPhotos: 1,
      );

      expect(AccountMapper.deletionSummaryOf(json, email: fakeEmail), expected);
      expect(
        AccountMapper.deletionSummaryOf([json], email: fakeEmail),
        expected,
      );
      expect(
        AccountMapper.deletionSummaryOf(<String, dynamic>{}, email: fakeEmail),
        const AccountDeletionSummary(
          firstName: '',
          upcomingAppointments: 0,
          email: fakeEmail,
        ),
      );
      expect(
        () => AccountMapper.deletionSummaryOf(null, email: fakeEmail),
        throwsFormatException,
      );
      // Spec 006: a count that is not a positive number is none.
      for (final count in [null, -1, 'dois']) {
        expect(
          AccountMapper.deletionSummaryOf({
            'push_devices': count,
          }, email: fakeEmail).pushDevices,
          0,
        );
        // Spec 007: and so are the counts of the reviews.
        final summary = AccountMapper.deletionSummaryOf({
          'live_reviews': count,
          'review_photos': count,
        }, email: fakeEmail);
        expect((summary.liveReviews, summary.reviewPhotos), (0, 0));
      }
    });

    test('reads the copy request in UTC, as an object or a row', () {
      const json = {'requested_at': '2026-11-24T09:00:00-03:00'};
      final expected = DataCopyRequest(
        requestedAt: DateTime.utc(2026, 11, 24, 12),
      );

      expect(AccountMapper.dataCopyRequestOf(json), expected);
      expect(AccountMapper.dataCopyRequestOf([json]), expected);
      expect(AccountMapper.dataCopyRequestOf(json).requestedAt.isUtc, isTrue);
      expect(
        () => AccountMapper.dataCopyRequestOf(null),
        throwsFormatException,
      );
    });
  });
}
