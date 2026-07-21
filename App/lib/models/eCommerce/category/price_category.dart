import 'dart:convert';

class PriceCategory {
  final int id;
  final String name;
  final String thumbnail;
  final double minPrice;
  final double? maxPrice;
  final int totalProducts;

  PriceCategory({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.minPrice,
    this.maxPrice,
    required this.totalProducts,
  });

  PriceCategory copyWith({
    int? id,
    String? name,
    String? thumbnail,
    double? minPrice,
    double? maxPrice,
    int? totalProducts,
  }) {
    return PriceCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      thumbnail: thumbnail ?? this.thumbnail,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      totalProducts: totalProducts ?? this.totalProducts,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
      'min_price': minPrice,
      'max_price': maxPrice,
      'total_products': totalProducts,
    };
  }

  factory PriceCategory.fromMap(Map<String, dynamic> map) {
    return PriceCategory(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String,
      thumbnail: map['thumbnail'] as String,
      minPrice: map['min_price'] != null ? (map['min_price'] as num).toDouble() : 0.0,
      maxPrice: map['max_price'] != null ? (map['max_price'] as num).toDouble() : null,
      totalProducts: map['total_products'] != null ? (map['total_products'] as num).toInt() : 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory PriceCategory.fromJson(String source) =>
      PriceCategory.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'PriceCategory(id: $id, name: $name, minPrice: $minPrice, maxPrice: $maxPrice)';
  }

  @override
  bool operator ==(covariant PriceCategory other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.thumbnail == thumbnail &&
        other.minPrice == minPrice &&
        other.maxPrice == maxPrice &&
        other.totalProducts == totalProducts;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        thumbnail.hashCode ^
        minPrice.hashCode ^
        maxPrice.hashCode ^
        totalProducts.hashCode;
  }
}
