import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/common/common_response.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/eCommerce/address_service/address_service.dart';

final addressControllerProvider =
    StateNotifierProvider<AddressController, bool>(
        (ref) => AddressController(ref));

class AddressController extends StateNotifier<bool> {
  final Ref ref;
  AddressController(this.ref) : super(false);

  List<AddAddress> _addressList = [];
  List<AddAddress> get addressList => _addressList;

  Future<CommonResponse> addAddress({required AddAddress addAddress}) async {
    try {
      state = true;
      debugPrint('📍 Adding address with data: ${addAddress.toMap()}');
      
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (!isLoggedIn) {
        // Guest user: save locally
        await ref.read(hiveServiceProvider).addLocalAddress(addAddress);
        _addressList = await ref.read(hiveServiceProvider).getLocalAddresses();
        state = false;
        return CommonResponse(isSuccess: true, message: 'Address saved locally');
      }
      
      // Logged-in user: save via API
      final response = await ref
          .read(addressServiceProvider)
          .addAddress(addAddress: addAddress);
      debugPrint('✅ Add address response: ${response.data}');
      state = false;
      
      // Return the address data from the server response
      // The server should return the newly created address with its ID
      if (response.data != null && response.data['address'] != null) {
        return CommonResponse(
          isSuccess: true, 
          message: response.data['message'],
          data: response.data['address'], // Return the address object with ID
        );
      }
      
      return CommonResponse(isSuccess: true, message: response.data['message']);
    } catch (error) {
      debugPrint('❌ Add address error: $error');
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> updateAddress({required AddAddress addAddress}) async {
    try {
      state = true;
      
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (!isLoggedIn) {
        // Guest user: update locally
        await ref.read(hiveServiceProvider).updateLocalAddress(addAddress);
        _addressList = await ref.read(hiveServiceProvider).getLocalAddresses();
        state = false;
        return CommonResponse(isSuccess: true, message: 'Address updated locally');
      }
      
      // Logged-in user: update via API
      final response = await ref
          .read(addressServiceProvider)
          .updateAddress(addAddress: addAddress);
      state = false;
      return CommonResponse(isSuccess: true, message: response.data['message']);
    } catch (error) {
      debugPrint(error.toString());
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> deleteAddress({required int addressId}) async {
    try {
      state = true;
      
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (!isLoggedIn) {
        // Guest user: delete locally
        await ref.read(hiveServiceProvider).deleteLocalAddress(addressId);
        _addressList = await ref.read(hiveServiceProvider).getLocalAddresses();
        state = false;
        return CommonResponse(isSuccess: true, message: 'Address deleted');
      }
      
      // Logged-in user: delete via API
      final response = await ref
          .read(addressServiceProvider)
          .deleteAddress(addressId: addressId);
      state = false;
      return CommonResponse(isSuccess: true, message: response.data['message']);
    } catch (error) {
      debugPrint(error.toString());
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> getAddress() async {
    try {
      state = true;
      
      // Check if user is logged in
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (!isLoggedIn) {
        // For guests, load addresses from local storage
        final localAddresses = await ref.read(hiveServiceProvider).getLocalAddresses();
        _addressList = localAddresses;
        state = false;
        return CommonResponse(
          isSuccess: true,
          message: 'Local addresses loaded'
        );
      }
      
      // For logged-in users, fetch from API
      final response = await ref.read(addressServiceProvider).getAddress();

      // Safely parse addresses with error handling for each item
      final List<dynamic> addressData =
          response.data['data']['addresses'] ?? [];
      _addressList = [];

      for (var addressMap in addressData) {
        try {
          final address =
              AddAddress.fromMap(addressMap as Map<String, dynamic>);
          _addressList.add(address);
        } catch (e) {
          debugPrint('⚠️ Failed to parse address: $e');
          debugPrint('Address data: $addressMap');
          // Skip this address and continue with others
          continue;
        }
      }

      if (_addressList.isEmpty) {
        ref.read(hiveServiceProvider).clearDefaultAddress();
      }

      for (AddAddress address in _addressList) {
        if (address.isDefault == true) {
          try {
            ref
                .read(hiveServiceProvider)
                .saveDefaultDeliveryAddress(address: address);
          } catch (e) {
            debugPrint('⚠️ Failed to save default address: $e');
          }
        }
      }

      state = false;
      return CommonResponse(
          isSuccess: true,
          message: response.data['message'] ?? 'Addresses loaded');
    } catch (error, stk) {
      debugPrint('❌ getAddress error stack: $stk');
      debugPrint('❌ getAddress error: $error');
      state = false;
      return CommonResponse(
          isSuccess: false, message: 'Failed to load addresses');
    }
  }
}
