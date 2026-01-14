import 'package:flutter/material.dart';
import 'package:fishmongers/views/eCommerce/products/layouts/variant_selection_layout.dart';

class VariantSelectionWithScrollView extends StatelessWidget {
  final int parentProductId;
  final int selectedVariantId;

  const VariantSelectionWithScrollView({
    super.key,
    required this.parentProductId,
    required this.selectedVariantId,
  });

  @override
  Widget build(BuildContext context) {
    return VariantSelectionLayout(
      parentProductId: parentProductId,
      selectedVariantId: selectedVariantId,
    );
  }
}
