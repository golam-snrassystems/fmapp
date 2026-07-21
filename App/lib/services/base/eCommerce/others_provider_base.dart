import 'package:dio/dio.dart';

abstract class OtherProviderBase {
  Future<Response> getTermsAndConditions();
  Future<Response> getPrivacyPolicy();
  Future<Response> getRefundPolicy();
  Future<Response> support({
    required String subject,
    required String message,
    String? name,
    String? email,
    String? phone,
    String? orderCode,
  });
  Future<Response> getContactUsinfo();
  Future<Response> getProfileinfo();
  Future<Response> getSellerInformation();
  Future<Response> getCartPolicies();
}
