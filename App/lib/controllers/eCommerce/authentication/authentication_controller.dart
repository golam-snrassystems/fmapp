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

          // Preserve guest's selected location before clearing
          final box = await Hive.openBox(AppConstants.userBox);
          final guestSelectedAddress = box.get('selected_location_address');
          final guestLocalAddresses = box.get('local_addresses');

          // Clear any previous user's address state
          await ref.read(hiveServiceProvider).setLastSelectedAddressId(null);
          ref.read(hiveServiceProvider).clearSelectedLocationAddress();
          ref.read(selectedLocationAddress.notifier).state = null;
          box.delete('authenticated_location_prompted');

          // Fetch user's addresses
          try {
            final addressController =
                ref.read(addressControllerProvider.notifier);
            await addressController.getAddress();
          } catch (_) {}

          // DON'T migrate guest addresses to server - they'll be saved after first order
          // Just keep the guest's selected location for immediate use
          if (guestSelectedAddress != null) {
            try {
              debugPrint(
                  '🗺️ Preserving guest selected location (not saving to server yet)...');
              final selectedAddrData =
                  Map<String, dynamic>.from(guestSelectedAddress);

              // Create a temporary address with user's info but NO server ID
              final tempAddress = AddAddress(
                addressId: null, // No ID means it's not saved to server
                name: userInfo.name ?? '',
                phone: userInfo.phone ?? '',
                area: selectedAddrData['area'] ?? '',
                flatNo: selectedAddrData['flat_no'] ?? '',
                postCode: selectedAddrData['post_code'] ?? '',
                addressLine: selectedAddrData['address_line'] ?? '',
                addressLine2: selectedAddrData['address_line_2'],
                addressType:
                    'current_location', // Mark for later save in checkout
                latitude: selectedAddrData['latitude']?.toString(),
                longitude: selectedAddrData['longitude']?.toString(),
                isDefault: false,
                pincode: selectedAddrData['pincode'],
              );

              // Set in state and Hive for immediate use (but NOT saved to server)
              ref.read(selectedLocationAddress.notifier).state = tempAddress;
              ref.read(selectedDeliveryAddress.notifier).state = tempAddress;
              await ref
                  .read(hiveServiceProvider)
                  .saveSelectedLocationAddress(address: tempAddress);
              await ref
                  .read(hiveServiceProvider)
                  .saveDefaultDeliveryAddress(address: tempAddress);
              debugPrint(
                  '✅ Guest location preserved as temporary address (will save after first order)');
            } catch (e) {
              debugPrint('⚠️ Failed to preserve guest location: $e');
            }
          }

          // Clear guest local addresses - no longer needed
          if (guestLocalAddresses != null) {
            box.delete('local_addresses');
            debugPrint('✅ Cleared guest local addresses');
          }

          // Sync local guest cart to server (if any)
          try {
            await ref
                .read(cartControllerProvider.notifier)
                .syncLocalCartToServer();
            debugPrint('✅ Synced guest cart to server');
          } catch (cartError) {
            debugPrint('⚠️ Failed to sync cart on signup: $cartError');
          }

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

        // Preserve guest's selected location before clearing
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
          final addressController =
              ref.read(addressControllerProvider.notifier);
          await addressController.getAddress();
        } catch (_) {}

        // DON'T migrate guest addresses to server - they'll be saved after first order
        // Just keep the guest's selected location for immediate use
        if (guestSelectedAddress != null) {
          try {
            debugPrint(
                '🗺️ Preserving guest selected location (not saving to server yet)...');
            final selectedAddrData =
                Map<String, dynamic>.from(guestSelectedAddress);

            // Create a temporary address with user's info but NO server ID
            final tempAddress = AddAddress(
              addressId: null, // No ID means it's not saved to server
              name: userInfo.name ?? '',
              phone: userInfo.phone ?? '',
              area: selectedAddrData['area'] ?? '',
              flatNo: selectedAddrData['flat_no'] ?? '',
              postCode: selectedAddrData['post_code'] ?? '',
              addressLine: selectedAddrData['address_line'] ?? '',
              addressLine2: selectedAddrData['address_line_2'],
              addressType:
                  'current_location', // Mark for later save in checkout
              latitude: selectedAddrData['latitude']?.toString(),
              longitude: selectedAddrData['longitude']?.toString(),
              isDefault: false,
            );

            // Set in state and Hive for immediate use (but NOT saved to server)
            ref.read(selectedLocationAddress.notifier).state = tempAddress;
            ref.read(selectedDeliveryAddress.notifier).state = tempAddress;
            await ref
                .read(hiveServiceProvider)
                .saveSelectedLocationAddress(address: tempAddress);
            await ref
                .read(hiveServiceProvider)
                .saveDefaultDeliveryAddress(address: tempAddress);
            debugPrint(
                '✅ Guest location preserved as temporary address (will save after first order)');
          } catch (e) {
            debugPrint('⚠️ Failed to preserve guest location: $e');
          }
        }

        // Clear guest local addresses - no longer needed
        if (guestLocalAddresses != null) {
          box.delete('local_addresses');
          debugPrint('✅ Cleared guest local addresses');
        }

        // Sync local guest cart to server (if any)
        try {
          await ref
              .read(cartControllerProvider.notifier)
              .syncLocalCartToServer();
          debugPrint('✅ Synced guest cart to server');
        } catch (cartError) {
          debugPrint('⚠️ Failed to sync cart on login: $cartError');
        }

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

        // Preserve guest's selected location before clearing
        final box = await Hive.openBox(AppConstants.userBox);
        final guestSelectedAddress = box.get('selected_location_address');
        final guestLocalAddresses = box.get('local_addresses');

        // Clear any previous user's address state and location prompt flags
        await ref.read(hiveServiceProvider).setLastSelectedAddressId(null);
        ref.read(hiveServiceProvider).clearSelectedLocationAddress();
        ref.read(selectedLocationAddress.notifier).state = null;
        box.delete('authenticated_location_prompted');
        debugPrint(
            '✅ Cleared previous address state and location prompt flag for logged-in user');

        // Fetch user's addresses and auto-select default
        try {
          final addressController =
              ref.read(addressControllerProvider.notifier);
          await addressController.getAddress();
          debugPrint('✅ Fetched and set default address for logged-in user');
        } catch (addressError) {
          debugPrint('⚠️ Failed to fetch addresses on login: $addressError');
          // Don't fail login if address fetch fails
        }

        // DON'T migrate guest addresses to server - they'll be saved after first order
        // Just keep the guest's selected location for immediate use
        if (guestSelectedAddress != null) {
          try {
            debugPrint(
                '🗺️ Preserving guest selected location (not saving to server yet)...');
            final selectedAddrData =
                Map<String, dynamic>.from(guestSelectedAddress);

            // Create a temporary address with user's info but NO server ID
            final tempAddress = AddAddress(
              addressId: null, // No ID means it's not saved to server
              name: userInfo.name ?? '',
              phone: userInfo.phone ?? '',
              area: selectedAddrData['area'] ?? '',
              flatNo: selectedAddrData['flat_no'] ?? '',
              postCode: selectedAddrData['post_code'] ?? '',
              addressLine: selectedAddrData['address_line'] ?? '',
              addressLine2: selectedAddrData['address_line_2'],
              addressType:
                  'current_location', // Mark for later save in checkout
              latitude: selectedAddrData['latitude']?.toString(),
              longitude: selectedAddrData['longitude']?.toString(),
              isDefault: false,
              pincode: selectedAddrData['pincode'],
            );

            // Set in state and Hive for immediate use (but NOT saved to server)
            ref.read(selectedLocationAddress.notifier).state = tempAddress;
            ref.read(selectedDeliveryAddress.notifier).state = tempAddress;
            await ref
                .read(hiveServiceProvider)
                .saveSelectedLocationAddress(address: tempAddress);
            await ref
                .read(hiveServiceProvider)
                .saveDefaultDeliveryAddress(address: tempAddress);
            debugPrint(
                '✅ Guest location preserved as temporary address (will save after first order)');
          } catch (e) {
            debugPrint('⚠️ Failed to preserve guest location: $e');
          }
        }

        // Clear guest local addresses - no longer needed
        if (guestLocalAddresses != null) {
          box.delete('local_addresses');
          debugPrint('✅ Cleared guest local addresses');
        }

        // Sync local guest cart to server (if any)
        try {
          await ref
              .read(cartControllerProvider.notifier)
              .syncLocalCartToServer();
          debugPrint('✅ Synced guest cart to server');
        } catch (cartError) {
          debugPrint('⚠️ Failed to sync cart on login: $cartError');
          // Don't fail login if cart sync fails
        }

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
      state = false;
      return CommonResponse(isSuccess: true, message: message);
    } catch (error) {
      state = false;
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  /// Send Firebase OTP for login
  Future<CommonResponse> sendFirebaseOtp({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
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
        onAutoVerified: () async {
          // Auto-verified! Complete login directly
          await verifyFirebaseOtpAndCompleteLogin(phone: phone);
        },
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

        // Handle address/cart sync (same as existing login)
        final box = await Hive.openBox(AppConstants.userBox);
        final guestSelectedAddress = box.get('selected_location_address');

        await ref.read(hiveServiceProvider).setLastSelectedAddressId(null);
        ref.read(hiveServiceProvider).clearSelectedLocationAddress();
        ref.read(selectedLocationAddress.notifier).state = null;
        box.delete('authenticated_location_prompted');

        try {
          await ref.read(addressControllerProvider.notifier).getAddress();
        } catch (_) {}

        if (guestSelectedAddress != null) {
          try {
            final selectedAddrData =
                Map<String, dynamic>.from(guestSelectedAddress);
            final tempAddress = AddAddress(
              addressId: null,
              name: userInfo.name ?? '',
              phone: userInfo.phone ?? '',
              area: selectedAddrData['area'] ?? '',
              flatNo: selectedAddrData['flat_no'] ?? '',
              postCode: selectedAddrData['post_code'] ?? '',
              addressLine: selectedAddrData['address_line'] ?? '',
              addressLine2: selectedAddrData['address_line_2'],
              addressType: 'current_location',
              latitude: selectedAddrData['latitude']?.toString(),
              longitude: selectedAddrData['longitude']?.toString(),
              isDefault: false,
              pincode: selectedAddrData['pincode'],
            );

            ref.read(selectedLocationAddress.notifier).state = tempAddress;
            ref.read(selectedDeliveryAddress.notifier).state = tempAddress;
            await ref
                .read(hiveServiceProvider)
                .saveSelectedLocationAddress(address: tempAddress);
            await ref
                .read(hiveServiceProvider)
                .saveDefaultDeliveryAddress(address: tempAddress);
          } catch (e) {
            debugPrint('⚠️ Failed to preserve guest location: $e');
          }
        }

        try {
          await ref
              .read(cartControllerProvider.notifier)
              .syncLocalCartToServer();
        } catch (_) {}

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
}
