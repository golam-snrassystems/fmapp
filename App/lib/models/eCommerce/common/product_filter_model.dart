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
  final String? addressType;
  final List<int>? variantIds;
  final List<int>? productIds;
  final int? priceCategoryId;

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
    this.addressType,
    this.variantIds,
    this.productIds,
    this.priceCategoryId,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (page != null) 'page': page,
      if (perPage != null) 'per_page': perPage,
      if (search != null) 'search': search,
      if (shopId != null) 'shop_id': shopId,
      if (productId != null) 'product_id': productId,
      if (productVariantId != null) 'product_variant_id': productVariantId,
      if (categoryId != null) 'category_id': categoryId,
      if (rating != null) 'rating': rating,
      if (minPrice != null) 'min_price': minPrice,
      if (maxPrice != null) 'max_price': maxPrice,
      if (sortType != null) 'sort_type': sortType,
      if (subCategoryId != null) 'sub_category_id': subCategoryId,
      if (brandId != null) 'brand_id': brandId,
      if (sizeId != null) 'size_id': sizeId,
      if (colorId != null) 'color_id': colorId,
      if (userLat != null) 'latitude': userLat,
      if (userLng != null) 'longitude': userLng,
      if (addressType != null) 'address_type': addressType,
      if (variantIds != null) 'variant_ids': variantIds,
      if (productIds != null) 'product_ids': productIds,
      if (priceCategoryId != null) 'price_category_id': priceCategoryId,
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
      addressType: map['address_type'] as String?,
      variantIds: (map['variant_ids'] as List?)?.map((e) => e as int).toList(),
      productIds: (map['product_ids'] as List?)?.map((e) => e as int).toList(),
      priceCategoryId: map['price_category_id'] as int?,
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
    String? addressType,
    List<int>? variantIds,
    List<int>? productIds,
    int? priceCategoryId,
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
      addressType: addressType ?? this.addressType,
      variantIds: variantIds ?? this.variantIds,
      productIds: productIds ?? this.productIds,
      priceCategoryId: priceCategoryId ?? this.priceCategoryId,
    );
  }
}
