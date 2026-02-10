import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/services/stock_notification_service.dart';

/// State notifier for managing stock notification subscriptions
class StockNotificationController extends StateNotifier<Map<int, bool>> {
  final StockNotificationService _service;

  StockNotificationController(this._service) : super({});

  /// Check if user is subscribed to a variant
  Future<bool> checkSubscription(int variantId) async {
    final result = await _service.checkSubscription(variantId);
    if (result['success']) {
      state = {...state, variantId: result['is_subscribed']};
      return result['is_subscribed'];
    }
    return false;
  }

  /// Subscribe to notifications
  Future<Map<String, dynamic>> subscribe(int variantId) async {
    final result = await _service.subscribe(variantId);
    if (result['success']) {
      state = {...state, variantId: true};
    }
    return result;
  }

  /// Unsubscribe from notifications
  Future<Map<String, dynamic>> unsubscribe(int variantId) async {
    final result = await _service.unsubscribe(variantId);
    if (result['success']) {
      state = {...state, variantId: false};
    }
    return result;
  }

  /// Check if variant is subscribed (from state)
  bool isSubscribed(int variantId) {
    return state[variantId] ?? false;
  }
}

/// Provider for stock notification controller
final stockNotificationControllerProvider =
    StateNotifierProvider<StockNotificationController, Map<int, bool>>((ref) {
  return StockNotificationController(
    ref.read(stockNotificationServiceProvider),
  );
});
