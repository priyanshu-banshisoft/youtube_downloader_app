import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/models/download_task.dart';
import 'package:youtube_downloader_app/services/download_service.dart';

final downloadServiceProvider = Provider((ref) {
  print('DownloadServiceProvider: Creating DownloadService');
  final service = DownloadService();
  
  // Set callback to refresh videos when a download completes
  service.onDownloadComplete = () {
    print('DownloadService: Notifying download complete, refreshing videos');
    // Refresh the videos list when a download completes
  };
  
  ref.onDispose(() {
    print('DownloadServiceProvider: Disposing DownloadService');
    service.dispose();
  });
  return service;
});

// Provider for adding a single download
final addDownloadProvider = Provider((ref) {
  return (DownloadTask task, String format) async {
    try {
      final service = ref.read(downloadServiceProvider);
      await service.addDownload(task, format);
    } catch (e) {
      print('Error adding download: $e');
      rethrow;
    }
  };
});

// Provider for pausing a download
final pauseDownloadProvider = Provider((ref) {
  return (String taskId) async {
    try {
      final service = ref.read(downloadServiceProvider);
      await service.pauseDownload(taskId);
    } catch (e) {
      print('Error pausing download: $e');
      rethrow;
    }
  };
});

// Provider for resuming a download
final resumeDownloadProvider = Provider((ref) {
  return (String taskId) async {
    try {
      final service = ref.read(downloadServiceProvider);
      await service.resumeDownload(taskId);
    } catch (e) {
      print('Error resuming download: $e');
      rethrow;
    }
  };
});

// Provider for canceling a download
final cancelDownloadProvider = Provider((ref) {
  return (String taskId) async {
    try {
      final service = ref.read(downloadServiceProvider);
      await service.cancelDownload(taskId);
    } catch (e) {
      print('Error canceling download: $e');
      rethrow;
    }
  };
});

// Provider for watching download updates
final downloadUpdatesProvider = StreamProvider<List<DownloadTask>>((ref) {
  print('DownloadUpdatesProvider: Creating stream provider');
  final service = ref.watch(downloadServiceProvider);
  // Add error handling to the stream
  return service.downloadsStream.handleError((error) {
    print('DownloadUpdatesProvider: Error in stream - $error');
    // Return empty list on error to prevent the app from hanging
    return <DownloadTask>[];
  });
});