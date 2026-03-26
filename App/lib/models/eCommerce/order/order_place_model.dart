import 'dart:convert';

class OrderPlaceModel {
  final int? addressId;
  final String? couponId;
  final String? note;
  final String paymentMethod;
  List<int> shopIds;
  final int? isBuyNow;
  final int? deliveryWindowId;
  final int? isWalletApplied;

  OrderPlaceModel({
    required this.addressId,
    required this.couponId,
    required this.note,
    required this.paymentMethod,
    required this.shopIds,
    this.isBuyNow,
    this.deliveryWindowId,
    this.isWalletApplied,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'address_id': addressId,
      'coupon_code': couponId,
      'note': note,
      'payment_method': paymentMethod,
      'shop_ids': shopIds,
      'is_buy_now': isBuyNow,
      if (deliveryWindowId != null) 'delivery_window_id': deliveryWindowId,
      if (isWalletApplied != null) 'is_wallet_applied': isWalletApplied,
    };
  }

  factory OrderPlaceModel.fromMap(Map<String, dynamic> map) {
    return OrderPlaceModel(
      addressId: map['address_id'] != null ? map['address_id'] as int : null,
      couponId:
          map['coupon_code'] != null ? map['coupon_code'] as String : null,
      note: map['note'] != null ? map['note'] as String : null,
      paymentMethod: map['payment_method'] as String,
      shopIds: List<int>.from(
        (map['shop_ids'] as List<int>),
      ),
      isBuyNow: map['is_buy_now'] != null ? map['is_buy_now'] as int : null,
      deliveryWindowId: map['delivery_window_id'] != null
          ? map['delivery_window_id'] as int
          : null,
      isWalletApplied: map['is_wallet_applied'] != null
          ? map['is_wallet_applied'] as int
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderPlaceModel.fromJson(String source) =>
      OrderPlaceModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
