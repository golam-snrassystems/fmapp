class BulkProduct {
  final int id;
  final String name;
  final String slug;
  final String? thumbnail;
  final int? shopId;
  final String? shopName;
  final String? brandName;
  final int minOrderQuantity;
  final bool isParentSelected;
  final double? parentDisplayPrice;
  final List<BulkVariant> variants;

  BulkProduct({
    required this.id,
    required this.name,
    required this.slug,
    this.thumbnail,
    this.shopId,
    this.shopName,
    this.brandName,
    required this.minOrderQuantity,
    this.isParentSelected = false,
    this.parentDisplayPrice,
    required this.variants,
  });

  factory BulkProduct.fromJson(Map<String, dynamic> json) {
    return BulkProduct(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      thumbnail: json['thumbnail'],
      shopId: json['shop_id'],
      shopName: json['shop_name'],
      brandName: json['brand_name'],
      minOrderQuantity: json['min_order_quantity'] ?? 1,
      isParentSelected: json['is_parent_selected'] ?? false,
      parentDisplayPrice: json['parent_display_price'] != null
          ? _parseDouble(json['parent_display_price'])
          : null,
      variants: (json['variants'] as List<dynamic>?)
              ?.map((v) => BulkVariant.fromJson(v))
              .toList() ??
          [],
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // Helper to determine display mode
  bool get showAsParentOnly => isParentSelected && variants.isEmpty;
  bool get showAsParentWithVariants => isParentSelected && variants.isNotEmpty;
  bool get showVariantsOnly => !isParentSelected && variants.isNotEmpty;
}

class BulkVariant {
  final int id;
  final int? productId;
  final String name;
  final String displayName;
  final String sku;
  final double price;
  final double discountPrice;
  final double? bulkDisplayPrice;
  final int stock;
  final int minOrderQuantity;
  final String? thumbnail;

  BulkVariant({
    required this.id,
    this.productId,
    required this.name,
    required this.displayName,
    required this.sku,
    required this.price,
    required this.discountPrice,
    this.bulkDisplayPrice,
    required this.stock,
    required this.minOrderQuantity,
    this.thumbnail,
  });

  factory BulkVariant.fromJson(Map<String, dynamic> json) {
    return BulkVariant(
      id: json['id'] ?? 0,
      productId: json['product_id'],
      name: json['name'] ?? '',
      displayName: json['display_name'] ?? '',
      sku: json['sku'] ?? '',
      price: _parseDouble(json['price']),
      discountPrice: _parseDouble(json['discount_price']),
      bulkDisplayPrice: json['bulk_display_price'] != null
          ? _parseDouble(json['bulk_display_price'])
          : null,
      stock: json['stock'] ?? 0,
      minOrderQuantity: json['min_order_quantity'] ?? 1,
      thumbnail: json['thumbnail'],
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  double get effectivePrice {
    return bulkDisplayPrice ??
        (discountPrice > 0 ? discountPrice : price);
  }
}
