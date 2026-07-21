import 'dart:convert';

import 'package:flutter/foundation.dart';

class ShopDetails {
  final int id;
  final String name;
  final String logo;
  final String banner;
  final String? shortDescription;
  final String? description;
  final int totalProducts;
  final int totalReviews;
  final double rating;
  final String shopStatus;
  final List<Banner> banners;
  final String address;
  final String pincode;
  final String city;
  final List<String> additionalImages;
  final String? googlePlaceId;
  final double? latitude;
  final double? longitude;
  ShopDetails({
    required this.id,
    required this.name,
    required this.logo,
    required this.banner,
    this.shortDescription,
    required this.description,
    required this.totalProducts,
    this.totalReviews = 0,
    required this.rating,
    required this.shopStatus,
    required this.banners,
    this.address = '',
    this.pincode = '',
    this.city = '',
    this.additionalImages = const [],
    this.googlePlaceId,
    this.latitude,
    this.longitude,
  });

  ShopDetails copyWith({
    int? id,
    String? name,
    String? logo,
    String? banner,
    String? shortDescription,
    String? description,
    int? totalProducts,
    int? totalReviews,
    double? rating,
    String? shopStatus,
    List<Banner>? banners,
    String? address,
    String? pincode,
    String? city,
    List<String>? additionalImages,
    String? googlePlaceId,
    double? latitude,
    double? longitude,
  }) {
    return ShopDetails(
      id: id ?? this.id,
      name: name ?? this.name,
      logo: logo ?? this.logo,
      banner: banner ?? this.banner,
      shortDescription: shortDescription ?? this.shortDescription,
      description: description ?? this.description,
      totalProducts: totalProducts ?? this.totalProducts,
      totalReviews: totalReviews ?? this.totalReviews,
      rating: rating ?? this.rating,
      shopStatus: shopStatus ?? this.shopStatus,
      banners: banners ?? this.banners,
      address: address ?? this.address,
      pincode: pincode ?? this.pincode,
      city: city ?? this.city,
      additionalImages: additionalImages ?? this.additionalImages,
      googlePlaceId: googlePlaceId ?? this.googlePlaceId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'logo': logo,
      'banner': banner,
      'short_description': shortDescription,
      'description': description,
      'total_products': totalProducts,
      'total_reviews': totalReviews,
      'rating': rating,
      'shop_status': shopStatus,
      'banners': banners.map((x) => x.toMap()).toList(),
      'address': address,
      'pincode': pincode,
      'city': city,
      'additional_images': additionalImages,
      'google_place_id': googlePlaceId,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory ShopDetails.fromMap(Map<String, dynamic> map) {
    return ShopDetails(
      id: map['id'].toInt() as int,
      name: map['name'] as String,
      logo: map['logo'] as String,
      banner: map['banner'] as String,
      shortDescription: map['short_description'] as String?,
      description: map['description'] as String?,
      totalProducts: map['total_products'].toInt() as int,
      totalReviews: (map['total_reviews'] as num?)?.toInt() ?? 0,
      rating: map['rating'].toDouble() as double,
      shopStatus: map['shop_status'] as String,
      address: map['address'] as String? ?? '',
      pincode: map['pincode'] as String? ?? '',
      city: map['city'] as String? ?? '',
      additionalImages: List<String>.from((map['additional_images'] as List<dynamic>?) ?? []),
      googlePlaceId: map['google_place_id'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      banners: List<Banner>.from(
        ((map['banners'] as List<dynamic>?) ?? []).map<Banner>(
          (x) => Banner.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory ShopDetails.fromJson(String source) =>
      ShopDetails.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'ShopDetails(id: $id, name: $name, logo: $logo, banner: $banner, description: $description, totalProducts: $totalProducts, rating: $rating, shopStatus: $shopStatus, banners: $banners, address: $address, pincode: $pincode, city: $city, additionalImages: $additionalImages, googlePlaceId: $googlePlaceId)';
  }

  @override
  bool operator ==(covariant ShopDetails other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.name == name &&
        other.logo == logo &&
        other.banner == banner &&
        other.description == description &&
        other.totalProducts == totalProducts &&
        other.rating == rating &&
        other.shopStatus == shopStatus &&
        listEquals(other.banners, banners) &&
        other.address == address &&
        other.pincode == pincode &&
        other.city == city &&
        listEquals(other.additionalImages, additionalImages) &&
        other.googlePlaceId == googlePlaceId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        logo.hashCode ^
        banner.hashCode ^
        description.hashCode ^
        totalProducts.hashCode ^
        rating.hashCode ^
        shopStatus.hashCode ^
        banners.hashCode ^
        address.hashCode ^
        pincode.hashCode ^
        city.hashCode ^
        additionalImages.hashCode ^
        googlePlaceId.hashCode;
  }
}

class Banner {
  final int id;
  final String? title;
  final String thumbnail;
  Banner({
    required this.id,
    required this.title,
    required this.thumbnail,
  });

  Banner copyWith({
    int? id,
    String? title,
    String? thumbnail,
  }) {
    return Banner(
      id: id ?? this.id,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'thumbnail': thumbnail,
    };
  }

  factory Banner.fromMap(Map<String, dynamic> map) {
    return Banner(
      id: map['id'].toInt() as int,
      title: map['title'] ?? '',
      thumbnail: map['thumbnail'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory Banner.fromJson(String source) =>
      Banner.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'Banner(id: $id, title: $title, thumbnail: $thumbnail)';

  @override
  bool operator ==(covariant Banner other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.thumbnail == thumbnail;
  }

  @override
  int get hashCode => id.hashCode ^ title.hashCode ^ thumbnail.hashCode;
}
