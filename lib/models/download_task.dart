class DownloadTask {
  final String id;
  final String videoId;
  final String title;
  final String url;
  final String filePath;
  final String format; // Format information
  final DownloadStatus status;
  final double progress;
  final int speed; // Speed in bytes per second
  final DateTime addedTime;
  final DateTime? completedTime;
  final String? errorMessage;
  final int estimatedFileSizeLowerBound; // Estimated file size lower bound in bytes
  final int estimatedFileSizeUpperBound; // Estimated file size upper bound in bytes
  final Duration estimatedTimeRemaining; // Estimated time remaining
  final int actualFileSize; // Actual file size in bytes (when known)

  DownloadTask({
    required this.id,
    required this.videoId,
    required this.title,
    required this.url,
    required this.filePath,
    required this.format, // Add format parameter
    required this.status,
    required this.progress,
    required this.speed, // Add speed parameter
    required this.addedTime,
    this.completedTime,
    this.errorMessage,
    this.estimatedFileSizeLowerBound = 0, // Default to 0
    this.estimatedFileSizeUpperBound = 0, // Default to 0
    this.estimatedTimeRemaining = Duration.zero, // Default to zero duration
    this.actualFileSize = 0, // Default to 0
  });

  DownloadTask copyWith({
    String? id,
    String? videoId,
    String? title,
    String? url,
    String? filePath,
    String? format, // Add format parameter
    DownloadStatus? status,
    double? progress,
    int? speed, // Add speed parameter
    DateTime? addedTime,
    DateTime? completedTime,
    String? errorMessage,
    int? estimatedFileSizeLowerBound, // Add estimated file size lower bound parameter
    int? estimatedFileSizeUpperBound, // Add estimated file size upper bound parameter
    Duration? estimatedTimeRemaining, // Add estimated time remaining parameter
    int? actualFileSize, // Add actual file size parameter
  }) {
    return DownloadTask(
      id: id ?? this.id,
      videoId: videoId ?? this.videoId,
      title: title ?? this.title,
      url: url ?? this.url,
      filePath: filePath ?? this.filePath,
      format: format ?? this.format, // Add format parameter
      status: status ?? this.status,
      progress: progress ?? this.progress,
      speed: speed ?? this.speed, // Add speed parameter
      addedTime: addedTime ?? this.addedTime,
      completedTime: completedTime ?? this.completedTime,
      errorMessage: errorMessage ?? this.errorMessage,
      estimatedFileSizeLowerBound: estimatedFileSizeLowerBound ?? this.estimatedFileSizeLowerBound, // Add estimated file size lower bound parameter
      estimatedFileSizeUpperBound: estimatedFileSizeUpperBound ?? this.estimatedFileSizeUpperBound, // Add estimated file size upper bound parameter
      estimatedTimeRemaining: estimatedTimeRemaining ?? this.estimatedTimeRemaining, // Add estimated time remaining parameter
      actualFileSize: actualFileSize ?? this.actualFileSize, // Add actual file size parameter
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'videoId': videoId,
      'title': title,
      'url': url,
      'filePath': filePath,
      'format': format, // Add format to JSON
      'status': status.index,
      'progress': progress,
      'speed': speed, // Add speed to JSON
      'addedTime': addedTime.millisecondsSinceEpoch,
      'completedTime': completedTime?.millisecondsSinceEpoch,
      'errorMessage': errorMessage,
      'estimatedFileSizeLowerBound': estimatedFileSizeLowerBound, // Add estimated file size lower bound to JSON
      'estimatedFileSizeUpperBound': estimatedFileSizeUpperBound, // Add estimated file size upper bound to JSON
      'estimatedTimeRemaining': estimatedTimeRemaining.inSeconds, // Add estimated time remaining to JSON
      'actualFileSize': actualFileSize, // Add actual file size to JSON
    };
  }

  factory DownloadTask.fromJson(Map<String, dynamic> json) {
    return DownloadTask(
      id: json['id'] as String,
      videoId: json['videoId'] as String,
      title: json['title'] as String,
      url: json['url'] as String,
      filePath: json['filePath'] as String,
      format: json['format'] as String, // Add format from JSON
      status: DownloadStatus.values[json['status'] as int],
      progress: (json['progress'] as num).toDouble(),
      speed: json['speed'] as int, // Add speed from JSON
      addedTime: DateTime.fromMillisecondsSinceEpoch(json['addedTime'] as int),
      completedTime: json['completedTime'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['completedTime'] as int) 
          : null,
      errorMessage: json['errorMessage'] as String?,
      estimatedFileSizeLowerBound: (json['estimatedFileSizeLowerBound'] as num?)?.toInt() ?? 0, // Add estimated file size lower bound from JSON
      estimatedFileSizeUpperBound: (json['estimatedFileSizeUpperBound'] as num?)?.toInt() ?? 0, // Add estimated file size upper bound from JSON
      estimatedTimeRemaining: Duration(seconds: (json['estimatedTimeRemaining'] as num?)?.toInt() ?? 0), // Add estimated time remaining from JSON
      actualFileSize: (json['actualFileSize'] as num?)?.toInt() ?? 0, // Add actual file size from JSON
    );
  }
  
  // Equality operator for proper stream updates
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DownloadTask) return false;
    
    return id == other.id &&
        videoId == other.videoId &&
        title == other.title &&
        url == other.url &&
        filePath == other.filePath &&
        format == other.format &&
        status == other.status &&
        progress == other.progress &&
        speed == other.speed &&
        addedTime == other.addedTime &&
        completedTime == other.completedTime &&
        errorMessage == other.errorMessage &&
        estimatedFileSizeLowerBound == other.estimatedFileSizeLowerBound &&
        estimatedFileSizeUpperBound == other.estimatedFileSizeUpperBound &&
        estimatedTimeRemaining == other.estimatedTimeRemaining &&
        actualFileSize == other.actualFileSize;
  }
  
  @override
  int get hashCode {
    return Object.hash(
      id,
      videoId,
      title,
      url,
      filePath,
      format,
      status,
      progress,
      speed,
      addedTime,
      completedTime,
      errorMessage,
      estimatedFileSizeLowerBound,
      estimatedFileSizeUpperBound,
      estimatedTimeRemaining,
      actualFileSize,
    );
  }
}

enum DownloadStatus { queued, downloading, completed, failed, paused }