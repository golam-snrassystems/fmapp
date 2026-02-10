import 'package:flutter/foundation.dart';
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
      // Request permission first if not already granted
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      
      debugPrint('🔔 Notification permission status: ${settings.authorizationStatus}');
      
      // Get the token
      final fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint('🔑 Stock Notification - FCM Token: ${fcmToken ?? "NULL"}');
      return fcmToken;
    } catch (e) {
      debugPrint('❌ Error getting FCM token: $e');
      return null;
    }
  }

  /// Subscribe to stock notifications for a product variant
  Future<Map<String, dynamic>> subscribe(int productVariantId) async {
    try {
      final deviceToken = await _getDeviceToken();
      
      debugPrint('📱 Subscribing to stock notifications...');
      debugPrint('   Product Variant ID: $productVariantId');
      debugPrint('   Device Token: ${deviceToken ?? "NULL"}');
      
      if (deviceToken == null || deviceToken.isEmpty) {
        return {
          'success': false,
          'message': 'Please enable notifications to subscribe',
        };
      }
      
      final response = await _apiClient.post(
        AppConstants.stockNotificationSubscribe,
        data: {
          'product_variant_id': productVariantId,
          'device_token': deviceToken,
        },
      );

      debugPrint('📱 Subscribe response: ${response.statusCode}');
      debugPrint('   Response data: ${response.data}');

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
      debugPrint('❌ Subscribe error: $e');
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
      
      debugPrint('📱 Unsubscribing from stock notifications...');
      debugPrint('   Product Variant ID: $productVariantId');
      debugPrint('   Device Token: ${deviceToken ?? "NULL"}');
      
      if (deviceToken == null || deviceToken.isEmpty) {
        return {
          'success': false,
          'message': 'Please enable notifications to unsubscribe',
        };
      }
      
      final response = await _apiClient.post(
        AppConstants.stockNotificationUnsubscribe,
        data: {
          'product_variant_id': productVariantId,
          'device_token': deviceToken,
        },
      );

      debugPrint('📱 Unsubscribe response: ${response.statusCode}');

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
      debugPrint('❌ Unsubscribe error: $e');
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
      
      debugPrint('📱 Checking subscription status...');
      debugPrint('   Product Variant ID: $productVariantId');
      debugPrint('   Device Token: ${deviceToken ?? "NULL"}');
      
      // Build query parameters - always include device_token for guests
      final queryParams = {
        'product_variant_id': productVariantId,
        if (deviceToken != null && deviceToken.isNotEmpty) 
          'device_token': deviceToken,
      };
      
      final response = await _apiClient.get(
        AppConstants.stockNotificationCheck,
        query: queryParams,
      );

      debugPrint('📱 Check subscription response: ${response.statusCode}');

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
      debugPrint('❌ Check subscription error: $e');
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
