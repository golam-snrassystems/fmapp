import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/utils/api_client.dart';

class ReferralService {
  final ApiClient _apiClient;

  ReferralService(this._apiClient);

  Future<Response> getReferralStatus() async {
    return _apiClient.get(AppConstants.getReferralStatus);
  }

  Future<Response> claimReferralCode(String code) async {
    return _apiClient.post(
      AppConstants.claimReferralCode,
      data: {'referral_code': code},
    );
  }
}

final referralServiceProvider = Provider(
  (ref) => ReferralService(ref.read(apiClientProvider)),
);
