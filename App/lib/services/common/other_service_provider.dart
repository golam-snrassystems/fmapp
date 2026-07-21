import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/services/base/eCommerce/others_provider_base.dart';
import 'package:fishmongers/utils/api_client.dart';

class OtherServiceProvider implements OtherProviderBase {
  final Ref ref;
  OtherServiceProvider(this.ref);
  @override
  Future<Response> getPrivacyPolicy() async {
    final response =
        await ref.read(apiClientProvider).get(AppConstants.privacyPolicy);
    return response;
  }

  @override
  Future<Response> getTermsAndConditions() async {
    final response =
        ref.read(apiClientProvider).get(AppConstants.termsAndConditions);
    return response;
  }

  @override
  Future<Response> support({
    required String subject,
    required String message,
    String? name,
    String? email,
    String? phone,
    String? orderCode,
  }) {
    final respnse =
        ref.read(apiClientProvider).post(AppConstants.support, data: {
      'subject': subject,
      'message': message,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (orderCode != null) 'order_code': orderCode,
    });
    return respnse;
  }

  @override
  Future<Response> getRefundPolicy() {
    final response = ref.read(apiClientProvider).get(AppConstants.refundPolicy);
    return response;
  }

  @override
  Future<Response> getContactUsinfo() {
    final response = ref.read(apiClientProvider).get(AppConstants.contactUs);
    return response;
  }

  @override
  Future<Response> getProfileinfo() async {
    final response = ref.read(apiClientProvider).get(AppConstants.profileinfo);
    return response;
  }

  @override
  Future<Response> getSellerInformation() async {
    final response =
        ref.read(apiClientProvider).get(AppConstants.sellerInformation);
    return response;
  }

  @override
  Future<Response> getCartPolicies() async {
    final response = ref.read(apiClientProvider).get(AppConstants.cartPolicies);
    return response;
  }
}

final otherServiceProvider = Provider((ref) => OtherServiceProvider(ref));
