import 'package:dropora/core/localization/app_localizations.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:dropora/viewmodels/settings_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SettingsViewModel & AppLocalizations', () {
    late InMemoryCacheStore store;
    late SettingsViewModel viewModel;

    setUp(() {
      store = InMemoryCacheStore();
      viewModel = SettingsViewModel(store);
    });

    test('persists Tamil language, text scale, high contrast, and reduced motion',
        () async {
      await viewModel.loadSettings();
      expect(viewModel.locale.languageCode, 'en');
      expect(viewModel.textScaleFactor, 1.0);
      expect(viewModel.highContrast, isFalse);
      expect(viewModel.reducedMotion, isFalse);

      await viewModel.setLanguage('ta');
      await viewModel.setTextScale(1.3);
      await viewModel.setHighContrast(true);
      await viewModel.setReducedMotion(true);

      final reloaded = SettingsViewModel(store);
      await reloaded.loadSettings();
      expect(reloaded.locale.languageCode, 'ta');
      expect(reloaded.textScaleFactor, 1.3);
      expect(reloaded.highContrast, isTrue);
      expect(reloaded.reducedMotion, isTrue);

      await reloaded.resetDefaults();
      expect(reloaded.locale.languageCode, 'en');
      expect(reloaded.textScaleFactor, 1.0);
      expect(reloaded.highContrast, isFalse);
    });

    test('AppLocalizations returns English and Tamil strings', () {
      const en = AppLocalizations(Locale('en'));
      const ta = AppLocalizations(Locale('ta'));

      expect(en.navHome, 'Home');
      expect(ta.navHome, 'முகப்பு');
      expect(en.welcomeGreeting('Atchaya'), 'Welcome, Atchaya');
      expect(ta.welcomeGreeting('Atchaya'), 'வணக்கம், Atchaya');
      expect(AppLocalizations.supportedLocales.length, 2);
    });
  });
}
