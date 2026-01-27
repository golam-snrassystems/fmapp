import 'dart:convert';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

/// Response model for /products/variants endpoint
/// Used for parent product pages showing all variants
class ParentProductResponse {
  final ParentProductInfo product;
  final List<ProductVariant> variants;
  final List<ProductVariant> similarProducts;

  ParentProductResponse({
    required this.product,
    required this.variants,
    required this.similarProducts,
  });

  factory ParentProductResponse.fromMap(Map<String, dynamic> map) {
    return ParentProductResponse(
      product: ParentProductInfo.fromMap(map['product'] as Map<String, dynamic>),
      variants: (map['variants'] as List<dynamic>)
          .map((x) => ProductVariant.fromMap(x as Map<String, dynamic>))
          .toList(),
      similarProducts: (map['similar_products'] as List<dynamic>?)
              ?.map((x) => ProductVariant.fromMap(x as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  factory ParentProductResponse.fromJson(String source) =>
      ParentProductResponse.fromMap(json.decode(source) as Map<String, dynamic>);
}

/// Basic parent product info from /products/variants endpoint
class ParentProductInfo {
  final int id;
  final String name;
  final String thumbnail;
  final String? shortDescription;
  final String? description;
  final ReferenceVariantInfo? referenceVariant;

  ParentProductInfo({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.shortDescription,
    this.description,
    this.referenceVariant,
  });

  factory ParentProductInfo.fromMap(Map<String, dynamic> map) {
    return ParentProductInfo(
      id: (map['id'] ?? 0).toInt(),
      name: map['name'] ?? '',
      thumbnail: map['thumbnail'] ?? '',
      shortDescription: map['short_description'],
      description: map['description'],
      referenceVariant: map['reference_variant'] != null
          ? ReferenceVariantInfo.fromMap(map['reference_variant'])
          : null,
    );
  }
}

/// Reference variant pricing info
class ReferenceVariantInfo {
  final int id;
  final double price;
  final double discountPrice;
  final double discountRate;

  ReferenceVariantInfo({
    required this.id,
    required this.price,
    required this.discountPrice,
    required this.discountRate,
  });

  double get effectivePrice => discountPrice > 0 ? discountPrice : price;

  factory ReferenceVariantInfo.fromMap(Map<String, dynamic> map) {
    return ReferenceVariantInfo(
      id: (map['id'] ?? 0).toInt(),
      price: (map['price'] ?? 0).toDouble(),
      discountPrice: (map['discount_price'] ?? 0).toDouble(),
      discountRate: (map['discount_rate'] ?? 0).toDouble(),
    );
  }
}
