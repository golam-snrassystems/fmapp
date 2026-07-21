import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_cart_controller.dart';
import 'package:fishmongers/models/eCommerce/bulk_enquiry/bulk_product.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

// Case 1: Parent product only (no variants selected)
class ParentProductCard extends ConsumerWidget {
  final BulkProduct product;
  const ParentProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    final cartItems = ref.watch(bulkCartControllerProvider);
    final cartIndex =
        cartItems.indexWhere((item) => item.productId == product.id);
    final inCart = cartIndex != -1;
    final qty = inCart ? cartItems[cartIndex].productsQTY : 0;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: inCart
              ? (colors(context).primaryColor ?? Colors.blue)
              : (isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05)),
          width: inCart ? 2 : 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CachedNetworkImage(
              imageUrl: product.thumbnail ?? '',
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
                  product.name,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        letterSpacing: -0.2,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gap(4.h),
                Text(
                  '₹${(product.parentDisplayPrice ?? 0).toStringAsFixed(2)}/kg',
                  style: AppTextStyle(context).bodyText.copyWith(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Gap(2.h),
                Text(
                  'Min: ${product.minOrderQuantity} kg',
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                        color: Colors.grey[600],
                        fontSize: 11.sp,
                      ),
                ),
              ],
            ),
          ),

          // Add/Update button
          if (!inCart)
            ElevatedButton(
              onPressed: () {
                // Add parent product to cart
                ref
                    .read(bulkCartControllerProvider.notifier)
                    .addParentProductToCart(
                      product,
                      product.minOrderQuantity,
                    );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors(context).primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                minimumSize: Size(0, 36.h),
              ),
              child: const Text('Add'),
            )
          else
            _QuantityControls(
              qty: qty,
              minQty: product.minOrderQuantity,
              onUpdate: (newQty) {
                ref
                    .read(bulkCartControllerProvider.notifier)
                    .updateQuantity(cartIndex, newQty);
              },
            ),
        ],
      ),
    );
  }
}

// Case 2: Parent with variants (show parent with badge indicating variant count)
class ParentWithVariantsCard extends ConsumerWidget {
  final BulkProduct product;
  const ParentWithVariantsCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.1)
              : Colors.black.withOpacity(0.05),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CachedNetworkImage(
              imageUrl: product.thumbnail ?? '',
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
                  product.name,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        letterSpacing: -0.2,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gap(4.h),
                Text(
                  '₹${(product.parentDisplayPrice ?? 0).toStringAsFixed(2)}/kg',
                  style: AppTextStyle(context).bodyText.copyWith(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (product.brandName != null) ...[
                  Gap(2.h),
                  Text(
                    product.brandName!,
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                          color: Colors.grey[500],
                          fontSize: 11.sp,
                        ),
                  ),
                ],
              ],
            ),
          ),

          // Add button with options text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: () => _showVariantsModal(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  minimumSize: Size(0, 36.h),
                ),
                child: const Text('Add'),
              ),
              Gap(4.h),
              Text(
                '${product.variants.length} option${product.variants.length != 1 ? 's' : ''}',
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: Colors.grey[600],
                      fontSize: 10.sp,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showVariantsModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => VariantsModal(product: product),
    );
  }
}

// Case 3: Variant only (no parent selected)
class VariantOnlyCard extends ConsumerWidget {
  final BulkVariant variant;
  final BulkProduct product;
  const VariantOnlyCard(
      {super.key, required this.variant, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    final cartItems = ref.watch(bulkCartControllerProvider);
    final cartIndex =
        cartItems.indexWhere((item) => item.productId == variant.id);
    final inCart = cartIndex != -1;
    final qty = inCart ? cartItems[cartIndex].productsQTY : 0;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: inCart
              ? (colors(context).primaryColor ?? Colors.blue)
              : (isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05)),
          width: inCart ? 2 : 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CachedNetworkImage(
              imageUrl: variant.thumbnail ?? product.thumbnail ?? '',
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
                  variant.displayName.isNotEmpty
                      ? variant.displayName
                      : '${product.name}${variant.name.isNotEmpty ? ' - ${variant.name}' : ''}',
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        letterSpacing: -0.2,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gap(4.h),
                Text(
                  '₹${variant.effectivePrice.toStringAsFixed(2)}/kg',
                  style: AppTextStyle(context).bodyText.copyWith(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Gap(2.h),
                Text(
                  'Min: ${variant.minOrderQuantity} kg',
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                        color: Colors.grey[600],
                        fontSize: 11.sp,
                      ),
                ),
              ],
            ),
          ),

          // Add/Update button
          if (!inCart)
            ElevatedButton(
              onPressed: () {
                ref
                    .read(bulkCartControllerProvider.notifier)
                    .addBulkVariantToCart(
                      variant,
                      variant.minOrderQuantity,
                      product,
                    );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors(context).primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                minimumSize: Size(0, 36.h),
              ),
              child: const Text('Add'),
            )
          else
            _QuantityControls(
              qty: qty,
              minQty: variant.minOrderQuantity,
              onUpdate: (newQty) {
                ref
                    .read(bulkCartControllerProvider.notifier)
                    .updateQuantity(cartIndex, newQty);
              },
            ),
        ],
      ),
    );
  }
}

// Quantity controls widget
class _QuantityControls extends StatelessWidget {
  final int qty;
  final int minQty;
  final Function(int) onUpdate;

  const _QuantityControls({
    required this.qty,
    required this.minQty,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 16),
            onPressed: () =>
                onUpdate(qty - 1), // Always enabled, will remove if below min
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          GestureDetector(
            onTap: () => _showQuantityDialog(context),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text('$qty kg',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 16),
            onPressed: () => onUpdate(qty + 1),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  void _showQuantityDialog(BuildContext context) {
    final controller = TextEditingController(text: qty.toString());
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
              final newQty = int.tryParse(controller.text) ?? minQty;
              if (newQty >= minQty) {
                onUpdate(newQty);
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

// Variants Modal for parent with variants
class VariantsModal extends ConsumerWidget {
  final BulkProduct product;
  const VariantsModal({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.symmetric(vertical: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: AppTextStyle(context).title.copyWith(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (product.brandName != null) ...[
                            Gap(4.h),
                            Text(
                              product.brandName!,
                              style: AppTextStyle(context)
                                  .bodyTextSmall
                                  .copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              Divider(height: 1.h),
              Gap(8.h),

              // Variants list
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  itemCount: product.variants.length,
                  separatorBuilder: (_, __) => Gap(12.h),
                  itemBuilder: (context, index) {
                    return _VariantModalItem(
                      variant: product.variants[index],
                      product: product,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VariantModalItem extends ConsumerWidget {
  final BulkVariant variant;
  final BulkProduct product;
  const _VariantModalItem({required this.variant, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    final cartItems = ref.watch(bulkCartControllerProvider);
    final cartIndex =
        cartItems.indexWhere((item) => item.productId == variant.id);
    final inCart = cartIndex != -1;
    final qty = inCart ? cartItems[cartIndex].productsQTY : 0;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: inCart
              ? (colors(context).primaryColor ?? Colors.blue)
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // Image
          if (variant.thumbnail != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: CachedNetworkImage(
                imageUrl: variant.thumbnail!,
                height: 60.w,
                width: 60.w,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(color: Colors.grey[300]),
              ),
            ),
          if (variant.thumbnail != null) Gap(12.w),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.displayName.isNotEmpty
                      ? variant.displayName
                      : '${product.name}${variant.name.isNotEmpty ? ' - ${variant.name}' : ''}',
                  style: AppTextStyle(context)
                      .bodyText
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                Gap(4.h),
                Text(
                  '₹${variant.effectivePrice.toStringAsFixed(2)}/kg',
                  style: AppTextStyle(context).bodyText.copyWith(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Gap(2.h),
                Text(
                  'Min: ${variant.minOrderQuantity} kg',
                  style: AppTextStyle(context)
                      .bodyTextSmall
                      .copyWith(color: Colors.grey[600], fontSize: 11.sp),
                ),
              ],
            ),
          ),

          // Add/Update button
          if (!inCart)
            ElevatedButton(
              onPressed: () {
                ref
                    .read(bulkCartControllerProvider.notifier)
                    .addBulkVariantToCart(
                      variant,
                      variant.minOrderQuantity,
                      product,
                    );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors(context).primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                minimumSize: Size(0, 36.h),
              ),
              child: const Text('Add'),
            )
          else
            _QuantityControls(
              qty: qty,
              minQty: variant.minOrderQuantity,
              onUpdate: (newQty) {
                ref
                    .read(bulkCartControllerProvider.notifier)
                    .updateQuantity(cartIndex, newQty);
              },
            ),
        ],
      ),
    );
  }
}
