import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_downloader_app/models/video_info.dart';
import 'package:youtube_downloader_app/models/download_task.dart';
import 'package:youtube_downloader_app/models/app_settings.dart';

void main() {
  group('Models', () {
    test('VideoInfo can be created', () {
      final videoInfo = VideoInfo(
        id: 'test_id',
        title: 'Test Video',
        thumbnailUrl: 'https://example.com/thumbnail.jpg',
        duration: Duration(minutes: 5),
        formats: [],
      );

      expect(videoInfo.id, 'test_id');
      expect(videoInfo.title, 'Test Video');
    });

    test('DownloadTask can be created', () {
      final task = DownloadTask(
        id: 'task_id',
        videoId: 'video_id',
        title: 'Test Video',
        url: 'https://example.com/video.mp4',
        filePath: '/path/to/video.mp4',
        format: 'mp4',
        status: DownloadStatus.queued,
        progress: 0.0,
        speed: 0,
        addedTime: DateTime.now(),
      );

      expect(task.id, 'task_id');
      expect(task.status, DownloadStatus.queued);
    });

    test('AppSettings can be created', () {
      final settings = AppSettings(
        isDarkMode: true,
        lastDownloadChoice: '720p',
        autoDownloadEnabled: false,
        downloadLocation: '/downloads',
      );

      expect(settings.isDarkMode, true);
      expect(settings.lastDownloadChoice, '720p');
    });
  });
}