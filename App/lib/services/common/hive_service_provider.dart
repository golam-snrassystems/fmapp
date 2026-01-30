import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/authentication/user.dart';

class HiveService {
  final Ref ref;

  HiveService(this.ref);

  // save the first open status
  Future setFirstOpenValue({required bool value}) async {
    final appSettingsBox = await Hive.openBox(AppConstants.appSettingsBox);
    appSettingsBox.put(AppConstants.firstOpen, value);
  }

  Future setPrimaryColor({required String color}) async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    if (appSettingsBox.get(AppConstants.primaryColor) != color) {
      appSettingsBox.put(AppConstants.primaryColor, color);
    }
  }

  Future setAppLogo({required String logo}) async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    if (appSettingsBox.get(AppConstants.appLogo) != logo) {
      appSettingsBox.put(AppConstants.appLogo, logo);
    }
  }

  Future setAppName({required String name}) async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    if (appSettingsBox.get(AppConstants.appName) != name) {
      appSettingsBox.put(AppConstants.appName, name);
    }
  }

  Future setAppTheme({required bool isDarkTheme}) async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    appSettingsBox.put(AppConstants.isDarkTheme, isDarkTheme);
  }

  Future setSplashLogo({required String splashLogo}) async {
    final appSettingsBox = Hive.box(AppConstants.appSettingsBox);
    if (appSettingsBox.get(AppConstants.splashLogo) != splashLogo) {
      appSettingsBox.put(AppConstants.splashLogo, splashLogo);
    }
  }

  // save access token
  Future saveUserAuthToken({required String authToken}) async {
    final authBox = await Hive.openBox(AppConstants.authBox);
    authBox.put(AppConstants.authToken, authToken);
  }

  // save app local
  Future<void> saveAppLocal({required String local}) async {
    final appSettingBox = Hive.box(AppConstants.appSettingsBox);
    appSettingBox.put(AppConstants.appLocal, local);
  }

  // get appLocal
  Future<String?> getAppLocal() async {
    final appSettingBox = Hive.box(AppConstants.appSettingsBox);
    final data = appSettingBox.get(AppConstants.appLocal);
    return data;
  }

  // get user auth token
  Future<String?> getAuthToken() async {
    final authToken = await Hive.openBox(AppConstants.authBox)
        .then((box) => box.get(AppConstants.authToken));

    if (authToken != null) {
      return authToken;
    }
    return null;
  }

  bool userIsLoggedIn() {
    final userAuthToken =
        Hive.box(AppConstants.authBox).get(AppConstants.authToken);
    return userAuthToken == null ? false : true;
  }

  // remove access token
  Future removeUserAuthToken() async {
    final authBox = await Hive.openBox(AppConstants.authBox);
    authBox.clear();
  }

  // save user information
  Future saveUserInfo({required User userInfo}) async {
    final userBox = await Hive.openBox(AppConstants.userBox);
    userBox.put(AppConstants.userData, userInfo.toMap());
  }

  // get user information
  Future<User?> getUserInfo() async {
    final userBox = await Hive.openBox(AppConstants.userBox);
    Map<dynamic, dynamic>? userInfo = userBox.get(AppConstants.userData);
    if (userInfo != null) {
      Map<String, dynamic> userInfoStringKeys =
          userInfo.cast<String, dynamic>();
      User user = User.fromMap(userInfoStringKeys);
      return user;
    }
    return null;
  }

  // save default deliveryAddress
  Future<void> saveDefaultDeliveryAddress({required AddAddress address}) async {
    DefaultAddressModel addressModel = DefaultAddressModel(
        addressId: address.addressId,
        name: address.name,
        phone: address.phone,
        area: address.area,
        flatNo: address.flatNo,
        postCode: address.postCode,
        addressLine: address.addressLine,
        addressLine2: address.addressLine2 ?? '',
        addressType: address.addressType,
        latitude: address.latitude,
        longitude: address.longitude,
        isDefault: address.isDefault,
        pincode: address.pincode);
    final userBox = Hive.box(AppConstants.userBox);
    userBox.put(AppConstants.defaultAddress, addressModel.toMap());
  }

  void clearDefaultAddress() {
    final userBox = Hive.box(AppConstants.userBox);
    final data = userBox.get(AppConstants.defaultAddress);
    if (data != null) {
      userBox.delete(AppConstants.defaultAddress);
    }
  }

  // get default deliveryAddress
  Future<AddAddress?> getDefaultAddress() async {
    final userBox = Hive.box(AppConstants.userBox);
    Map<dynamic, dynamic>? defaultAddressData =
        userBox.get(AppConstants.defaultAddress);
    if (defaultAddressData != null) {
      Map<String, dynamic> addressStringKeys =
          defaultAddressData.cast<String, dynamic>();
      AddAddress address = AddAddress.fromMap(addressStringKeys);
      return address;
    }
    return null;
  }

  // Save selected location address (user's active choice for filtering)
  Future<void> saveSelectedLocationAddress(
      {required AddAddress address}) async {
    DefaultAddressModel addressModel = DefaultAddressModel(
        addressId: address.addressId,
        name: address.name,
        phone: address.phone,
        area: address.area,
        flatNo: address.flatNo,
        postCode: address.postCode,
        addressLine: address.addressLine,
        addressLine2: address.addressLine2 ?? '',
        addressType: address.addressType,
        latitude: address.latitude,
        longitude: address.longitude,
        isDefault: address.isDefault,
        pincode: address.pincode);
    final userBox = Hive.box(AppConstants.userBox);
    userBox.put('selected_location_address', addressModel.toMap());
  }

  // Get selected location address (user's active choice for filtering)
  Future<AddAddress?> getSelectedLocationAddress() async {
    final userBox = Hive.box(AppConstants.userBox);
    Map<dynamic, dynamic>? selectedAddressData =
        userBox.get('selected_location_address');
    if (selectedAddressData != null) {
      Map<String, dynamic> addressStringKeys =
          selectedAddressData.cast<String, dynamic>();
      AddAddress address = AddAddress.fromMap(addressStringKeys);
      return address;
    }
    return null;
  }

  // Clear selected location address
  void clearSelectedLocationAddress() {
    final userBox = Hive.box(AppConstants.userBox);
    final data = userBox.get('selected_location_address');
    if (data != null) {
      userBox.delete('selected_location_address');
    }
  }

  // Save last selected address ID for cart synchronization
  Future<void> setLastSelectedAddressId(int? addressId) async {
    final userBox = Hive.box(AppConstants.userBox);
    if (addressId == null) {
      userBox.delete('last_selected_address_id');
    } else {
      userBox.put('last_selected_address_id', addressId);
    }
  }

  // Get last selected address ID
  Future<int?> getLastSelectedAddressId() async {
    final userBox = Hive.box(AppConstants.userBox);
    return userBox.get('last_selected_address_id');
  }

  // Get user first open status
  Future<bool?> getUserFirstOpenStatus() async {
    final appSettingsBox = await Hive.openBox(AppConstants.appSettingsBox);
    final status = appSettingsBox.get(AppConstants.firstOpen);
    debugPrint(
        '📦 getUserFirstOpenStatus: Raw value from Hive: $status (type: ${status.runtimeType})');
    if (status != null) {
      debugPrint('📦 getUserFirstOpenStatus: Returning stored value: $status');
      return status;
    }
    debugPrint(
        '📦 getUserFirstOpenStatus: No value found, returning false (fresh install)');
    return false;
  }

  // load token and user info
  Future<List<dynamic>?> loadTokenAndUser() async {
    debugPrint('📦 loadTokenAndUser: Starting...');
    final firstOpenStatus = await getUserFirstOpenStatus();
    final authToken = await getAuthToken();
    final user = await getUserInfo();
    debugPrint(
        '📦 loadTokenAndUser: firstOpenStatus=$firstOpenStatus, hasToken=${authToken != null}, hasUser=${user != null}');
    return [firstOpenStatus, authToken, user];
  }

  // remove user data
  Future removeUserData() async {
    final userBox = await Hive.openBox(AppConstants.userBox);
    userBox.clear();
  }

  // Get customer UUID from saved user data
  String? getCustomerUuid() {
    final userBox = Hive.box(AppConstants.userBox);
    Map<dynamic, dynamic>? userInfo = userBox.get(AppConstants.userData);
    if (userInfo != null) {
      return userInfo['customer_uuid'];
    }
    return null;
  }

  // Get guest UUID (locally generated, not from server)
  String? getGuestUuid() {
    final userBox = Hive.box(AppConstants.userBox);
    return userBox.get('guest_uuid');
  }

  // Set guest UUID
  Future<void> setGuestUuid(String uuid) async {
    final userBox = Hive.box(AppConstants.userBox);
    await userBox.put('guest_uuid', uuid);
  }

  // Clear guest UUID (called when user logs in for the first time)
  void clearGuestUuid() {
    final userBox = Hive.box(AppConstants.userBox);
    userBox.delete('guest_uuid');
  }

  Future<bool> removeAllData() async {
    try {
      await removeUserAuthToken();
      await removeUserData();

      // Clear location prompt flags so skip button shows immediately after logout
      final userBox = Hive.box(AppConstants.userBox);
      userBox.delete('guest_location_prompted');
      userBox.delete('authenticated_location_prompted');

      return true;
    } catch (e) {
      return false;
    }
  }

  // Local address management for guest users
  Future<List<AddAddress>> getLocalAddresses() async {
    final userBox = Hive.box(AppConstants.userBox);
    final List<dynamic>? addressesData = userBox.get('local_addresses');

    if (addressesData == null) {
      debugPrint('💾 getLocalAddresses: No addresses found in Hive');
      return [];
    }
    debugPrint('💾 getLocalAddresses: Found ${addressesData.length} records');

    return addressesData
        .map((data) => AddAddress.fromMap(Map<String, dynamic>.from(data)))
        .toList();
  }

  Future<void> saveLocalAddresses(List<AddAddress> addresses) async {
    final userBox = Hive.box(AppConstants.userBox);
    final addressesData = addresses.map((addr) => addr.toMap()).toList();
    await userBox.put('local_addresses', addressesData);
  }

  Future<void> addLocalAddress(AddAddress address) async {
    final addresses = await getLocalAddresses();

    // Generate a unique ID for the new address
    final newId = addresses.isEmpty
        ? 1
        : (addresses
                .map((a) => a.addressId ?? 0)
                .reduce((a, b) => a > b ? a : b)) +
            1;

    final addressWithId = AddAddress(
      addressId: newId,
      name: address.name,
      phone: address.phone,
      area: address.area,
      flatNo: address.flatNo,
      postCode: address.postCode,
      addressLine: address.addressLine,
      addressLine2: address.addressLine2,
      addressType: address.addressType,
      latitude: address.latitude,
      longitude: address.longitude,
      isDefault: addresses.isEmpty
          ? true
          : address.isDefault, // First address is default
      pincode: address.pincode,
    );

    // If this is set as default, remove default from others
    if (addressWithId.isDefault == true) {
      for (int i = 0; i < addresses.length; i++) {
        addresses[i] = AddAddress(
          addressId: addresses[i].addressId,
          name: addresses[i].name,
          phone: addresses[i].phone,
          area: addresses[i].area,
          flatNo: addresses[i].flatNo,
          postCode: addresses[i].postCode,
          addressLine: addresses[i].addressLine,
          addressLine2: addresses[i].addressLine2,
          addressType: addresses[i].addressType,
          latitude: addresses[i].latitude,
          longitude: addresses[i].longitude,
          isDefault: false,
          pincode: addresses[i].pincode,
        );
      }
    }

    addresses.add(addressWithId);
    debugPrint('💾 saving local addresses: count=${addresses.length}');
    await saveLocalAddresses(addresses);
  }

  Future<void> updateLocalAddress(AddAddress address) async {
    final addresses = await getLocalAddresses();
    final index = addresses.indexWhere((a) => a.addressId == address.addressId);

    if (index != -1) {
      // If this is set as default, remove default from others
      if (address.isDefault == true) {
        for (int i = 0; i < addresses.length; i++) {
          if (i != index) {
            addresses[i] = AddAddress(
              addressId: addresses[i].addressId,
              name: addresses[i].name,
              phone: addresses[i].phone,
              area: addresses[i].area,
              flatNo: addresses[i].flatNo,
              postCode: addresses[i].postCode,
              addressLine: addresses[i].addressLine,
              addressLine2: addresses[i].addressLine2,
              addressType: addresses[i].addressType,
              latitude: addresses[i].latitude,
              longitude: addresses[i].longitude,
              isDefault: false,
              pincode: addresses[i].pincode,
            );
          }
        }
      }

      addresses[index] = address;
      debugPrint(
          '💾 updating local address: index=$index, count=${addresses.length}');
      await saveLocalAddresses(addresses);
    } else {
      // Address not found in list (phantom address?), add it
      debugPrint(
          '💾 updateLocalAddress: ID not found, adding new. ID=${address.addressId}');
      await addLocalAddress(address);
    }
  }

  Future<void> deleteLocalAddress(int addressId) async {
    final addresses = await getLocalAddresses();
    addresses.removeWhere((a) => a.addressId == addressId);
    await saveLocalAddresses(addresses);
  }
}

final hiveServiceProvider = Provider((ref) => HiveService(ref));
