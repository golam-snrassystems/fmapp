import 'dart:async';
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
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story.dart';
import 'package:fishmongers/services/common/video_cache_service.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_modal_bottom_sheet.dart';
import 'package:visibility_detector/visibility_detector.dart';


/// Featured ad widget displaying image or auto-play muted video
class FeaturedAdWidget extends ConsumerStatefulWidget {
  final FeaturedAd featuredAd;
  final bool enableFadeIn;
  final void Function(double aspectRatio)? onAspectRatioCalculated;
  final VoidCallback? onLoaded;

  const FeaturedAdWidget({
    super.key,
    required this.featuredAd,
    this.enableFadeIn = true,
    this.onAspectRatioCalculated,
    this.onLoaded,
  });

  @override
  ConsumerState<FeaturedAdWidget> createState() => _FeaturedAdWidgetState();
}

class _FeaturedAdWidgetState extends ConsumerState<FeaturedAdWidget> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _hasError = false;
  bool _isImageLoaded = false; // Track if image callback has been called
  bool _isVisible = false;
  bool _isInitializing = false;

  @override
  void initState() {
    super.initState();
    // We delay video initialization until it's actually visible
    // to save resources during initial page load/scroll
  }

  Future<void> _initializeVideo() async {
    if (_isInitializing || _isVideoInitialized || _hasError) return;
    _isInitializing = true;

    try {
      final String videoUrl = widget.featuredAd.mediaUrl;
      
      // Try to get cached file first
      final cachedFile = await ref.read(videoCacheServiceProvider).getCachedVideoFile(videoUrl);
      
      if (cachedFile != null) {
        debugPrint('🎬 [FeaturedAdWidget] Playing from CACHE: ${cachedFile.path}');
        _videoController = VideoPlayerController.file(cachedFile);
      } else {
        debugPrint('🌐 [FeaturedAdWidget] Playing from NETWORK: $videoUrl');
        // Fallback to network if not cached yet
        _videoController = VideoPlayerController.networkUrl(
          Uri.parse(videoUrl),
        );
        
        // Trigger a background download so it's cached for next time
        Future.microtask(() {
          ref.read(videoCacheServiceProvider).preCacheVideo(videoUrl);
        });
      }

      await _videoController!.initialize();
      _videoController!.setLooping(true);
      _videoController!.setVolume(0); // Muted
      
      if (_isVisible) {
        _videoController!.play(); // Only play if still visible
      }

      if (mounted) {
        final videoRatio = _videoController!.value.aspectRatio;
        if (videoRatio > 0) {
          widget.onAspectRatioCalculated?.call(videoRatio);
        }
        setState(() {
          _isVideoInitialized = true;
          _isInitializing = false;
        });
        // Notify that video is loaded and ready
        widget.onLoaded?.call();
      }
    } catch (e) {
      debugPrint('Error initializing video: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _isInitializing = false;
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

    return VisibilityDetector(
      key: Key('ad-${widget.featuredAd.id}-${widget.featuredAd.mediaUrl}'),
      onVisibilityChanged: (info) {
        final visible = info.visibleFraction > 0.5; // At least 50% visible
        if (_isVisible != visible) {
          _isVisible = visible;
          if (_isVisible) {
            if (!_isVideoInitialized && widget.featuredAd.mediaType == 'video') {
              _initializeVideo();
            } else {
              _videoController?.play();
            }
          } else {
            _videoController?.pause();
          }
        }
      },
      child: GestureDetector(
        onTap: widget.featuredAd.isClickable ? () => _handleTap(context) : null,
        child: Container(
          margin: EdgeInsets.only(bottom: 8.h), // Only bottom spacing
          width: double.infinity, // Full width
          child: _buildMediaContent(isDark),
        ),
      ),
    );
  }

  void _handleTap(BuildContext context) {
    // PREFERENCE GUARD: If no location is selected, don't navigate.
    // Instead, open the location selection modal.
    if (ref.read(selectedLocationAddress) == null) {
      debugPrint('🛡️ Ad navigation blocked: No location selected. Opening location picker...');
      showModalBottomSheet(
        isScrollControlled: true,
        backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.8),
        context: context,
        builder: (_) => const AddressModalBottomSheet(isLocationSelection: true),
      );
      return;
    }

    final ad = widget.featuredAd;

    if (ad.clickType == 'page' &&
        ad.targetPage != null &&
        ad.targetPageId != null) {
      // Navigate to specific page based on target type
      switch (ad.targetPage) {
        case 'blog':
          // Navigate to blog details page (same as "View More" on blog)
          debugPrint(
              'Ad blog nav: targetPageId=${ad.targetPageId}, type=${ad.targetPageId.runtimeType}');
          context.nav.pushNamed(Routes.blogDetails, arguments: ad.targetPageId);
          break;

        case 'flash_sale':
          // Navigate to flash sale details page
          context.nav.pushNamed(
            Routes.flashSaleDetails,
            arguments: [ad.targetPageId, ad.title],
          );
          break;

        case 'category':
          // Navigate to products view for this category (same as category icon click)
          context.nav.pushNamed(
            Routes.getProductsViewRouteName(AppConstants.appServiceName),
            arguments: [
              ad.targetPageId, // categoryId (index 0)
              ad.title, // categoryName (index 1)
              null, // sortType (index 2)
              null, // subCategoryId (index 3)
              null, // shopName (index 4)
              <SubCategory>[], // subCategories (index 5)
              <int>[], // variantIds (index 6)
            ],
          );
          break;

        case 'special_category':
          // Find the SpecialCategory object from dashboard data
          final dashboard = ref.read(dashboardControllerProvider).value;
          if (dashboard?.specialCategories != null) {
            final specialCategory = dashboard!.specialCategories!
                .cast<SpecialCategory?>()
                .firstWhere(
                  (sc) => sc?.id == ad.targetPageId,
                  orElse: () => null,
                );
            if (specialCategory != null) {
              context.nav.pushNamed(
                Routes.getSpecialCategoryViewAllRouteName(
                    AppConstants.appServiceName),
                arguments: specialCategory,
              );
            } else {
              debugPrint('Special category not found: ${ad.targetPageId}');
            }
          }
          break;

        case 'story':
          // Find the Story object from dashboard data
          final dashboard = ref.read(dashboardControllerProvider).value;
          Story? story;
          if (dashboard?.storySections != null) {
            for (final section in dashboard!.storySections!) {
              final found = section.stories.cast<Story?>().firstWhere(
                    (s) => s?.id == ad.targetPageId,
                    orElse: () => null,
                  );
              if (found != null) {
                story = found;
                break;
              }
            }
          }
          if (story != null && story.isClickable && story.variants.isNotEmpty) {
            context.nav.pushNamed(
              Routes.getStoryVariantsRouteName(AppConstants.appServiceName),
              arguments: story,
            );
          } else {
            debugPrint('Story not found or not clickable: ${ad.targetPageId}');
          }
          break;

        default:
          debugPrint('Unknown target page: ${ad.targetPage}');
      }
    } else {
      // Check if only 1 item is selected -> Direct Navigation
      final totalItems = ad.variantIds.length + ad.productIds.length;

      if (totalItems == 1) {
        if (ad.variantIds.isNotEmpty) {
          // Single Variant -> Product Details View
          context.nav.pushNamed(
            Routes.getProductDetailsRouteName(AppConstants.appServiceName),
            arguments: ad.variantIds.first,
          );
        } else if (ad.productIds.isNotEmpty) {
          // Single Parent Product -> Parent Product View
          context.nav.pushNamed(
            Routes.getParentProductViewRouteName(AppConstants.appServiceName),
            arguments: ad.productIds.first,
          );
        }
      } else {
        // Multiple items -> navigate to ad variants display (grid)
        context.nav.pushNamed(
          Routes.getAdVariantsRouteName(AppConstants.appServiceName),
          arguments: ad,
        );
      }
    }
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
        fadeInDuration: widget.enableFadeIn
            ? const Duration(milliseconds: 500)
            : Duration.zero,
        fit: BoxFit.fitWidth,
        maxHeightDiskCache: 1080,
        maxWidthDiskCache: 1080,
        memCacheHeight: 1080,
        memCacheWidth: 1080,
        filterQuality: FilterQuality.medium,
        placeholder: (_, __) =>
            _buildLoadingPlaceholder(isDark), // Show loading
        errorWidget: (context, url, error) => _buildErrorPlaceholder(isDark),
        imageBuilder: (context, imageProvider) {
          // Trigger callbacks when image is loaded (only once)
          if (!_isImageLoaded) {
            // Use Future.microtask to avoid changing state during build
            Future.microtask(() async {
              if (mounted && !_isImageLoaded) {
                _isImageLoaded = true;
                widget.onLoaded?.call();

                // Calculate aspect ratio
                final ImageStream stream =
                    imageProvider.resolve(ImageConfiguration.empty);
                final Completer<double> completer = Completer<double>();
                final ImageStreamListener listener = ImageStreamListener(
                  (ImageInfo frame, bool synchronousCall) {
                    if (!completer.isCompleted) {
                      final ratio = frame.image.width / frame.image.height;
                      completer.complete(ratio);
                    }
                  },
                  onError: (dynamic exception, StackTrace? stackTrace) {
                    if (!completer.isCompleted) {
                      completer.completeError(exception);
                    }
                  },
                );

                stream.addListener(listener);
                try {
                  final ratio = await completer.future;
                  if (mounted && ratio > 0) {
                    widget.onAspectRatioCalculated?.call(ratio);
                  }
                } catch (e) {
                  debugPrint('⚠️ Failed to get image aspect ratio: $e');
                } finally {
                  stream.removeListener(listener);
                }
              }
            });
          }

          return Image(
            image: imageProvider,
            fit: BoxFit.fitWidth,
          );
        },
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
