import 'dart:io';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

class AppUpdateService {
  static final AppUpdateService _instance = AppUpdateService._internal();
  factory AppUpdateService() => _instance;
  AppUpdateService._internal();

  AppUpdateInfo? _updateInfo;

  /// Check for Android in-app updates
  Future<void> checkAndroidUpdate({
    bool isFlexible = true,
  }) async {
    if (!Platform.isAndroid) return;

    try {
      _updateInfo = await InAppUpdate.checkForUpdate();

      if (_updateInfo?.updateAvailability == UpdateAvailability.updateAvailable) {
        debugPrint('Update available: ${_updateInfo?.availableVersionCode}');
        
        if (isFlexible && (_updateInfo?.flexibleUpdateAllowed ?? false)) {
          // Flexible update - user can continue using app while downloading
          await _performFlexibleUpdate();
        } else if (_updateInfo?.immediateUpdateAllowed ?? false) {
          // Immediate update - blocks app usage until update is complete
          await InAppUpdate.performImmediateUpdate();
        } else {
          debugPrint('No update type allowed by Play Store');
        }
      } else {
        debugPrint('No update available. Status: ${_updateInfo?.updateAvailability}');
      }
    } catch (e) {
      debugPrint('Error checking for Android update: $e');
      // Don't crash the app if update check fails
    }
  }

  /// Perform flexible update with proper flow
  Future<void> _performFlexibleUpdate() async {
    try {
      // Start the flexible update
      await InAppUpdate.startFlexibleUpdate();
      
      // Listen for download completion
      InAppUpdate.completeFlexibleUpdate().then((_) {
        debugPrint('Flexible update completed successfully');
      }).catchError((e) {
        debugPrint('Error completing flexible update: $e');
      });
    } catch (e) {
      debugPrint('Error starting flexible update: $e');
    }
  }

  /// Check for updates on app startup
  Future<void> checkForUpdates({
    bool isFlexible = true,
    bool skipInDebug = true, // Skip in debug mode
  }) async {
    // Skip update checks in debug mode if specified
    if (skipInDebug) {
      bool isDebugMode = false;
      assert(isDebugMode = true); // Only true in debug mode
      if (isDebugMode) {
        debugPrint('Skipping update check in debug mode');
        return;
      }
    }
    
    if (Platform.isAndroid) {
      await checkAndroidUpdate(isFlexible: isFlexible);
    }
    // iOS updates are handled by UpgradeAlert widget
  }

  /// Get current update info
  AppUpdateInfo? get updateInfo => _updateInfo;
}
