import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/app_settings.dart';

void main() {
  group('AppSettings presets and theme round-trips', () {
    for (final preset in AppSettings.currencyPresets) {
      test('round-trips currency preset ${preset.name}', () {
        final AppSettings s = AppSettings(currencySymbol: preset.symbol);
        final AppSettings restored = AppSettings.fromKeyValues(s.toKeyValues());
        expect(restored.currencySymbol, preset.symbol);
      });
    }

    for (final ThemeMode mode in ThemeMode.values) {
      test('round-trips ThemeMode.${mode.name}', () {
        final AppSettings s = AppSettings(themeMode: mode);
        final AppSettings restored = AppSettings.fromKeyValues(s.toKeyValues());
        expect(restored.themeMode, mode);
      });
    }
  });
}
