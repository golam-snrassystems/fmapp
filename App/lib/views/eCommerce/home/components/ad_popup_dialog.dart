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
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _autoCloseTimer?.cancel();
    super.dispose();
  }

  void _startAutoCloseTimer() {
    // Cancel any existing timer
    _autoCloseTimer?.cancel();

    // Start 3 second timer
    _autoCloseTimer = Timer(const Duration(seconds: 3), () {
      if (!_isDisposed && mounted) {
        debugPrint('⏱️ Auto-closing ad popup after 3 seconds');
        widget.onClose();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Stack(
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
    );
  }
}
