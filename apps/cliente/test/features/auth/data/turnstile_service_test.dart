import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/data/services/turnstile_page.dart';
import 'package:horelia_cliente/features/auth/data/services/turnstile_service.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_core/horelia_core.dart';

class _FakePage implements TurnstilePage {
  final StreamController<String> controller =
      StreamController<String>.broadcast(sync: true);
  final List<String> calls = [];
  bool failToOpen = false;

  @override
  Stream<String> get messages => controller.stream;

  @override
  Future<void> open(Uri page) async {
    calls.add('open $page');
    if (failToOpen) throw StateError('no web view');
  }

  @override
  Future<void> close() async => calls.add('close');

  void say(String message) => controller.add(message);
}

final Uri _page = Uri.parse(
  'https://negocios.horelia.test/turnstile.html?sitekey=1x00000000000000000000AA',
);

void main() {
  late _FakePage page;

  setUp(() => page = _FakePage());

  TurnstileService build({Uri? at}) =>
      TurnstileService(page: at ?? _page, view: page);

  test('off without the page: no token, nothing opened', () async {
    final check = TurnstileService(page: null, view: page);

    expect(check.enabled, isFalse);
    expect(await check.token(), const Success<String?>(null));
    expect(page.calls, isEmpty);
  });

  test('the token of the page, out of sight; the page goes after', () async {
    final check = build();
    final stages = <EntryCheckStage>[];
    check.stages.listen(stages.add);

    final token = check.token();
    expect(check.stage, EntryCheckStage.invisible);
    await pumpEventQueue();
    page.say('{"token":"XXXX.DUMMY.TOKEN.XXXX"}');

    expect(await token, const Success<String?>('XXXX.DUMMY.TOKEN.XXXX'));
    expect(stages, [EntryCheckStage.invisible, EntryCheckStage.idle]);
    expect(page.calls, ['open $_page', 'close']);
  });

  test('a second call while one is on its way waits for the same', () async {
    final check = build();

    final first = check.token();
    final second = check.token();
    await pumpEventQueue();
    page.say('{"token":"t"}');

    expect(await first, const Success<String?>('t'));
    expect(await second, const Success<String?>('t'));
    expect(page.calls.where((call) => call.startsWith('open')), hasLength(1));
  });

  test(
    'an error of the page fails the check (key that always fails)',
    () async {
      final check = build();

      final token = check.token();
      await pumpEventQueue();
      page.say('{"error":"110200"}');

      expect(
        await token,
        const Failure<String?>(ConflictFailure(code: EntryCheckCodes.failed)),
      );
    },
  );

  test('a page that does not load fails the check', () async {
    page.failToOpen = true;

    expect(
      await build().token(),
      const Failure<String?>(ConflictFailure(code: EntryCheckCodes.failed)),
    );
  });

  test('what the page says that is not an answer is left alone', () async {
    final check = build();

    final token = check.token();
    await pumpEventQueue();
    page
      ..say('not json')
      ..say('[1, 2]')
      ..say('{"token": ""}')
      ..say('{"other": true}');
    expect(check.stage, EntryCheckStage.invisible);
    page.say('{"token":"t"}');

    expect(await token, const Success<String?>('t'));
  });

  test('after the answer, nothing more from the page counts', () async {
    final check = build();

    final token = check.token();
    await pumpEventQueue();
    page.say('{"token":"t"}');
    await token;
    page.say('{"error":"expired"}');

    expect(check.stage, EntryCheckStage.idle);
  });

  test('a page that asks for her comes into sight at once', () async {
    final check = build();

    unawaited(check.token());
    await pumpEventQueue();
    page.say('{"interactive":true}');

    expect(check.stage, EntryCheckStage.challenge);
  });

  test('no answer: in sight after 4 s, failed after 60 s', () {
    fakeAsync((async) {
      final check = build();
      Result<String?>? answer;
      unawaited(check.token().then((value) => answer = value));

      async.elapse(const Duration(seconds: 3));
      expect(check.stage, EntryCheckStage.invisible);
      async.elapse(const Duration(seconds: 1));
      expect(check.stage, EntryCheckStage.challenge);
      async.elapse(const Duration(seconds: 56));

      expect(
        answer,
        const Failure<String?>(ConflictFailure(code: EntryCheckCodes.failed)),
      );
      expect(check.stage, EntryCheckStage.idle);
    });
  });

  test('closing the challenge cancels the token', () async {
    final check = build();

    final token = check.token();
    await pumpEventQueue();
    check.cancel();

    expect(
      await token,
      const Failure<String?>(ConflictFailure(code: EntryCheckCodes.cancelled)),
    );
    // Nothing on its way: nothing to cancel.
    check.cancel();
  });

  test('a new token opens the page again (a token is good once)', () async {
    final check = build();

    for (final value in ['a', 'b']) {
      final token = check.token();
      await pumpEventQueue();
      page.say('{"token":"$value"}');
      expect(await token, Success<String?>(value));
    }
    expect(page.calls, ['open $_page', 'close', 'open $_page', 'close']);
    await check.dispose();
  });

  group('the web view only goes to the page and to Cloudflare', () {
    bool allows(String target, {bool mainFrame = true}) =>
        WebViewTurnstilePage.allows(
          _page,
          Uri.tryParse(target),
          mainFrame: mainFrame,
        );

    test('the page, the widget and the blank page', () {
      expect(allows(_page.toString()), isTrue);
      expect(
        allows('https://challenges.cloudflare.com/cdn-cgi/challenge'),
        isTrue,
      );
      expect(allows('about:blank'), isTrue);
    });

    test('anything else in the main frame is refused', () {
      expect(allows('https://example.com/'), isFalse);
      expect(allows('https://negocios.horelia.test/agenda'), isFalse);
      expect(allows('http://challenges.cloudflare.com/x'), isFalse);
      expect(
        WebViewTurnstilePage.allows(
          null,
          Uri.parse('https://negocios.horelia.test/turnstile.html'),
          mainFrame: true,
        ),
        isFalse,
      );
      expect(
        WebViewTurnstilePage.allows(_page, null, mainFrame: true),
        isFalse,
      );
    });

    test('frames inside the page are the widget own', () {
      expect(allows('https://example.com/', mainFrame: false), isTrue);
    });
  });
}
