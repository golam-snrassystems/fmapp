import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/services/eCommerce/auth_service/firebase_phone_auth_service.dart';

/// Provider for Firebase Phone Auth Service
final firebasePhoneAuthServiceProvider = Provider<FirebasePhoneAuthService>((ref) {
  return FirebasePhoneAuthService();
});
