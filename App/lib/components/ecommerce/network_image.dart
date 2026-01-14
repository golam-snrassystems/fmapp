import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:shimmer/shimmer.dart';

Widget networkImage(String? url, {double? width, double? height, BoxFit? fit}) {
  if (url == null || url.isEmpty) return SizedBox.shrink();

  // Debug: Print the image URL to see what's being received
  print('🖼️ Loading image: $url');

  final isDark = isDarkMode();
  final baseColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
  final highlightColor = isDark ? Colors.grey.shade700 : Colors.grey.shade100;

  return CachedNetworkImage(
    imageUrl: url,
    height: height,
    width: width,
    fit: fit,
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
      // Debug: Print error details
      print('❌ Image load error for $url: $error');
      return Icon(
        Icons.broken_image,
        color: Colors.red,
      );
    },
  );
}
