import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/delivery_window_slot.dart';
import 'package:fishmongers/models/eCommerce/delivery_windows_response.dart';
import 'package:fishmongers/services/eCommerce/dashboard_service/dashboard_service.dart';

/// Provider for the currently selected delivery window in cart
final selectedDeliveryWindowProvider =
    StateProvider<DeliveryWindowSlot?>((ref) => null);

/// Provider for available delivery windows from API
final availableDeliveryWindowsProvider =
    FutureProvider.autoDispose<DeliveryWindowsResponse?>((ref) async {
  try {
    final response =
        await ref.read(dashboardServiceProvider).getDeliveryWindows();

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;

      // Handle both direct response and wrapped response
      Map<String, dynamic>? windowsData;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('data')) {
          // Response is wrapped like {"status": true, "data": {...}}
          final innerData = data['data'];
          if (innerData is Map<String, dynamic> &&
              innerData.containsKey('delivery_windows')) {
            windowsData =
                innerData['delivery_windows'] as Map<String, dynamic>?;
          } else {
            windowsData = innerData as Map<String, dynamic>?;
          }
        } else if (data.containsKey('delivery_windows')) {
          windowsData = data['delivery_windows'] as Map<String, dynamic>?;
        } else {
          windowsData = data;
        }
      }

      if (windowsData != null) {
        return DeliveryWindowsResponse.fromMap(windowsData);
      }
    }
    return null;
  } catch (e) {
    print('❌ Error fetching delivery windows: $e');
    return null;
  }
});

/// Provider that returns just the list of available delivery window slots
final deliveryWindowSlotsProvider = Provider<List<DeliveryWindowSlot>>((ref) {
  final windowsAsync = ref.watch(availableDeliveryWindowsProvider);
  return windowsAsync.when(
    data: (response) => response?.availableWindows ?? [],
    loading: () => [],
    error: (_, __) => [],
  );
});
