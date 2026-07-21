import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/common/common_response.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/eCommerce/address_service/address_service.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';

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
      debugPrint('📍 addAddress: isLoggedIn=$isLoggedIn');

      if (!isLoggedIn) {
        debugPrint('👤 Guest user: addAddress called');
        // Guest user: save locally
        await ref.read(hiveServiceProvider).addLocalAddress(addAddress);
        final localAddresses =
            await ref.read(hiveServiceProvider).getLocalAddresses();
        _addressList = List<AddAddress>.from(localAddresses);
        debugPrint(
            '👤 Guest user: Local list updated. Count: ${_addressList.length}');
        state = false;
        return CommonResponse(
            isSuccess: true, message: 'Address saved locally');
      }

      // Logged-in user: save via API
      final response = await ref
          .read(addressServiceProvider)
          .addAddress(addAddress: addAddress);
      debugPrint('✅ Add address response: ${response.data}');

      // Return the address data from the server response
      // The server should return the newly created address with its ID
      if (response.data != null &&
          response.data['data'] != null &&
          response.data['data']['address'] != null) {
        // Parse the new address
        final newAddressData = response.data['data']['address'];
        debugPrint('📦 Parsing new address data: $newAddressData');
        try {
          final newAddress = AddAddress.fromMap(newAddressData);
          debugPrint(
              '✅ Parsed new address ID: ${newAddress.addressId}, Name: ${newAddress.name}');

          // Add to local list immediately
          final updatedList = List<AddAddress>.from(_addressList);
          updatedList.insert(0, newAddress);
          _addressList = updatedList;
          debugPrint(
              '➕ Added to local list. New count: ${_addressList.length}');

          // If default, update others in list
          if (newAddress.isDefault) {
            for (var i = 1; i < _addressList.length; i++) {
              _addressList[i] = _addressList[i].copyWith(isDefault: false);
            }
            // Update global selection if marked as default
            ref.read(selectedDeliveryAddress.notifier).state = newAddress;
            ref.read(selectedLocationAddress.notifier).state = newAddress;
          }
        } catch (e) {
          debugPrint('⚠️ Failed to parse new address locally: $e');
        }

        state = false;
        return CommonResponse(
          isSuccess: true,
          message: response.data['message'],
          data: newAddressData,
        );
      }

      state = false;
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
        final localAddresses =
            await ref.read(hiveServiceProvider).getLocalAddresses();
        _addressList = List<AddAddress>.from(localAddresses);
        state = false;
        return CommonResponse(
            isSuccess: true, message: 'Address updated locally');
      }

      // Logged-in user: update via API
      final response = await ref
          .read(addressServiceProvider)
          .updateAddress(addAddress: addAddress);

      if (response.data != null &&
          response.data['data'] != null &&
          response.data['data']['address'] != null) {
        try {
          final updatedAddress =
              AddAddress.fromMap(response.data['data']['address']);

          // Find and update in local list
          final index = _addressList.indexWhere(
              (element) => element.addressId == updatedAddress.addressId);
          if (index != -1) {
            final updatedList = List<AddAddress>.from(_addressList);
            updatedList[index] = updatedAddress;
            _addressList = updatedList;

            // If set as default, update others
            if (updatedAddress.isDefault) {
              for (var i = 0; i < _addressList.length; i++) {
                if (i != index) {
                  _addressList[i] = _addressList[i].copyWith(isDefault: false);
                }
              }
              // Sort list to put default at top? Or keep user order?
              // Usually default is shown first or starred.
              _addressList.sort((a, b) =>
                  (b.isDefault ? 1 : 0).compareTo(a.isDefault ? 1 : 0));
            }

            // Sync global selection if this address was already selected
            final currentSelected = ref.read(selectedDeliveryAddress);
            if (currentSelected?.addressId == updatedAddress.addressId) {
              debugPrint('🔄 Syncing selectedDeliveryAddress with updated data');
              ref.read(selectedDeliveryAddress.notifier).state = updatedAddress;
            }

            final currentLocSelected = ref.read(selectedLocationAddress);
            if (currentLocSelected?.addressId == updatedAddress.addressId) {
              debugPrint('🔄 Syncing selectedLocationAddress with updated data');
              ref.read(selectedLocationAddress.notifier).state = updatedAddress;
            }
          }
        } catch (e) {
          debugPrint('⚠️ Failed to parse updated address locally: $e');
        }
      }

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

      // Clear from global selection if deleted
      final currentSelected = ref.read(selectedDeliveryAddress);
      if (currentSelected?.addressId == addressId) {
        ref.read(selectedDeliveryAddress.notifier).state = null;
      }
      final currentLocSelected = ref.read(selectedLocationAddress);
      if (currentLocSelected?.addressId == addressId) {
        ref.read(selectedLocationAddress.notifier).state = null;
      }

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
      debugPrint('📍 getAddress: isLoggedIn=$isLoggedIn');

      if (!isLoggedIn) {
        debugPrint('👤 Guest user: getAddress called');
        // For guests, load addresses from local storage
        final localAddresses =
            await ref.read(hiveServiceProvider).getLocalAddresses();
        _addressList = localAddresses;
        debugPrint(
            '👤 Guest user: Loaded ${localAddresses.length} addresses locally');
        state = false;
        return CommonResponse(
            isSuccess: true, message: 'Local addresses loaded');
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

      // Remove duplicates based on addressId
      _addressList = _removeDuplicatesById(_addressList);
      debugPrint('📍 Loaded ${_addressList.length} unique addresses');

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

  /// Remove duplicate addresses based on addressId
  /// Keeps the first occurrence of each unique ID
  List<AddAddress> _removeDuplicatesById(List<AddAddress> addresses) {
    final seen = <int>{};
    return addresses.where((addr) {
      // Keep addresses without IDs (temporary/local addresses)
      if (addr.addressId == null) return true;

      // Skip if we've already seen this ID
      if (seen.contains(addr.addressId)) {
        debugPrint('🗑️ Removing duplicate address ID: ${addr.addressId}');
        return false;
      }

      // Mark this ID as seen and keep the address
      seen.add(addr.addressId!);
      return true;
    }).toList();
  }
}
