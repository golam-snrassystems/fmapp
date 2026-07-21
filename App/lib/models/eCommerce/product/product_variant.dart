import 'dart:convert';

/// ProductVariant model representing a specific variant of a product
/// This is now the primary entity for displaying products in the app
class ProductVariant {
  final int id;
  final int productId;
  final String name;
  final String fullName; // Product Name (Variant Name)
  final String slug;
  final String sku;
  final String thumbnail;
  final String shortDescription;
  final String description;

  // Pricing
  final double price;
  final double discountPrice;
  final double discountRate;
  final double buyPrice;

  // Stock
  final int stock;
  final int quantity;
  final int minOrderQuantity;

  // Media
  final List<String> images;
  final ProductVideo? video;

  // Product info
  final ProductInfo product;

  // Ratings
  final double averageRating;
  final int reviewsCount;

  // Additional
  final String unit;
  final double unitMeasurementAdd;
  final int weightGrams;
  final String? displayWeight;
  final String? weight;
  final String? pieces;
  final String? serves;

  // Parent product flag
  final bool isParentProduct;

  // Variants count for parent products
  final int variantsCount;

  // Status
  final bool isActive;
  final bool isApprove;
  final bool isNew;
  final bool isFavorite;
  
  // Stock notification subscription status
  final bool? isSubscribedToStockNotification;

  // Bulk enquiry custom price (overrides discountPrice if set)
  final double? bulkDisplayPrice;

  // Delivery Window
  final DeliveryWindow? deliveryWindow;

  ProductVariant({
    required this.id,
    required this.productId,
    required this.name,
    required this.fullName,
    required this.slug,
    required this.sku,
    required this.thumbnail,
    required this.shortDescription,
    required this.description,
    required this.price,
    required this.discountPrice,
    required this.discountRate,
    required this.buyPrice,
    required this.stock,
    required this.quantity,
    required this.minOrderQuantity,
    required this.images,
    this.video,
    required this.product,
    required this.averageRating,
    required this.reviewsCount,
    required this.unit,
    required this.unitMeasurementAdd,
    required this.weightGrams,
    this.displayWeight,
    this.weight,
    this.pieces,
    this.serves,
    this.isParentProduct = false,
    this.variantsCount = 0,
    required this.isActive,
    required this.isApprove,
    required this.isNew,
    required this.isFavorite,
    this.isSubscribedToStockNotification,
    this.bulkDisplayPrice,
    this.deliveryWindow,
  });

  // Calculate discount percentage
  double get discountPercentage {
    if (discountRate > 0) return discountRate;
    if (price > 0 && discountPrice > 0 && discountPrice < price) {
      return ((price - discountPrice) / price) * 100;
    }
    return 0;
  }

  // Get effective price (with discount if available)
  double get effectivePrice => discountPrice > 0 ? discountPrice : price;

  // Get display name - for parent products, show just the product name; for variants, show full name
  String get displayName => isParentProduct ? product.name : fullName;

  ProductVariant copyWith({
    int? id,
    int? productId,
    String? name,
    String? fullName,
    String? slug,
    String? sku,
    String? thumbnail,
    String? shortDescription,
    String? description,
    double? price,
    double? discountPrice,
    double? discountRate,
    double? buyPrice,
    int? stock,
    int? quantity,
    int? minOrderQuantity,
    List<String>? images,
    ProductVideo? video,
    ProductInfo? product,
    double? averageRating,
    int? reviewsCount,
    String? unit,
    double? unitMeasurementAdd,
    int? weightGrams,
    String? displayWeight,
    String? weight,
    String? pieces,
    String? serves,
    bool? isParentProduct,
    int? variantsCount,
    bool? isActive,
    bool? isApprove,
    bool? isNew,
    bool? isFavorite,
    bool? isSubscribedToStockNotification,
    double? bulkDisplayPrice,
    DeliveryWindow? deliveryWindow,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      fullName: fullName ?? this.fullName,
      slug: slug ?? this.slug,
      sku: sku ?? this.sku,
      thumbnail: thumbnail ?? this.thumbnail,
      shortDescription: shortDescription ?? this.shortDescription,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      discountRate: discountRate ?? this.discountRate,
      buyPrice: buyPrice ?? this.buyPrice,
      stock: stock ?? this.stock,
      quantity: quantity ?? this.quantity,
      minOrderQuantity: minOrderQuantity ?? this.minOrderQuantity,
      images: images ?? this.images,
      video: video ?? this.video,
      product: product ?? this.product,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      unit: unit ?? this.unit,
      unitMeasurementAdd: unitMeasurementAdd ?? this.unitMeasurementAdd,
      weightGrams: weightGrams ?? this.weightGrams,
      displayWeight: displayWeight ?? this.displayWeight,
      weight: weight ?? this.weight,
      pieces: pieces ?? this.pieces,
      serves: serves ?? this.serves,
      isParentProduct: isParentProduct ?? this.isParentProduct,
      variantsCount: variantsCount ?? this.variantsCount,
      isActive: isActive ?? this.isActive,
      isApprove: isApprove ?? this.isApprove,
      isNew: isNew ?? this.isNew,
      isFavorite: isFavorite ?? this.isFavorite,
      isSubscribedToStockNotification: isSubscribedToStockNotification ?? this.isSubscribedToStockNotification,
      bulkDisplayPrice: bulkDisplayPrice ?? this.bulkDisplayPrice,
      deliveryWindow: deliveryWindow ?? this.deliveryWindow,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'name': name,
      'full_name': fullName,
      'slug': slug,
      'sku': sku,
      'thumbnail': thumbnail,
      'short_description': shortDescription,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'discount_rate': discountRate,
      'buy_price': buyPrice,
      'stock': stock,
      'quantity': quantity,
      'min_order_quantity': minOrderQuantity,
      'images': images,
      'video': video?.toMap(),
      'product': product.toMap(),
      'average_rating': averageRating,
      'reviews_count': reviewsCount,
      'unit': unit,
      'unit_measurement_add': unitMeasurementAdd,
      'weight_grams': weightGrams,
      'display_weight': displayWeight,
      'weight': weight,
      'pieces': pieces,
      'serves': serves,
      'is_parent_product': isParentProduct,
      'variants_count': variantsCount,
      'is_active': isActive,
      'is_approve': isApprove,
      'is_new': isNew,
      'is_favorite': isFavorite,
      'is_subscribed_to_stock_notification': isSubscribedToStockNotification,
      'bulk_display_price': bulkDisplayPrice,
      'delivery_window': deliveryWindow?.toMap(),
    };
  }

  factory ProductVariant.fromMap(Map<String, dynamic> map) {
    // Handle thumbnail - can be either a string or extracted from thumbnails array
    String thumbnailUrl = '';
    if (map['thumbnail'] != null &&
        map['thumbnail'] is String &&
        (map['thumbnail'] as String).isNotEmpty) {
      thumbnailUrl = map['thumbnail'];
    } else if (map['thumbnails'] != null &&
        map['thumbnails'] is List &&
        (map['thumbnails'] as List).isNotEmpty) {
      // Extract first thumbnail from array
      final firstThumbnail = (map['thumbnails'] as List)[0];
      if (firstThumbnail is Map && firstThumbnail['thumbnail'] != null) {
        thumbnailUrl = firstThumbnail['thumbnail'].toString();
      }
    }

    // Fallback to parent/product thumbnail (needed for parent products in cards)
    if (thumbnailUrl.isEmpty) {
      final productData = map['product'];
      if (productData is Map) {
        final productThumb = productData['thumbnail'] ??
            productData['parent_product_thumbnail'] ??
            productData['image'];
        if (productThumb is String && productThumb.isNotEmpty) {
          thumbnailUrl = productThumb;
        }
      }
      if (thumbnailUrl.isEmpty &&
          map['parent_product_thumbnail'] is String &&
          (map['parent_product_thumbnail'] as String).isNotEmpty) {
        thumbnailUrl = map['parent_product_thumbnail'];
      }
    }

    return ProductVariant(
      id: (map['id'] ?? 0).toInt(),
      productId: (map['product_id'] ?? 0).toInt(),
      name: map['name'] ?? '',
      fullName: map['full_name'] ?? map['name'] ?? '',
      slug: map['slug'] ?? '',
      sku: map['sku'] ?? '',
      thumbnail: thumbnailUrl,
      shortDescription: map['short_description'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      discountPrice: (map['discount_price'] ?? 0).toDouble(),
      discountRate: (map['discount_rate'] ?? 0).toDouble(),
      buyPrice: (map['buy_price'] ?? 0).toDouble(),
      stock: (map['stock'] ?? map['quantity'] ?? 0)
          .toInt(), // Try stock first, fallback to quantity
      quantity: (map['quantity'] ?? map['stock'] ?? 0).toInt(),
      minOrderQuantity:
          int.tryParse(map['min_order_quantity']?.toString() ?? '1') ?? 1,
      images: (map['images'] as List<dynamic>?)
              ?.map((e) {
                if (e is String) {
                  return e;
                } else if (e is Map && e['url'] != null) {
                  return e['url'].toString();
                }
                return '';
              })
              .where((url) => url.isNotEmpty)
              .toList() ??
          [],
      video: map['video'] != null ? ProductVideo.fromMap(map['video']) : null,
      product: _parseProductInfo(map),
      averageRating: (map['average_rating'] ?? map['rating'] ?? 0).toDouble(),
      reviewsCount: (map['reviews_count'] ?? 0).toInt(),
      unit: map['unit'] ?? 'N/A',
      unitMeasurementAdd: (map['unit_measurement_add'] ?? 0).toDouble(),
      weightGrams: (map['weight_grams'] ?? 0).toInt(),
      displayWeight: map['display_weight'],
      weight: map['weight'],
      pieces: map['pieces'],
      serves: map['serves'],
      isParentProduct:
          map['is_parent_product'] == true || map['is_parent_product'] == 1,
      variantsCount: (map['variants_count'] ?? 0).toInt(),
      isActive: map['is_active'] == true || map['is_active'] == 1,
      isApprove: map['is_approve'] == true || map['is_approve'] == 1,
      isNew: map['is_new'] == true || map['is_new'] == 1,
      isFavorite: map['is_favorite'] == true || map['is_favorite'] == 1,
      isSubscribedToStockNotification: map['is_subscribed_to_stock_notification'] == true || map['is_subscribed_to_stock_notification'] == 1,
      bulkDisplayPrice: map['bulk_display_price'] != null
          ? (map['bulk_display_price'] as num).toDouble()
          : null,
      deliveryWindow: map['delivery_window'] != null
          ? DeliveryWindow.fromMap(map['delivery_window'])
          : null,
    );
  }

  /// Helper method to parse product info from different API response structures
  static ProductInfo _parseProductInfo(Map<String, dynamic> map) {
    // Check if shop is at the top level (from /product-variants/show endpoint)
    if (map['shop'] != null) {
      // Shop is at top level, create ProductInfo with data from current level
      return ProductInfo(
        id: (map['product_id'] ?? 0).toInt(), // product_id at variant level
        name: '', // Product name not available at this level
        code: '',
        brand: map['brand'] != null ? Brand.fromMap(map['brand']) : null,
        categories: (map['categories'] as List<dynamic>?)
                ?.map((x) => Category.fromMap(x))
                .toList() ??
            [],
        shop: Shop.fromMap(map['shop']),
      );
    } else if (map['product'] != null) {
      // Standard nested structure
      return ProductInfo.fromMap(map['product']);
    } else {
      // Fallback to empty
      return ProductInfo(
        id: 0,
        name: '',
        code: '',
        categories: [],
        shop: Shop.fromMap({}),
      );
    }
  }

  String toJson() => json.encode(toMap());

  factory ProductVariant.fromJson(String source) =>
      ProductVariant.fromMap(json.decode(source));

  @override
  String toString() =>
      'ProductVariant(id: $id, fullName: $fullName, sku: $sku)';
}

class ProductInfo {
  final int id;
  final String name;
  final String code;
  final Brand? brand;
  final List<Category> categories;
  final Shop shop;

  ProductInfo({
    required this.id,
    required this.name,
    required this.code,
    this.brand,
    required this.categories,
    required this.shop,
  });

  ProductInfo copyWith({
    int? id,
    String? name,
    String? code,
    Brand? brand,
    List<Category>? categories,
    Shop? shop,
  }) {
    return ProductInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      brand: brand ?? this.brand,
      categories: categories ?? this.categories,
      shop: shop ?? this.shop,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'brand': brand?.toMap(),
      'categories': categories.map((x) => x.toMap()).toList(),
      'shop': shop.toMap(),
    };
  }

  factory ProductInfo.fromMap(Map<String, dynamic> map) {
    return ProductInfo(
      id: (map['id'] ?? 0).toInt(),
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      brand: map['brand'] != null ? Brand.fromMap(map['brand']) : null,
      categories: (map['categories'] as List<dynamic>?)
              ?.map((x) => Category.fromMap(x))
              .toList() ??
          [],
      shop: Shop.fromMap(map['shop'] ?? {}),
    );
  }
}

class Brand {
  final int id;
  final String name;

  Brand({required this.id, required this.name});

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory Brand.fromMap(Map<String, dynamic> map) {
    return Brand(
      id: (map['id'] ?? 0).toInt(),
      name: map['name'] ?? '',
    );
  }
}

class Category {
  final int id;
  final String name;
  final String? thumbnail;

  Category({required this.id, required this.name, this.thumbnail});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'thumbnail': thumbnail};
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: (map['id'] ?? 0).toInt(),
      name: map['name'] ?? '',
      thumbnail: map['thumbnail'],
    );
  }
}

class Shop {
  final int id;
  final String name;
  final String logo;
  final double rating;
  final double deliveryCharge;
  final String deliveryChargeType;

  Shop({
    required this.id,
    required this.name,
    required this.logo,
    required this.rating,
    required this.deliveryCharge,
    required this.deliveryChargeType,
  });

  Map<String, dynamic> toMap() {
    return {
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
      id: (map['id'] ?? 0).toInt(),
      name: map['name'] ?? '',
      logo: map['logo'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      deliveryCharge: (map['delivery_charge'] ?? 0).toDouble(),
      deliveryChargeType: map['estimated_delivery_time'] ?? '',
    );
  }
}

class ProductVideo {
  final int id;
  final String url;
  final String? thumbnail;

  ProductVideo({required this.id, required this.url, this.thumbnail});

  Map<String, dynamic> toMap() {
    return {'id': id, 'url': url, 'thumbnail': thumbnail};
  }

  factory ProductVideo.fromMap(Map<String, dynamic> map) {
    return ProductVideo(
      id: (map['id'] ?? 0).toInt(),
      url: map['url'] ?? '',
      thumbnail: map['thumbnail'],
    );
  }
}

class DeliveryWindow {
  final String name;
  final String timeRange;
  final int estimatedDeliveryMinutes;
  final bool isTomorrow;

  DeliveryWindow({
    required this.name,
    required this.timeRange,
    this.estimatedDeliveryMinutes = 0,
    this.isTomorrow = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'time_range': timeRange,
      'estimated_delivery_minutes': estimatedDeliveryMinutes,
      'is_tomorrow': isTomorrow,
    };
  }

  factory DeliveryWindow.fromMap(Map<String, dynamic> map) {
    return DeliveryWindow(
      name: map['name'] ?? '',
      timeRange: map['time_range'] ?? '',
      estimatedDeliveryMinutes:
          (map['estimated_delivery_minutes'] ?? 0).toInt(),
      isTomorrow: map['is_tomorrow'] ?? false,
    );
  }
}
