import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

/// Model for preference category data
/// Contains a category with its associated products
class PreferenceCategoryData {
  final int categoryId;
  final String categoryName;
  final List<ProductVariant> products;

  PreferenceCategoryData({
    required this.categoryId,
    required this.categoryName,
    required this.products,
  });

  factory PreferenceCategoryData.fromJson(Map<String, dynamic> json) {
    return PreferenceCategoryData(
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      products: (json['products'] as List<dynamic>?)
              ?.map((productJson) => ProductVariant.fromMap(productJson as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'products': products.map((product) => product.toJson()).toList(),
    };
  }
}
