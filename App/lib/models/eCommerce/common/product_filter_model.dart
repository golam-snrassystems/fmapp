import 'dart:convert';

class ProductFilterModel {
  final int? page;
  final int? perPage;
  final String? search;
  final int? shopId;
  final int? productId;
  final int? productVariantId;
  final int? categoryId;
  final double? rating;
  final int? minPrice;
  final int? maxPrice;
  final String? sortType;
  final int? subCategoryId;
  final int? brandId;
  final int? sizeId;
  final int? colorId;
  final double? userLat;
  final double? userLng;
  final List<int>? variantIds;
  final List<int>? productIds;

  ProductFilterModel({
    this.page,
    this.perPage,
    this.search,
    this.shopId,
    this.productId,
    this.productVariantId,
    this.categoryId,
    this.rating,
    this.minPrice,
    this.maxPrice,
    this.sortType,
    this.subCategoryId,
    this.brandId,
    this.sizeId,
    this.colorId,
    this.userLat,
    this.userLng,
    this.variantIds,
    this.productIds,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'page': page,
      'per_page': perPage,
      'search': search,
      'shop_id': shopId,
      'product_id': productId,
      'product_variant_id': productVariantId,
      'category_id': categoryId,
      'rating': rating,
      'min_price': minPrice,
      'max_price': maxPrice,
      'sort_type': sortType,
      'sub_category_id': subCategoryId,
      'brand_id': brandId,
      'size_id': sizeId,
      'color_id': colorId,
      'user_lat': userLat,
      'user_lng': userLng,
      'variant_ids': variantIds,
      'product_ids': productIds,
    };
  }

  factory ProductFilterModel.fromMap(Map<String, dynamic> map) {
    return ProductFilterModel(
      page: map['page'] as int?,
      perPage: map['per_page'] as int?,
      search: map['search'] as String?,
      shopId: map['shop_id'] as int?,
      productId: map['product_id'] as int?,
      productVariantId: map['product_variant_id'] as int?,
      categoryId: map['category_id'] as int?,
      rating: map['rating'] as double?,
      minPrice: map['min_price'] as int?,
      maxPrice: map['max_price'] as int?,
      sortType: map['sort_type'] as String?,
      subCategoryId: map['sub_category_id'] as int?,
      brandId: map['brand_id'] as int?,
      sizeId: map['size_id'] as int?,
      colorId: map['color_id'] as int?,
      userLat: map['user_lat'] as double?,
      userLng: map['user_lng'] as double?,
      variantIds: (map['variant_ids'] as List?)?.map((e) => e as int).toList(),
      productIds: (map['product_ids'] as List?)?.map((e) => e as int).toList(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ProductFilterModel.fromJson(String source) =>
      ProductFilterModel.fromMap(json.decode(source) as Map<String, dynamic>);

  ProductFilterModel copyWith({
    int? page,
    int? perPage,
    String? search,
    int? shopId,
    int? productId,
    int? productVariantId,
    int? categoryId,
    double? rating,
    int? minPrice,
    int? maxPrice,
    String? sortType,
    int? subCategoryId,
    int? brandId,
    int? sizeId,
    int? colorId,
    double? userLat,
    double? userLng,
    List<int>? variantIds,
    List<int>? productIds,
  }) {
    return ProductFilterModel(
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
      search: search ?? this.search,
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      categoryId: categoryId ?? this.categoryId,
      rating: rating ?? this.rating,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      sortType: sortType ?? this.sortType,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      brandId: brandId ?? this.brandId,
      sizeId: sizeId ?? this.sizeId,
      colorId: colorId ?? this.colorId,
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      variantIds: variantIds ?? this.variantIds,
      productIds: productIds ?? this.productIds,
    );
  }
}
