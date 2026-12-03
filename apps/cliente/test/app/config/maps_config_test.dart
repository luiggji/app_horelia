import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/config/maps_config.dart';

void main() {
  test('Android shows the map with its key, and only with it (Q11)', () {
    expect(
      MapsConfig.fromValues(
        androidKey: 'chave',
        platform: MapsPlatform.android,
      ).available,
      isTrue,
    );
    expect(
      MapsConfig.fromValues(
        androidKey: '  ',
        iosKey: 'chave',
        webKey: 'chave',
        platform: MapsPlatform.android,
      ).available,
      isFalse,
    );
  });

  test('the iPhone and the web wait for their wiring, even with a key', () {
    for (final platform in [
      MapsPlatform.ios,
      MapsPlatform.web,
      MapsPlatform.other,
    ]) {
      expect(
        MapsConfig.fromValues(
          androidKey: 'chave',
          iosKey: 'chave',
          webKey: 'chave',
          platform: platform,
        ).available,
        isFalse,
        reason: platform.name,
      );
    }
  });

  test('a build without the defines has no map', () {
    final config = MapsConfig.fromEnvironment();
    expect(config.available, isFalse);
    expect(config.hasAndroidKey, isFalse);
    expect(const MapsConfig().available, isFalse);
  });

  test('compares by value and never prints a key', () {
    final config = MapsConfig.fromValues(
      androidKey: 'AIza-secreta',
      platform: MapsPlatform.android,
    );
    expect(
      config,
      const MapsConfig(hasAndroidKey: true, platform: MapsPlatform.android),
    );
    expect(
      config.hashCode,
      const MapsConfig(
        hasAndroidKey: true,
        platform: MapsPlatform.android,
      ).hashCode,
    );
    expect(config.toString(), isNot(contains('AIza')));
    expect(config.toString(), contains('android: true'));
  });

  test('the example configs carry the three keys, empty', () {
    for (final flavor in ['dev', 'stg', 'prod']) {
      final file = File('config/$flavor.example.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      for (final key in [
        MapsConfig.androidKeyKey,
        MapsConfig.iosKeyKey,
        MapsConfig.webKeyKey,
      ]) {
        expect(json[key], '', reason: '$flavor $key');
      }
    }
  });

  test('Gradle puts the Android key in the manifest, never a value', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('dartDefines["${MapsConfig.androidKeyKey}"]'));
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains(r'android:value="${googleMapsAndroidKey}"'));
    expect(manifest, isNot(contains('AIza')));
  });
}
