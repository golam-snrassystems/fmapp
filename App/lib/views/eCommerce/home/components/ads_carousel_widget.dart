import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/views/eCommerce/home/components/featured_ad_widget.dart';

/// Auto-scrolling carousel for multiple ads
/// Shows single ad without carousel if only one ad is available
class AdsCarouselWidget extends StatelessWidget {
  final List<FeaturedAd> ads;

  const AdsCarouselWidget({
    super.key,
    required this.ads,
  });

  @override
  Widget build(BuildContext context) {
    if (ads.isEmpty) {
      return const SizedBox.shrink();
    }

    // Show single ad without carousel if only one ad
    if (ads.length == 1) {
      return FeaturedAdWidget(featuredAd: ads.first);
    }

    // Multiple ads - use carousel with auto-scroll
    return CarouselSlider.builder(
      itemCount: ads.length,
      options: CarouselOptions(
        aspectRatio: 16 / 9, // Standard widescreen ratio (adjusts height automatically)
        viewportFraction: 1.0, // Full width
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 5), // Slower than banner (typically 3s)
        autoPlayAnimationDuration: const Duration(milliseconds: 1000),
        enlargeCenterPage: false,
        enableInfiniteScroll: true,
        pauseAutoPlayOnTouch: true,
        pauseAutoPlayOnManualNavigate: true,
        // No page indicator needed
      ),
      itemBuilder: (context, index, realIndex) {
        return FeaturedAdWidget(featuredAd: ads[index]);
      },
    );
  }
}
