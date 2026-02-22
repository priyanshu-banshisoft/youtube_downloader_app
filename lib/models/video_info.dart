class VideoInfo {
  final String id;
  final String title;
  final String thumbnailUrl;
  final Duration duration;
  final List<VideoFormat> formats;

  VideoInfo({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.duration,
    required this.formats,
  });
}

class VideoFormat {
  final String quality;
  final String mimeType;
  final int bitrate;
  final String url;
  final String? audioQuality;

  VideoFormat({
    required this.quality,
    required this.mimeType,
    required this.bitrate,
    required this.url,
    this.audioQuality,
  });
}