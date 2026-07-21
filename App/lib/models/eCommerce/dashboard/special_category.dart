import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

class SpecialCategory {
  final int id;
  final String title;
  final String? description;
  final String? thumbnail;
  final List<ProductVariant> variants;

  SpecialCategory({
    required this.id,
    required this.title,
    this.description,
    this.thumbnail,
    required this.variants,
  });

  SpecialCategory copyWith({
    int? id,
    String? title,
    String? description,
    String? thumbnail,
    List<ProductVariant>? variants,
  }) {
    return SpecialCategory(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnail: thumbnail ?? this.thumbnail,
      variants: variants ?? this.variants,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'thumbnail': thumbnail,
      'variants': variants.map((x) => x.toMap()).toList(),
    };
  }

  factory SpecialCategory.fromMap(Map<String, dynamic> map) {
    return SpecialCategory(
      id: (map['id'] as num).toInt(),
      title: map['title'] as String,
      description: map['description'] as String?,
      thumbnail: map['thumbnail'] as String?,
      variants: List<ProductVariant>.from(
        (map['variants'] as List<dynamic>).map<ProductVariant>(
          (x) => ProductVariant.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory SpecialCategory.fromJson(String source) =>
      SpecialCategory.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'SpecialCategory(id: $id, title: $title, description: $description, thumbnail: $thumbnail, variants: $variants)';
  }

  @override
  bool operator ==(covariant SpecialCategory other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.description == description &&
        other.thumbnail == thumbnail &&
        listEquals(other.variants, variants);
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        thumbnail.hashCode ^
        Object.hashAll(variants);
  }
}
