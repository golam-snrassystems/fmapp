import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/utils/request_handler.dart';

final bulkEnquiryServiceProvider = Provider<BulkEnquiryService>((ref) {
  return BulkEnquiryService();
});

class BulkEnquiryService {
  final Dio _dio = Dio();

  BulkEnquiryService() {
    _dio.options.baseUrl = AppConstants.baseUrl;
    ApiInterceptors.addInterceptors(_dio);
  }

  Future<Response> getVariants(String city,
      {String? search, int page = 1}) async {
    final Map<String, dynamic> query = {'page': page};
    if (search != null && search.isNotEmpty) {
      query['search'] = search;
    }
    // Encode city just in case, though usually handled by Dio/Uri
    return await _dio.get(
      AppConstants.getBulkVariantsUrl(city),
      queryParameters: query,
    );
  }

  Future<Response> sendOtp(String phone) async {
    return await _dio.post(AppConstants.sendBulkOtp, data: {'phone': phone});
  }

  Future<Response> verifyOtp(String phone, String city,
      {String? otp, String? firebaseIdToken}) async {
    final data = {'phone': phone, 'city': city};
    if (otp != null) data['otp'] = otp;
    if (firebaseIdToken != null) data['firebase_id_token'] = firebaseIdToken;
    return await _dio.post(AppConstants.verifyBulkOtp, data: data);
  }

  Future<Response> submitOrder(Map<String, dynamic> orderData) async {
    return await _dio.post(AppConstants.submitBulkOrder, data: orderData);
  }
}
