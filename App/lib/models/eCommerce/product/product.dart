import 'dart:convert';

import 'package:fishmongers/models/eCommerce/product/product_details.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart'
    show DeliveryWindow;

class Product {
  final int id;
  final String name;
  final String thumbnail;
  final double price;
  final double discountPrice;
  final double discountPercentage;
  final double rating;
  final String? totalReviews;
  final String? totalSold;
  final int? quantity;
  final bool isFavorite;
  final List<Color> colors;
  final List<SizeModel> productSizeList;
  final String? brand;
  final Shop shop;
  final int? variantId;
  final String? variantName;
  final int? variantsCount;
  final DeliveryWindow? deliveryWindow;
  final List<String> images;
  final String? weight;
  final String? pieces;
  final String? serves;
  Product({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.price,
    required this.discountPrice,
    required this.discountPercentage,
    required this.rating,
    this.totalReviews,
    this.totalSold,
    this.quantity,
    required this.colors,
    required this.productSizeList,
    required this.isFavorite,
    this.brand,
    required this.shop,
    this.variantId,
    this.variantName,
    this.variantsCount,
    this.deliveryWindow,
    required this.images,
    this.weight,
    this.pieces,
    this.serves,
  });

  Product copyWith({
    int? id,
    String? name,
    String? thumbnail,
    double? price,
    double? discountPrice,
    double? discountPercentage,
    double? rating,
    String? totalReviews,
    String? totalSold,
    int? quantity,
    List<Color>? colors,
    List<SizeModel>? productSizeList,
    bool? isFavorite,
    String? brand,
    Shop? shop,
    int? variantId,
    String? variantName,
    int? variantsCount,
    DeliveryWindow? deliveryWindow,
    List<String>? images,
    String? weight,
    String? pieces,
    String? serves,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      thumbnail: thumbnail ?? this.thumbnail,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      totalSold: totalSold ?? this.totalSold,
      quantity: quantity ?? this.quantity,
      colors: colors ?? this.colors,
      productSizeList: productSizeList ?? this.productSizeList,
      isFavorite: isFavorite ?? this.isFavorite,
      brand: brand ?? this.brand,
      shop: shop ?? this.shop,
      variantId: variantId ?? this.variantId,
      variantName: variantName ?? this.variantName,
      variantsCount: variantsCount ?? this.variantsCount,
      deliveryWindow: deliveryWindow ?? this.deliveryWindow,
      images: images ?? this.images,
      weight: weight ?? this.weight,
      pieces: pieces ?? this.pieces,
      serves: serves ?? this.serves,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'thumbnail': thumbnail,
      'price': price,
      'discount_price': discountPrice,
      'discount_percentage': discountPercentage,
      'rating': rating,
      'total_reviews': totalReviews,
      'total_sold': totalSold,
      'quantity': quantity,
      'is_favorite': isFavorite,
      'shop': shop.toMap(),
      'variant_id': variantId,
      'variant_name': variantName,
      'variants_count': variantsCount,
      'delivery_window': deliveryWindow?.toMap(),
      'images': images,
      'weight': weight,
      'pieces': pieces,
      'serves': serves,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'].toInt() as int,
      name: map['name'] as String,
      thumbnail: map['thumbnail'] as String,
      price: map['price'].toDouble() as double,
      discountPrice: map['discount_price'].toDouble() as double,
      discountPercentage: map['discount_percentage'].toDouble() as double,
      rating: map['rating'] as double,
      totalReviews: map['total_reviews'] as String?,
      totalSold: map['total_sold'] as String?,
      quantity: map['quantity']?.toInt() as int?,
      colors: (map['colors'] as List<dynamic>?)
              ?.map<Color>((x) => Color.fromMap(x as Map<String, dynamic>))
              .toList() ??
          [],
      productSizeList: (map['sizes'] as List<dynamic>?)
              ?.map<SizeModel>((e) => SizeModel.fromMap(e))
              .toList() ??
          [],
      isFavorite: map['is_favorite'] as bool? ?? false,
      brand: map['brand'] as String?,
      shop: Shop.fromMap(map['shop'] as Map<String, dynamic>),
      variantId: map['variant_id']?.toInt(),
      variantName: map['variant_name'],
      variantsCount: map['variants_count']?.toInt(),
      deliveryWindow: map['delivery_window'] != null
          ? DeliveryWindow.fromMap(
              map['delivery_window'] as Map<String, dynamic>)
          : null,
      images: (map['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      weight: map['weight'] as String?,
      pieces: map['pieces'] as String?,
      serves: map['serves'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory Product.fromJson(String source) =>
      Product.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Product(id: $id, name: $name, thumbnail: $thumbnail, price: $price, discountPrice: $discountPrice, discountPercentage: $discountPercentage, rating: $rating, totalReviews: $totalReviews, totalSold: $totalSold, quantity: $quantity, isFavorite: $isFavorite, shop: $shop, variantId: $variantId, variantName: $variantName, variantsCount: $variantsCount)';
  }

  @override
  bool operator ==(covariant Product other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.thumbnail == thumbnail &&
        other.price == price &&
        other.discountPrice == discountPrice &&
        other.discountPercentage == discountPercentage &&
        other.rating == rating &&
        other.totalReviews == totalReviews &&
        other.totalSold == totalSold &&
        other.quantity == quantity &&
        other.isFavorite == isFavorite &&
        other.shop == shop &&
        other.variantId == variantId &&
        other.variantName == variantName &&
        other.variantsCount == variantsCount;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        thumbnail.hashCode ^
        price.hashCode ^
        discountPrice.hashCode ^
        discountPercentage.hashCode ^
        rating.hashCode ^
        totalReviews.hashCode ^
        totalSold.hashCode ^
        quantity.hashCode ^
        isFavorite.hashCode ^
        shop.hashCode ^
        variantId.hashCode ^
        variantName.hashCode ^
        variantsCount.hashCode;
  }
}

class Shop {
  final int id;
  final String name;
  final String? logo;
  final double? rating;
  final double? deliveryCharge;
  final String? deliveryChargeType;
  Shop({
    required this.id,
    required this.name,
    this.logo,
    this.rating,
    this.deliveryCharge,
    this.deliveryChargeType,
  });

  Shop copyWith({
    int? id,
    String? name,
    String? logo,
    double? rating,
    double? deliveryCharge,
    String? deliveryChargeType,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      rating: rating ?? this.rating,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      deliveryChargeType: deliveryChargeType ?? this.deliveryChargeType,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'logo': logo,
      'rating': rating,
      'delivery_charge': deliveryCharge,
      'delivery_charge_type': deliveryChargeType,
    };
  }

  factory Shop.fromMap(Map<String, dynamic> map) {
    return Shop(
      id: map['id'].toInt() as int,
      name: map['name'] as String,
      logo: map['logo'] as String?,
      rating: map['rating']?.toDouble() as double?,
      deliveryCharge: map['delivery_charge']?.toDouble() as double?,
      deliveryChargeType: map['estimated_delivery_time'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory Shop.fromJson(String source) =>
      Shop.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Shop(id: $id, name: $name, logo: $logo, rating: $rating, deliveryCharge: $deliveryCharge, deliveryChargeType: $deliveryChargeType)';
  }

  @override
  bool operator ==(covariant Shop other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.logo == logo &&
        other.rating == rating &&
        other.deliveryCharge == deliveryCharge &&
        other.deliveryChargeType == deliveryChargeType;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        logo.hashCode ^
        rating.hashCode ^
        deliveryCharge.hashCode ^
        deliveryChargeType.hashCode;
  }
}
