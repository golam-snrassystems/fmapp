class OrderModel {
  OrderModel({
    required this.id,
    required this.orderCode,
    required this.quantity,
    required this.amount,
    this.currencySymbol,
    required this.orderStatus,
    required this.createdAt,
    required this.address,
    this.deliverySlot,
    this.trackingOtp,
    this.contactNumber,
    this.products,
  });

  late final int id;
  late final String orderCode;
  late final int quantity;
  late final double amount;
  late final String? currencySymbol;
  late final String orderStatus;
  late final String createdAt;
  late final Address address;
  late final String? deliverySlot;
  late final String? trackingOtp;
  late final String? contactNumber;
  late final List<Products>? products;


  OrderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderCode = json['order_code'];
    quantity = json['quantity'];
    amount = (json['amount'] is String) 
        ? double.parse(json['amount']) 
        : (json['amount'] as num).toDouble();
    currencySymbol = json['currency_symbol'];
    orderStatus = json['order_status'];
    createdAt = json['created_at'];
    address = Address.fromJson(json['address']);
    deliverySlot = json['delivery_slot'];
    trackingOtp = json['tracking_otp'];
    contactNumber = json['contact_number'];
    products = json['products'] != null

        ? List.from(json['products']).map((e) => Products.fromJson(e)).toList()
        : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['order_code'] = orderCode;
    data['quantity'] = quantity;
    data['amount'] = amount;
    data['currency_symbol'] = currencySymbol;
    data['order_status'] = orderStatus;
    data['created_at'] = createdAt;
    data['address'] = address.toJson();
    data['delivery_slot'] = deliverySlot;
    data['tracking_otp'] = trackingOtp;
    data['contact_number'] = contactNumber;
    if (products != null) {

      data['products'] = products!.map((e) => e.toJson()).toList();
    }
    return data;
  }
}

class Address {
  Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.area,
    required this.flatNo,
    required this.addressType,
    required this.addressLine,
    required this.addressLine2,
    required this.postCode,
    required this.isDefault,
    this.latitude,
    this.longitude,
  });
  late final int id;
  late final String name;
  late final String phone;
  late final String area;
  late final String flatNo;
  late final String addressType;
  late final String addressLine;
  late final String addressLine2;
  late final String postCode;
  late final bool isDefault;
  late final double? latitude;
  late final double? longitude;

  Address.fromJson(Map<dynamic, dynamic> json) {
    id = json['id'];
    name = json['name'];
    phone = json['phone'];
    area = json['area'] ?? '';
    flatNo = json['flat_no'] ?? '';
    addressType = json['address_type'];
    addressLine = json['address_line'];
    addressLine2 = json['address_line2'] ?? '';
    postCode = json['post_code'] ?? '';
    isDefault = json['is_default'];
    latitude = json['latitude'] != null ? double.parse(json['latitude'].toString()) : null;
    longitude = json['longitude'] != null ? double.parse(json['longitude'].toString()) : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['area'] = area;
    data['flat_no'] = flatNo;
    data['address_type'] = addressType;
    data['address_line'] = addressLine;
    data['address_line2'] = addressLine2;
    data['post_code'] = postCode;
    data['is_default'] = isDefault;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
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
    price = (json['price'] as num).toDouble();
    orderQty = json['order_qty'];
    color = json['color'];
    size = json['size'];
    discountPrice = (json['discount_price'] as num).toDouble();
    rating = json['rating'] != null ? (json['rating'] as num).toDouble() : null;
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
