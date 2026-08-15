import 'package:flutter/material.dart';
import '../../compress/models/compression_settings.dart';
import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';

class SettingsController with ChangeNotifier {
  final SettingsRepository _repository;

  AppSettings _settings = const AppSettings();
  bool _isLoaded = false;

  SettingsController(this._repository);

  AppSettings get settings => _settings;
  bool get isLoaded => _isLoaded;

  Future<void> loadSettings() async {
    _settings = await _repository.loadSettings();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    if (_settings == newSettings) return;
    _settings = newSettings;
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> resetSettings() async {
    _settings = const AppSettings();
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    await updateSettings(_settings.copyWith(themeMode: mode));
  }

  Future<void> updateDefaultCompressionMode(CompressionMode mode) async {
    await updateSettings(_settings.copyWith(defaultCompressionMode: mode));
  }

  Future<void> updateDefaultCompressionPreset(CompressionPreset preset) async {
    await updateSettings(_settings.copyWith(defaultCompressionPreset: preset));
  }

  Future<void> updateDefaultOutputFormat(CompressionFormat format) async {
    await updateSettings(_settings.copyWith(defaultOutputFormat: format));
  }

  Future<void> updateMaintainAspectRatio(bool maintain) async {
    await updateSettings(_settings.copyWith(maintainAspectRatio: maintain));
  }

  Future<void> updateKeepHistory(bool keep) async {
    await updateSettings(_settings.copyWith(keepHistory: keep));
  }

  Future<void> completeOnboarding() async {
    await updateSettings(_settings.copyWith(onboardingCompleted: true));
  }
}
