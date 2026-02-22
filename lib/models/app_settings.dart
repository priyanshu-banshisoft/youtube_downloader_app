class AppSettings {
  final bool isDarkMode;
  final String? lastDownloadChoice;
  final bool autoDownloadEnabled;
  final String downloadLocation;

  AppSettings({
    required this.isDarkMode,
    required this.lastDownloadChoice,
    required this.autoDownloadEnabled,
    required this.downloadLocation,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? lastDownloadChoice,
    bool? autoDownloadEnabled,
    String? downloadLocation,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      lastDownloadChoice: lastDownloadChoice ?? this.lastDownloadChoice,
      autoDownloadEnabled: autoDownloadEnabled ?? this.autoDownloadEnabled,
      downloadLocation: downloadLocation ?? this.downloadLocation,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'lastDownloadChoice': lastDownloadChoice,
      'autoDownloadEnabled': autoDownloadEnabled,
      'downloadLocation': downloadLocation,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      isDarkMode: json['isDarkMode'] as bool? ?? false,
      lastDownloadChoice: json['lastDownloadChoice'] as String?,
      autoDownloadEnabled: json['autoDownloadEnabled'] as bool? ?? false,
      downloadLocation: json['downloadLocation'] as String? ?? '',
    );
  }
}