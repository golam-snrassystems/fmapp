import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/utils/api_client.dart';

class StockNotificationService {
  final ApiClient _apiClient;

  StockNotificationService(this._apiClient);

  /// Get device token (FCM token) for guest users
  Future<String?> _getDeviceToken() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      return fcmToken;
    } catch (e) {
      return null;
    }
  }

  /// Subscribe to stock notifications for a product variant
  Future<Map<String, dynamic>> subscribe(int productVariantId) async {
    try {
      final deviceToken = await _getDeviceToken();
      
      final response = await _apiClient.post(
        AppConstants.stockNotificationSubscribe,
        data: {
          'product_variant_id': productVariantId,
          if (deviceToken != null) 'device_token': deviceToken,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Subscribed successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to subscribe',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Unsubscribe from stock notifications
  Future<Map<String, dynamic>> unsubscribe(int productVariantId) async {
    try {
      final deviceToken = await _getDeviceToken();
      
      final response = await _apiClient.post(
        AppConstants.stockNotificationUnsubscribe,
        data: {
          'product_variant_id': productVariantId,
          if (deviceToken != null) 'device_token': deviceToken,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Unsubscribed successfully',
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to unsubscribe',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Check if user is subscribed to a product variant
  Future<Map<String, dynamic>> checkSubscription(int productVariantId) async {
    try {
      final deviceToken = await _getDeviceToken();
      
      // Build query parameters - always include device_token for guests
      final queryParams = {
        'product_variant_id': productVariantId,
        'device_token': deviceToken ?? '', // Send empty string if null
      };
      
      final response = await _apiClient.get(
        AppConstants.stockNotificationCheck,
        query: queryParams,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'is_subscribed': response.data['data']?['is_subscribed'] ?? false,
        };
      } else {
        return {
          'success': false,
          'is_subscribed': false,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'is_subscribed': false,
      };
    }
  }

  /// Get all active subscriptions
  Future<Map<String, dynamic>> getMySubscriptions() async {
    try {
      final response = await _apiClient.get(
        AppConstants.stockNotificationMySubscriptions,
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'subscriptions': response.data['data']?['subscriptions'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to fetch subscriptions',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Migrate guest subscriptions to authenticated user account
  /// Call this after login/registration
  Future<Map<String, dynamic>> migrateGuestSubscriptions() async {
    try {
      final deviceToken = await _getDeviceToken();
      
      if (deviceToken == null) {
        return {
          'success': false,
          'message': 'No device token available',
        };
      }

      final response = await _apiClient.post(
        '${AppConstants.baseUrl}/stock-notifications/migrate',
        data: {
          'device_token': deviceToken,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Subscriptions migrated successfully',
          'migrated_count': response.data['data']?['migrated_count'] ?? 0,
        };
      } else {
        return {
          'success': false,
          'message': response.data['message'] ?? 'Failed to migrate subscriptions',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }
}

// Provider for the service
final stockNotificationServiceProvider = Provider<StockNotificationService>((ref) {
  return StockNotificationService(
    ref.read(apiClientProvider),
  );
});
