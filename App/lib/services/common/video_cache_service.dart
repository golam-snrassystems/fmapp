import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Custom cache manager with optimized settings for video caching
class CustomVideoCacheManager extends CacheManager {
  static const key = 'customVideoCache';
  
  static CustomVideoCacheManager? _instance;
  
  factory CustomVideoCacheManager() {
    _instance ??= CustomVideoCacheManager._();
    return _instance!;
  }
  
  CustomVideoCacheManager._() : super(
    Config(
      key,
      // Cache for 7 days
      stalePeriod: const Duration(days: 7),
      // Maximum 50 cached videos (to prevent excessive disk usage)
      maxNrOfCacheObjects: 50,
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}

class VideoCacheService {
  final CacheManager _cacheManager = CustomVideoCacheManager();

  /// Pre-cache a video in the background without blocking the UI
  Future<void> preCacheVideo(String url) async {
    if (url.isEmpty) return;
    
    try {
      // Check if already in cache first
      final FileInfo? fileInfo = await _cacheManager.getFileFromCache(url);
      if (fileInfo != null) {
        debugPrint('🎬 [VideoCache] Already cached: $url');
        return;
      }

      debugPrint('🎬 [VideoCache] PRE-CACHING started: $url');
      // Download file to cache in background
      await _cacheManager.downloadFile(url);
      debugPrint('✅ [VideoCache] PRE-CACHING complete: $url');
    } catch (e) {
      debugPrint('⚠️ [VideoCache] PRE-CACHING failed for $url: $e');
    }
  }

  /// Get the cached file if it exists, otherwise return null
  /// This is fast and non-blocking for the UI
  Future<File?> getCachedVideoFile(String url) async {
    if (url.isEmpty) return null;
    
    try {
      final FileInfo? fileInfo = await _cacheManager.getFileFromCache(url);
      if (fileInfo != null) {
        debugPrint('✅ [VideoCache] Cache HIT for: $url');
        return fileInfo.file;
      }
      debugPrint('🌐 [VideoCache] Cache MISS for: $url');
      return null;
    } catch (e) {
      debugPrint('⚠️ [VideoCache] Error checking cache: $e');
      return null;
    }
  }

  /// Clean old or excessive video cache 
  /// Usually called during app startup
  Future<void> cleanCacheIfNeeded() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final videoCacheDir = Directory('${cacheDir.path}/${CustomVideoCacheManager.key}');
      
      if (await videoCacheDir.exists()) {
        int totalSize = 0;
        await for (var file in videoCacheDir.list(recursive: true)) {
          if (file is File) {
            totalSize += await file.length();
          }
        }
        
        final sizeInMb = totalSize / (1024 * 1024);
        debugPrint('📦 Current Video Cache Size: ${sizeInMb.toStringAsFixed(2)} MB');

        // 500 MB limit for videos
        if (totalSize > 500 * 1024 * 1024) {
          debugPrint('⚠️ Video cache exceeds 500MB. Clearing...');
          await CustomVideoCacheManager().emptyCache();
          debugPrint('✅ Video cache cleared to free up space.');
        }
      }
    } catch (e) {
      debugPrint('❌ Error enforcing video cache limit: $e');
    }
  }
}

final videoCacheServiceProvider = Provider((ref) => VideoCacheService());
