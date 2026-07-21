class VoucherModel {
  VoucherModel({
    required this.id,
    required this.voucherType,
    required this.code,
    required this.discountType,
    required this.discount,
    required this.minOrderAmount,
    required this.maxDiscountAmount,
    required this.limitForUser,
    this.shopId, // Made nullable
    required this.started,
    required this.validity,
    required this.isCollected,
    this.autoApplyCondition,
    required this.freeDelivery,
  });
  late final int id;
  late final String voucherType;
  late final String code;
  late final String discountType;
  late final double discount;
  late final double minOrderAmount;
  late final double maxDiscountAmount;
  late final int limitForUser;
  late final int? shopId;
  late final String started;
  late final String validity;
  late final bool isCollected;
  late final String? autoApplyCondition;
  late final bool freeDelivery;

  VoucherModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    voucherType = json['voucher_type'];
    code = json['code'];
    discountType = json['discount_type'];
    discount = (json['discount'] as num).toDouble();
    minOrderAmount = (json['min_order_amount'] as num).toDouble();
    maxDiscountAmount = (json['max_discount_amount'] as num).toDouble();
    limitForUser = json['limit_for_user'];
    shopId = json['shop_id'];
    started = json['started'];
    validity = json['validity'];
    isCollected = json['is_collected'];
    autoApplyCondition = json['auto_apply_condition'];
    freeDelivery = json['free_delivery'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['id'] = id;
    data['voucher_type'] = voucherType;
    data['code'] = code;
    data['discount_type'] = discountType;
    data['discount'] = discount;
    data['min_order_amount'] = minOrderAmount;
    data['max_discount_amount'] = maxDiscountAmount;
    data['limit_for_user'] = limitForUser;
    data['shop_id'] = shopId;
    data['started'] = started;
    data['validity'] = validity;
    data['is_collected'] = isCollected;
    data['auto_apply_condition'] = autoApplyCondition;
    data['free_delivery'] = freeDelivery;
    return data;
  }
}
