import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fishmongers/config/image_cache_config.dart';


/// Image size categories for optimization
enum ImageSize {
  thumbnail,  // 150x150 - for tiny previews
  small,      // 300x300 - for list items
  medium,     // 600x600 - for product cards
  large,      // 1200x1200 - for detail views
  original,   // No resize - for zoom/full screen
}

/// Lazy loading image widget that only loads when visible
class LazyImageLoader extends StatefulWidget {
  final String imageUrl;
  final ImageSize size;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool useOptimizedUrl;
  final VoidCallback? onLoad;
  
  const LazyImageLoader({
    super.key,
    required this.imageUrl,
    required this.size,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
    this.useOptimizedUrl = false, // Temporarily disabled until proxy is fixed
    this.onLoad,
  });

  @override
  State<LazyImageLoader> createState() => _LazyImageLoaderState();
}

class _LazyImageLoaderState extends State<LazyImageLoader> {
  bool _hasError = false;

  @override
  Widget build(BuildContext context) {
    return _buildImage();
  }

  Widget _buildImage() {
    if (_hasError) {
      return _buildErrorWidget();
    }

    // Always use original Firebase URL for now (bypass proxy)
    final imageUrl = widget.imageUrl;

    return ClipRRect(
      borderRadius: widget.borderRadius ?? BorderRadius.zero,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        cacheManager: CustomImageCacheManager(),
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        memCacheWidth: _getCacheWidth(),
        memCacheHeight: _getCacheHeight(),
        maxWidthDiskCache: _getDiskCacheWidth(),
        maxHeightDiskCache: _getDiskCacheHeight(),
        placeholder: (context, url) => widget.placeholder ?? _buildPlaceholder(),
        imageBuilder: (context, imageProvider) {
          if (widget.onLoad != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) widget.onLoad!();
            });
          }
          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: imageProvider,
                fit: widget.fit,
              ),
            ),
          );
        },
        errorWidget: (context, url, error) {
          _hasError = true;
          return widget.errorWidget ?? _buildErrorWidget();
        },
        fadeInDuration: const Duration(milliseconds: 300),
        fadeOutDuration: const Duration(milliseconds: 100),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey[200],
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey[200],
      child: const Icon(Icons.broken_image, color: Colors.grey),
    );
  }

  int? _getCacheWidth() {
    switch (widget.size) {
      case ImageSize.thumbnail: return 150;
      case ImageSize.small: return 300;
      case ImageSize.medium: return 600;
      case ImageSize.large: return 1200;
      default: return null;
    }
  }

  int? _getCacheHeight() {
    switch (widget.size) {
      case ImageSize.thumbnail: return 150;
      case ImageSize.small: return 300;
      case ImageSize.medium: return 600;
      case ImageSize.large: return 1200;
      default: return null;
    }
  }

  int? _getDiskCacheWidth() {
    switch (widget.size) {
      case ImageSize.thumbnail: return 200;
      case ImageSize.small: return 400;
      case ImageSize.medium: return 800;
      case ImageSize.large: return 1600;
      default: return null;
    }
  }

  int? _getDiskCacheHeight() {
    switch (widget.size) {
      case ImageSize.thumbnail: return 200;
      case ImageSize.small: return 400;
      case ImageSize.medium: return 800;
      case ImageSize.large: return 1600;
      default: return null;
    }
  }


}

