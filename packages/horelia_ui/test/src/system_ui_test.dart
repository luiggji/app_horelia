import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the system bars are transparent, with dark icons and no scrim', () {
    const style = HoreliaSystemUi.light;

    expect(style.systemNavigationBarColor, Colors.transparent);
    expect(style.systemNavigationBarDividerColor, Colors.transparent);
    expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
    expect(style.statusBarColor, Colors.transparent);
    expect(style.statusBarIconBrightness, Brightness.dark);
    expect(style.statusBarBrightness, Brightness.light);
    expect(style.systemStatusBarContrastEnforced, isFalse);
  });

  test('over a photo, only the status bar icons turn light', () {
    final style = HoreliaSystemUi.onPhoto;

    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.statusBarBrightness, Brightness.dark);
    expect(style.statusBarColor, Colors.transparent);
    expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    expect(style.systemNavigationBarColor, Colors.transparent);
    expect(style.systemNavigationBarContrastEnforced, isFalse);
  });

  test('the app is drawn edge to edge from the start', () async {
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
            calls.add(call);
            return null;
          });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await HoreliaSystemUi.drawEdgeToEdge();
    // The style is sent at the end of the frame's microtasks.
    await Future<void>.delayed(Duration.zero);

    expect(
      calls.map((call) => (call.method, call.arguments)),
      contains((
        'SystemChrome.setEnabledSystemUIMode',
        SystemUiMode.edgeToEdge.toString(),
      )),
    );
    expect(SystemChrome.latestStyle, HoreliaSystemUi.light);
  });
}
