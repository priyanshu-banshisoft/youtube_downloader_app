import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/services/simple_youtube_client_service.dart';

final simpleYoutubeClientServiceProvider = Provider((ref) => YouTubeClientService());

final simpleVideoInfoProvider = FutureProvider.family<SimpleVideoInfo, String>((ref, url) async {
  final service = ref.read(simpleYoutubeClientServiceProvider);
  return await service.extractVideoInfo(url);
});