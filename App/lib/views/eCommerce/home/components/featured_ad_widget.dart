import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:video_player/video_player.dart';

/// Featured ad widget displaying image or auto-play muted video
class FeaturedAdWidget extends ConsumerStatefulWidget {
  final FeaturedAd featuredAd;
  
  const FeaturedAdWidget({
    super.key,
    required this.featuredAd,
  });

  @override
  ConsumerState<FeaturedAdWidget> createState() => _FeaturedAdWidgetState();
}

class _FeaturedAdWidgetState extends ConsumerState<FeaturedAdWidget> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (widget.featuredAd.mediaType == 'video') {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    try {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(widget.featuredAd.mediaUrl),
      );
      
      await _videoController!.initialize();
      _videoController!.setLooping(true);
      _videoController!.setVolume(0); // Muted
      _videoController!.play(); // Auto-play
      
      if (mounted) {
        setState(() {
          _isVideoInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing video: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();

    return GestureDetector(
      onTap: () {
        // Navigate to featured ad products page
        context.nav.pushNamed(
          Routes.getProductsViewRouteName(AppConstants.appServiceName),
          arguments: [
            null, // variantId
            widget.featuredAd.title,
            null, // argument
            null, // categoryId
            null, // shopId
            [], // subCategories
            widget.featuredAd.variantIds, // featured ad variant IDs
          ],
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h), // Only bottom spacing
        width: double.infinity, // Full width
        child: _buildMediaContent(isDark),
      ),
    );
  }

  Widget _buildMediaContent(bool isDark) {
    if (widget.featuredAd.mediaType == 'video') {
      if (_hasError) {
        // Fallback to showing error
        return _buildErrorPlaceholder(isDark);
      }
      
      if (!_isVideoInitialized) {
        // Show loading
        return _buildLoadingPlaceholder(isDark);
      }

      return Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(_videoController!),
          // Play indicator overlay (optional)
          Positioned(
            bottom: 8.h,
            right: 8.w,
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 16.sp,
              ),
            ),
          ),
        ],
      );
    } else {
      // Image - High quality settings
      return CachedNetworkImage(
        imageUrl: widget.featuredAd.mediaUrl,
        fit: BoxFit.contain, // Fit entire image without cropping
        maxHeightDiskCache: 1920, // High quality cache
        maxWidthDiskCache: 1920,
        memCacheHeight: 1920,
        memCacheWidth: 1920,
        filterQuality: FilterQuality.high, // High quality rendering
        placeholder: (context, url) => _buildLoadingPlaceholder(isDark),
        errorWidget: (context, url, error) => _buildErrorPlaceholder(isDark),
      );
    }
  }

  Widget _buildLoadingPlaceholder(bool isDark) {
    return Container(
      color: isDark ? Colors.grey[850] : Colors.grey[200],
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorPlaceholder(bool isDark) {
    return Container(
      color: isDark ? Colors.grey[850] : Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48.sp,
              color: Colors.grey,
            ),
            SizedBox(height: 8.h),
            Text(
              'Failed to load ad',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
