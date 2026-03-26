import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/services/base/eCommerce/address_provider_base.dart';
import 'package:fishmongers/utils/api_client.dart';

final addressServiceProvider = Provider((ref) => AddressService(ref));

class AddressService implements AddressProviderBase {
  final Ref ref;
  AddressService(this.ref);
  @override
  Future<Response> addAddress({required AddAddress addAddress}) async {
    final response = await ref.read(apiClientProvider).post(
          AppConstants.addAddress,
          data: addAddress.toMap()..remove('id'),
        );
    return response;
  }

  @override
  Future<Response> updateAddress({required AddAddress addAddress}) async {
    // Safety check: addressId must not be null for update operations
    // If null, redirect to addAddress instead of failing
    if (addAddress.addressId == null) {
      debugPrint(
          '⚠️ Warning: updateAddress called with null ID. Redirecting to addAddress.');
      return await this.addAddress(addAddress: addAddress);
    }

    final response = await ref.read(apiClientProvider).put(
          "${AppConstants.address}/${addAddress.addressId}",
          data: addAddress.toMap()..remove('id'),
        );
    return response;
  }

  @override
  Future<Response> deleteAddress({required int addressId}) async {
    final response = await ref
        .read(apiClientProvider)
        .delete("${AppConstants.address}/$addressId");
    return response;
  }

  @override
  Future<Response> getAddress() async {
    final response =
        await ref.read(apiClientProvider).get(AppConstants.getAddress);
    return response;
  }
}
