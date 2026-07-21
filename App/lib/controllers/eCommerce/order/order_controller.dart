import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/common/common_response.dart';
import 'package:fishmongers/models/eCommerce/order/add_product_review_model.dart';
import 'package:fishmongers/models/eCommerce/order/buy_now_order_place.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/models/eCommerce/order/order_place_model.dart';
import 'package:fishmongers/services/eCommerce/order/order_service.dart';
import 'package:fishmongers/controllers/eCommerce/order/active_orders_controller.dart';
import 'package:fishmongers/utils/request_handler.dart';

import '../../../models/eCommerce/order/order_details_model.dart';

final orderControllerProvider =
    StateNotifierProvider<OrderController, bool>((ref) => OrderController(ref));

class OrderController extends StateNotifier<bool> {
  final Ref ref;
  OrderController(this.ref) : super(false);

  int? _totalOrder;
  int? get totalOrder => _totalOrder;
  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;
  int? _orderId;
  int? get orderId => _orderId;
  String? _orderCode;
  String? get orderCode => _orderCode;

  Future<CommonResponse> placeOrder(
      {required OrderPlaceModel orderPlaceModel}) async {
    try {
      state = true;
      final response = await ref
          .read(orderServiceProvider)
          .placeOrder(orderPlaceModel: orderPlaceModel);
      // Safely parse the response data
      final data = response.data['data'];
      final String? url = data?['order_payment_url'];
      _orderId = data?['order_id'];
      _orderCode = data?['order_code'];

      debugPrint(
          '📦 Place Order Response - Status Code: ${response.statusCode}');
      debugPrint(
          '✅ Order placed successfully. Order ID: $_orderId, Order Code: $_orderCode, Payment URL: ${url != null ? "Present" : "None"}');

      state = false;
      ref.invalidate(activeOrdersProvider);
      return CommonResponse(
        isSuccess: true,
        message: response.data['message'] ?? 'Order placed successfully',
        data: url,
      );
    } catch (error) {
      debugPrint('❌ Error placing order: $error');
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> buyNow(
      {required BuyNowOrderPlace orderPlaceModel}) async {
    try {
      state = true;
      final response = await ref
          .read(orderServiceProvider)
          .buyNow(orderPlaceModel: orderPlaceModel);
      final String? url = response.data['data']['order_payment_url'];

      state = false;
      ref.invalidate(activeOrdersProvider);
      return CommonResponse(
        isSuccess: true,
        message: response.data['message'],
        data: url,
      );
    } catch (error) {
      debugPrint(error.toString());
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> orderAgain(
      {required int orderId, required String paymentMethod}) async {
    try {
      state = true;
      final response = await ref
          .read(orderServiceProvider)
          .orderAgain(orderId: orderId, paymentMethod: paymentMethod);
      // Check for any 2xx success status code (200, 201, etc.)
      final status = response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      debugPrint(
          '📦 Order Again Response - Status Code: ${response.statusCode}, Is Success: $status');

      // Safely extract data from response
      final data = response.data['data'];
      _orderId = data?['order_id'];
      _orderCode = data?['order_code'];
      final String? paymentUrl = data?['order_payment_url'];

      debugPrint(
          '✅ Order Again successful. Order ID: $_orderId, Order Code: $_orderCode, Payment URL: ${paymentUrl != null ? "Present" : "None"}');

      state = false;
      ref.invalidate(activeOrdersProvider);
      return CommonResponse(
        isSuccess: status,
        message: response.data['message'] ?? 'Order placed successfully',
        data: paymentUrl,
      );
    } catch (error) {
      debugPrint('❌ Error in order again: $error');
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<void> getOrders({
    required String? orderStatus,
    required int page,
    required int perPage,
    required bool isPagination,
  }) async {
    try {
      state = true;
      final response = await ref.read(orderServiceProvider).getOrders(
            orderStatus: orderStatus,
            page: page,
            perPage: perPage,
          );

      _totalOrder = response.data['data']['total'];
      final List<dynamic> ordersData = response.data['data']['orders'];
      List<OrderModel> orders =
          ordersData.map((order) => OrderModel.fromJson(order)).toList();
      if (isPagination) {
        _orders.addAll(orders);
      } else {
        _orders = orders;
      }
      state = false;
    } catch (error) {
      debugPrint(error.toString());
      state = false;
    }
  }

  Future<CommonResponse> cancelOrder({required int orderId}) async {
    try {
      state = true;
      final response =
          await ref.read(orderServiceProvider).cancelOrder(orderId: orderId);
      state = false;
      ref.invalidate(activeOrdersProvider);
      return CommonResponse(
        isSuccess: true,
        message: response.data['message'],
      );
    } catch (error) {
      debugPrint(error.toString());
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> addProudctReview(
      {required AddProductReviewModel productReviewModel}) async {
    try {
      state = true;
      final response = await ref
          .read(orderServiceProvider)
          .addProductReview(addProductReviewModel: productReviewModel);
      state = false;
      return CommonResponse(isSuccess: true, message: response.data['message']);
    } catch (error) {
      debugPrint(error.toString());
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }
}

final orderDetailsControllerProvider = StateNotifierProvider.family
    .autoDispose<OrderDetailsController, AsyncValue<OrderDetails>, int>(
        (ref, shopId) {
  final controller = OrderDetailsController(ref);
  controller.getOrderDetails(orderId: shopId);
  return controller;
});

class OrderDetailsController extends StateNotifier<AsyncValue<OrderDetails>> {
  final Ref ref;

  OrderDetailsController(
    this.ref,
  ) : super(const AsyncValue.loading());

  Future<void> getOrderDetails({required int orderId}) async {
    try {
      final response = await ref
          .read(orderServiceProvider)
          .getOrderDetails(orderId: orderId);
      state = AsyncData(OrderDetails.fromJson(response.data));
    } catch (error, stackTrace) {
      debugPrint(error.toString());
      debugPrint(stackTrace.toString());
      state = AsyncError(
          error is DioException ? ApiInterceptors.handleError(error) : error,
          stackTrace);
    }
  }
}
