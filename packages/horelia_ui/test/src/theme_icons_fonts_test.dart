import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Serves the license texts from memory, under the app's asset keys.
class _FakeBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (!HoreliaFonts.licenseAssets.containsValue(key)) {
      throw FlutterError('missing $key');
    }
    final bytes = utf8.encode('license of $key');
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

void main() {
  // Some tests read assets, so they need the binding even without the
  // package's flutter_test_config.dart.
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HoreliaTheme.light', () {
    final theme = HoreliaTheme.light();
    const colors = HoreliaColors.light;

    test('carries the color tokens and maps them to Material', () {
      expect(theme.extension<HoreliaColors>(), same(colors));
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, colors.raspberry);
      expect(theme.colorScheme.onPrimary, colors.white);
      expect(theme.colorScheme.secondary, colors.plum);
      expect(theme.colorScheme.error, colors.error);
      expect(theme.colorScheme.surface, colors.surface);
      expect(theme.colorScheme.onSurface, colors.ink);
      expect(theme.colorScheme.outline, colors.taupe);
      expect(theme.colorScheme.outlineVariant, colors.line);
      expect(theme.scaffoldBackgroundColor, colors.offWhite);
      expect(theme.dividerTheme.color, colors.line);
      expect(theme.iconTheme.color, colors.plum);
      expect(theme.iconTheme.size, HoreliaSizes.iconLg);
    });

    test('maps the text styles with the default color of each role', () {
      final text = theme.textTheme;

      expect(text.displayLarge?.fontSize, 32);
      expect(text.displayLarge?.color, colors.plum);
      expect(text.headlineMedium?.fontSize, 22);
      expect(text.titleLarge?.fontFamily, 'packages/horelia_ui/Montserrat');
      expect(text.bodyMedium?.fontSize, 14);
      expect(text.bodyMedium?.color, colors.ink);
      expect(text.bodySmall?.color, colors.muted);
      expect(text.labelLarge?.fontWeight, FontWeight.w600);
      expect(text.labelSmall?.letterSpacing, 0.6);
    });
  });

  group('HoreliaIcons', () {
    test('has the 24 icons of DS-00, from the bundled Phosphor fonts', () {
      expect(HoreliaIcons.all, hasLength(24));
      for (final MapEntry(key: name, value: icon) in HoreliaIcons.all.entries) {
        expect(icon.fontPackage, 'horelia_ui', reason: name);
        expect(
          icon.fontFamily,
          icon == HoreliaIcons.rating
              ? HoreliaFonts.phosphorFill
              : HoreliaFonts.phosphorRegular,
          reason: name,
        );
      }
      expect(HoreliaIcons.home.codePoint, 0xe2c2);
      expect(HoreliaIcons.rating.codePoint, 0xe46a);
    });

    test('every icon is distinct', () {
      expect(HoreliaIcons.all.values.toSet(), hasLength(24));
    });
  });

  group('HoreliaFonts', () {
    test('names the bundled families', () {
      expect(HoreliaFonts.package, 'horelia_ui');
      expect(HoreliaFonts.montserrat, 'Montserrat');
      expect(HoreliaFonts.playfair, 'Playfair Display');
    });

    test('registers the font licenses on the license page', () async {
      HoreliaFonts.registerLicenses(bundle: _FakeBundle());

      final entries = await LicenseRegistry.licenses.toList();
      final packages = entries.expand((entry) => entry.packages).toSet();

      expect(packages, containsAll(HoreliaFonts.licenseAssets.keys));
      final montserrat = entries.firstWhere(
        (entry) => entry.packages.contains(HoreliaFonts.montserrat),
      );
      expect(
        montserrat.paragraphs.first.text,
        contains(HoreliaFonts.licenseAssets[HoreliaFonts.montserrat]),
      );
    });

    test('the license files exist in the package', () async {
      for (final asset in HoreliaFonts.licenseAssets.values) {
        final key = asset.replaceFirst('packages/horelia_ui/', '');
        expect(await rootBundle.loadString(key), contains('Copyright'));
      }
    });
  });
}
