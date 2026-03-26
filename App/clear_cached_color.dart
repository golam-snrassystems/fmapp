// Temporary script to clear cached primary color
// Run this once, then delete this file

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  await Hive.openBox('appSettingsBox');
  
  final box = Hive.box('appSettingsBox');
  
  // Clear the cached primary color
  await box.delete('primaryColor');
  
  debugPrint('✅ Cleared cached primary color from Hive');
  debugPrint('✅ Now restart your app to fetch the new orange color from backend');
  
  await Hive.close();
}
