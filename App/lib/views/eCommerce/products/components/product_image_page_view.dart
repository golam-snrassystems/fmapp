import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/network_image.dart';
import 'package:fishmongers/components/ecommerce/zoom_able_image.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/product/product_details.dart';
import 'package:fishmongers/views/eCommerce/products/components/video_player.dart';

import '../../../../config/app_constants.dart';

class ProductImagePageView extends ConsumerStatefulWidget {
  final ProductDetails productDetails;
  final double height;
  const ProductImagePageView({
    super.key,
    required this.productDetails,
    this.height = 416,
  });

  @override
  ConsumerState<ProductImagePageView> createState() =>
      _ProductImagePageViewState();
}

class _ProductImagePageViewState extends ConsumerState<ProductImagePageView> {
  PageController pageController = PageController();
  Timer? _timer;
  int _lastImageCount = 0;
  int _imageCount = 0;
  bool _isAutoscrollDisabled = false;
  bool _ignoreNextSignal = false;

  @override
  void initState() {
    // ignore: unused_result
    Future.microtask(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        var _ = ref.refresh(currentPageController);
        pageController.addListener(() {
          if (_imageCount == 0) return;
          int? newPage = pageController.page?.round();
          int modPage = newPage! % _imageCount;
          if (modPage != ref.read(currentPageController)) {
            setState(() {
              ref.read(currentPageController.notifier).state = modPage;
            });
          }
        });
      });
      Future.delayed(Duration.zero)
          .then((_) => ref.read(currentPageController.notifier).state = 0);
    });
    super.initState();
  }

  void _startTimer(int imageCount) {
    if (imageCount == _lastImageCount) return;
    _lastImageCount = imageCount;
    _timer?.cancel();

    if (imageCount > 1) {
      _scheduleNextScroll(imageCount);
    }
  }

  void _scheduleNextScroll(int imageCount) {
    if (!mounted || _isAutoscrollDisabled) return;
    int delaySeconds = 4;
    _timer = Timer(Duration(seconds: delaySeconds), () {
      if (pageController.hasClients) {
        int currentPage = pageController.page?.round() ?? 0;
        int nextPage = currentPage + 1;

        pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        scrollToSelected(nextPage % imageCount);
      }
      _scheduleNextScroll(imageCount);
    });
  }

  ScrollController scrollController = ScrollController();
  final int visibleItems = 5;
  void scrollToSelected(int index) {
    // item width + margin approximation
    double itemWidth = 50.w + 8.w; // 50 width + 4+4 margin
    double screenWidth = MediaQuery.of(context).size.width;
    double offset = index * itemWidth - (screenWidth / 2) + (itemWidth / 2);

    scrollController.animateTo(
      offset.clamp(
        scrollController.position.minScrollExtent,
        scrollController.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
    pageController.dispose();
    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // double screenWidth = MediaQuery.of(context).size.width;
    // double itemWidth = screenWidth / visibleItems;

    // Use variant images if available, otherwise fall back to product thumbnails
    final images = widget.productDetails.product.thumbnails;
    _imageCount = images.length;

    // Start timer when we know how many images there are
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTimer(images.length);
    });

    // Listen for global interaction signals to resume autoscroll
    ref.listen(globalInteractionSignalProvider, (previous, next) {
      if (_isAutoscrollDisabled) {
        if (_ignoreNextSignal) {
          _ignoreNextSignal = false;
        } else {
          if (mounted) {
            setState(() {
              _isAutoscrollDisabled = false;
            });
            _startTimer(_imageCount);
          }
        }
      }
    });

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: widget.height.h,
          child: Listener(
            onPointerDown: (_) {
              _ignoreNextSignal = true;
              if (!_isAutoscrollDisabled) {
                setState(() {
                  _isAutoscrollDisabled = true;
                });
              }
              _timer?.cancel();
            },
            child: PageView.builder(
              controller: pageController,
            itemBuilder: (context, index) {
              final actualIndex = index % images.length;
              final fileSystem = images[actualIndex].type;
              final url = images[actualIndex].thumbnail;
              if (fileSystem == FileSystem.file.name) {
                return VideoPlayer(
                  videoUrl:
                      // 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'
                      url ?? '',
                );
              } else {
                // Default to image for null or 'image' type
                return InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ZoomAbleImageView(
                                  url: url,
                                )));
                  },
                  child: networkImage(
                    url ?? '',
                    fit: BoxFit.cover,
                  ),
                );
              }
            },
          ),
        ),
      ),
        Positioned(
          bottom: 8.h,
          left: 0,
          right: 0,
          child: Center(
            child: SizedBox(
              height: 50.h,
              width: 282.w,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double listWidth = constraints.maxWidth;
                  double maxItemWidth = 50.w;
                  double minItemWidth = 50.w;
                  double itemMargin = 4.w;

                  return ListView.builder(
                    controller: scrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    itemBuilder: (context, index) {
                      final bool isSelected =
                          ref.watch(currentPageController) == index;

                      double itemWidth =
                          isSelected ? maxItemWidth : minItemWidth;

                      return GestureDetector(
                        onTap: () {
                          // animate PageView to the closest index
                          int targetMod = index;
                          int currentPage = pageController.page?.round() ?? 0;
                          int currentMod = currentPage % images.length;
                          int diff = targetMod - currentMod;

                          pageController.animateToPage(
                            currentPage + diff,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );

                          // scroll to center
                          double offset =
                              (index * (maxItemWidth + itemMargin)) -
                                  (listWidth / 2) +
                                  (itemWidth / 2);

                          scrollController.animateTo(
                            offset.clamp(
                              scrollController.position.minScrollExtent,
                              scrollController.position.maxScrollExtent,
                            ),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: itemWidth,
                          width: itemWidth,
                          margin:
                              EdgeInsets.symmetric(horizontal: itemMargin / 2),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colors(context).light
                                : Colors.black.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child: networkImage(
                              widget.productDetails.product.thumbnails[index]
                                  .thumbnail,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        )
      ],
    );
  }
}
