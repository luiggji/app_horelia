import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/config/store_review_config.dart';

void main() {
  test('only true turns the store review dialog on', () {
    expect(StoreReviewConfig.fromValue('true').enabled, isTrue);
    expect(StoreReviewConfig.fromValue(' TRUE ').enabled, isTrue);
  });

  test('absent, false or anything else keeps it off (US-077)', () {
    expect(StoreReviewConfig.fromValue('').enabled, isFalse);
    expect(StoreReviewConfig.fromValue('false').enabled, isFalse);
    expect(StoreReviewConfig.fromValue('yes').enabled, isFalse);
    expect(const StoreReviewConfig().enabled, isFalse);
  });

  test('a build without the define never asks', () {
    expect(StoreReviewConfig.fromEnvironment().enabled, isFalse);
  });

  test('compares by value and prints the switch', () {
    expect(
      StoreReviewConfig.fromValue('true'),
      const StoreReviewConfig(enabled: true),
    );
    expect(
      StoreReviewConfig.fromValue('true').hashCode,
      const StoreReviewConfig(enabled: true).hashCode,
    );
    expect(
      const StoreReviewConfig().toString(),
      'StoreReviewConfig(enabled: false)',
    );
  });

  test('the example configs carry the switch, off', () {
    for (final flavor in ['dev', 'stg', 'prod']) {
      final file = File('config/$flavor.example.json');
      final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      expect(json[StoreReviewConfig.enabledKey], isFalse, reason: flavor);
    }
  });
}
