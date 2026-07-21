import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/services/eCommerce/order/order_service.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';

final activeOrdersProvider = StateNotifierProvider<ActiveOrdersController, AsyncValue<List<OrderModel>>>((ref) {
  return ActiveOrdersController(ref);
});

class ActiveOrdersController extends StateNotifier<AsyncValue<List<OrderModel>>> {
  final Ref ref;
  Timer? _timer;

  ActiveOrdersController(this.ref) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    fetchActiveOrders();
    // Refresh every 30 seconds to keep track of status changes
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (ref.read(hiveServiceProvider).userIsLoggedIn()) {
        fetchActiveOrders(isBackground: true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchActiveOrders({bool isBackground = false}) async {
    if (!ref.read(hiveServiceProvider).userIsLoggedIn()) {
      state = const AsyncValue.data([]);
      return;
    }

    if (!isBackground) {
      state = const AsyncValue.loading();
    }

    try {
      final response = await ref.read(orderServiceProvider).getOrders(
            orderStatus: null, // Fetch all orders to filter active ones
            page: 1,
            perPage: 20, // Should be enough to catch recent active orders
          );

      final List<dynamic> ordersData = response.data['data']['orders'];
      final List<OrderModel> allOrders =
          ordersData.map((order) => OrderModel.fromJson(order)).toList();

      // Filter for active statuses: Pending, Confirm, Pickup
      // User requested: "currently not delivered or cancelled or expired"
      final activeOrders = allOrders.where((order) {
        final status = order.orderStatus.toLowerCase();
        return status != 'delivered' && 
               status != 'cancelled' && 
               status != 'expired';
      }).toList();

      state = AsyncValue.data(activeOrders);
    } catch (error, stackTrace) {
      if (!isBackground) {
        state = AsyncValue.error(error, stackTrace);
      }
    }
  }
}
