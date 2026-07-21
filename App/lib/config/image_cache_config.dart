import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:fishmongers/config/app_constants.dart';

/// Custom cache manager with optimized settings for image caching
class CustomImageCacheManager extends CacheManager {
  static const key = 'customImageCache';
  
  static CustomImageCacheManager? _instance;
  
  factory CustomImageCacheManager() {
    _instance ??= CustomImageCacheManager._();
    return _instance!;
  }
  
  CustomImageCacheManager._() : super(
    Config(
      key,
      // Cache for 15 days (reduced from 30)
      stalePeriod: const Duration(days: 15),
      // Maximum 800 cached objects
      maxNrOfCacheObjects: 800,
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}

/// Configuration for image cache settings
class ImageCacheConfig {
  /// Maximum allowed disk cache size in bytes (250 MB)
  static const int maxDiskCacheSizeBytes = 250 * 1024 * 1024;

  /// Initialize image cache with optimal settings
  static Future<void> initialize() async {
    // Increase image cache size (default is 1000 images, 100MB)
    // This keeps more images in memory for instant display
    PaintingBinding.instance.imageCache.maximumSize = 500; // Number of images
    PaintingBinding.instance.imageCache.maximumSizeBytes = 150 * 1024 * 1024; // 150MB

    // Daily Cache Cleaning Check (Non-blocking)
    // We don't await this to keep startup fast
    Future.microtask(() async {
      try {
        final box = Hive.box(AppConstants.appSettingsBox);
        final lastCleanup = box.get('last_image_cache_cleanup', defaultValue: '');
        final today = DateTime.now().toIso8601String().split('T')[0];

        if (lastCleanup != today) {
          debugPrint('🧹 New day detected ($today). Checking disk cache usage in background...');
          await _enforceDiskCacheLimit();
          await box.put('last_image_cache_cleanup', today);
        }
      } catch (e) {
        debugPrint('❌ Error during daily cache cleanup check: $e');
      }
    });
  }

  /// Check disk usage and clear cache if it exceeds the limit
  static Future<void> _enforceDiskCacheLimit() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final imageCacheDir = Directory('${cacheDir.path}/${CustomImageCacheManager.key}');
      
      if (await imageCacheDir.exists()) {
        int totalSize = 0;
        await for (var file in imageCacheDir.list(recursive: true)) {
          if (file is File) {
            totalSize += await file.length();
          }
        }
        
        final sizeInMb = totalSize / (1024 * 1024);
        debugPrint('📦 Current disk cache size: ${sizeInMb.toStringAsFixed(2)} MB');

        if (totalSize > maxDiskCacheSizeBytes) {
          debugPrint('⚠️ Disk cache exceeds ${maxDiskCacheSizeBytes / (1024 * 1024)} MB. Clearing...');
          await clearCache();
          debugPrint('✅ Disk cache cleared to free up space.');
        } else {
          debugPrint('✅ Disk cache size is within limits.');
        }
      }
    } catch (e) {
      debugPrint('❌ Error enforcing disk cache limit: $e');
    }
  }
  
  /// Clear all cached images (use for logout or settings)
  static Future<void> clearCache() async {
    await CustomImageCacheManager().emptyCache();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }
  
  /// Get cache size information
  static Future<Map<String, dynamic>> getCacheInfo() async {
    final cacheManager = CustomImageCacheManager();
    // Get cache info without storing unused variable
    await cacheManager.getFileFromCache(CustomImageCacheManager.key);
    
    return {
      'memoryImageCount': PaintingBinding.instance.imageCache.currentSize,
      'memoryImageBytes': PaintingBinding.instance.imageCache.currentSizeBytes,
      'maxMemoryImages': PaintingBinding.instance.imageCache.maximumSize,
      'maxMemoryBytes': PaintingBinding.instance.imageCache.maximumSizeBytes,
    };
  }
}
