import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/review_answers.dart';

/// The tool against the contract of spec 007 as the database landed: the
/// example answers of `supabase/tests/fixtures/rpc/`, the enums of the
/// migrations and the admin examples kept next to the tests.
void main() {
  group('enums of the migrations', () {
    final types = migration('20261202120000_add_review_types.sql');

    List<String> values(String type) {
      final match = RegExp('create type public\\.$type as enum \\(([^)]*)\\)')
          .firstMatch(types);
      expect(match, isNotNull, reason: type);
      return RegExp("'([a-z_]+)'")
          .allMatches(match!.group(1)!)
          .map((m) => m.group(1)!)
          .toList();
    }

    test('the reasons are the six of US-076 and the system one', () {
      expect(values('review_report_reason'), [
        ...reportReasonLabels.keys,
        systemReportReason,
      ]);
    });

    test('the statuses of a request', () {
      expect(values('review_report_status'), reportStatuses);
    });
  });

  group('the salon shape the admin decisions answer', () {
    final reviews = salonReviews();

    test('every review of list_salon_reviews reads as a decision', () {
      expect(reviews, isNotEmpty);
      for (final json in reviews) {
        final decision = ReviewDecision.fromJson(json);
        expect(decision.id, json['id']);
        expect(decision.status, json['status']);
        if (decision.status == 'taken_down') {
          expect(decision.takenDownReason, isNotNull);
        }
      }
    });

    test('the photos carry path and small_path', () {
      final photos = [
        for (final r in reviews)
          for (final p in r['photos'] as List) ReviewPhoto.fromJson(p),
      ];
      expect(photos, isNotEmpty);
      for (final photo in photos) {
        expect(photo.path, endsWith('.jpg'));
        expect(photo.smallPath, endsWith('.sm.jpg'));
      }
    });

    test('the reply carries public and not_public_reason', () {
      final replies = [
        for (final r in reviews)
          if (r['reply'] is Map) r['reply'] as Map,
      ];
      expect(replies, isNotEmpty);
      for (final reply in replies) {
        expect(reply.keys, containsAll(['public', 'not_public_reason']));
      }
      final withReply = reviews.firstWhere((r) => r['reply'] is Map);
      expect(ReviewDecision.fromJson(withReply).replyPublic, isTrue);
    });

    test('the request the salon sees is never the system entry', () {
      for (final r in reviews) {
        final report = r['report'];
        if (report is! Map) continue;
        expect(
          report.keys,
          containsAll(['id', 'status', 'reason', 'decision_reason']),
        );
        expect(report['reason'], isNot(systemReportReason));
      }
      final created =
          (rpcFixture('request_review_analysis')! as Map)['report'] as Map;
      expect(reportReasonLabels.keys, contains(created['reason']));
    });
  });

  group('the admin examples follow the migration', () {
    final sql = migration('20261202120500_add_review_replies_and_reports.sql');

    String body(String function) {
      final start = sql.indexOf('create function public.$function(');
      expect(start, isNot(-1), reason: function);
      return sql.substring(start, sql.indexOf(r'$$;', start));
    }

    test('admin_list_review_reports', () {
      final source = body('admin_list_review_reports');
      final list = adminFixture('admin_list_review_reports')! as List;
      for (final item in list) {
        for (final key in (item as Map).keys) {
          expect(source, contains("'$key'"), reason: key as String);
        }
        expect(ReviewReport.fromJson(item).id, item['id']);
      }
      expect(source, contains("then 'system' else 'salon'"));
      expect(
        list.map((r) => (r as Map)['source']),
        containsAll(['salon', 'system']),
      );
    });

    test('the photo functions', () {
      for (final name in [
        'admin_take_down_review_photo',
        'admin_restore_review_photo',
      ]) {
        final source = body(name);
        final json = adminFixture(name)! as Map;
        for (final key in json.keys) {
          expect(source, contains("'$key'"), reason: '$name.$key');
        }
        expect(ReviewPhoto.fromJson(json).id, json['id']);
      }
    });

    test('admin_dismiss_review_report', () {
      final source = body('admin_dismiss_review_report');
      final json = adminFixture('admin_dismiss_review_report')! as Map;
      for (final key in (json['report'] as Map).keys) {
        expect(source, contains("'$key'"), reason: key as String);
      }
      expect(DismissedReport.fromJson(json).status, 'dismissed');
    });

    test('takedown and restore of a review answer the salon shape', () {
      for (final name in ['admin_take_down_review', 'admin_restore_review']) {
        expect(
          body(name),
          contains("return private.review_json(v_review, 'salon')"),
          reason: name,
        );
      }
    });

    test('every refusal the admin functions raise has a message', () {
      final raised = {
        for (final name in [
          'admin_take_down_review',
          'admin_restore_review',
          'admin_take_down_review_photo',
          'admin_restore_review_photo',
          'admin_dismiss_review_report',
        ])
          ...RegExp("raise exception '([a-z_]+)'")
              .allMatches(body(name))
              .map((m) => m.group(1)!),
      };
      expect(raised, isNotEmpty);
      expect(reviewRefusals.keys, containsAll(raised));
      expect(
        reviewRefusals.keys,
        containsAll(['report_already_decided', 'invalid_request']),
      );
    });
  });

  group('the admin examples the database generates', () {
    // Generated from the review follow-ups of spec 007 on; until those are
    // on main, each test is skipped and the hand-written examples above
    // stand in.
    String? skip(String name) => generatedRpcFixture(name) == null
        ? 'supabase/tests/fixtures/rpc/$name.json not generated yet'
        : null;

    test('admin_list_review_reports', () {
      final list = generatedRpcFixture('admin_list_review_reports')! as List;
      expect(list, isNotEmpty);
      for (final item in list.cast<Map<String, dynamic>>()) {
        final report = ReviewReport.fromJson(item);
        expect(report.id, item['id']);
        expect(report.bySystem, item['source'] == 'system');
        final review = item['review'] as Map?;
        expect(report.review?.id, review?['id']);
        expect(
          report.review?.photos.length,
          (review?['photos'] as List?)?.length,
        );
      }
    }, skip: skip('admin_list_review_reports'));

    for (final name in ['admin_take_down_review', 'admin_restore_review']) {
      test(name, () {
        final json = generatedRpcFixture(name)! as Map<String, dynamic>;
        final decision = ReviewDecision.fromJson(json);
        expect(decision.id, json['id']);
        expect(decision.status, json['status']);
        expect(decision.reportId, (json['report'] as Map?)?['id']);
        if (name == 'admin_take_down_review') {
          expect(decision.status, 'taken_down');
          expect(decision.takenDownReason, json['taken_down_reason']);
        }
      }, skip: skip(name));
    }

    for (final name in [
      'admin_take_down_review_photo',
      'admin_restore_review_photo',
    ]) {
      test(name, () {
        final json = generatedRpcFixture(name)! as Map<String, dynamic>;
        final photo = ReviewPhoto.fromJson(json);
        expect(photo.id, json['id']);
        expect(photo.path, json['path']);
        expect(photo.smallPath, json['small_path']);
        expect(photo.takenDown, json['taken_down']);
      }, skip: skip(name));
    }

    test('admin_dismiss_review_report', () {
      final json =
          generatedRpcFixture('admin_dismiss_review_report')!
              as Map<String, dynamic>;
      final dismissed = DismissedReport.fromJson(json);
      expect(dismissed.id, (json['report'] as Map)['id']);
      expect(dismissed.status, 'dismissed');
    }, skip: skip('admin_dismiss_review_report'));

    test('the refusal reason_too_long has a message', () {
      final json =
          generatedRpcFixture('admin_take_down_review.refusal.reason_too_long')!
              as Map;
      expect(reviewRefusals, contains(json['message']));
    }, skip: skip('admin_take_down_review.refusal.reason_too_long'));
  });
}
