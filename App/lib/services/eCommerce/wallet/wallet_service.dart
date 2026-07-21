import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/services/base/eCommerce/wallet_provider_base.dart';
import 'package:fishmongers/utils/api_client.dart';

class WalletService implements WalletProviderBase {
  final Ref ref;
  WalletService(this.ref);

  @override
  Future<Response> getWalletDetails({int? limit}) async {
    final response = await ref.read(apiClientProvider).get(
          AppConstants.getWalletDetails,
          query: limit != null ? {'limit': limit} : null,
        );
    return response;
  }

  @override
  Future<Response> getWalletBalance() async {
    final response = await ref.read(apiClientProvider).get(
          AppConstants.getWalletBalance,
        );
    return response;
  }
}

final walletServiceProvider = Provider((ref) => WalletService(ref));
