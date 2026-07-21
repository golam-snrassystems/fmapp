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
  final String? pincode; // For pincode-based location selection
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
    this.pincode,
  });

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      'id': addressId,
      'name': name,
      'phone': phone,
      'area': area,
      'flat_no': flatNo,
      'post_code': postCode ?? pincode,
      'address_line': addressLine,
      'address_line2': addressLine2,
      'address_type': addressType,
      'latitude': latitude,
      'longitude': longitude,
      'is_default': isDefault ? 1 : 0,
      'pincode': pincode ?? postCode,
    };
    if (addressId != null) {
      map['id'] = addressId;
    }
    return map;
  }

  AddAddress copyWith({
    int? addressId,
    String? name,
    String? phone,
    String? area,
    String? flatNo,
    String? postCode,
    String? addressLine,
    String? addressLine2,
    String? addressType,
    String? latitude,
    String? longitude,
    bool? isDefault,
    String? pincode,
  }) {
    return AddAddress(
      addressId: addressId ?? this.addressId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      area: area ?? this.area,
      flatNo: flatNo ?? this.flatNo,
      postCode: postCode ?? this.postCode,
      addressLine: addressLine ?? this.addressLine,
      addressLine2: addressLine2 ?? this.addressLine2,
      addressType: addressType ?? this.addressType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
      pincode: pincode ?? this.pincode,
    );
  }

  factory AddAddress.fromMap(Map<String, dynamic> map) {
    final String? pc = map['post_code']?.toString() ?? map['pincode']?.toString();
    return AddAddress(
      addressId: map['id'] != null
          ? (map['id'] is int ? map['id'] : int.tryParse(map['id'].toString()))
          : null,
      name: (map['name'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      area: map['area'] as String?,
      flatNo: map['flat_no'] as String?,
      postCode: pc,
      addressLine: (map['address_line'] ?? '') as String,
      addressLine2: map['address_line2'] as String?,
      addressType: (map['address_type'] ?? 'home') as String,
      latitude: map['latitude']?.toString(),
      longitude: map['longitude']?.toString(),
      isDefault: map['is_default'] == true || map['is_default'] == 1,
      pincode: pc,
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
  final String? pincode; // For pincode-based locations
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
    this.pincode,
  });

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      'id': addressId,
      'name': name,
      'phone': phone,
      'area': area,
      'flat_no': flatNo,
      'post_code': postCode ?? pincode,
      'address_line': addressLine,
      'address_line2': addressLine2,
      'address_type': addressType,
      'latitude': latitude,
      'longitude': longitude,
      'is_default': isDefault,
      'pincode': pincode ?? postCode,
    };
    if (addressId != null) {
      map['id'] = addressId;
    }
    return map;
  }

  factory DefaultAddressModel.fromMap(Map<String, dynamic> map) {
    final String? pc = map['post_code']?.toString() ?? map['pincode']?.toString();
    return DefaultAddressModel(
      addressId: map['id'] as int?,
      name: (map['name'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      area: map['area'] as String?,
      flatNo: map['flat_no'] as String?,
      postCode: pc,
      addressLine: (map['address_line'] ?? '') as String,
      addressLine2: map['address_line2'] as String? ?? '',
      addressType: (map['address_type'] ?? 'home') as String,
      latitude: map['latitude']?.toString(),
      longitude: map['longitude']?.toString(),
      isDefault: map['is_default'] == true || map['is_default'] == 1,
      pincode: pc,
    );
  }

  String toJson() => json.encode(toMap());

  factory DefaultAddressModel.fromJson(String source) =>
      DefaultAddressModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
