import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';

/// Utility function to clear all Hive storage for testing fresh install
Future<void> clearHiveStorage() async {
  try {
    debugPrint('🧹 Clearing Hive storage...');
    
    // Clear appSettingsBox (contains firstOpen flag)
    final appSettingsBox = await Hive.openBox(AppConstants.appSettingsBox);
    await appSettingsBox.clear();
    debugPrint('   ✅ Cleared appSettingsBox');
    
    // Clear authBox (contains auth token)
    final authBox = await Hive.openBox(AppConstants.authBox);
    await authBox.clear();
    debugPrint('   ✅ Cleared authBox');
    
    // Clear userBox (contains user data)
    final userBox = await Hive.openBox(AppConstants.userBox);
    await userBox.clear();
    debugPrint('   ✅ Cleared userBox');
    
    // Clear cartModelBox (contains cart data)
    final cartBox = await Hive.openBox(AppConstants.cartModelBox);
    await cartBox.clear();
    debugPrint('   ✅ Cleared cartModelBox');
    
    debugPrint('🧹 Hive storage cleared successfully!');
  } catch (e) {
    debugPrint('❌ Error clearing Hive storage: $e');
  }
}
