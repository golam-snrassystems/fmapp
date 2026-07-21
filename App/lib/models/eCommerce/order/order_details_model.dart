import 'package:fishmongers/models/eCommerce/address/add_address.dart';

class OrderDetails {
  OrderDetails({
    required this.message,
    required this.data,
  });
  late final String message;
  late final Data data;

  OrderDetails.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = Data.fromJson(json['data']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['message'] = message;
    data['data'] = data;
    return data;
  }
}

class Data {
  Data({
    required this.order,
  });
  late final Order order;

  Data.fromJson(Map<String, dynamic> json) {
    order = Order.fromJson(json['order']);
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['order'] = order.toJson();
    return data;
  }
}

class Order {
  Order({
    required this.id,
    required this.orderCode,
    required this.orderStatus,
    required this.createdAt,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.taxAmount,
    required this.totalAmount,
    required this.discount,
    required this.couponDiscount,
    required this.walletDiscount,
    required this.payableAmount,
    required this.quantity,
    required this.deliveryCharge,
    required this.shop,
    required this.products,
    this.invoiceUrl,
    this.paymentReceiptUrl,
    required this.address,
    this.deliveryDate,
    this.deliverySlot,
    this.trackingOtp,
    this.contactNumber,
    this.currentLocation,
    this.currencySymbol,
  });
  late final int id;
  late final String orderCode;
  late final String orderStatus;
  late final String createdAt;
  late final String paymentMethod;
  late final String paymentStatus;
  late double taxAmount;
  late final double totalAmount;
  late final double discount;
  late final double couponDiscount;
  late final double walletDiscount;
  late final double payableAmount;
  late final int quantity;
  late final double deliveryCharge;
  late final Shop shop;
  late final List<Products> products;
  late final String? invoiceUrl;
  late final String? paymentReceiptUrl;
  late final AddAddress address;
  late final String? deliveryDate;
  late final String? deliverySlot;
  late final String? trackingOtp;
  late final String? contactNumber;
  late final CurrentLocation? currentLocation;
  late final String? currencySymbol;

  Order.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderCode = json['order_code'];
    orderStatus = json['order_status'];
    createdAt = json['created_at'];
    taxAmount = json['tax_amount'];
    paymentMethod = json['payment_method'];
    paymentStatus = json['payment_status'];
    totalAmount = json['total_amount'] != null
        ? (json['total_amount'] as num).toDouble()
        : 0.0;
    discount =
        json['discount'] != null ? (json['discount'] as num).toDouble() : 0.0;
    couponDiscount = json['coupon_discount'] != null
        ? (json['coupon_discount'] as num).toDouble()
        : 0.0;
    walletDiscount = json['wallet_discount'] != null
        ? (json['wallet_discount'] as num).toDouble()
        : 0.0;
    payableAmount = json['payable_amount'] != null
        ? (json['payable_amount'] as num).toDouble()
        : 0.0;
    quantity = json['quantity'];
    deliveryCharge = json['delivery_charge'];
    shop = Shop.fromJson(json['shop']);
    products =
        List.from(json['products']).map((e) => Products.fromJson(e)).toList();
    invoiceUrl = json['invoice_url'];
    paymentReceiptUrl = json['payment_receipt_url'];
    address = AddAddress.fromMap(json['address']);
    deliveryDate = json['delivery_date'];
    deliverySlot = json['delivery_slot'];
    trackingOtp = json['tracking_otp'];
    contactNumber = json['contact_number'];
    currentLocation = json['current_location'] != null ? CurrentLocation.fromJson(json['current_location']) : null;
    currencySymbol = json['currency_symbol'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['order_code'] = orderCode;
    data['order_status'] = orderStatus;
    data['created_at'] = createdAt;
    data['payment_method'] = paymentMethod;
    data['payment_status'] = paymentStatus;
    data['tax_amount'] = taxAmount;
    data['total_amount'] = totalAmount;
    data['discount'] = discount;
    data['coupon_discount'] = couponDiscount;
    data['wallet_discount'] = walletDiscount;
    data['payable_amount'] = payableAmount;
    data['quantity'] = quantity;
    data['delivery_charge'] = deliveryCharge;
    data['shop'] = shop.toJson();
    data['products'] = products.map((e) => e.toJson()).toList();
    data['invoice_url'] = invoiceUrl;
    data['address'] = address.toJson();
    data['delivery_date'] = deliveryDate;
    data['delivery_slot'] = deliverySlot;
    data['tracking_otp'] = trackingOtp;
    data['contact_number'] = contactNumber;
    data['current_location'] = currentLocation?.toJson();
    data['currency_symbol'] = currencySymbol;
    return data;
  }
}

class CurrentLocation {
  CurrentLocation({
    required this.orderId,
    required this.latitude,
    required this.longitude,
    required this.bearing,
    required this.speed,
    required this.timestamp,
  });
  late final String orderId;
  late final double latitude;
  late final double longitude;
  late final double bearing;
  late final double speed;
  late final int timestamp;

  CurrentLocation.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id']?.toString() ?? '';
    latitude = json['latitude'] != null ? (json['latitude'] is String ? double.parse(json['latitude']) : (json['latitude'] as num).toDouble()) : 0.0;
    longitude = json['longitude'] != null ? (json['longitude'] is String ? double.parse(json['longitude']) : (json['longitude'] as num).toDouble()) : 0.0;
    bearing = json['bearing'] != null ? (json['bearing'] is String ? double.parse(json['bearing']) : (json['bearing'] as num).toDouble()) : 0.0;
    speed = json['speed'] != null ? (json['speed'] is String ? double.parse(json['speed']) : (json['speed'] as num).toDouble()) : 0.0;
    timestamp = json['timestamp'] != null ? (json['timestamp'] is String ? int.parse(json['timestamp']) : (json['timestamp'] as num).toInt()) : 0;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['order_id'] = orderId;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['bearing'] = bearing;
    data['speed'] = speed;
    data['timestamp'] = timestamp;
    return data;
  }
}

class Shop {
  Shop({
    required this.id,
    required this.name,
    required this.logo,
    required this.banner,
    required this.totalProducts,
    required this.totalCategories,
    required this.rating,
    required this.shopStatus,
    required this.totalReviews,
    this.latitude,
    this.longitude,
    this.phone,
  });
  late final int id;
  late final String name;
  late final String logo;
  late final String banner;
  late final int totalProducts;
  late final int totalCategories;
  late final double rating;
  late final String shopStatus;
  late final String totalReviews;
  late final double? latitude;
  late final double? longitude;
  late final String? phone;

  Shop.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    logo = json['logo'];
    banner = json['banner'];
    totalProducts = json['total_products'];
    totalCategories = json['total_categories'];
    rating = json['rating'] is int ? (json['rating'] as int).toDouble() : json['rating'];
    shopStatus = json['shop_status'];
    totalReviews = json['total_reviews'];
    latitude = json['latitude'] != null ? (json['latitude'] is String ? double.parse(json['latitude']) : (json['latitude'] as num).toDouble()) : null;
    longitude = json['longitude'] != null ? (json['longitude'] is String ? double.parse(json['longitude']) : (json['longitude'] as num).toDouble()) : null;
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['logo'] = logo;
    data['banner'] = banner;
    data['total_products'] = totalProducts;
    data['total_categories'] = totalCategories;
    data['rating'] = rating;
    data['shop_status'] = shopStatus;
    data['total_reviews'] = totalReviews;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['phone'] = phone;
    return data;
  }
}

class Products {
  Products({
    required this.id,
    this.productVariantId,
    required this.name,
    required this.brand,
    required this.thumbnail,
    required this.price,
    required this.orderQty,
    required this.color,
    required this.size,
    required this.discountPrice,
    required this.rating,
  });
  late final int id;
  late final int? productVariantId;
  late final String name;
  late final String? brand;
  late final String thumbnail;
  late final double price;
  late final int orderQty;
  late final String? color;
  late final String? size;
  late final double discountPrice;
  late final double? rating;

  Products.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productVariantId = json['product_variant_id'];
    name = json['name'];
    brand = json['brand'] as String?;
    thumbnail = json['thumbnail'];
    price = json['price'];
    orderQty = json['order_qty'];
    color = json['color'];
    size = json['size'];
    discountPrice = (json['discount_price'] as num).toDouble();
    rating = json['rating'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['product_variant_id'] = productVariantId;
    data['name'] = name;
    data['brand'] = brand;
    data['thumbnail'] = thumbnail;
    data['price'] = price;
    data['order_qty'] = orderQty;
    data['color'] = color;
    data['size'] = size;
    data['discount_price'] = discountPrice;
    data['rating'] = rating;
    return data;
  }
}
