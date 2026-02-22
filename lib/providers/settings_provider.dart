import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/models/app_settings.dart';
import 'package:youtube_downloader_app/services/settings_service.dart';

final settingsServiceProvider = Provider((ref) => SettingsService());

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref);
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  final Ref _ref;
  
  SettingsNotifier(this._ref) : super(AppSettings(
    isDarkMode: false,
    lastDownloadChoice: null,
    autoDownloadEnabled: false,
    downloadLocation: '',
  )) {
    _loadSettings();
  }
  
  /// Load settings from storage
  Future<void> _loadSettings() async {
    final service = _ref.read(settingsServiceProvider);
    final settings = await service.loadSettings();
    state = settings;
  }
  
  /// Update dark mode setting
  Future<void> toggleDarkMode() async {
    state = state.copyWith(
      isDarkMode: !state.isDarkMode,
    );
    await _saveSettings();
  }
  
  /// Update last download choice
  Future<void> updateLastDownloadChoice(String? choice) async {
    state = state.copyWith(lastDownloadChoice: choice);
    await _saveSettings();
  }
  
  /// Toggle auto download
  Future<void> toggleAutoDownload() async {
    state = state.copyWith(autoDownloadEnabled: !state.autoDownloadEnabled);
    await _saveSettings();
  }
  
  /// Save settings to storage
  Future<void> _saveSettings() async {
    final service = _ref.read(settingsServiceProvider);
    await service.saveSettings(state);
  }
}