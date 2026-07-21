import 'package:fishmongers/models/eCommerce/cart/gift.dart';

class CartItem {
  CartItem({
    required this.shopId,
    required this.shopName,
    required this.shopLogo,
    required this.shopRating,
    required this.cartProduct,
    this.hasGift = false,
    this.latitude,
    this.longitude,
    this.deliveryRadiusKm,
    this.deliveryWindow,
    this.deliveryCharge,
    this.deliveryChargeType,
  });
  late final int shopId;
  late final String shopName;
  late final String shopLogo;
  late final String shopRating;
  late final bool hasGift;
  late final double? latitude;
  late final double? longitude;
  late final double? deliveryRadiusKm;
  late final String? deliveryWindow;
  late final double? deliveryCharge;
  late final String? deliveryChargeType;
  late final List<CartProduct> cartProduct;

  CartItem.fromJson(Map<String, dynamic> json) {
    shopId = json['shop_id'] is int ? json['shop_id'] : int.tryParse(json['shop_id']?.toString() ?? '0') ?? 0;
    shopName = json['shop_name']?.toString() ?? '';
    shopLogo = json['shop_logo']?.toString() ?? '';
    shopRating = json['shop_rating']?.toString() ?? '0';
    hasGift = json['has_gift'] ?? false;
    latitude = json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null;
    longitude = json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null;
    deliveryRadiusKm = json['delivery_radius_km'] != null ? double.tryParse(json['delivery_radius_km'].toString()) : null;
    deliveryWindow = json['delivery_window'];
    deliveryCharge = json['delivery_charge'] != null ? double.tryParse(json['delivery_charge'].toString()) : null;
    deliveryChargeType = json['delivery_charge_type'];
    cartProduct = json['products'] != null 
        ? (json['products'] as List<dynamic>)
            .map((product) => CartProduct.fromJson(product is Map<String, dynamic> ? product : Map<String, dynamic>.from(product as Map)))
            .toList()
        : [];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['shop_id'] = shopId;
    data['shop_name'] = shopName;
    data['shop_logo'] = shopLogo;
    data['shop_rating'] = shopRating;
    data['has_gift'] = hasGift;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['delivery_radius_km'] = deliveryRadiusKm;
    data['delivery_window'] = deliveryWindow;
    data['delivery_charge'] = deliveryCharge;
    data['delivery_charge_type'] = deliveryChargeType;
    data['products'] = cartProduct.map((product) => product.toJson()).toList();
    return data;
  }
}

class CartProduct {
  CartProduct({
    required this.id,
    this.productVariantId,
    required this.quantity,
    required this.minOrderQuantity,
    this.productStock = 0,
    required this.name,
    this.thumbnail,
    this.brand,
    required this.price,
    required this.discountPrice,
    required this.discountPercentage,
    required this.rating,
    required this.totalReviews,
    required this.totalSold,
    required this.color,
    required this.size,
    required this.unit,
    this.gift,
  });
  late final int id;
  late final int? productVariantId;
  late final int quantity;
  late final int minOrderQuantity;
  late final int productStock;
  late final String name;
  late final String? thumbnail;
  late final String? brand;
  late final double price;
  late final double discountPrice;
  late final double discountPercentage;
  late final double rating;
  late final String totalReviews;
  late final String totalSold;
  Color? color;
  Color? size;
  late final String? unit;
  late final Gift? gift;

  CartProduct.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0;
    productVariantId = json['product_variant_id'] is int ? json['product_variant_id'] : int.tryParse(json['product_variant_id']?.toString() ?? '');
    quantity = json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity']?.toString() ?? '1') ?? 1;
    minOrderQuantity = json['min_order_quantity'] is int ? json['min_order_quantity'] : int.tryParse(json['min_order_quantity']?.toString() ?? '1') ?? 1;
    productStock = json['product_stock'] is int ? json['product_stock'] : (json['product_stock'] is double ? (json['product_stock'] as double).toInt() : int.tryParse(json['product_stock']?.toString() ?? '0') ?? 0);
    name = json['name']?.toString() ?? '';
    thumbnail = json['thumbnail'];
    brand = json['brand'];
    price = json['price'] is double ? json['price'] : double.tryParse(json['price']?.toString() ?? '0') ?? 0.0;
    discountPrice = json['discount_price'] is double ? json['discount_price'] : double.tryParse(json['discount_price']?.toString() ?? '0') ?? 0.0;
    discountPercentage = json['discount_percentage'] is double ? json['discount_percentage'] : double.tryParse(json['discount_percentage']?.toString() ?? '0') ?? 0.0;
    rating = json['rating'] is double ? json['rating'] : double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0;
    totalReviews = json['total_reviews']?.toString() ?? '0';
    totalSold = json['total_sold']?.toString() ?? '0';
    color = json["color"] == null ? null : Color.fromJson(json["color"]);
    size = json["size"] == null ? null : Color.fromJson(json["size"]);
    unit = json['unit'];
    gift = json['gift'] != null ? Gift.fromMap(json['gift']) : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['product_variant_id'] = productVariantId;
    data['quantity'] = quantity;
    data['min_order_quantity'] = minOrderQuantity;
    data['product_stock'] = productStock;
    data['name'] = name;
    data['thumbnail'] = thumbnail;
    data['brand'] = brand;
    data['price'] = price;
    data['discount_price'] = discountPrice;
    data['discount_percentage'] = discountPercentage;
    data['rating'] = rating;
    data['total_reviews'] = totalReviews;
    data['total_sold'] = totalSold;
    data['color'] = color?.toJson();
    data['size'] = color?.toJson();
    data['unit'] = unit;
    data['gift'] = gift?.toJson();
    return data;
  }
}

class Color {
  int? id;
  String? name;
  String? colorCode;
  double? price;

  Color({
    this.id,
    this.name,
    this.colorCode,
    this.price,
  });

  factory Color.fromJson(Map<String, dynamic> json) => Color(
        id: json["id"],
        name: json["name"],
        colorCode: json["color_code"],
        price: json["price"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "color_code": colorCode,
        "price": price,
      };
}
