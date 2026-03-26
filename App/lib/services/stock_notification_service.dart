import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

class StockNotificationService {
  final ApiClient _apiClient;
  static const String _deviceIdKey = 'guest_device_id';

  StockNotificationService(this._apiClient);

  /// Get or create a persistent device identifier for guest users
  Future<String> _getOrCreateDeviceId() async {
    try {
      final box = await Hive.openBox('app_settings');
      String? deviceId = box.get(_deviceIdKey);
      
      if (deviceId == null || deviceId.isEmpty) {
        // Generate a new UUID for this device
        deviceId = const Uuid().v4();
        await box.put(_deviceIdKey, deviceId);
        debugPrint('🆔 Generated new device ID: $deviceId');
      } else {
        debugPrint('🆔 Using existing device ID: $deviceId');
      }
      
      return deviceId;
    } catch (e) {
      debugPrint('❌ Error getting device ID: $e');
      // Fallback to a temporary UUID if Hive fails
      return const Uuid().v4();
    }
  }

  /// Get device token (FCM token) for push notifications
  /// Falls back to device ID if FCM is not available
  Future<String> _getDeviceToken() async {
    try {
      // Request permission first if not already granted
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      
      debugPrint('🔔 Notification permission status: ${settings.authorizationStatus}');
      
      // Try to get FCM token
      final fcmToken = await FirebaseMessaging.instance.getToken();
      
      if (fcmToken != null && fcmToken.isNotEmpty) {
        debugPrint('🔑 Using FCM Token: ${fcmToken.substring(0, 20)}...');
        return fcmToken;
      }
    } catch (e) {
      debugPrint('⚠️ FCM token not available: $e');
    }
    
    // Fallback to device ID if FCM token is not available
    debugPrint('🔄 Falling back to device ID');
    return await _getOrCreateDeviceId();
  }

  /// Subscribe to stock notifications for a product variant
  Future<Map<String, dynamic>> subscribe(int productVariantId) async {
    try {
      final deviceToken = await _getDeviceToken();
      
      debugPrint('📱 Subscribing to stock notifications...');
      debugPrint('   Product Variant ID: $productVariantId');
      debugPrint('   Device Token: ${deviceToken.substring(0, 20)}...');
      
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
      debugPrint('   Device Token: ${deviceToken.substring(0, 20)}...');
      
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
      debugPrint('   Device Token: ${deviceToken.substring(0, 20)}...');
      
      // Build query parameters
      final queryParams = {
        'product_variant_id': productVariantId,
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
