import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_enquiry_controller.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_cart_controller.dart';
import 'package:fishmongers/services/eCommerce/bulk_enquiry_service/bulk_enquiry_service.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/views/eCommerce/bulk_enquiry/bulk_cart_page.dart';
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
    final variantsAsync = ref.watch(bulkVariantsProvider(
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
          Column(
            children: [
              // Banner Image at top
              bulkMetadata.when(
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
                    // Default banner if no image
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

              // Products List
              Expanded(
                child: variantsAsync.when(
                  data: (variants) {
                    if (variants.isEmpty) {
                      return Center(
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
                      );
                    }
                    return ListView.separated(
                      controller: _scrollController,
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w,
                          100.h), // Bottom padding for search bar
                      itemCount: variants.length,
                      separatorBuilder: (_, __) => Gap(12.h),
                      itemBuilder: (context, index) {
                        return _BulkProductCard(variant: variants[index]);
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(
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
              bottom: 90.h, // Above search bar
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

// Provider for bulk enquiry metadata
final bulkEnquiryMetadataProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, city) async {
  final service = ref.read(bulkEnquiryServiceProvider);
  final response = await service.getVariants(city, page: 1);

  // Extract bulk_enquiry metadata from API response
  if (response.data['bulk_enquiry'] != null) {
    return Map<String, dynamic>.from(response.data['bulk_enquiry']);
  }

  // Fallback if no metadata
  return {
    'image': null,
    'description': null,
    'city': city,
  };
});

class _BulkProductCard extends ConsumerWidget {
  final ProductVariant variant;
  const _BulkProductCard({required this.variant});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CachedNetworkImage(
              imageUrl: variant.thumbnail,
              height: 80.w,
              width: 80.w,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(color: Colors.grey[200]),
            ),
          ),
          Gap(12.w),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.displayName,
                  style: AppTextStyle(context)
                      .bodyText
                      .copyWith(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gap(4.h),
                // Use bulkDisplayPrice if set, otherwise fall back to discountPrice or price
                Text(
                  '₹${(variant.bulkDisplayPrice ?? (variant.discountPrice > 0 ? variant.discountPrice : variant.price)).toStringAsFixed(2)}',
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: Colors.grey[700], fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // Add to Cart / Qty
          _buildAction(context, ref),
        ],
      ),
    );
  }

  Widget _buildAction(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(bulkCartControllerProvider);
    final cartIndex =
        cartItems.indexWhere((item) => item.productId == variant.id);
    final inCart = cartIndex != -1;
    final qty = inCart ? cartItems[cartIndex].productsQTY : 0;

    if (!inCart) {
      return ElevatedButton(
        onPressed: () {
          ref
              .read(bulkCartControllerProvider.notifier)
              .addToCart(variant, variant.minOrderQuantity);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: colors(context).primaryColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          minimumSize: Size(0, 36.h),
        ),
        child: const Text('Add'),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 16),
            onPressed: qty > variant.minOrderQuantity
                ? () {
                    ref
                        .read(bulkCartControllerProvider.notifier)
                        .updateQuantity(cartIndex, qty - 1);
                  }
                : null, // Disable if at minimum
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          GestureDetector(
            onTap: () => _showQuantityDialog(
                context, ref, cartIndex, qty, variant.minOrderQuantity),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text('$qty kg',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 16),
            onPressed: () {
              ref
                  .read(bulkCartControllerProvider.notifier)
                  .updateQuantity(cartIndex, qty + 1);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  void _showQuantityDialog(BuildContext context, WidgetRef ref, int cartIndex,
      int currentQty, int minQty) {
    final controller = TextEditingController(text: currentQty.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Quantity (kg)'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Minimum $minQty kg',
            suffix: const Text('kg'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final qty = int.tryParse(controller.text) ?? minQty;
              if (qty >= minQty) {
                ref
                    .read(bulkCartControllerProvider.notifier)
                    .updateQuantity(cartIndex, qty);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Minimum quantity is $minQty kg')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
