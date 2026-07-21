import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/authentication/sign_up.dart';
import 'package:fishmongers/models/eCommerce/authentication/user.dart';
import 'package:fishmongers/models/eCommerce/common/common_response.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/eCommerce/auth_service/auth_service.dart';
import 'package:fishmongers/services/eCommerce/auth_service/firebase_phone_auth_service.dart';
import 'package:fishmongers/utils/api_client.dart';

final authControllerProvider =
    StateNotifierProvider<AuthController, bool>((ref) => AuthController(ref));

class AuthController extends StateNotifier<bool> {
  final Ref ref;
  AuthController(this.ref) : super(false);

  Future<CommonResponse> singUp({required SingUp singUpInfo}) async {
    try {
      state = true;
      debugPrint('🚀 Starting signup request...');
      final response =
          await ref.read(authServiceProvider).signUp(singUpInfo: singUpInfo);
      debugPrint('✅ Signup response received: ${response.statusCode}');
      final String message = response.data['message']?.toString() ?? '';
      if (response.statusCode == 200) {
        if (response.data['data'] != null &&
            response.data['data']['user'] != null &&
            response.data['data']['access'] != null) {
          final userInfo = User.fromMap(response.data['data']['user']);
          final accessToken =
              response.data['data']['access']['token']?.toString() ?? '';

          if (accessToken.isNotEmpty) {
            ref.read(hiveServiceProvider).saveUserInfo(userInfo: userInfo);
            ref
                .read(hiveServiceProvider)
                .saveUserAuthToken(authToken: accessToken);
            ref.read(apiClientProvider).updateToken(token: accessToken);
          }

          // Migrate guest address and sync cart
          await _migrateGuestAddress(userInfo);

          state = false;
          return CommonResponse(isSuccess: true, message: message);
        }
      }
      state = false;
      return CommonResponse(isSuccess: false, message: message);
    } catch (error) {
      state = false;
      debugPrint('❌ Signup error: $error');
      return CommonResponse(
          isSuccess: false, message: 'Signup failed: ${error.toString()}');
    }
  }

  Future<CommonResponse> sendOTP(
      {required String phone, required bool isForgot}) async {
    try {
      state = true;
      final response = await ref
          .read(authServiceProvider)
          .sendOTP(phone: phone, isForgot: isForgot);
      final String message = response.data['message']?.toString() ?? '';
      // Safely access OTP - it might be in data['data']['otp'] or just data['otp']
      String? otp;
      if (response.data['data'] != null &&
          response.data['data']['otp'] != null) {
        otp = response.data['data']['otp'].toString();
      } else if (response.data['otp'] != null) {
        otp = response.data['otp'].toString();
      }
      state = false;
      return CommonResponse(isSuccess: true, message: message, data: otp);
    } catch (error) {
      state = false;
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> verifyOTP(
      {required String phone, required String otp}) async {
    try {
      state = true;
      final response =
          await ref.read(authServiceProvider).verifyOTP(phone: phone, otp: otp);
      final String message = response.data['message']?.toString() ?? '';
      final String token = response.data['data']['token']?.toString() ?? '';
      state = false;
      return CommonResponse(isSuccess: true, message: message, data: token);
    } catch (error) {
      state = false;
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> sendLoginOtp({required String emailOrPhone}) async {
    try {
      state = true;
      final response = await ref
          .read(authServiceProvider)
          .sendLoginOtp(emailOrPhone: emailOrPhone);
      state = false;
      return CommonResponse(
          isSuccess: true, message: response.data['message']?.toString() ?? '');
    } catch (error) {
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> loginWithOtp(
      {required String emailOrPhone, required String otp}) async {
    try {
      state = true;
      final response = await ref
          .read(authServiceProvider)
          .loginWithOtp(emailOrPhone: emailOrPhone, otp: otp);

      final String message = response.data['message']?.toString() ?? '';

      if (response.data['data'] != null &&
          response.data['data']['user'] != null &&
          response.data['data']['access'] != null) {
        final userInfo = User.fromMap(response.data['data']['user']);
        final accessToken =
            response.data['data']['access']['token']?.toString() ?? '';

        if (accessToken.isNotEmpty) {
          ref.read(hiveServiceProvider).saveUserInfo(userInfo: userInfo);
          ref
              .read(hiveServiceProvider)
              .saveUserAuthToken(authToken: accessToken);
          ref.read(apiClientProvider).updateToken(token: accessToken);
        }

        // Migrate guest address and sync cart
        await _migrateGuestAddress(userInfo);

        state = false;
        return CommonResponse(isSuccess: true, message: message);
      }

      state = false;
      return CommonResponse(isSuccess: false, message: "Invalid response data");
    } catch (error) {
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> sendRegistrationOtp({required String email}) async {
    try {
      state = true;
      final response =
          await ref.read(authServiceProvider).sendRegistrationOtp(email: email);
      state = false;
      return CommonResponse(isSuccess: true, message: response.data['message']);
    } catch (error) {
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> verifyRegistrationOtp(
      {required String email, required String otp}) async {
    try {
      state = true;
      final response = await ref
          .read(authServiceProvider)
          .verifyRegistrationOtp(email: email, otp: otp);
      state = false;
      // Check the server's success field to determine if OTP was valid
      final bool isSuccess = response.data['success'] == true;
      final String message = response.data['message']?.toString() ?? '';
      return CommonResponse(isSuccess: isSuccess, message: message);
    } catch (error) {
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  /// Check if a phone number is registered
  Future<bool> checkPhoneRegistration({required String phone}) async {
    try {
      state = true;
      final response = await ref
          .read(authServiceProvider)
          .checkPhoneRegistration(phone: phone);
      state = false;

      if (response.data['data'] != null) {
        return response.data['data']['is_registered'] as bool;
      }

      return false;
    } catch (error) {
      state = false;
      debugPrint('Error checking phone registration: $error');
      return false;
    }
  }

  Future<CommonResponse> resetPassword({
    required String password,
    required String confrimPassword,
    required String forgotPasswordToken,
  }) async {
    try {
      state = true;
      final response = await ref.read(authServiceProvider).resetPassword(
            password: password,
            confirmPassword: confrimPassword,
            forgotPasswordToken: forgotPasswordToken,
          );
      final String message = response.data['message']?.toString() ?? '';

      if (response.statusCode == 200) {
        state = false;
        return CommonResponse(isSuccess: true, message: message);
      }
      state = false;
      return CommonResponse(
        isSuccess: false,
        message: message,
      );
    } catch (error) {
      state = false;
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> login(
      {required String phone, required String password}) async {
    try {
      state = true;
      debugPrint('🚀 Starting login request...');
      final response = await ref
          .read(authServiceProvider)
          .login(phone: phone, password: password);
      debugPrint('✅ Login response received: ${response.statusCode}');
      final String message = response.data['message']?.toString() ?? '';

      // 2FA Flow
      // Check data['data'] because Controller.php wraps response in 'data' key
      if (response.data['data'] != null &&
          response.data['data']['otp_required'] == true) {
        state = false;
        // Pass the inner data map so frontend can access 'phone', 'otp_required', etc directly
        return CommonResponse(
            isSuccess: true, message: message, data: response.data['data']);
      }

      if (response.data['data'] != null &&
          response.data['data']['user'] != null &&
          response.data['data']['access'] != null) {
        final userInfo = User.fromMap(response.data['data']['user']);
        final accessToken =
            response.data['data']['access']['token']?.toString() ?? '';

        if (accessToken.isNotEmpty) {
          ref.read(hiveServiceProvider).saveUserInfo(userInfo: userInfo);
          ref
              .read(hiveServiceProvider)
              .saveUserAuthToken(authToken: accessToken);
          ref.read(apiClientProvider).updateToken(token: accessToken);
        }

        // Migrate guest address and sync cart
        await _migrateGuestAddress(userInfo);

        state = false;
        return CommonResponse(isSuccess: true, message: message);
      }

      state = false;
      return CommonResponse(
          isSuccess: false,
          message:
              message.isNotEmpty ? message : "Login failed: Invalid response");
    } catch (error) {
      state = false;
      debugPrint('❌ Login error: $error');
      return CommonResponse(
          isSuccess: false, message: 'Login failed: ${error.toString()}');
    }
  }

  Future<CommonResponse> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    try {
      state = true;
      final response = await ref.read(authServiceProvider).changePassword(
            oldPassword: oldPassword,
            newPassword: newPassword,
            confirmNewPassword: confirmNewPassword,
          );
      final String message = response.data['message']?.toString() ?? '';
      if (response.statusCode == 200) {
        state = false;
        return CommonResponse(isSuccess: true, message: message);
      } else {
        state = false;
        return CommonResponse(isSuccess: false, message: message);
      }
    } catch (error) {
      state = false;
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> updateProfile(
      {required User userInfo, required File? file}) async {
    try {
      state = true;
      final response = await ref.read(authServiceProvider).updateProfile(
            userInfo: userInfo,
            file: file,
          );
      final String message = response.data['message']?.toString() ?? '';
      if (response.data['data'] != null &&
          response.data['data']['user'] != null) {
        final User userData = User.fromMap(response.data['data']['user']);
        ref.read(hiveServiceProvider).saveUserInfo(userInfo: userData);
      }
      state = false;
      return CommonResponse(isSuccess: true, message: message);
    } catch (error) {
      state = false;
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> logout() async {
    try {
      state = true;

      // Clear cart on server before logout
      try {
        await ref.read(apiClientProvider).delete(AppConstants.clearCart);
        debugPrint('✅ Server cart cleared before logout');
      } catch (e) {
        debugPrint('⚠️ Failed to clear server cart: $e');
        // Continue with logout even if cart clear fails
      }

      final response = await ref.read(authServiceProvider).logout();
      final String message = response.data['message'];

      // Clear location providers to force a fresh state/prompt on home screen
      ref.read(selectedLocationAddress.notifier).state = null;
      ref.read(selectedDeliveryAddress.notifier).state = null;

      state = false;
      return CommonResponse(isSuccess: true, message: message);
    } catch (error) {
      state = false;
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  /// Send Firebase OTP for login
  /// Auto-verification is DISABLED to force manual OTP entry
  Future<CommonResponse> sendFirebaseOtp({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
    // Auto-verify callbacks kept for API compatibility but will never be called
    Function(CommonResponse response)? onAutoVerifySuccess,
    Function(String error)? onAutoVerifyError,
  }) async {
    try {
      state = true;
      final firebaseAuth = FirebasePhoneAuthService();

      await firebaseAuth.verifyPhoneNumber(
        phoneNumber: phone,
        onCodeSent: (verificationId) {
          state = false;
          onCodeSent(verificationId);
        },
        onError: (error) {
          state = false;
          onError(error);
        },
        // onAutoVerified is no longer used - auto-verification is disabled
      );

      return CommonResponse(isSuccess: true, message: 'OTP sent');
    } catch (error) {
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  /// Verify OTP and complete login
  Future<CommonResponse> verifyFirebaseOtpAndCompleteLogin({
    required String phone,
    String? verificationId,
    String? otp,
  }) async {
    try {
      state = true;
      final firebaseAuth = FirebasePhoneAuthService();

      // If OTP provided, verify it first
      if (verificationId != null && otp != null) {
        await firebaseAuth.verifyOtp(verificationId, otp);
      }

      // Get Firebase ID token
      final idToken = await firebaseAuth.getIdToken();

      // Send to backend
      final response = await ref.read(authServiceProvider).verifyFirebaseLogin(
            firebaseIdToken: idToken,
            phone: phone,
          );

      final String message = response.data['message']?.toString() ?? '';

      if (response.data['data'] != null) {
        final userInfo = User.fromMap(response.data['data']['user']);
        final accessToken =
            response.data['data']['access']['token']?.toString() ?? '';

        if (accessToken.isNotEmpty) {
          ref.read(hiveServiceProvider).saveUserInfo(userInfo: userInfo);
          ref
              .read(hiveServiceProvider)
              .saveUserAuthToken(authToken: accessToken);
          ref.read(apiClientProvider).updateToken(token: accessToken);
        }

        // Migrate guest address and sync cart
        await _migrateGuestAddress(userInfo);

        // Reset tab index to 0 (Home) so user lands on dashboard, not back on cart
        ref.read(selectedTabIndexProvider.notifier).state = 0;

        state = false;
        return CommonResponse(isSuccess: true, message: message);
      }

      state = false;
      return CommonResponse(isSuccess: false, message: message);
    } catch (error) {
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  /// Helper to migrate guest address to server
  Future<void> _migrateGuestAddress(User userInfo) async {
    final box = await Hive.openBox(AppConstants.userBox);
    final guestSelectedAddress = box.get('selected_location_address');
    final guestLocalAddresses = box.get('local_addresses');

    // Clear previous user state
    await ref.read(hiveServiceProvider).setLastSelectedAddressId(null);
    ref.read(hiveServiceProvider).clearSelectedLocationAddress();
    ref.read(selectedLocationAddress.notifier).state = null;
    box.delete('authenticated_location_prompted');

    // Fetch user's addresses
    try {
      final addressController = ref.read(addressControllerProvider.notifier);
      await addressController.getAddress();
    } catch (_) {}

    // Migrate guest selected address to server
    if (guestSelectedAddress != null) {
      try {
        debugPrint('🗺️ Migrating guest selected location to server...');
        final selectedAddrData =
            Map<String, dynamic>.from(guestSelectedAddress);

        final guestLat = selectedAddrData['latitude']?.toString();
        final guestLng = selectedAddrData['longitude']?.toString();
        final guestPostCode = selectedAddrData['post_code']?.toString();
        final guestAddressLine = selectedAddrData['address_line']?.toString();

        // Check if this address already exists in the user's list
        final existingAddresses =
            ref.read(addressControllerProvider.notifier).addressList;
        AddAddress? duplicateAddress;

        try {
          duplicateAddress = existingAddresses.firstWhere((addr) {
            // Use fuzzy coordinate matching to handle floating point precision
            final latMatch = _coordinatesMatch(addr.latitude, guestLat);
            final lngMatch = _coordinatesMatch(addr.longitude, guestLng);

            // Check postcode/pincode match
            final postCodeMatch = (addr.postCode == guestPostCode) ||
                (addr.pincode != null &&
                    addr.pincode == selectedAddrData['pincode']);

            // Use normalized (lowercase, trimmed) address comparison
            final addressLineMatch = _normalizeAddress(addr.addressLine) ==
                _normalizeAddress(guestAddressLine);

            // Address is duplicate if coordinates AND (postcode OR address) match
            return latMatch && lngMatch && (postCodeMatch || addressLineMatch);
          });
        } catch (_) {
          duplicateAddress = null;
        }

        if (duplicateAddress != null) {
          debugPrint(
              '✅ Found existing duplicate address (ID: ${duplicateAddress.addressId}). Using it instead of creating new one.');

          ref.read(selectedLocationAddress.notifier).state = duplicateAddress;
          ref.read(selectedDeliveryAddress.notifier).state = duplicateAddress;

          await ref
              .read(hiveServiceProvider)
              .saveSelectedLocationAddress(address: duplicateAddress);
          await ref
              .read(hiveServiceProvider)
              .saveDefaultDeliveryAddress(address: duplicateAddress);
          await ref
              .read(hiveServiceProvider)
              .setLastSelectedAddressId(duplicateAddress.addressId);
        } else {
          debugPrint('➕ No duplicate found. Creating new address...');

          // Create new address object with user's info
          final newAddress = AddAddress(
            addressId: null, // New address
            name: userInfo.name ?? '',
            phone: userInfo.phone ?? '',
            area: selectedAddrData['area'] ?? '',
            flatNo: selectedAddrData['flat_no'] ?? '',
            postCode: selectedAddrData['post_code'] ?? '',
            addressLine: selectedAddrData['address_line'] ?? '',
            addressLine2: selectedAddrData['address_line_2'],
            addressType: 'Home', // Default to Home for migrated address
            latitude: selectedAddrData['latitude']?.toString(),
            longitude: selectedAddrData['longitude']?.toString(),
            isDefault: true, // Make it default since it was selected
            pincode: null,
          );

          final addressToSave = newAddress.copyWith(
            pincode: selectedAddrData['pincode'],
            addressType: 'Home',
          );

          await ref
              .read(addressControllerProvider.notifier)
              .addAddress(addAddress: addressToSave);
          debugPrint('✅ Migrated guest address to server');

          // Sync logic for newly added address
          final updatedList =
              ref.read(addressControllerProvider.notifier).addressList;
          if (updatedList.isNotEmpty) {
            final added = updatedList.firstWhere((a) => a.isDefault == true,
                orElse: () => updatedList.first);
            ref.read(selectedLocationAddress.notifier).state = added;
            ref.read(selectedDeliveryAddress.notifier).state = added;

            await ref
                .read(hiveServiceProvider)
                .saveSelectedLocationAddress(address: added);
            await ref
                .read(hiveServiceProvider)
                .saveDefaultDeliveryAddress(address: added);
            await ref
                .read(hiveServiceProvider)
                .setLastSelectedAddressId(added.addressId);
          }
        }
      } catch (e) {
        debugPrint('⚠️ Failed to migrate guest address: $e');
      }
    }

    // Clear guest local addresses
    if (guestLocalAddresses != null) {
      box.delete('local_addresses');
    }

    // Sync cart
    try {
      await ref.read(cartControllerProvider.notifier).syncLocalCartToServer();
    } catch (_) {}
  }

  /// Check if two coordinate strings match with tolerance for floating point precision
  /// Returns true if coordinates are within ~10 meters of each other
  bool _coordinatesMatch(String? coord1, String? coord2) {
    if (coord1 == null || coord2 == null) return false;
    if (coord1 == coord2) return true; // Exact match

    final val1 = double.tryParse(coord1);
    final val2 = double.tryParse(coord2);

    if (val1 == null || val2 == null) return false;

    // Allow 0.0001 degree difference (~10 meters)
    return (val1 - val2).abs() < 0.0001;
  }

  /// Normalize address string for comparison (lowercase, trim whitespace)
  String _normalizeAddress(String? address) {
    if (address == null) return '';
    return address.toLowerCase().trim();
  }
}
