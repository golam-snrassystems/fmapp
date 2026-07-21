import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/views/eCommerce/home/components/featured_ad_widget.dart';

/// Dialog widget for displaying popup ads
class AdPopupDialog extends StatefulWidget {
  final FeaturedAd ad;
  final VoidCallback onClose;
  final double? aspectRatio;

  const AdPopupDialog({
    super.key,
    required this.ad,
    required this.onClose,
    this.aspectRatio,
  });

  @override
  State<AdPopupDialog> createState() => _AdPopupDialogState();
}

class _AdPopupDialogState extends State<AdPopupDialog> {
  Timer? _autoCloseTimer;
  Timer? _dismissTimer;
  bool _isDisposed = false;
  bool _canBeDismissed = false;

  @override
  void initState() {
    super.initState();
    // Allow dismissing the dialog by tapping outside after 3 seconds
    _dismissTimer = Timer(const Duration(seconds: 3), () {
      if (!_isDisposed && mounted) {
        setState(() {
          _canBeDismissed = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _autoCloseTimer?.cancel();
    _dismissTimer?.cancel();
    super.dispose();
  }

  void _startAutoCloseTimer() {
    // Cancel any existing timer
    _autoCloseTimer?.cancel();

    // Start 5 second timer
    _autoCloseTimer = Timer(const Duration(seconds: 5), () {
      if (!_isDisposed && mounted) {
        debugPrint('⏱️ Auto-closing ad popup after 5 seconds');
        widget.onClose();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold provides a full-screen background that we can tap
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          // If tapped outside the dialog content, check if we can dismiss it
          if (_canBeDismissed) {
            widget.onClose();
          } else {
            debugPrint('🛡️ Ad popup background tap ignored (within first 3s)');
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black54, // Match typical dialog barrier color
          child: Center(
            child: GestureDetector(
              // Prevent taps on the dialog content from bubbling up to the background
              onTap: () {},
              child: Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 16),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Ad content
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: widget.aspectRatio != null
                          ? AspectRatio(
                              aspectRatio: widget.aspectRatio!,
                              child: FeaturedAdWidget(
                                featuredAd: widget.ad,
                                enableFadeIn: false,
                                onLoaded: _startAutoCloseTimer,
                              ),
                            )
                          : FeaturedAdWidget(
                              featuredAd: widget.ad,
                              enableFadeIn: false,
                              onLoaded: _startAutoCloseTimer,
                            ),
                    ),
                    // Close button
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: widget.onClose,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
