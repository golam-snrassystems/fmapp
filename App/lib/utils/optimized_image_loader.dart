import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/image_cache_config.dart';

/// Optimized image loading utility with best practices for performance
class OptimizedImageLoader {
  /// Base URL for image optimization proxy
  static String proxyBaseUrl = AppConstants.baseUrl.replaceAll('/v1', '');
  
  /// Whether to use image optimization proxy
  static bool useProxy = false; // Temporarily disabled until proxy is fixed
  
  /// Get optimized image URL using proxy
  static String getOptimizedImageUrl(String originalUrl, ImageSize size) {
    if (!useProxy) return originalUrl;
    
    // If it's already an optimized URL, return as-is
    if (originalUrl.contains('/images/optimize/')) {
      return originalUrl;
    }
    
    // Encode Firebase URL for proxy
    final encodedUrl = Uri.encodeComponent(originalUrl);
    final sizeName = size.toString().split('.').last.toLowerCase();
    
    return '$proxyBaseUrl/images/optimize/$sizeName/$encodedUrl';
  }
  
  /// Load image with automatic size optimization
  static Widget load({
    required String imageUrl,
    required ImageSize size,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    BorderRadius? borderRadius,
    double? width,
    double? height,
    bool useLazyLoading = true,
  }) {
    // Use optimized URL if proxy is enabled
    final optimizedUrl = useProxy 
        ? getOptimizedImageUrl(imageUrl, size)
        : imageUrl;
    
    // Calculate memory cache dimensions based on size category
    final cacheDimensions = _getCacheDimensions(size);
    
    Widget imageWidget = CachedNetworkImage(
      imageUrl: optimizedUrl,
      cacheManager: CustomImageCacheManager(),
      fit: fit,
      width: width,
      height: height,
      
      // Memory cache optimization - resize in memory
      memCacheWidth: cacheDimensions.width,
      memCacheHeight: cacheDimensions.height,
      
      // Disk cache optimization
      maxWidthDiskCache: cacheDimensions.diskWidth,
      maxHeightDiskCache: cacheDimensions.diskHeight,
      
      // Smooth fade-in animation
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 100),
      
      // Optimized placeholder
      placeholder: (context, url) => placeholder ?? _defaultPlaceholder(size),
      
      // Error handling
      errorWidget: (context, url, error) => errorWidget ?? _defaultErrorWidget(size),
    );
    
    // Apply border radius if provided
    if (borderRadius != null) {
      imageWidget = ClipRRect(
        borderRadius: borderRadius,
        child: imageWidget,
      );
    }
    
    return imageWidget;
  }
  
  /// Load image using CachedNetworkImageProvider for DecorationImage
  static ImageProvider loadProvider({
    required String imageUrl,
    required ImageSize size,
  }) {
    final cacheDimensions = _getCacheDimensions(size);
    final optimizedUrl = useProxy 
        ? getOptimizedImageUrl(imageUrl, size)
        : imageUrl;
    
    return CachedNetworkImageProvider(
      optimizedUrl,
      cacheManager: CustomImageCacheManager(),
      maxWidth: cacheDimensions.diskWidth,
      maxHeight: cacheDimensions.diskHeight,
      errorListener: (error) => debugPrint('Image load error: $error'),
    );
  }
  
  /// Preload critical images for instant display
  static Future<void> preloadImages(
    BuildContext context,
    List<String> imageUrls, {
    ImageSize size = ImageSize.medium,
    int maxConcurrent = 3,
  }) async {
    final cacheDimensions = _getCacheDimensions(size);
    
    // Load images in batches to avoid overwhelming network
    for (var i = 0; i < imageUrls.length; i += maxConcurrent) {
      final batch = imageUrls.sublist(
        i, 
        i + maxConcurrent < imageUrls.length ? i + maxConcurrent : imageUrls.length
      );
      
      await Future.wait(batch.map((url) async {
        try {
          final optimizedUrl = useProxy 
              ? getOptimizedImageUrl(url, size)
              : url;
              
          await precacheImage(
            CachedNetworkImageProvider(
              optimizedUrl,
              cacheManager: CustomImageCacheManager(),
              maxWidth: cacheDimensions.diskWidth,
              maxHeight: cacheDimensions.diskHeight,
            ),
            context,
          );
        } catch (e) {
          debugPrint('Failed to preload image: $url - $e');
        }
      }));
    }
  }
  
  /// Get cache dimensions based on image size category
  static _CacheDimensions _getCacheDimensions(ImageSize size) {
    switch (size) {
      case ImageSize.thumbnail:
        return _CacheDimensions(
          width: 150,
          height: 150,
          diskWidth: 200,
          diskHeight: 200,
        );
      case ImageSize.small:
        return _CacheDimensions(
          width: 300,
          height: 300,
          diskWidth: 400,
          diskHeight: 400,
        );
      case ImageSize.medium:
        return _CacheDimensions(
          width: 600,
          height: 600,
          diskWidth: 800,
          diskHeight: 800,
        );
      case ImageSize.large:
        return _CacheDimensions(
          width: 1200,
          height: 1200,
          diskWidth: 1600,
          diskHeight: 1600,
        );
      case ImageSize.original:
        return _CacheDimensions(
          width: null,
          height: null,
          diskWidth: null,
          diskHeight: null,
        );
    }
  }
  
  /// Default shimmer placeholder
  static Widget _defaultPlaceholder(ImageSize size) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        color: Colors.white,
      ),
    );
  }
  
  /// Default error widget
  static Widget _defaultErrorWidget(ImageSize size) {
    final iconSize = size == ImageSize.thumbnail ? 24.sp : 36.sp;
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Icon(
          Icons.broken_image,
          size: iconSize,
          color: Colors.grey[400],
        ),
      ),
    );
  }
}

/// Image size categories for optimization
enum ImageSize {
  thumbnail,  // 150x150 - for tiny previews
  small,      // 300x300 - for list items
  medium,     // 600x600 - for product cards
  large,      // 1200x1200 - for detail views
  original,   // No resize - for zoom/full screen
}

/// Internal class for cache dimensions
class _CacheDimensions {
  final int? width;
  final int? height;
  final int? diskWidth;
  final int? diskHeight;
  
  _CacheDimensions({
    required this.width,
    required this.height,
    required this.diskWidth,
    required this.diskHeight,
  });
}
