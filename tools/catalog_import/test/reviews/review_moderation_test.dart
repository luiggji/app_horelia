import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';
import '../support/review_answers.dart';

void main() {
  late FakeGateway gateway;
  late ReviewModeration moderation;

  setUp(() {
    gateway = FakeGateway();
    moderation = ReviewModeration(gateway);
  });

  group('checkDecisionReason', () {
    test('trims and accepts 10 to 300 characters', () {
      expect(
        checkDecisionReason('  Ofensa à profissional  '),
        'Ofensa à profissional',
      );
      expect(checkDecisionReason('a' * 300), hasLength(300));
    });

    test('refuses a short or a long reason', () {
      expect(
        () => checkDecisionReason(' curto    '),
        throwsA(
          isA<ReasonError>().having((e) => e.code, 'code', 'reason_too_short'),
        ),
      );
      expect(
        () => checkDecisionReason('a' * 301),
        throwsA(
          isA<ReasonError>().having((e) => e.code, 'code', 'reason_too_long'),
        ),
      );
    });
  });

  test('counts characters as the database does, not UTF-16 units', () {
    // char_length in Postgres counts code points; an emoji is one character
    // there and two UTF-16 units in Dart.
    expect(checkDecisionReason('💅' * 300), '💅' * 300);
    expect(checkDecisionReason('Ótima! 💅🏽✨'), 'Ótima! 💅🏽✨');
    expect(
      () => checkDecisionReason('💅' * 301),
      throwsA(
        isA<ReasonError>().having((e) => e.code, 'code', 'reason_too_long'),
      ),
    );
    expect(
      () => checkDecisionReason('💅' * 9),
      throwsA(
        isA<ReasonError>().having((e) => e.code, 'code', 'reason_too_short'),
      ),
    );
  });

  group('reasons', () {
    test('every reason of US-076 has a label', () {
      expect(reportReasonLabels.keys, [
        'offensive',
        'personal_data',
        'advertising',
        'inappropriate_photo',
        'wrong_place',
        'other',
      ]);
    });

    test('the system reason reads as the system entry', () {
      expect(reportReasonLabel('offensive'), 'ofensa');
      expect(reportReasonLabel(systemReportReason), contains('sistema'));
      expect(reportReasonLabel('unknown'), 'unknown');
    });
  });

  group('reports', () {
    test('passes the status and reads salon and system entries', () async {
      gateway.functions['admin_list_review_reports'] = (_) =>
          adminFixture('admin_list_review_reports');
      final reports = await moderation.reports('open');
      expectCall(gateway.calls.single, 'admin_list_review_reports', {
        'p_status': 'open',
      });
      expect(reports.map((r) => r.source), ['salon', 'system']);
      expect(reports.first.bySystem, isFalse);
      expect(reports.last.bySystem, isTrue);
      expect(reports.last.reason, systemReportReason);
      expect(reports.first.establishmentSlug, 'studio-bela-flor');
      final photos = reports.first.review!.photos;
      expect(photos.first.path, endsWith('a1.jpg'));
      expect(photos.first.smallPath, endsWith('a1.sm.jpg'));
      expect(photos.map((p) => p.takenDown), [false, true]);
    });

    test('an empty list is empty, another shape is refused', () async {
      gateway.functions['admin_list_review_reports'] = (_) => <Object?>[];
      expect(await moderation.reports('upheld'), isEmpty);
      gateway.functions['admin_list_review_reports'] = (_) => {
        'reports': <Object?>[],
      };
      await expectLater(
        moderation.reports('open'),
        throwsA(
          isA<RemoteError>().having((e) => e.code, 'code', 'unexpected_answer'),
        ),
      );
    });

    test('an unknown source is refused', () async {
      final report = copyOf(
        (adminFixture('admin_list_review_reports')! as List).first,
      )..['source'] = 'admin';
      gateway.functions['admin_list_review_reports'] = (_) => [report];
      await expectLater(
        moderation.reports('open'),
        throwsA(isA<RemoteError>()),
      );
    });
  });

  test('takeDownReview and dismiss send the trimmed reason', () async {
    gateway.functions['admin_take_down_review'] = (_) =>
        takenDownReview('Xinga a profissional');
    gateway.functions['admin_dismiss_review_report'] = (_) =>
        adminFixture('admin_dismiss_review_report');
    final decision = await moderation.takeDownReview(
      'v1',
      '  Xinga a profissional  ',
    );
    final dismissed = await moderation.dismiss('r1', 'Crítica sem ofensa');
    expect(gateway.calls, hasLength(2));
    expectCall(gateway.calls.first, 'admin_take_down_review', {
      'p_review_id': 'v1',
      'p_reason': 'Xinga a profissional',
    });
    expectCall(gateway.calls.last, 'admin_dismiss_review_report', {
      'p_report_id': 'r1',
      'p_reason': 'Crítica sem ofensa',
    });
    expect(decision.status, 'taken_down');
    expect(decision.takenDownReason, 'Xinga a profissional');
    expect(decision.reportStatus, 'upheld');
    expect(dismissed.status, 'dismissed');
    expect(dismissed.bySystem, isFalse);
  });

  test('dismissing the system entry says so', () async {
    final answer = copyOf(adminFixture('admin_dismiss_review_report'));
    (answer['report'] as Map)['reason'] = systemReportReason;
    gateway.functions['admin_dismiss_review_report'] = (_) => answer;
    expect(
      (await moderation.dismiss('r2', 'Falta corrigida')).bySystem,
      isTrue,
    );
  });

  test('a short reason never reaches the database', () async {
    await expectLater(
      moderation.takeDownReview('v1', 'curto'),
      throwsA(isA<ReasonError>()),
    );
    expect(gateway.calls, isEmpty);
  });

  test('restoreReview reads the status and the reply', () async {
    gateway.functions['admin_restore_review'] = (_) =>
        restoredReview('replaced');
    final decision = await moderation.restoreReview('v1');
    expect(decision.status, 'replaced');
    expect(decision.takenDownReason, isNull);
    expect(decision.replyPublic, isNull);

    final withReply = restoredReview('published')
      ..['reply'] = {
        'body': 'Obrigada!',
        'updated_at': '2026-12-02T10:00:00+00:00',
        'edited': false,
        'public': false,
        'not_public_reason': 'author_account_deleted',
      };
    gateway.functions['admin_restore_review'] = (_) => withReply;
    final back = await moderation.restoreReview('v1');
    expect(back.replyPublic, isFalse);
    expect(back.replyNotPublicReason, 'author_account_deleted');
  });

  group('photos', () {
    test('takedown and restore read the answer and move nothing', () async {
      gateway.functions['admin_take_down_review_photo'] = (_) =>
          adminFixture('admin_take_down_review_photo');
      gateway.functions['admin_restore_review_photo'] = (_) =>
          adminFixture('admin_restore_review_photo');
      final down = await moderation.takeDownPhoto(
        'p1',
        'Rosto de outra cliente',
      );
      expectCall(gateway.calls.single, 'admin_take_down_review_photo', {
        'p_photo_id': 'p1',
        'p_reason': 'Rosto de outra cliente',
      });
      expect(down.takenDown, isTrue);
      expect(down.smallPath, endsWith('.sm.jpg'));
      final back = await moderation.restorePhoto('p1');
      expectCall(gateway.calls.last, 'admin_restore_review_photo', {
        'p_photo_id': 'p1',
      });
      expect(back.takenDown, isFalse);
      expect(gateway.uploads, isEmpty);
      expect(gateway.removed, isEmpty);
    });

    test('an answer without the paths is refused', () async {
      gateway.functions['admin_take_down_review_photo'] = (_) => {
        'id': 'p1',
        'path': 'x.jpg',
        'taken_down': true,
      };
      await expectLater(
        moderation.takeDownPhoto('p1', 'Rosto de outra cliente'),
        throwsA(isA<RemoteError>()),
      );
    });
  });
}

/// [call] is the function [name] with [params].
void expectCall(
  (String, Map<String, Object?>) call,
  String name,
  Map<String, Object?> params,
) {
  expect(call.$1, name);
  expect(call.$2, params);
}
