import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

// Simplified model classes
class SimpleVideoInfo {
  final String id;
  final String title;
  final String thumbnailUrl;
  final Duration duration;
  final List<SimpleVideoFormat> formats;

  SimpleVideoInfo({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.duration,
    required this.formats,
  });
}

class SimpleVideoFormat {
  final String quality;
  final String mimeType;
  final int bitrate;
  final String url;
  final String? audioQuality;
  final String formatId;
  final int width;
  final int height;
  final int fps;
  final String codec;
  final int fileSize; // Add file size information

  SimpleVideoFormat({
    required this.quality,
    required this.mimeType,
    required this.bitrate,
    required this.url,
    required this.formatId,
    this.audioQuality,
    this.width = 0,
    this.height = 0,
    this.fps = 0,
    this.codec = '',
    this.fileSize = 0, // Default to 0
  });
}

class YouTubeClientService {
  final YoutubeExplode _yt = YoutubeExplode();
  
  /// Extract video information using youtube_explode_dart package
  Future<SimpleVideoInfo> extractVideoInfo(String videoUrl) async {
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
      rethrow;
    }
  }
  
  /// Parse video ID from YouTube URL
  String? _parseVideoId(String url) {
    try {
      final uri = Uri.parse(url);

      // Handle youtu.be short links
      if (uri.host.contains('youtu.be')) {
        return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
      }

      // Handle normal youtube.com links
      if (uri.host.contains('youtube.com')) {
        // Standard watch URL
        if (uri.path == '/watch') {
          return uri.queryParameters['v'];
        }

        // Shorts URL: /shorts/VIDEO_ID
        if (uri.pathSegments.contains('shorts')) {
          final index = uri.pathSegments.indexOf('shorts');
          if (index != -1 && uri.pathSegments.length > index + 1) {
            return uri.pathSegments[index + 1];
          }
        }

        // Embed URL: /embed/VIDEO_ID
        if (uri.pathSegments.contains('embed')) {
          final index = uri.pathSegments.indexOf('embed');
          if (index != -1 && uri.pathSegments.length > index + 1) {
            return uri.pathSegments[index + 1];
          }
        }
      }
    } catch (e) {
      print('Error parsing video ID: $e');
    }

    return null;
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
      
      // Get download directory with subfolder based on format type
      final downloadDir = await _getOrganizedDownloadDirectory(format);
      final outputPath = downloadDir.path;
      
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
      
      // For audio-only downloads
      if (format == 'audio' || format.contains('audio') || format.contains('mp3') || format.contains('m4a')) {
        final audioStreams = manifest.audioOnly;
        if (audioStreams.isNotEmpty) {
          // Return highest quality audio stream
          streamInfo = audioStreams.withHighestBitrate();
          print('Selected audio stream with bitrate: ${streamInfo!.bitrate.kiloBitsPerSecond} kbps');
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
            
            // Find matching quality streams
            final matchingStreams = videoStreams.where((s) => s.qualityLabel.contains(quality)).toList();
            if (matchingStreams.isNotEmpty) {
              streamInfo = matchingStreams.withHighestBitrate();
              print('Found matching video stream with quality: ${streamInfo!.qualityLabel}');
            }
          }
          
          // If no matching quality found, use highest quality
          if (streamInfo == null) {
            streamInfo = videoStreams.withHighestBitrate();
            print('Selected highest quality video stream: ${streamInfo!.qualityLabel}');
          }
        }
      }
      
      if (streamInfo == null) {
        // Fallback to muxed streams
        final muxedStreams = manifest.muxed;
        if (muxedStreams.isNotEmpty) {
          streamInfo = muxedStreams.withHighestBitrate();
          print('Selected muxed stream with quality: ${streamInfo!.qualityLabel}');
        } else {
          throw Exception('No suitable stream found for format: $format');
        }
      }
      
      // Generate file name
      final video = await _yt.videos.get(videoId);
      String fileName;
      if (format == 'audio' || format.contains('audio') || format.contains('mp3') || format.contains('m4a')) {
        fileName = '${video.title.replaceAll(RegExp(r'[^\w\s\.-]'), '')}.${streamInfo!.container.name}';
      } else {
        fileName = '${video.title.replaceAll(RegExp(r'[^\w\s\.-]'), '')}_${streamInfo!.qualityLabel}.${streamInfo!.container.name}';
      }
      
      final filePath = '$outputPath/$fileName';
      print('Downloading to: $filePath');
      
      // Create file and stream
      final file = File(filePath);
      final fileSink = file.openWrite();
      
      // Download with progress
      var downloadedBytes = 0;
      final totalBytes = streamInfo!.size.totalBytes;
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
      rethrow;
    }
  }
  
  /// Get organized download directory based on format type
  Future<Directory> _getOrganizedDownloadDirectory(String format) async {
    final baseDir = await getApplicationDocumentsDirectory();
    String subDir;
    
    if (format.contains('audio') || format.contains('mp3') || format.contains('m4a')) {
      subDir = 'Music';
    } else if (format.contains('p')) {
      // Format like '720p', '1080p', etc.
      subDir = 'Videos';
    } else {
      subDir = 'Downloads';
    }
    
    final downloadDir = Directory('${baseDir.path}/$subDir');
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    
    return downloadDir;
  }
  
  /// Parse video information from YouTube Explode data
  SimpleVideoInfo _parseVideoInfo(Video video, StreamManifest manifest) {
    final formats = <SimpleVideoFormat>[];
    
    // Extract audio formats
    for (final audio in manifest.audioOnly) {
      formats.add(SimpleVideoFormat(
        quality: 'audio',
        mimeType: audio.container.name,
        bitrate: audio.bitrate.kiloBitsPerSecond.toInt(),
        url: audio.url.toString(),
        formatId: audio.tag.toString(),
        audioQuality: audio.bitrate.kiloBitsPerSecond.toString(),
        width: 0,
        height: 0,
        fps: 0,
        codec: audio.codec.toString(),
        fileSize: audio.size.totalBytes.toInt(),
      ));
    }
    
    // Extract video formats
    for (final stream in manifest.video) {
      formats.add(SimpleVideoFormat(
        quality: stream.qualityLabel,
        mimeType: stream.container.name,
        bitrate: stream.bitrate.kiloBitsPerSecond.toInt(),
        url: stream.url.toString(),
        formatId: stream.tag.toString(),
        audioQuality: null,
        width: 0, // stream.size doesn't have width/height
        height: 0, // stream.size doesn't have width/height
        fps: 0, // stream doesn't have fps directly
        codec: stream.codec.toString(),
        fileSize: stream.size.totalBytes.toInt(),
      ));
    }
    
    // Extract muxed formats
    for (final stream in manifest.muxed) {
      formats.add(SimpleVideoFormat(
        quality: stream.qualityLabel,
        mimeType: stream.container.name,
        bitrate: stream.bitrate.kiloBitsPerSecond.toInt(),
        url: stream.url.toString(),
        formatId: stream.tag.toString(),
        audioQuality: null, // stream doesn't have audioBitrate directly
        width: 0, // stream.size doesn't have width/height
        height: 0, // stream.size doesn't have width/height
        fps: 0, // stream doesn't have fps directly
        codec: '${stream.videoCodec}, ${stream.audioCodec}',
        fileSize: stream.size.totalBytes.toInt(),
      ));
    }
    
    return SimpleVideoInfo(
      id: video.id.value,
      title: video.title,
      thumbnailUrl: video.thumbnails.maxResUrl,
      duration: video.duration ?? Duration.zero,
      formats: formats,
    );
  }
}