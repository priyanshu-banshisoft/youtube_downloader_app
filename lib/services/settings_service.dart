import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_downloader_app/models/app_settings.dart';

class SettingsService {
  static const String _settingsKey = 'app_settings';
  
  /// Load settings from shared preferences
  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsString = prefs.getString(_settingsKey);
    
    if (settingsString != null) {
      try {
        final Map<String, dynamic> json = jsonDecode(settingsString);
        return AppSettings(
          isDarkMode: json['isDarkMode'] as bool? ?? false,
          lastDownloadChoice: json['lastDownloadChoice'] as String?,
          autoDownloadEnabled: json['autoDownloadEnabled'] as bool? ?? false,
          downloadLocation: json['downloadLocation'] as String? ?? '',
        );
      } catch (e) {
        // If there's an error parsing, return default settings
        return _getDefaultSettings();
      }
    }
    
    // Return default settings if none are saved
    return _getDefaultSettings();
  }
  
  /// Save settings to shared preferences
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final settingsMap = {
      'isDarkMode': settings.isDarkMode,
      'lastDownloadChoice': settings.lastDownloadChoice,
      'autoDownloadEnabled': settings.autoDownloadEnabled,
      'downloadLocation': settings.downloadLocation,
    };
    final settingsString = jsonEncode(settingsMap);
    await prefs.setString(_settingsKey, settingsString);
  }
  
  /// Get default settings
  AppSettings _getDefaultSettings() {
    return AppSettings(
      isDarkMode: false,
      lastDownloadChoice: null,
      autoDownloadEnabled: false,
      downloadLocation: '', // Will be set when app initializes
    );
  }
}