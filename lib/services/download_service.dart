import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:youtube_downloader_app/services/simple_youtube_client_service.dart';
import 'package:youtube_downloader_app/services/database_service.dart';
import 'package:youtube_downloader_app/models/download_task.dart';
import 'package:permission_handler/permission_handler.dart';

class DownloadService {
  final YouTubeClientService _youtubeService = YouTubeClientService();
  final DatabaseService _databaseService = DatabaseService();
  final List<DownloadTask> _downloads = [];
  final StreamController<List<DownloadTask>> _downloadsController = 
      StreamController<List<DownloadTask>>.broadcast();
  
  Stream<List<DownloadTask>> get downloadsStream => _downloadsController.stream;
  
  List<DownloadTask> get downloads => List.unmodifiable(_downloads);
  
  // Callback for when a download completes
  void Function()? onDownloadComplete;
  
  DownloadService() {
    print('DownloadService: Created');
    // Emit initial empty list when service is created
    // Use a small delay to ensure the stream is properly set up
    Future.microtask(() {
      _notifyListeners();
    });
  }
  
  void dispose() {
    print('DownloadService: Disposed');
    _downloadsController.close();
  }
  
  void _notifyListeners() {
    print('DownloadService: Notifying listeners with ${_downloads.length} downloads');
    // Check if the controller is closed before adding data
    if (!_downloadsController.isClosed) {
      _downloadsController.add(List.unmodifiable(_downloads));
    }
  }
  
  /// Add a new download task
  Future<void> addDownload(DownloadTask task, String format) async {
    print('DownloadService: Adding download task ${task.title}');
    
    // Check if this video is already in the download queue or currently downloading
    final existingDownloadIndex = _downloads.indexWhere((element) => 
      element.videoId == task.videoId && 
      (element.status == DownloadStatus.queued || element.status == DownloadStatus.downloading)
    );
    
    if (existingDownloadIndex != -1) {
      // Video is already in queue or downloading
      final existingTask = _downloads[existingDownloadIndex];
      print('DownloadService: Video ${task.title} is already in queue or downloading (status: ${existingTask.status})');
      throw Exception('This video is already ${existingTask.status == DownloadStatus.downloading ? 'downloading' : 'in the queue'}');
    }
    
    _downloads.add(task);
    _notifyListeners(); // Notify immediately when task is added
    
    // Start the download asynchronously without waiting
    _startDownload(task, format);
    
    // Return immediately so UI is not blocked
    return Future.value();
  }
  
  /// Start downloading a task (internal method)
  Future<void> _startDownload(DownloadTask task, String format) async {
    print('DownloadService: Starting download for ${task.title} with format: $format');
    try {
      // Update status to downloading immediately
      final index = _downloads.indexWhere((element) => element.id == task.id);
      if (index != -1) {
        _downloads[index] = _downloads[index].copyWith(
          status: DownloadStatus.downloading,
          progress: 0.0, // Set initial progress to 0
        );
        _notifyListeners();
      }
      
      // Request storage permissions on Android
      if (Platform.isAndroid) {
        print('Requesting storage permissions on Android');
        final status = await Permission.storage.request();
        if (status != PermissionStatus.granted) {
          print('Storage permission not granted, trying manage external storage');
          // On Android 11+, we might need to request manage external storage
          final manageStatus = await Permission.manageExternalStorage.request();
          if (manageStatus != PermissionStatus.granted) {
            throw Exception('Storage permissions are required to download videos');
          }
        }
        print('Storage permissions granted');
      }
      
      // Download the file using the client-side service
      print('Starting download process');
      final downloadedFilePath = await _youtubeService.downloadVideo(
        task.url, 
        format,
        (progress) {
          // Update progress immediately
          final index = _downloads.indexWhere((element) => element.id == task.id);
          if (index != -1) {
            _downloads[index] = _downloads[index].copyWith(
              status: DownloadStatus.downloading,
              progress: progress,
            );
            _notifyListeners();
          }
        },
      );
      print('Download completed, file saved to: $downloadedFilePath');
      
      // Update status to completed
      final newIndex = _downloads.indexWhere((element) => element.id == task.id);
      if (newIndex != -1) {
        // Get actual file size
        final actualFileSize = await _getFileSize(downloadedFilePath);
        print('Actual file size: $actualFileSize bytes');
        
        _downloads[newIndex] = _downloads[newIndex].copyWith(
          status: DownloadStatus.completed,
          progress: 100.0,
          completedTime: DateTime.now(),
          filePath: downloadedFilePath, // Update with actual file path
          actualFileSize: actualFileSize, // Update with actual file size
          speed: 0, // Reset speed when completed
        );
        _notifyListeners();
        
        // Save video info to database
        await _saveVideoInfoToDatabase(task, downloadedFilePath, actualFileSize, format);
        
        // Remove completed download from active downloads list after a short delay
        // This gives time for UI to show the completed state before removing it
        Future.delayed(Duration(seconds: 2), () {
          _downloads.removeWhere((element) => element.id == task.id);
          _notifyListeners();
        });
        
        // Notify that a new video has been downloaded (to refresh the database)
        if (onDownloadComplete != null) {
          Future.delayed(Duration(seconds: 1), () {
            onDownloadComplete!();
          });
        }
      }
    } catch (e, stackTrace) {
      print('Download failed: $e');
      print('Stack trace: $stackTrace');
      // Update status to failed
      final index = _downloads.indexWhere((element) => element.id == task.id);
      if (index != -1) {
        _downloads[index] = _downloads[index].copyWith(
          status: DownloadStatus.failed,
          errorMessage: e.toString(),
        );
        _notifyListeners();
      }
    }
  }
  
  /// Save video info to database
  Future<void> _saveVideoInfoToDatabase(DownloadTask task, String filePath, int fileSize, String format) async {
    try {
      print('Saving video info to database');
      // Extract video info from the task
      final videoInfo = VideoInfo(
        videoId: task.videoId,
        title: task.title,
        thumbnailUrl: '', // Would need to get this from the video info
        duration: 0, // Would need to get this from the video info
        filePath: filePath,
        fileSize: fileSize,
        format: format,
        downloadDate: DateTime.now(),
      );
      
      // Save to database
      await _databaseService.insertVideo(videoInfo);
      print('DownloadService: Saved video info to database for ${task.title}');
    } catch (e) {
      print('DownloadService: Failed to save video info to database: $e');
    }
  }
  
  /// Pause a download
  Future<void> pauseDownload(String taskId) async {
    final index = _downloads.indexWhere((element) => element.id == taskId);
    if (index != -1) {
      _downloads[index] = _downloads[index].copyWith(status: DownloadStatus.paused);
      _notifyListeners();
    }
  }
  
  /// Resume a download
  Future<void> resumeDownload(String taskId) async {
    final index = _downloads.indexWhere((element) => element.id == taskId);
    if (index != -1) {
      _downloads[index] = _downloads[index].copyWith(status: DownloadStatus.downloading);
      _notifyListeners();
      // In a real implementation, you would resume the actual download
    }
  }
  
  /// Cancel a download
  Future<void> cancelDownload(String taskId) async {
    _downloads.removeWhere((element) => element.id == taskId);
    _notifyListeners();
  }
  
  /// Get download directory with configurable path and subfolder organization
  Future<Directory> getDownloadDirectory(String? category) async {
    // Get the custom download path from settings, or use default
    var downloadPath = await DatabaseAppSettings.getDownloadPath();
    
    if (downloadPath.isEmpty) {
      // Use default path based on platform
      if (Platform.isAndroid) {
        // On Android, use external storage
        try {
          final directory = await getExternalStorageDirectory();
          downloadPath = '${directory?.path ?? "/storage/emulated/0"}/Download';
        } catch (e) {
          // Fallback to internal storage
          final directory = await getApplicationDocumentsDirectory();
          downloadPath = '${directory.path}/downloads';
        }
      } else {
        // On other platforms, use documents directory
        final directory = await getApplicationDocumentsDirectory();
        downloadPath = '${directory.path}/downloads';
      }
    }
    
    // Create subfolder based on category if provided
    if (category != null && category.isNotEmpty) {
      downloadPath = '$downloadPath/$category';
    }
    
    final downloadDir = Directory(downloadPath);
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    return downloadDir;
  }
  
  /// Set custom download path
  Future<void> setDownloadPath(String path) async {
    await DatabaseAppSettings.setDownloadPath(path);
  }
  
  /// Get current download path
  Future<String> getDownloadPath() async {
    final path = await DatabaseAppSettings.getDownloadPath();
    if (path.isEmpty) {
      // Return default path based on platform
      if (Platform.isAndroid) {
        // On Android, use external storage
        try {
          final directory = await getExternalStorageDirectory();
          return '${directory?.path ?? "/storage/emulated/0"}/Download';
        } catch (e) {
          // Fallback to internal storage
          final directory = await getApplicationDocumentsDirectory();
          return '${directory.path}/downloads';
        }
      } else {
        // On other platforms, use documents directory
        final directory = await getApplicationDocumentsDirectory();
        return '${directory.path}/downloads';
      }
    }
    return path;
  }
  
  /// Calculate estimated file size range based on bitrate and duration
  /// Returns a range like [lowerBound, upperBound] in bytes
  List<int> calculateEstimatedFileSizeRange(int bitrate, Duration duration) {
    if (bitrate <= 0 || duration.inSeconds <= 0) return [0, 0];
    
    // Calculate base file size: bitrate (bps) * duration (seconds) / 8 bits per byte
    // YouTube's bitrate values might be in kbps, so we need to convert them
    final bitrateInBps = bitrate < 100000 ? bitrate * 1000 : bitrate; // Convert kbps to bps if needed
    final baseFileSizeBytes = (bitrateInBps * duration.inSeconds) ~/ 8;
    
    // For a realistic range to account for compression variations
    // Lower bound: 50% of base size (more compressed)
    // Upper bound: 150% of base size (less compressed)
    final lowerBound = (baseFileSizeBytes * 0.5).toInt();
    final upperBound = (baseFileSizeBytes * 1.5).toInt();
    
    return [lowerBound, upperBound];
  }
  
  /// Format file size in human readable format
  String formatFileSize(int bytes) {
    if (bytes <= 0) return 'Unknown size';
    
    const List<String> units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = bytes.toDouble();
    
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    
    // Format with appropriate decimal places
    if (size >= 100) {
      return '${size.toStringAsFixed(0)} ${units[unitIndex]}';
    } else if (size >= 10) {
      return '${size.toStringAsFixed(1)} ${units[unitIndex]}';
    } else {
      return '${size.toStringAsFixed(2)} ${units[unitIndex]}';
    }
  }
  
  /// Format file size as a range (e.g., ~50-69 MB)
  String formatFileSizeRange(int lowerBound, int upperBound) {
    if (lowerBound <= 0 || upperBound <= 0) return 'Unknown size';
    
    return '~${formatFileSize(lowerBound)}-${formatFileSize(upperBound)}';
  }
  
  /// Get actual file size
  Future<int> _getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final stat = await file.stat();
        return stat.size;
      }
    } catch (e) {
      print('Error getting file size: $e');
    }
    return 0;
  }
}