import 'package:flutter/material.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/views/eCommerce/products/layouts/products_layout.dart';

class EcommerceProductsView extends StatelessWidget {
  final int? categoryId;
  final String categoryName;
  final String? sortType;
  final int? subCategoryId;
  final String? shopName;
  final List<SubCategory>? subCategories;
  final List<int>? variantIds;
  final List<int>? productIds;

  const EcommerceProductsView({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.sortType,
    this.subCategoryId,
    this.shopName,
    this.subCategories,
    this.variantIds,
    this.productIds,
  });

  @override
  Widget build(BuildContext context) {
    return EcommerceProductsLayout(
      categoryId: categoryId,
      categoryName: categoryName,
      sortType: sortType,
      subCategoryId: subCategoryId,
      shopName: shopName,
      subCategories: subCategories,
      variantIds: variantIds,
      productIds: productIds,
    );
  }
}
