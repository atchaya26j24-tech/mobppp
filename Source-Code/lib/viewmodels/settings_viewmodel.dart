import 'dart:convert';

import 'package:dropora/data/models/app_settings.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:material_ui/material_ui.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._store);

  static const String storageKey = 'dropora_app_settings_v1';

  final OfflineCacheStore _store;
  AppSettings _settings = const AppSettings();
  bool _isLoading = false;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  Locale get locale => _settings.locale;
  double get textScaleFactor => _settings.textScaleFactor;
  bool get highContrast => _settings.highContrast;
  bool get reducedMotion => _settings.reducedMotion;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();
    try {
      final raw = await _store.readString(storageKey);
      if (raw != null && raw.trim().isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _settings = AppSettings.fromJson(decoded);
      }
    } catch (_) {
      _settings = const AppSettings();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setLanguage(String languageCode) async {
    final normalized = languageCode == 'ta' ? 'ta' : 'en';
    if (_settings.languageCode == normalized) return;
    _settings = _settings.copyWith(languageCode: normalized);
    await _persist();
    notifyListeners();
  }

  Future<void> setTextScale(double scale) async {
    final clamped = scale.clamp(0.85, 1.5);
    if (_settings.textScaleFactor == clamped) return;
    _settings = _settings.copyWith(textScaleFactor: clamped);
    await _persist();
    notifyListeners();
  }

  Future<void> setHighContrast(bool enabled) async {
    if (_settings.highContrast == enabled) return;
    _settings = _settings.copyWith(highContrast: enabled);
    await _persist();
    notifyListeners();
  }

  Future<void> setReducedMotion(bool enabled) async {
    if (_settings.reducedMotion == enabled) return;
    _settings = _settings.copyWith(reducedMotion: enabled);
    await _persist();
    notifyListeners();
  }

  Future<void> resetDefaults() async {
    _settings = const AppSettings();
    await _store.remove(storageKey);
    notifyListeners();
  }

  Future<void> _persist() async {
    await _store.writeString(storageKey, jsonEncode(_settings.toJson()));
  }
}
