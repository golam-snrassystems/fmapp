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

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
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
      appBar: AppBar(
        title: Text('Bulk Orders - ${widget.city}'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      body: Stack(
        children: [
          // Main content
          // Main content
          CustomScrollView(
            controller: _scrollController,
            slivers: [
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
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h),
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

          // Fixed Search Bar at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  ref.read(bulkSearchProvider.notifier).state = val;
                },
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(bulkSearchProvider.notifier).state = '';
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  filled: true,
                  fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
                ),
              ),
            ),
          ),

          // Cart FAB
          if (cartItems.isNotEmpty)
            Positioned(
              bottom: 90.h,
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
