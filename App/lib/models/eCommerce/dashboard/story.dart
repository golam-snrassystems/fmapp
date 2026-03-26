import 'dart:convert';

import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

class Story {
  final int id;
  final String title;
  final String? thumbnail;
  final int position;
  final bool isClickable;
  final List<ProductVariant> variants;

  Story({
    required this.id,
    required this.title,
    this.thumbnail,
    required this.position,
    this.isClickable = true,
    required this.variants,
  });

  Story copyWith({
    int? id,
    String? title,
    String? thumbnail,
    int? position,
    bool? isClickable,
    List<ProductVariant>? variants,
  }) {
    return Story(
      id: id ?? this.id,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
      position: position ?? this.position,
      isClickable: isClickable ?? this.isClickable,
      variants: variants ?? this.variants,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'thumbnail': thumbnail,
      'position': position,
      'is_clickable': isClickable,
      'variants': variants.map((x) => x.toMap()).toList(),
    };
  }

  factory Story.fromMap(Map<String, dynamic> map) {
    return Story(
      id: (map['id'] as num).toInt(),
      title: map['title'] as String,
      thumbnail: map['thumbnail'] as String?,
      position: (map['position'] as num?)?.toInt() ?? 0,
      isClickable: map['is_clickable'] as bool? ?? true,
      variants: List<ProductVariant>.from(
        (map['variants'] as List<dynamic>).map<ProductVariant>(
          (x) => ProductVariant.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory Story.fromJson(String source) =>
      Story.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Story(id: $id, title: $title, thumbnail: $thumbnail, position: $position, variants: $variants)';
  }

  @override
  bool operator ==(covariant Story other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.thumbnail == thumbnail &&
        other.position == position;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        thumbnail.hashCode ^
        position.hashCode;
  }
}
