import 'package:flutter/material.dart';
import 'package:fishmongers/views/eCommerce/products/layouts/custom_collection_layout.dart';

class CustomCollectionView extends StatelessWidget {
  final String title;
  final List<int>? variantIds;
  final List<int>? productIds;

  const CustomCollectionView({
    super.key,
    required this.title,
    this.variantIds,
    this.productIds,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCollectionLayout(
      title: title,
      variantIds: variantIds,
      productIds: productIds,
    );
  }
}
