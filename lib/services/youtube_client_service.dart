import 'dart:io';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:path_provider/path_provider.dart';
import 'package:youtube_downloader_app/models/video_info.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class YouTubeClientService {
  final YoutubeExplode _yt = YoutubeExplode();
  
  /// Extract video information using youtube_explode_dart package
  Future<VideoInfo> extractVideoInfo(String videoUrl) async {
    try {
      print('===== Extracting video info for URL: $videoUrl =====');
      
      // Extract video ID from URL
      final videoId = _parseVideoId(videoUrl);
      if (videoId == null) {
        throw Exception('Invalid YouTube URL: $videoUrl');
      }
      
      print('Extracted video ID: $videoId');
      
      // Fetch video information
      final video = await _yt.videos.get(videoId);
      final streams = await _yt.videos.streamsClient.getManifest(videoId);
      
      print('Fetched video data with title: ${video.title}');
      return _parseVideoInfo(video, streams);
    } catch (e, stackTrace) {
      print('Error extracting video info: $e');
      print('Stack trace: $stackTrace');
      
      // Copy error to clipboard for debugging
      await _copyErrorToClipboard('Video Info Error', e.toString(), videoUrl, 
          stdout: '', stderr: stackTrace.toString());
      rethrow;
    }
  }
  
  /// Parse video ID from YouTube URL
  String? _parseVideoId(String url) {
    try {
      final uri = Uri.parse(url);
      if (uri.host.contains('youtube.com')) {
        return uri.queryParameters['v'];
      } else if (uri.host.contains('youtu.be')) {
        return uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : null;
      }
    } catch (e) {
      print('Error parsing video ID: $e');
    }
    return null;
  }
  
  /// Copy error details to clipboard for debugging
  Future<void> _copyErrorToClipboard(String errorType, String error, String url, 
      {String? stdout, String? stderr}) async {
    try {
      final errorDetails = '''
Error Type: $errorType
Error: $error
URL: $url
Timestamp: ${DateTime.now().toIso8601String()}
Platform: ${Platform.operatingSystem} (${Platform.operatingSystemVersion})
Stdout: $stdout
Stderr: $stderr
''';
      
      await Clipboard.setData(ClipboardData(text: errorDetails));
      print('Error details copied to clipboard');
    } catch (e) {
      print('Failed to copy error to clipboard: $e');
    }
  }
  
  /// Download a video/audio file using youtube_explode_dart
  Future<String> downloadVideo(
    String videoUrl, 
    String format, 
    Function(double) onProgress,
  ) async {
    try {
      print('===== Downloading video from URL: $videoUrl =====');
      print('Requested format: $format');
      
      // Extract video ID from URL
      final videoId = _parseVideoId(videoUrl);
      if (videoId == null) {
        throw Exception('Invalid YouTube URL: $videoUrl');
      }
      
      print('Extracted video ID: $videoId');
      
      // Get download directory
      final downloadDir = await getApplicationDocumentsDirectory();
      final outputPath = '${downloadDir.path}/downloads';
      
      // Create downloads directory if it doesn't exist
      final dir = Directory(outputPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      
      // Get video manifest
      final manifest = await _yt.videos.streamsClient.getManifest(videoId);
      print('Got stream manifest with ${manifest.audioOnly.length} audio streams and ${manifest.video.length} video streams');
      
      // Select appropriate stream based on format
      StreamInfo? streamInfo;
      String? audioStreamUrl;
      
      // For audio-only downloads
      if (format == 'audio' || format.contains('audio')) {
        final audioStreams = manifest.audioOnly;
        if (audioStreams.isNotEmpty) {
          // Return highest quality audio stream
          streamInfo = audioStreams.sortByBitrate().last;
          print('Selected audio stream with bitrate: ${streamInfo.bitrate.kiloBitsPerSecond} kbps');
        }
      } 
      // For video downloads
      else {
        // Try to find video stream with matching quality
        final videoStreams = manifest.video;
        if (videoStreams.isNotEmpty) {
          // Filter by quality if specified
          if (format.contains('p')) {
            // Format is like '720p', '1080p', etc.
            final quality = format.replaceAll('p', '');
            print('Looking for video stream with quality: $quality');
            
            final matchingStreams = videoStreams.where((s) => s.qualityLabel.contains(quality));
            if (matchingStreams.isNotEmpty) {
              streamInfo = matchingStreams.sortByVideoQuality().last;
              print('Found matching video stream with quality: ${streamInfo.qualityLabel}');
            }
          }
          
          // If no matching quality found, use highest quality
          if (streamInfo == null) {
            streamInfo = videoStreams.sortByVideoQuality().last;
            print('Selected highest quality video stream: ${streamInfo.qualityLabel}');
          }
          
          // For video streams, also get audio stream for muxing
          final audioStreams = manifest.audioOnly;
          if (audioStreams.isNotEmpty) {
            final audioStream = audioStreams.sortByBitrate().last;
            audioStreamUrl = audioStream.url.toString();
            print('Selected audio stream for muxing with bitrate: ${audioStream.bitrate.kiloBitsPerSecond} kbps');
          }
        }
      }
      
      if (streamInfo == null) {
        // Fallback to muxed streams
        final muxedStreams = manifest.muxed;
        if (muxedStreams.isNotEmpty) {
          streamInfo = muxedStreams.sortByVideoQuality().last;
          print('Selected muxed stream with quality: ${streamInfo.qualityLabel}');
        } else {
          throw Exception('No suitable stream found for format: $format');
        }
      }
      
      // Generate file name
      final video = await _yt.videos.get(videoId);
      String fileName;
      if (format == 'audio' || format.contains('audio')) {
        fileName = '${video.title.replaceAll(RegExp(r'[^\w\s\.-]'), '')}.${streamInfo.container.name}';
      } else {
        fileName = '${video.title.replaceAll(RegExp(r'[^\w\s\.-]'), '')}_${streamInfo.qualityLabel}.${streamInfo.container.name}';
      }
      
      final filePath = '$outputPath/$fileName';
      print('Downloading to: $filePath');
      
      // Create file and stream
      final file = File(filePath);
      final fileSink = file.openWrite();
      
      // Download with progress
      var downloadedBytes = 0;
      final totalBytes = streamInfo.size.totalBytes;
      print('Total bytes to download: $totalBytes');
      
      await for (final data in _yt.videos.streamsClient.get(streamInfo)) {
        fileSink.add(data);
        downloadedBytes += data.length;
        final progress = (downloadedBytes / totalBytes) * 100;
        print('Download progress: ${progress.toStringAsFixed(1)}% ($downloadedBytes/$totalBytes bytes)');
        onProgress(progress);
      }
      
      // Close file stream
      await fileSink.close();
      
      print('Download completed: $filePath');
      return filePath;
    } catch (e, stackTrace) {
      print('Error downloading video: $e');
      print('Stack trace: $stackTrace');
      
      // Copy error to clipboard for debugging
      await _copyErrorToClipboard('Download Error', e.toString(), videoUrl, 
          stdout: '', stderr: stackTrace.toString());
      rethrow;
    }
  }
  
  /// Parse video information from YouTube Explode data
  VideoInfo _parseVideoInfo(Video video, StreamManifest manifest) {
    final formats = <VideoFormat>[];
    
    // Extract audio formats
    for (final audio in manifest.audioOnly) {
      formats.add(VideoFormat(
        quality: 'audio',
        mimeType: audio.container.name,
        bitrate: audio.bitrate.kiloBitsPerSecond.toInt(),
        url: audio.url.toString(),
        audioQuality: audio.bitrate.kiloBitsPerSecond.toString(),
      ));
    }
    
    // Extract video formats
    for (final stream in manifest.video) {
      formats.add(VideoFormat(
        quality: stream.qualityLabel,
        mimeType: stream.container.name,
        bitrate: stream.bitrate.kiloBitsPerSecond.toInt(),
        url: stream.url.toString(),
        audioQuality: null,
      ));
    }
    
    // Extract muxed formats
    for (final stream in manifest.muxed) {
      formats.add(VideoFormat(
        quality: stream.qualityLabel,
        mimeType: stream.container.name,
        bitrate: stream.bitrate.kiloBitsPerSecond.toInt(),
        url: stream.url.toString(),
        audioQuality: null,
      ));
    }
    
    return VideoInfo(
      id: video.id.value,
      title: video.title,
      thumbnailUrl: video.thumbnails.maxResUrl,
      duration: video.duration ?? Duration.zero,
      formats: formats,
    );
  }
}