import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_enquiry_controller.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_cart_controller.dart';
import 'package:fishmongers/models/eCommerce/bulk_enquiry/bulk_product.dart';
import 'package:fishmongers/views/eCommerce/bulk_enquiry/bulk_cart_page.dart';
import 'package:fishmongers/views/eCommerce/bulk_enquiry/bulk_product_cards.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

class BulkProductsView extends ConsumerStatefulWidget {
  final String city;
  const BulkProductsView({super.key, required this.city});

  @override
  ConsumerState<BulkProductsView> createState() => _BulkProductsViewState();
}

class _BulkProductsViewState extends ConsumerState<BulkProductsView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Animated hint state
  Timer? _hintTimer;
  int _hintIndex = 0;
  final List<String> _hintCategories = ['fishes', 'prawns', 'crabs'];

  @override
  void initState() {
    super.initState();
    _startHintTimer();
  }

  void _startHintTimer() {
    _hintTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted && _searchController.text.isEmpty) {
        setState(() {
          _hintIndex = (_hintIndex + 1) % _hintCategories.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _hintTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    final search = ref.watch(bulkSearchProvider);
    final productsAsync = ref.watch(bulkProductsProvider(
      BulkVariantsParams(city: widget.city, search: search),
    ));
    final cartItems = ref.watch(bulkCartControllerProvider);
    final bulkMetadata = ref.watch(bulkEnquiryMetadataProvider(widget.city));

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Main content
          // Main content
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Space for floating header
              SliverGap(MediaQuery.of(context).padding.top + 70.h),
              // Banner Image at top
              SliverToBoxAdapter(
                child: bulkMetadata.when(
                  data: (metadata) {
                    if (metadata['image'] != null &&
                        metadata['image'].toString().isNotEmpty) {
                      return Container(
                        width: double.infinity,
                        color: isDark ? Colors.grey[900] : Colors.grey[100],
                        child: CachedNetworkImage(
                          imageUrl: metadata['image'],
                          fit: BoxFit.contain,
                          width: double.infinity,
                          placeholder: (context, url) => Center(
                            child: CircularProgressIndicator(),
                          ),
                          errorWidget: (context, url, error) => Center(
                            child: Icon(
                              Icons.shopping_bag,
                              size: 80.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    } else {
                      return AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                colors(context).primaryColor ?? Colors.blue,
                                (colors(context).primaryColor ?? Colors.blue)
                                    .withOpacity(0.7),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.shopping_cart_outlined,
                                  size: 60.sp,
                                  color: Colors.white,
                                ),
                                Gap(8.h),
                                Text(
                                  'Bulk Orders',
                                  style: TextStyle(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  widget.city,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  loading: () => AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      color: isDark ? Colors.grey[900] : Colors.grey[100],
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (_, __) => AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      color: isDark ? Colors.grey[900] : Colors.grey[100],
                      child: Center(
                        child: Icon(Icons.error_outline,
                            size: 60.sp, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ),

              // Products List
              productsAsync.when(
                data: (products) {
                  if (products.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off,
                                size: 60.sp, color: Colors.grey),
                            Gap(16.h),
                            Text(
                              'No products found in ${widget.city}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 40.h),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: _BulkProductCard(product: products[index]),
                          );
                        },
                        childCount: products.length,
                      ),
                    ),
                  );
                },
                loading: () => SliverFillRemaining(
                  child: const Center(child: CircularProgressIndicator()),
                ),
                error: (err, stack) => SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 60.sp, color: Colors.red),
                        Gap(16.h),
                        Text(
                          'Error: $err',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Fixed Minimalistic Search Bar at top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8.h,
                    bottom: 12.h,
                    left: 12.w,
                    right: 16.w,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Modern Back Button
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20.sp,
                          color: Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50.r),
                          ),
                        ),
                      ),
                      Gap(8.w),
                      // Capsule Search Field
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              // Animated Hint Text
                              if (_searchController.text.isEmpty)
                                Padding(
                                  padding: EdgeInsets.only(left: 48.w),
                                  child: Row(
                                    children: [
                                      Text(
                                        'Search ',
                                        style: TextStyle(
                                          color: Colors.black38,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 150.w, // Fixed width to prevent shifting
                                        child: AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 600),
                                          transitionBuilder: (Widget child, Animation<double> animation) {
                                            final isIncoming = child.key == ValueKey<int>(_hintIndex);
                                            final tween = isIncoming
                                                ? Tween<Offset>(begin: const Offset(0, 1.2), end: Offset.zero)
                                                : Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero);

                                            return FadeTransition(
                                              opacity: animation,
                                              child: SlideTransition(
                                                position: tween.animate(CurvedAnimation(
                                                  parent: animation,
                                                  curve: Curves.easeInOutQuart,
                                                )),
                                                child: child,
                                              ),
                                            );
                                          },
                                          child: Align(
                                            key: ValueKey<int>(_hintIndex),
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              _hintCategories[_hintIndex],
                                              style: TextStyle(
                                                color: Colors.blue.shade700,
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              TextField(
                                controller: _searchController,
                                onChanged: (val) {
                                  setState(() {}); // For hint visibility
                                  ref.read(bulkSearchProvider.notifier).state = val;
                                },
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: Colors.black87,
                                ),
                                decoration: InputDecoration(
                                  hintText: '', // Handled by overlay
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    size: 20.sp,
                                    color: Colors.black38,
                                  ),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(
                                            Icons.close_rounded,
                                            size: 18.sp,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            ref.read(bulkSearchProvider.notifier).state = '';
                                            setState(() {});
                                          },
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Cart FAB
          if (cartItems.isNotEmpty)
            Positioned(
              bottom: 24.h,
              right: 16.w,
              child: FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => BulkCartPage(city: widget.city)),
                  );
                },
                label: Text('${cartItems.length} Items | View Cart'),
                icon: const Icon(Icons.shopping_cart),
                backgroundColor: colors(context).primaryColor,
              ),
            ),
        ],
      ),
    );
  }
}

// Simple state provider for search query
final bulkSearchProvider = StateProvider.autoDispose<String?>((ref) => null);

class _BulkProductCard extends ConsumerWidget {
  final BulkProduct product;
  const _BulkProductCard({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Case 1: Parent product selected, no variants selected
    if (product.showAsParentOnly) {
      return ParentProductCard(product: product);
    }

    // Case 2: Parent product selected AND at least one variant selected
    if (product.showAsParentWithVariants) {
      return ParentWithVariantsCard(product: product);
    }

    // Case 3: Only variants selected (no parent)
    if (product.showVariantsOnly) {
      // Show each variant as a separate card
      return Column(
        children: product.variants.map((variant) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: VariantOnlyCard(variant: variant, product: product),
          );
        }).toList(),
      );
    }

    // Fallback (shouldn't happen)
    return SizedBox.shrink();
  }
}
