class BulkEnquiryTemplate {
  final int id;
  final String? description;
  final String? imageUrl;
  final List<BulkEnquiryTemplateItem> items;

  BulkEnquiryTemplate({
    required this.id,
    this.description,
    this.imageUrl,
    required this.items,
  });

  factory BulkEnquiryTemplate.fromMap(Map<String, dynamic> map) {
    return BulkEnquiryTemplate(
      id: map['id'] as int,
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      items: List<BulkEnquiryTemplateItem>.from(
        (map['items'] as List<dynamic>).map<BulkEnquiryTemplateItem>(
          (x) => BulkEnquiryTemplateItem.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }
}

class BulkEnquiryTemplateItem {
  final int id;
  final String shopName;
  final String productName;
  final String variantName;
  final int variantId;
  final int shopId;
  final double minQuantity;
  final String quantityUnit;
  final String? imageUrl;

  BulkEnquiryTemplateItem({
    required this.id,
    required this.shopName,
    required this.productName,
    required this.variantName,
    required this.variantId,
    required this.shopId,
    required this.minQuantity,
    required this.quantityUnit,
    this.imageUrl,
  });

  factory BulkEnquiryTemplateItem.fromMap(Map<String, dynamic> map) {
    return BulkEnquiryTemplateItem(
      id: map['id'] as int,
      shopName: map['shop_name'] ?? '',
      productName: map['product_name'] ?? '',
      variantName: map['variant_name'] ?? '',
      variantId: map['variant_id'] as int,
      shopId: map['shop_id'] as int,
      minQuantity: (map['min_quantity'] as num).toDouble(),
      quantityUnit: map['quantity_unit'] ?? 'kg',
      imageUrl: map['image_url'] as String?,
    );
  }
}
