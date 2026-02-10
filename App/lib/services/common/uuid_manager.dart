import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';

/// Provider for the UUID manager
final uuidManagerProvider = Provider<UuidManager>((ref) {
  return UuidManager(ref.read(hiveServiceProvider));
});

/// Manages UUIDs for both logged-in and guest users
/// 
/// - For logged-in users: Returns the customer UUID from the backend
/// - For guest users: Generates and stores a local UUID on the device
class UuidManager {
  final HiveService _hiveService;
  static const String _guestUuidKey = 'guest_uuid';
  static const _uuid = Uuid();

  UuidManager(this._hiveService);

  /// Get the current user's UUID
  /// - Returns customer UUID if logged in
  /// - Returns generated guest UUID if not logged in (persisted locally)
  String getUserUuid() {
    // Check if user is logged in
    if (_hiveService.userIsLoggedIn()) {
      // Get customer UUID from stored user data
      final customerUuid = _hiveService.getCustomerUuid();
      if (customerUuid != null && customerUuid.isNotEmpty) {
        return customerUuid;
      }
    }

    // User is guest or customer UUID not available - use local UUID
    return _getOrCreateGuestUuid();
  }

  /// Get or create a guest UUID (stored locally on device)
  String _getOrCreateGuestUuid() {
    // Try to get existing guest UUID
    String? guestUuid = _hiveService.getGuestUuid();

    // If no UUID exists, create a new one
    if (guestUuid == null || guestUuid.isEmpty) {
      guestUuid = _uuid.v4();
      _hiveService.setGuestUuid(guestUuid);
    }

    return guestUuid;
  }

  /// Clear guest UUID (call this when user logs in for the first time)
  /// This ensures the customer UUID takes over
  void clearGuestUuid() {
    _hiveService.clearGuestUuid();
  }

  /// Get the current UUID type
  UuidType getUuidType() {
    if (_hiveService.userIsLoggedIn()) {
      final customerUuid = _hiveService.getCustomerUuid();
      if (customerUuid != null && customerUuid.isNotEmpty) {
        return UuidType.customer;
      }
    }
    return UuidType.guest;
  }
}

enum UuidType {
  customer, // UUID from database (logged-in user)
  guest,    // Local UUID (guest user)
}
