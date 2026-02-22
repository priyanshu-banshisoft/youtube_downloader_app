// import 'dart:async';
// import 'package:receive_sharing_intent/receive_sharing_intent.dart';
// import 'package:flutter/services.dart';
//
// class SharingIntentHandler {
//   StreamSubscription? _intentDataStreamSubscription;
//   List<SharedMediaFile>? _lastSharedMedia;
//
//   /// Initialize sharing intent listener
//   void initListener(Function(String) onYouTubeUrlShared) {
//     try {
//       // Listen for sharing intents
//       _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen(
//         (List<SharedMediaFile> mediaFiles) {
//           _processSharedMedia(mediaFiles, onYouTubeUrlShared);
//         },
//         onError: (err) {
//           _reportError('SharingIntentStream', err.toString());
//         },
//       );
//
//       // Get the initial sharing intent
//       ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> mediaFiles) {
//         _processSharedMedia(mediaFiles, onYouTubeUrlShared);
//         // Reset the intent data
//         ReceiveSharingIntent.instance.reset();
//       }).catchError((error) {
//         _reportError('SharingIntentInitial', error.toString());
//       });
//     } catch (e) {
//       _reportError('SharingIntentInit', e.toString());
//     }
//   }
//
//   /// Process shared media files
//   void _processSharedMedia(List<SharedMediaFile> mediaFiles, Function(String) onYouTubeUrlShared) {
//     try {
//       final textContent = _extractTextContent(mediaFiles);
//       if (textContent != null && _isYouTubeUrl(textContent)) {
//         onYouTubeUrlShared(textContent);
//       } else {
//         // Try to extract YouTube URL from text content
//         final youtubeUrl = _extractYouTubeUrl(textContent ?? '');
//         if (youtubeUrl != null) {
//           onYouTubeUrlShared(youtubeUrl);
//         }
//       }
//     } catch (e) {
//       _reportError('SharingIntentProcess', e.toString());
//     }
//   }
//
//   /// Extract text content from shared media files
//   String? _extractTextContent(List<SharedMediaFile> mediaFiles) {
//     for (final mediaFile in mediaFiles) {
//       // Check if it's a text or URL type
//       if (mediaFile.type == SharedMediaType.text || mediaFile.type == SharedMediaType.url) {
//         return mediaFile.path;
//       }
//       // For files, check if the path looks like a URL
//       if (mediaFile.type == SharedMediaType.file && _isYouTubeUrl(mediaFile.path)) {
//         return mediaFile.path;
//       }
//     }
//     return null;
//   }
//
//   /// Extract YouTube URL from text content
//   String? _extractYouTubeUrl(String text) {
//     // Regular expression to match YouTube URLs
//     final youtubeRegex = RegExp(
//       r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:watch\?v=|embed\/|v\/)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
//       caseSensitive: false,
//     );
//
//     final match = youtubeRegex.firstMatch(text);
//     if (match != null) {
//       final videoId = match.group(1);
//       return 'https://www.youtube.com/watch?v=$videoId';
//     }
//
//     return null;
//   }
//
//   /// Check if string is a YouTube URL
//   bool _isYouTubeUrl(String text) {
//     return text.contains('youtube.com') || text.contains('youtu.be');
//   }
//
//   /// Report error to main app
//   void _reportError(String type, String message) {
//     try {
//       final platform = MethodChannel('youtube_downloader_app/errors');
//       platform.invokeMethod('addError', {
//         'type': type,
//         'message': message,
//       });
//     } catch (e) {
//       // Silently ignore errors in error reporting
//     }
//   }
//
//   /// Dispose of the listener
//   void dispose() {
//     _intentDataStreamSubscription?.cancel();
//   }
// }