import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';
import 'package:fishmongers/services/eCommerce/product_variant_service/product_variant_service.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';

/// Layout for displaying ad's selected variants/products as cards (like stories)
class AdVariantsLayout extends ConsumerStatefulWidget {
  final FeaturedAd ad;

  const AdVariantsLayout({super.key, required this.ad});

  @override
  ConsumerState<AdVariantsLayout> createState() => _AdVariantsLayoutState();
}

class _AdVariantsLayoutState extends ConsumerState<AdVariantsLayout> {
  List<ProductVariant> _variants = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVariants();
  }

  Future<void> _loadVariants() async {
    try {
      final List<ProductVariant> loadedVariants = [];

      // Get user's location for delivery radius filtering
      double? latitude;
      double? longitude;
      try {
        var addressToUse =
            await ref.read(hiveServiceProvider).getSelectedLocationAddress();
        addressToUse ??=
            await ref.read(hiveServiceProvider).getDefaultAddress();
        if (addressToUse != null &&
            addressToUse.latitude != null &&
            addressToUse.latitude!.isNotEmpty &&
            addressToUse.longitude != null &&
            addressToUse.longitude!.isNotEmpty) {
          latitude = double.tryParse(addressToUse.latitude!);
          longitude = double.tryParse(addressToUse.longitude!);
        }
      } catch (e) {
        debugPrint('Error getting location for ad variants: $e');
      }

      // Fetch variants by IDs
      if (widget.ad.variantIds.isNotEmpty) {
        for (final variantId in widget.ad.variantIds) {
          try {
            final variant = await ref
                .read(productVariantServiceProvider)
                .getProductVariantDetails(variantId);
            loadedVariants.add(variant);
          } catch (e) {
            debugPrint('Error loading variant $variantId: $e');
          }
        }
      }

      // Fetch parent products by IDs (get their reference variant to show as parent card)
      if (widget.ad.productIds.isNotEmpty) {
        for (final productId in widget.ad.productIds) {
          try {
            // 1. Get parent product info to find the reference variant ID
            final response = await ref
                .read(productServiceProvider)
                .getProductVariantsByParent(
                  productId: productId,
                  latitude: latitude,
                  longitude: longitude,
                );

            if (response.statusCode == 200 && response.data['data'] != null) {
              final parentData = response.data['data'];
              final productInfo = parentData['product'];

              if (productInfo != null &&
                  productInfo['reference_variant'] != null) {
                final referenceVariantId =
                    productInfo['reference_variant']['id'];
                final parentName = productInfo['name'] ?? '';

                // Get parent product's thumbnail and thumbnails (same as parent product page)
                final parentThumbnail =
                    productInfo['thumbnail'] as String? ?? '';
                final parentThumbnails = (productInfo['thumbnails'] as List?)
                        ?.map((url) => url.toString())
                        .where((url) => url.isNotEmpty)
                        .toList() ??
                    <String>[];

                // Combine thumbnail and thumbnails for images list
                final parentImages = <String>{
                  if (parentThumbnail.isNotEmpty) parentThumbnail,
                  ...parentThumbnails,
                }.toList();

                // 2. Fetch full details of the reference variant
                final variant = await ref
                    .read(productVariantServiceProvider)
                    .getProductVariantDetails(referenceVariantId);

                // 3. Add as a parent product with parent's images
                loadedVariants.add(variant.copyWith(
                    isParentProduct: true,
                    product: variant.product.copyWith(name: parentName),
                    thumbnail:
                        parentThumbnail, // Use parent product's thumbnail
                    images: parentImages, // Use parent product's images
                    variantsCount:
                        (parentData['variants'] as List?)?.length ?? 0));
              }
            }
          } catch (e) {
            debugPrint('Error loading parent product $productId: $e');
          }
        }
      }

      if (mounted) {
        setState(() {
          _variants = loadedVariants;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ad.title),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _variants.isEmpty
                  ? const Center(child: Text('No products found'))
                  : GridView.builder(
                      padding: EdgeInsets.all(16.w),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        childAspectRatio: 0.70,
                        crossAxisCount: 2,
                        mainAxisSpacing: 16.h,
                        crossAxisSpacing: 16.w,
                      ),
                      itemCount: _variants.length,
                      itemBuilder: (context, index) {
                        final variant = _variants[index];

                        return PopularProductCard(
                          variant: variant,
                          onTap: () {
                            // Navigate to parent product page (same as stories)
                            context.nav.pushNamed(
                              Routes.getParentProductViewRouteName(
                                  AppConstants.appServiceName),
                              arguments: variant.productId,
                            );
                          },
                          hideCartButton: true,
                        );
                      },
                    ),
    );
  }
}
