import 'dart:convert';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/models/eCommerce/product/recipe.dart';
import 'package:fishmongers/models/eCommerce/product/preference_category_group.dart';

/// Response model for /products/variants endpoint
/// Used for parent product pages showing all variants
class ParentProductResponse {
  final ParentProductInfo product;
  final List<ProductVariant> variants;
  final List<ProductVariant> similarProducts;
  final List<Recipe> recipes;
  final List<PreferenceCategoryGroup> preferenceCategoryGroups;

  ParentProductResponse({
    required this.product,
    required this.variants,
    required this.similarProducts,
    required this.recipes,
    this.preferenceCategoryGroups = const [],
  });

  factory ParentProductResponse.fromMap(Map<String, dynamic> map) {
    final productInfo =
        ParentProductInfo.fromMap(map['product'] as Map<String, dynamic>);

    return ParentProductResponse(
      product: productInfo,
      variants: (map['variants'] as List<dynamic>)
          .map((x) => ProductVariant.fromMap(x as Map<String, dynamic>))
          .toList(),
      similarProducts: (map['similar_products'] as List<dynamic>?)
              ?.map((x) => ProductVariant.fromMap(x as Map<String, dynamic>))
              .toList() ??
          [],
      recipes: (map['recipes'] as List<dynamic>?)?.map((x) {
            final recipe = Recipe.fromMap(x as Map<String, dynamic>);
            return Recipe(
              id: recipe.id,
              title: recipe.title,
              productName: productInfo.name,
              description: recipe.description,
              thumbnail: recipe.thumbnail,
              ingredients: recipe.ingredients,
              isHighlighted: recipe.isHighlighted,
              createdAt: recipe.createdAt,
            );
          }).toList() ??
          [],
      preferenceCategoryGroups: (map['preference_category_groups']
                  as List<dynamic>?)
              ?.map((x) =>
                  PreferenceCategoryGroup.fromJson(x as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  factory ParentProductResponse.fromJson(String source) =>
      ParentProductResponse.fromMap(
          json.decode(source) as Map<String, dynamic>);
}

/// Basic parent product info from /products/variants endpoint
class ParentProductInfo {
  final int id;
  final String name;
  final String thumbnail;
  final List<String> thumbnails;
  final String? shortDescription;
  final String? description;
  final String? displayWeight;
  final String? weight;
  final String? pieces;
  final String? serves;
  final ReferenceVariantInfo? referenceVariant;
  final Map<String, dynamic>? additionalInfo;
  final bool hasRecipesTab;

  ParentProductInfo({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.thumbnails,
    this.shortDescription,
    this.description,
    this.displayWeight,
    this.weight,
    this.pieces,
    this.serves,
    this.referenceVariant,
    this.additionalInfo,
    this.hasRecipesTab = true,
  });

  factory ParentProductInfo.fromMap(Map<String, dynamic> map) {
    return ParentProductInfo(
      id: (map['id'] ?? 0).toInt(),
      name: map['name'] ?? '',
      thumbnail: map['thumbnail'] ?? '',
      thumbnails: (map['thumbnails'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      shortDescription: map['short_description'],
      description: map['description'],
      displayWeight: map['display_weight'],
      weight: map['weight'],
      pieces: map['pieces'],
      serves: map['serves'],
      referenceVariant: map['reference_variant'] != null
          ? ReferenceVariantInfo.fromMap(map['reference_variant'])
          : null,
      additionalInfo: map['additional_info'] != null
          ? Map<String, dynamic>.from(map['additional_info'])
          : null,
      hasRecipesTab: (map['has_recipes_tab'] ?? true) as bool,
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
