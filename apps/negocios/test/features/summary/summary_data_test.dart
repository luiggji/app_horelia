import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/summary/data/mappers/summary_mapper.dart';
import 'package:horelia_negocios/features/summary/data/repositories/supabase_summary_repository.dart';
import 'package:horelia_negocios/features/summary/data/services/summary_service.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';
import 'package:horelia_negocios/features/summary/summary_di.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/trial_feed.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements SummaryRepository;

// Spec 010, T085: the summary read from `get_salon_summary` (FR-031 to
// FR-035) and the trial of the banner (FR-033).
void main() {
  setUpAll(() => registerFallbackValue(const SummaryMonth(2026, 1)));

  group('SummaryMapper', () {
    test('in the trial: the trial, no limit, and the numbers', () {
      final summary = SummaryMapper.fromJson({
        'plan': {'code': 'flor', 'name': 'Flor', 'max_active_staff': 3},
        'active_staff': 4,
        'over_limit': true,
        'trial': {
          'starts_on': '2026-12-01',
          'ends_on': '2026-12-31',
          'days_left': 3,
          'ending_soon': true,
          'ended': false,
          'activated': false,
        },
        'metrics': {
          'booked': 40,
          'completed': 22.0,
          'no_show': 2,
          'cancelled_by_client': 5,
          'cancelled_late': 2,
          'cancelled_by_establishment': 1,
          'no_show_rate': '0.0833',
          'late_cancel_rate': 0.05,
        },
      });
      expect(summary.plan, isNull, reason: 'not activated yet');
      expect(
        summary.trial,
        SummaryTrial(
          daysLeft: 3,
          endsOn: DateTime.utc(2026, 12, 31),
          endingSoon: true,
        ),
      );
      expect(summary.activeStaff, 4);
      expect(summary.overLimit, isTrue);
      expect(
        summary.numbers,
        const MonthNumbers(
          booked: 40,
          completed: 22,
          noShow: 2,
          cancelledByClient: 5,
          cancelledLate: 2,
          cancelledBySalon: 1,
          noShowRate: 0.0833,
          lateCancelRate: 0.05,
        ),
      );
      expect(summary.hashCode, isNot(0));
    });

    test('activated by Horélia: the plan and its limit, no trial', () {
      final summary = SummaryMapper.fromJson({
        'plan': {'code': 'flor', 'name': 'Flor', 'max_active_staff': 3},
        'active_staff': 3,
        'over_limit': false,
        'trial': {
          'starts_on': '2026-12-01',
          'ends_on': '2026-12-31',
          'days_left': 0,
          'ending_soon': false,
          'ended': true,
          'activated': true,
        },
      });
      expect(summary.plan, const SummaryPlan(name: 'Flor', staffLimit: 3));
      expect(summary.trial, isNull);
    });

    test('nothing in the answer reads as no plan, no trial and zeros', () {
      final summary = SummaryMapper.fromJson(null);
      expect(summary.plan, isNull);
      expect(summary.trial, isNull);
      expect(summary.activeStaff, 0);
      expect(summary.numbers, const MonthNumbers());
      expect(summary.numbers.noShowRate, isNull);
      expect(
        SummaryMapper.fromJson({
          'trial': {'ends_on': 'never'},
        }).trial,
        isNull,
      );
    });
  });

  group('SummaryMonth', () {
    test('parses YYYY-MM and refuses anything else', () {
      expect(SummaryMonth.tryParse('2026-12'), const SummaryMonth(2026, 12));
      expect(SummaryMonth.tryParse('2026-13'), isNull);
      expect(SummaryMonth.tryParse('2026-00'), isNull);
      expect(SummaryMonth.tryParse('dezembro'), isNull);
      expect(SummaryMonth.tryParse(null), isNull);
    });

    test('walks across the years and compares', () {
      const january = SummaryMonth(2027, 1);
      expect(january.previous, const SummaryMonth(2026, 12));
      expect(const SummaryMonth(2026, 12).next, january);
      expect(january.toIso(), '2027-01');
      expect(january.compareTo(january.previous), greaterThan(0));
      expect(january.previous.compareTo(january), lessThan(0));
    });

    test('the current month is the salon calendar, not UTC', () {
      // 01/12 at 01:00 UTC is still 30/11 in São Paulo.
      expect(
        currentSummaryMonth(FixedClock(DateTime.utc(2026, 12, 1, 1))),
        const SummaryMonth(2026, 11),
      );
    });
  });

  group('the demonstration and the repository', () {
    final repository = SupabaseSummaryRepository(
      DemoSummaryService(clock: FixedClock(DateTime.utc(2026, 12, 11, 15))),
    );

    test('Bela Flor in its trial, with the numbers of the board', () async {
      final result = await repository.get(
        DemoIds.belaFlor,
        const SummaryMonth(2026, 12),
      );
      final summary = result.valueOrNull!;
      expect(summary.plan, isNull);
      expect(summary.trial!.daysLeft, 20);
      expect(summary.trial!.endingSoon, isFalse);
      expect(summary.numbers.booked, 40);
      final before = await repository.get(
        DemoIds.belaFlor,
        const SummaryMonth(2026, 11),
      );
      expect(before.valueOrNull!.numbers.noShowRate, isNull);
    });

    test('another salon is refused, and so is a month out of range', () async {
      final other = await repository.get(
        DemoIds.primavera,
        const SummaryMonth(2026, 12),
      );
      expect((other as Failure).failure, isA<PermissionFailure>());
      final old = await repository.get(
        DemoIds.belaFlor,
        const SummaryMonth(2025, 12),
      );
      expect(
        (old as Failure).failure,
        isA<ConflictFailure>().having(
          (failure) => failure.code,
          'code',
          ConflictCodes.invalidMonth,
        ),
      );
    });
  });

  group('TrialFeed', () {
    late _MockRepository repository;
    late MemoryBrowser browser;
    late FixedClock clock;

    SalonSummary summary({SummaryTrial? trial, SummaryPlan? plan}) =>
        SalonSummary(
          plan: plan,
          trial: trial,
          activeStaff: 2,
          numbers: const MonthNumbers(),
        );

    setUp(() {
      repository = _MockRepository();
      browser = MemoryBrowser();
      clock = FixedClock(DateTime.utc(2026, 12, 27, 15));
    });

    Future<TrialFeed> feedWith(SalonSummary value) async {
      when(() => repository.get(any(), any()))
          .thenAnswer((_) async => Success(value));
      final feed = TrialFeed(repository, browser: browser, clock: clock);
      addTearDown(feed.dispose);
      expect(feed.trialOf('a'), isNull);
      await Future<void>.delayed(Duration.zero);
      return feed;
    }

    test('7 days or less: warns, and closes for today only', () async {
      final trial = SummaryTrial(
        daysLeft: 4,
        endsOn: DateTime.utc(2026, 12, 31),
        endingSoon: true,
      );
      final feed = await feedWith(summary(trial: trial));
      expect(feed.trialOf('a'), trial);
      var told = 0;
      feed
        ..addListener(() => told++)
        ..dismiss('a');
      expect(told, 1);
      expect(feed.trialOf('a'), isNull);
      // The next day it comes back.
      clock = FixedClock(DateTime.utc(2026, 12, 28, 15));
      final tomorrow = TrialFeed(repository, browser: browser, clock: clock);
      addTearDown(tomorrow.dispose);
      tomorrow.trialOf('a');
      await Future<void>.delayed(Duration.zero);
      expect(tomorrow.trialOf('a'), trial);
      verify(() => repository.get('a', const SummaryMonth(2026, 12))).called(2);
    });

    test('far from the end, with a plan or refused: no banner', () async {
      final far = SummaryTrial(
        daysLeft: 20,
        endsOn: DateTime.utc(2026, 12, 31),
      );
      expect((await feedWith(summary(trial: far))).trialOf('a'), isNull);
      final ended = SummaryTrial(
        daysLeft: 0,
        endsOn: DateTime.utc(2026, 12, 31),
        ended: true,
      );
      expect(
        (await feedWith(
          summary(
            trial: ended,
            plan: const SummaryPlan(name: 'Flor'),
          ),
        )).trialOf('a'),
        isNull,
      );
      when(() => repository.get(any(), any()))
          .thenAnswer((_) async => const Failure(PermissionFailure()));
      final refused = TrialFeed(repository, browser: browser, clock: clock);
      addTearDown(refused.dispose);
      refused.trialOf('a');
      await Future<void>.delayed(Duration.zero);
      expect(refused.trialOf('a'), isNull);
    });

    test('another person reads it again; an old answer is dropped', () async {
      final trial = SummaryTrial(
        daysLeft: 0,
        endsOn: DateTime.utc(2026, 12, 26),
        ended: true,
      );
      final feed = await feedWith(summary(trial: trial));
      expect(feed.trialOf('a'), trial);
      feed.forget();
      expect(feed.trialOf('a'), isNull);
      feed.forget();
      await Future<void>.delayed(Duration.zero);
      expect(feed.trialOf('a'), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(feed.trialOf('a'), trial);
    });
  });
}
