import 'dart:async';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io' show Platform;
import 'package:shared_preferences/shared_preferences.dart';

class VideoInfo {
  final int? id;
  final String videoId;
  final String title;
  final String thumbnailUrl;
  final int duration; // in seconds
  final String filePath;
  final int fileSize;
  final String format;
  final DateTime downloadDate;
  final String? description;

  VideoInfo({
    this.id,
    required this.videoId,
    required this.title,
    required this.thumbnailUrl,
    required this.duration,
    required this.filePath,
    required this.fileSize,
    required this.format,
    required this.downloadDate,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'videoId': videoId,
      'title': title,
      'thumbnailUrl': thumbnailUrl,
      'duration': duration,
      'filePath': filePath,
      'fileSize': fileSize,
      'format': format,
      'downloadDate': downloadDate.millisecondsSinceEpoch,
      'description': description,
    };
  }

  factory VideoInfo.fromMap(Map<String, dynamic> map) {
    return VideoInfo(
      id: map['id'] as int?,
      videoId: map['videoId'] as String,
      title: map['title'] as String,
      thumbnailUrl: map['thumbnailUrl'] as String,
      duration: map['duration'] as int,
      filePath: map['filePath'] as String,
      fileSize: map['fileSize'] as int,
      format: map['format'] as String,
      downloadDate: DateTime.fromMillisecondsSinceEpoch(map['downloadDate'] as int),
      description: map['description'] as String?,
    );
  }
}

class DatabaseAppSettings {
  static const String _downloadPathKey = 'download_path';
  
  static Future<String> getDownloadPath() async {
    final prefs = await SharedPreferences.getInstance();
    // Default to documents directory if not set
    return prefs.getString(_downloadPathKey) ?? '';
  }
  
  static Future<void> setDownloadPath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_downloadPathKey, path);
  }
}

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Initialize FFI for desktop platforms
    if (!Platform.isAndroid && !Platform.isIOS) {
      databaseFactory = databaseFactoryFfi;
    }
    
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'youtube_downloader.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE videos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        videoId TEXT NOT NULL,
        title TEXT NOT NULL,
        thumbnailUrl TEXT NOT NULL,
        duration INTEGER NOT NULL,
        filePath TEXT NOT NULL,
        fileSize INTEGER NOT NULL,
        format TEXT NOT NULL,
        downloadDate INTEGER NOT NULL,
        description TEXT
      )
    ''');
  }

  /// Insert a new video record
  Future<int> insertVideo(VideoInfo video) async {
    final db = await database;
    return await db.insert('videos', video.toMap());
  }

  /// Get all videos
  Future<List<VideoInfo>> getAllVideos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('videos', orderBy: 'downloadDate DESC');
    return List.generate(maps.length, (i) {
      return VideoInfo.fromMap(maps[i]);
    });
  }

  /// Get a video by ID
  Future<VideoInfo?> getVideoById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('videos', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return VideoInfo.fromMap(maps.first);
    }
    return null;
  }

  /// Get a video by videoId
  Future<VideoInfo?> getVideoByVideoId(String videoId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('videos', where: 'videoId = ?', whereArgs: [videoId]);
    if (maps.isNotEmpty) {
      return VideoInfo.fromMap(maps.first);
    }
    return null;
  }

  /// Update a video record
  Future<int> updateVideo(VideoInfo video) async {
    final db = await database;
    return await db.update('videos', video.toMap(), where: 'id = ?', whereArgs: [video.id]);
  }

  /// Delete a video record
  Future<int> deleteVideo(int id) async {
    final db = await database;
    return await db.delete('videos', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete all videos
  Future<int> deleteAllVideos() async {
    final db = await database;
    return await db.delete('videos');
  }
}