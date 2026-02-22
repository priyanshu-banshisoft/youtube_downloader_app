class VideoFormatDetail {
  final String id;
  final String url;
  final String? mimeType;
  final int? bitrate;
  final String? quality;
  final String? formatNote;
  final int? width;
  final int? height;
  final String? extension;
  final bool? hasAudio;
  final bool? hasVideo;

  VideoFormatDetail({
    required this.id,
    required this.url,
    this.mimeType,
    this.bitrate,
    this.quality,
    this.formatNote,
    this.width,
    this.height,
    this.extension,
    this.hasAudio,
    this.hasVideo,
  });
}