import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/services/database_service.dart';

final databaseServiceProvider = Provider((ref) {
  return DatabaseService();
});

final allVideosProvider = FutureProvider((ref) async {
  final databaseService = ref.watch(databaseServiceProvider);
  return await databaseService.getAllVideos();
});

final deleteVideoProvider = Provider((ref) {
  return (int videoId) async {
    final databaseService = ref.read(databaseServiceProvider);
    return await databaseService.deleteVideo(videoId);
  };
});