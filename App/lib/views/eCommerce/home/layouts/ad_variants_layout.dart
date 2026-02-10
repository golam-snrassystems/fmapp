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
                .getProductVariantsByParent(productId: productId);

            if (response.statusCode == 200 && response.data['data'] != null) {
              final parentData = response.data['data'];
              final productInfo = parentData['product'];

              if (productInfo != null &&
                  productInfo['reference_variant'] != null) {
                final referenceVariantId =
                    productInfo['reference_variant']['id'];
                final parentName = productInfo['name'] ?? '';

                // 2. Fetch full details of the reference variant
                final variant = await ref
                    .read(productVariantServiceProvider)
                    .getProductVariantDetails(referenceVariantId);

                // 3. Add as a parent product (using isParentProduct=true)
                // This ensures the card looks/behaves like a parent product (showing parent name, etc.)
                loadedVariants.add(variant.copyWith(
                    isParentProduct: true,
                    product: variant.product.copyWith(name: parentName),
                    // Optionally store variants count if needed for UI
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
                        childAspectRatio: 0.65,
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
