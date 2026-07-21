import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fishmongers/config/image_cache_config.dart';

Widget networkImage(String? url,
    {double? width,
    double? height,
    BoxFit? fit,
    int? memCacheWidth,
    int? memCacheHeight}) {
  if (url == null || url.isEmpty) return SizedBox.shrink();

  final isDark = isDarkMode();
  final baseColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
  final highlightColor = isDark ? Colors.grey.shade700 : Colors.grey.shade100;

  int? calculatedMemCacheWidth = memCacheWidth;
  int? calculatedMemCacheHeight = memCacheHeight;

  if (calculatedMemCacheWidth == null && width != null && width > 0) {
    calculatedMemCacheWidth = (width * 2.5).toInt();
  }
  if (calculatedMemCacheHeight == null && height != null && height > 0) {
    calculatedMemCacheHeight = (height * 2.5).toInt();
  }

  // If both are still null (no width/height specified), set a sensible upper cap
  if (calculatedMemCacheWidth == null && calculatedMemCacheHeight == null) {
    calculatedMemCacheWidth = 800; // Cap at 800px width in memory
  }

  return CachedNetworkImage(
    imageUrl: url,
    cacheManager: CustomImageCacheManager(),
    height: height,
    width: width,
    fit: fit,
    memCacheWidth: calculatedMemCacheWidth,
    memCacheHeight: calculatedMemCacheHeight,
    placeholder: (context, url) => Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        height: height,
        width: width,
        color: baseColor,
      ),
    ),
    errorWidget: (context, url, error) {
      return Icon(
        Icons.broken_image,
        color: Colors.red,
      );
    },
  );
}
