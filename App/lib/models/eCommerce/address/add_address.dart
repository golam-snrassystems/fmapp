import 'dart:convert';

class AddAddress {
  final int? addressId;
  final String name;
  final String phone;
  final String? area;
  final String? flatNo;
  final String? postCode;
  final String addressLine;
  final String? addressLine2;
  final String addressType;
  final String? latitude;
  final String? longitude;
  final bool isDefault;
  AddAddress({
    this.addressId,
    required this.name,
    required this.phone,
    this.area,
    this.flatNo,
    this.postCode,
    required this.addressLine,
    this.addressLine2,
    required this.addressType,
    this.latitude,
    this.longitude,
    required this.isDefault,
  });

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      'id': addressId,
      'name': name,
      'phone': phone,
      'area': area,
      'flat_no': flatNo,
      'post_code': postCode,
      'address_line': addressLine,
      'address_line2': addressLine2,
      'address_type': addressType,
      'latitude': latitude,
      'longitude': longitude,
      'is_default': isDefault ? 1 : 0,
    };
    if (addressId != null) {
      map['id'] = addressId;
    }
    return map;
  }

  factory AddAddress.fromMap(Map<String, dynamic> map) {
    return AddAddress(
      addressId: map['id'] != null ? (map['id'] is int ? map['id'] : int.tryParse(map['id'].toString())) : null,
      name: (map['name'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      area: map['area'] as String?,
      flatNo: map['flat_no'] as String?,
      postCode: map['post_code'] as String?,
      addressLine: (map['address_line'] ?? '') as String,
      addressLine2: map['address_line2'] as String?,
      addressType: (map['address_type'] ?? 'home') as String,
      latitude: map['latitude']?.toString(),
      longitude: map['longitude']?.toString(),
      isDefault: map['is_default'] == true || map['is_default'] == 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory AddAddress.fromJson(String source) =>
      AddAddress.fromMap(json.decode(source) as Map<String, dynamic>);
}

class DefaultAddressModel {
  final int? addressId;
  final String name;
  final String phone;
  final String? area;
  final String? flatNo;
  final String? postCode;
  final String addressLine;
  final String addressLine2;
  final String addressType;
  final String? latitude;
  final String? longitude;
  final bool isDefault;
  DefaultAddressModel({
    this.addressId,
    required this.name,
    required this.phone,
    required this.area,
    required this.flatNo,
    required this.postCode,
    required this.addressLine,
    required this.addressLine2,
    required this.addressType,
    this.latitude,
    this.longitude,
    required this.isDefault,
  });

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      'id': addressId,
      'name': name,
      'phone': phone,
      'area': area,
      'flat_no': flatNo,
      'post_code': postCode,
      'address_line': addressLine,
      'address_line2': addressLine2,
      'address_type': addressType,
      'latitude': latitude,
      'longitude': longitude,
      'is_default': isDefault,
    };
    if (addressId != null) {
      map['id'] = addressId;
    }
    return map;
  }

  factory DefaultAddressModel.fromMap(Map<String, dynamic> map) {
    return DefaultAddressModel(
      addressId: map['id'] as int,
      name: map['name'] as String,
      phone: map['phone'] as String,
      area: map['area'] as String?,
      flatNo: map['flat_no'] as String?,
      postCode: map['post_code'] as String?,
      addressLine: map['address_line'] as String,
      addressLine2: map['address_line2'] as String? ?? '',
      addressType: map['address_type'] as String,
      latitude: map['latitude']?.toString(),
      longitude: map['longitude']?.toString(),
      isDefault: map['is_default'] == true || map['is_default'] == 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory DefaultAddressModel.fromJson(String source) =>
      DefaultAddressModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
