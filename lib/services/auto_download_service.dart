import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/services/youtube_client_service.dart';
import 'package:youtube_downloader_app/models/video_info.dart';
import 'package:youtube_downloader_app/models/download_task.dart';
import 'package:youtube_downloader_app/providers/download_provider.dart';
import 'package:uuid/uuid.dart';

class AutoDownloadService {
  final YouTubeClientService _youtubeService = YouTubeClientService();
  
  /// Auto-download a video with the specified format
  Future<void> autoDownloadVideo(
    String url, 
    String format,
    WidgetRef ref, // We need access to the provider ref to add downloads
  ) async {
    try {
      // Extract video information
      final videoInfo = await _youtubeService.extractVideoInfo(url);
      
      // Find the appropriate format
      final selectedFormat = _findFormat(videoInfo, format);
      
      if (selectedFormat == null) {
        throw Exception('Could not find suitable format for $format');
      }
      
      // Create download task
      final downloadTask = DownloadTask(
        id: Uuid().v4(),
        videoId: videoInfo.id,
        title: videoInfo.title,
        url: url,
        filePath: '', // Will be set during download
        format: format,
        status: DownloadStatus.queued,
        progress: 0.0,
        speed: 0,
        addedTime: DateTime.now(),
      );
      
      // Add to download service
      await ref.read(addDownloadProvider)(downloadTask, format);
    } catch (e) {
      // Re-throw to be handled by the caller
      rethrow;
    }
  }
  
  /// Find the appropriate format based on user preference
  VideoFormat? _findFormat(VideoInfo videoInfo, String formatPreference) {
    if (formatPreference == 'audio') {
      // Find the best audio format
      final audioFormats = videoInfo.formats
          .where((format) => format.quality.toLowerCase().contains('audio'))
          .toList();
      
      if (audioFormats.isNotEmpty) {
        // Return the one with the highest bitrate
        audioFormats.sort((a, b) => b.bitrate.compareTo(a.bitrate));
        return audioFormats.first;
      }
      
      // If no explicit audio format, find formats that might be audio
      final formatsWithAudio = videoInfo.formats
          .where((format) => _isLikelyAudioFormat(format))
          .toList();
      
      if (formatsWithAudio.isNotEmpty) {
        formatsWithAudio.sort((a, b) => b.bitrate.compareTo(a.bitrate));
        return formatsWithAudio.first;
      }
    } else if (formatPreference == '720p') {
      // Find 720p video format
      final hdFormat = videoInfo.formats
          .firstWhereOrNull((format) => format.quality.contains('720'));
      
      if (hdFormat != null) {
        return hdFormat;
      }
      
      // If not found, find the closest format
      final videoFormats = videoInfo.formats
          .where((format) => !_isLikelyAudioFormat(format))
          .toList();
      
      if (videoFormats.isNotEmpty) {
        // Sort by resolution (closest to 720p)
        videoFormats.sort((a, b) {
          final resA = _parseResolution(a.quality);
          final resB = _parseResolution(b.quality);
          return (resA - 720).abs().compareTo((resB - 720).abs());
        });
        return videoFormats.first;
      }
    } else {
      // For other formats, try to match exactly or find the best available
      final exactMatch = videoInfo.formats
          .firstWhereOrNull((format) => format.quality == formatPreference);
      
      if (exactMatch != null) {
        return exactMatch;
      }
      
      // If no exact match, return the first available format
      if (videoInfo.formats.isNotEmpty) {
        return videoInfo.formats.first;
      }
    }
    
    return null;
  }
  
  /// Check if a format is likely an audio format
  bool _isLikelyAudioFormat(VideoFormat format) {
    // Check if the quality indicates audio or if it has audio quality info
    return format.quality.toLowerCase().contains('audio') || 
           (format.audioQuality != null && format.audioQuality!.isNotEmpty);
  }
  
  /// Parse resolution from quality string
  int _parseResolution(String quality) {
    final RegExp resolutionRegex = RegExp(r'(\d+)p');
    final match = resolutionRegex.firstMatch(quality);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '0') ?? 0;
    }
    return 0;
  }
}

/// Extension to add firstWhereOrNull method to Iterable
extension FirstWhereOrNullExtension<E> on Iterable<E> {
  E? firstWhereOrNull(bool Function(E) test) {
    for (E element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}