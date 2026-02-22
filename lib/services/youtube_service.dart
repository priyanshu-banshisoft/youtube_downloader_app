import 'package:youtube_downloader_app/models/video_info.dart';
import 'package:youtube_downloader_app/services/youtube_client_service.dart';

class YouTubeService {
  final YouTubeClientService _clientService = YouTubeClientService();
  
  /// Fetch video information from YouTube using local processing
  Future<VideoInfo> fetchVideoInfo(String videoUrl) async {
    // Use the client-side service for local processing
    // Don't catch errors here so they propagate to the UI
    return await _clientService.extractVideoInfo(videoUrl);
  }
  
  /// Download a video/audio file using local processing
  Future<void> downloadFile(
    String url, 
    String format,
    Function(double) onProgress,
  ) async {
    // Use the client-side service for local downloading
    await _clientService.downloadVideo(url, format, onProgress);
  }
}