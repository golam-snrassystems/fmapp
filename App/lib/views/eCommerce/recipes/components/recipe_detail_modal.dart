import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/models/eCommerce/product/recipe.dart';

class RecipeDetailModal extends StatelessWidget {
  final Recipe recipe;
  final bool isDark;

  const RecipeDetailModal({
    super.key,
    required this.recipe,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 1.0,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[700] : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Recipe Image
                      CachedNetworkImage(
                        imageUrl: recipe.thumbnail,
                        width: double.infinity,
                        height: 250.h,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          child: Icon(
                            Icons.restaurant_menu,
                            size: 80.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Recipe Title
                            Text(
                              recipe.title,
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),

                            if (recipe.productName != null) ...[
                              SizedBox(height: 4.h),
                              Text(
                                recipe.productName!,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color:
                                      isDark ? Colors.white70 : Colors.black54,
                                ),
                              ),
                            ],

                            SizedBox(height: 24.h),

                            // Instructions Section
                            if (recipe.description != null &&
                                recipe.description!.isNotEmpty) ...[
                              Text(
                                'Instructions',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Html(
                                data: recipe.description!,
                                style: {
                                  "body": Style(
                                    margin: Margins.zero,
                                    padding: HtmlPaddings.zero,
                                    fontSize: FontSize(15.sp),
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
                                    lineHeight: LineHeight(1.6),
                                  ),
                                  "p": Style(
                                    fontSize: FontSize(15.sp),
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
                                    lineHeight: LineHeight(1.6),
                                    margin: Margins.only(bottom: 4.h),
                                  ),
                                  "img": Style(
                                    width: Width.auto(),
                                    height: Height.auto(),
                                    margin: Margins.symmetric(vertical: 8.h),
                                  ),
                                  "div": Style(
                                    margin: Margins.only(bottom: 8.h),
                                  ),
                                },
                                extensions: [
                                  TagExtension(
                                    tagsToExtend: {"img"},
                                    builder: (extensionContext) {
                                      final src =
                                          extensionContext.attributes['src'];
                                      if (src == null || src.isEmpty) {
                                        return const SizedBox.shrink();
                                      }

                                      // Parse style attribute for width and float
                                      final style = extensionContext
                                              .attributes['style'] ??
                                          '';
                                      final classAttr = extensionContext
                                              .attributes['class'] ??
                                          '';

                                      double? width;
                                      Alignment alignment =
                                          Alignment.centerLeft;

                                      // Check for float in style or class
                                      if (style.contains('float: right') ||
                                          classAttr
                                              .contains('note-float-right')) {
                                        alignment = Alignment.centerRight;
                                      } else if (style
                                              .contains('float: left') ||
                                          classAttr
                                              .contains('note-float-left')) {
                                        alignment = Alignment.centerLeft;
                                      } else if (style
                                              .contains('text-align: center') ||
                                          classAttr
                                              .contains('note-align-center')) {
                                        alignment = Alignment.center;
                                      }

                                      // Parse width from style
                                      if (style.contains('width:')) {
                                        final widthMatch =
                                            RegExp(r'width:\s*(\d+)%')
                                                .firstMatch(style);
                                        if (widthMatch != null) {
                                          final percentage =
                                              int.parse(widthMatch.group(1)!);
                                          width = MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.9 *
                                              (percentage / 100);
                                        } else {
                                          // Try to parse pixel width
                                          final pxMatch =
                                              RegExp(r'width:\s*(\d+)px')
                                                  .firstMatch(style);
                                          if (pxMatch != null) {
                                            width =
                                                double.parse(pxMatch.group(1)!);
                                          }
                                        }
                                      }

                                      // Default width if not specified
                                      width ??=
                                          MediaQuery.of(context).size.width *
                                              0.9;

                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 8.h, horizontal: 4.w),
                                        child: Align(
                                          alignment: alignment,
                                          child: CachedNetworkImage(
                                            imageUrl: src,
                                            width: width,
                                            fit: BoxFit.contain,
                                            placeholder: (context, url) =>
                                                Container(
                                              width: width,
                                              height: 200.h,
                                              color: isDark
                                                  ? Colors.grey[800]
                                                  : Colors.grey[200],
                                              child: const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    Container(
                                              width: width,
                                              height: 200.h,
                                              color: isDark
                                                  ? Colors.grey[800]
                                                  : Colors.grey[200],
                                              child: Icon(
                                                Icons.broken_image,
                                                size: 60.sp,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
