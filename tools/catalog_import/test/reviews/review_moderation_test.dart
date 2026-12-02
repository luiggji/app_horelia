import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

const _path = '0b9f6a7e-3c1d-4e2f-9a8b-7c6d5e4f3a2b.jpg';
const _small = '0b9f6a7e-3c1d-4e2f-9a8b-7c6d5e4f3a2b.sm.jpg';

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

  group('reports', () {
    test('passes the status and reads a list', () async {
      gateway.functions['admin_list_review_reports'] = (_) => [
        {'id': 'r1'},
      ];
      final reports = await moderation.reports('upheld');
      expectCall(gateway.calls.single, 'admin_list_review_reports', {
        'p_status': 'upheld',
      });
      expect(reports.single['id'], 'r1');
    });

    test('reads an object with reports, and nothing as empty', () async {
      gateway.functions['admin_list_review_reports'] = (_) => {
        'reports': [
          {'id': 'r2'},
        ],
      };
      expect((await moderation.reports('open')).single['id'], 'r2');
      gateway.functions['admin_list_review_reports'] = (_) => null;
      expect(await moderation.reports('open'), isEmpty);
    });
  });

  test('takeDownReview and dismiss send the trimmed reason', () async {
    await moderation.takeDownReview('v1', '  Xinga a profissional  ');
    await moderation.dismiss('r1', 'Crítica sem ofensa');
    expect(gateway.calls, hasLength(2));
    expectCall(gateway.calls.first, 'admin_take_down_review', {
      'p_review_id': 'v1',
      'p_reason': 'Xinga a profissional',
    });
    expectCall(gateway.calls.last, 'admin_dismiss_review_report', {
      'p_report_id': 'r1',
      'p_reason': 'Crítica sem ofensa',
    });
  });

  test('a short reason never reaches the database', () async {
    await expectLater(
      moderation.takeDownReview('v1', 'curto'),
      throwsA(isA<ReasonError>()),
    );
    expect(gateway.calls, isEmpty);
  });

  test('restoreReview returns the status the database gives', () async {
    gateway.functions['admin_restore_review'] = (_) => {'status': 'replaced'};
    expect(await moderation.restoreReview('v1'), 'replaced');
    gateway.functions['admin_restore_review'] = (_) => null;
    expect(await moderation.restoreReview('v1'), isNull);
  });

  group('photos', () {
    setUp(() {
      gateway.functions['admin_take_down_review_photo'] = (_) => {
        'path': _path,
      };
      gateway.functions['admin_restore_review_photo'] = (_) => {
        'photo': {'id': 'p1', 'path': _path},
      };
    });

    test('takedown moves both versions to review-held', () async {
      gateway.files[reviewMediaBucket]!.addAll({
        _path: fakePhoto('1').large,
        _small: fakePhoto('1').small,
      });
      expect(
        await moderation.takeDownPhoto('p1', 'Rosto de outra pessoa'),
        _path,
      );
      expect(gateway.calls.single.$2, {
        'p_photo_id': 'p1',
        'p_reason': 'Rosto de outra pessoa',
      });
      expect(gateway.files[reviewMediaBucket], isEmpty);
      expect(
        gateway.files[reviewHeldBucket]!.keys,
        unorderedEquals([_path, _small]),
      );
    });

    test('restore moves both versions back to review-media', () async {
      gateway.files[reviewHeldBucket]!.addAll({
        _path: fakePhoto('1').large,
        _small: fakePhoto('1').small,
      });
      expect(await moderation.restorePhoto('p1'), _path);
      expect(gateway.files[reviewHeldBucket], isEmpty);
      expect(
        gateway.files[reviewMediaBucket]!.keys,
        unorderedEquals([_path, _small]),
      );
    });

    test('a photo already moved is fine', () async {
      gateway.files[reviewHeldBucket]!.addAll({
        _path: fakePhoto('1').large,
        _small: fakePhoto('1').small,
      });
      await moderation.takeDownPhoto('p1', 'Rosto de outra pessoa');
      expect(gateway.files[reviewHeldBucket]!.keys, hasLength(2));
      expect(gateway.uploads, isEmpty);
    });

    test('a half-moved photo finishes the move', () async {
      gateway.files[reviewMediaBucket]![_small] = fakePhoto('1').small;
      gateway.files[reviewHeldBucket]![_path] = fakePhoto('1').large;
      await moderation.takeDownPhoto('p1', 'Rosto de outra pessoa');
      expect(gateway.files[reviewMediaBucket], isEmpty);
      expect(gateway.files[reviewHeldBucket]!.keys, hasLength(2));
    });

    test('an answer without a valid path moves nothing', () async {
      gateway.files[reviewMediaBucket]![_path] = fakePhoto('1').large;
      for (final answer in <Object?>[
        null,
        {'path': '../catalog/x.jpg'},
        {'path': 'e1/$_path'},
      ]) {
        gateway.functions['admin_take_down_review_photo'] = (_) => answer;
        await expectLater(
          moderation.takeDownPhoto('p1', 'Rosto de outra pessoa'),
          throwsA(
            isA<RemoteError>().having(
              (e) => e.code,
              'code',
              'photo_path_missing',
            ),
          ),
        );
      }
      expect(gateway.files[reviewMediaBucket]!.keys, [_path]);
      expect(gateway.removed, isEmpty);
    });
  });
}

/// [call] is the function [name] with [params] (records compare maps by
/// identity, so each part is checked on its own).
void expectCall(
  (String, Map<String, Object?>) call,
  String name,
  Map<String, Object?> params,
) {
  expect(call.$1, name);
  expect(call.$2, params);
}
