import 'dart:convert';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

class Recipe {
  final int id;
  final String title;
  final String? productName;
  final String? description;
  final String thumbnail;
  final List<RecipeIngredient> ingredients;
  final bool isHighlighted;
  final String? createdAt;

  Recipe({
    required this.id,
    required this.title,
    this.productName,
    this.description,
    required this.thumbnail,
    required this.ingredients,
    this.isHighlighted = false,
    this.createdAt,
  });

  factory Recipe.fromMap(Map<String, dynamic> map) {
    return Recipe(
      id: (map['id'] ?? 0).toInt(),
      title: map['title'] ?? '',
      description: map['description'],
      thumbnail: map['thumbnail'] ?? '',
      ingredients: (map['ingredients'] as List<dynamic>?)
              ?.map((x) => RecipeIngredient.fromMap(x as Map<String, dynamic>))
              .toList() ??
          [],
      isHighlighted:
          map['is_highlighted'] == true || map['is_highlighted'] == 1,
      createdAt: map['created_at'],
    );
  }

  factory Recipe.fromJson(String source) =>
      Recipe.fromMap(json.decode(source) as Map<String, dynamic>);
}

class RecipeIngredient {
  final int id;
  final String? quantity;
  final ProductVariant? variant;

  RecipeIngredient({
    required this.id,
    this.quantity,
    this.variant,
  });

  factory RecipeIngredient.fromMap(Map<String, dynamic> map) {
    ProductVariant? variant;

    if (map['variant'] != null) {
      variant = ProductVariant.fromMap(map['variant'] as Map<String, dynamic>);
    } else if (map['product'] != null) {
      // Map parent product data to ProductVariant structure
      final productMap = map['product'] as Map<String, dynamic>;
      // Ensure specific fields are present if not sent by backend
      if (productMap['is_parent_product'] == null) {
        productMap['is_parent_product'] = true;
      }
      variant = ProductVariant.fromMap(productMap);
    }

    return RecipeIngredient(
      id: (map['id'] ?? 0).toInt(),
      quantity: map['quantity'],
      variant: variant,
    );
  }

  factory RecipeIngredient.fromJson(String source) =>
      RecipeIngredient.fromMap(json.decode(source) as Map<String, dynamic>);
}
