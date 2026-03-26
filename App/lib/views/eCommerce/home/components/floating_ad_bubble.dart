import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FloatingAdBubble extends StatefulWidget {
  final List<FeaturedAd> ads;
  final Function(FeaturedAd) onTap;
  final VoidCallback onClose;
  final double bottomPosition;
  final bool startCycling;

  const FloatingAdBubble({
    super.key,
    required this.ads,
    required this.onTap,
    required this.onClose,
    required this.bottomPosition,
    this.startCycling = false,
  });

  @override
  State<FloatingAdBubble> createState() => _FloatingAdBubbleState();
}

class _FloatingAdBubbleState extends State<FloatingAdBubble>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  Timer? _timer;
  int _currentIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  Timer? _visibilityTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    // Setup intro animation
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnimation =
        CurvedAnimation(parent: _animationController, curve: Curves.elasticOut);

    _startAutoScroll();
    _startVisibilityCycle();
  }

  @override
  void didUpdateWidget(FloatingAdBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ads.length != oldWidget.ads.length ||
        widget.startCycling != oldWidget.startCycling) {
      _startAutoScroll();
      _startVisibilityCycle();
    }
  }

  void _startVisibilityCycle() {
    _visibilityTimer?.cancel();
    if (widget.ads.isEmpty) return;

    // If we shouldn't cycle yet, just ensure it's visible and return
    if (!widget.startCycling) {
      _animationController.forward();
      return;
    }

    // Initial show
    _animationController.forward();

    // Hide after 7 seconds
    Timer(const Duration(seconds: 7), () {
      if (mounted) {
        _animationController.reverse();
      }
    });

    // Start 17s cycle (7s show + 10s hide)
    _visibilityTimer = Timer.periodic(const Duration(seconds: 17), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      // Reappear at start of each 17s block
      _animationController.forward();

      // Disappear after 7 seconds
      Timer(const Duration(seconds: 7), () {
        if (mounted) {
          _animationController.reverse();
        }
      });
    });
  }

  void _startAutoScroll() {
    _timer?.cancel();
    if (widget.ads.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          _currentIndex++;
          if (_currentIndex >= widget.ads.length) {
            _currentIndex = 0;
          }
        });

        if (_pageController.hasClients) {
          _pageController.animateToPage(
            _currentIndex,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOutBack,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _visibilityTimer?.cancel();
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ads.isEmpty) return const SizedBox.shrink();

    return Positioned(
      bottom: widget.bottomPosition,
      right: 16.w,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () {
                widget.onTap(widget.ads[_currentIndex]);
              },
              child: Container(
                width: 75.w,
                height: 75.w, // Ensure it is perfectly square
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: Theme.of(context).primaryColor,
                    width: 2.w,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: PageView.builder(
                    controller: _pageController,
                    physics:
                        const NeverScrollableScrollPhysics(), // Only auto-scroll
                    itemCount: widget.ads.length,
                    itemBuilder: (context, index) {
                      final ad = widget.ads[index];
                      // If it's a video, fallback to rendering a placeholder or icon
                      // since we don't want multiple videos playing in bubbles
                      if (ad.mediaType == 'video') {
                        return Container(
                          color: Colors.black87,
                          child: Center(
                            child: Icon(Icons.play_circle_outline,
                                color: Colors.white, size: 30.sp),
                          ),
                        );
                      }

                      return CachedNetworkImage(
                        imageUrl: ad.mediaUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2)),
                        errorWidget: (context, url, error) =>
                            const Center(child: Icon(Icons.error)),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Close button in top right
            Positioned(
              top: -8.w,
              right: -8.w,
              child: GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.w),
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
