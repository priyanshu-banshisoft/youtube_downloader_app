import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/models/video_info.dart';
import 'package:youtube_downloader_app/services/youtube_client_service.dart';

final youtubeClientServiceProvider = Provider((ref) => YouTubeClientService());

final videoInfoProvider = FutureProvider.family<VideoInfo, String>((ref, url) async {
  final service = ref.read(youtubeClientServiceProvider);
  return await service.extractVideoInfo(url);
});