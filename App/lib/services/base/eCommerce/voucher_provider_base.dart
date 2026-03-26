import 'package:dio/dio.dart';
import 'package:fishmongers/models/eCommerce/voucher/voucher_apply_model.dart';

abstract class VoucherProviderBase {
  Future<Response> getVouchers({required int shopId});
  Future<Response> getAllVouchers();
  Future<Response> collectVoucher({required int couponCode});
  Future<Response> applyVoucher({required VoucherApplyModel voucherApplyModel});
}
