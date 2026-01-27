import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/authentication/sign_up.dart';
import 'package:fishmongers/models/eCommerce/authentication/user.dart';
import 'package:fishmongers/services/base/eCommerce/auth_provider_base.dart';
import 'package:fishmongers/utils/api_client.dart';

final authServiceProvider = Provider((ref) => AuthService(ref));

class AuthService implements AuthProviderBase {
  final Ref ref;
  AuthService(this.ref);
  @override
  Future<Response> signUp({
    required SingUp singUpInfo,
  }) async {
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (e) {
      // Continue signup even if FCM token fails
      debugPrint('⚠️ FCM token error (continuing signup): $e');
      fcmToken = null;
    }

    final response = await ref.read(apiClientProvider).post(
      AppConstants.registrationUrl,
      data: {
        ...singUpInfo.toMap(),
        'device_key': fcmToken,
        'device_type': Platform.isIOS ? 'ios' : 'android',
      },
    );
    return response;
  }

  @override
  Future<Response> sendOTP(
      {required String phone, required bool isForgot}) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.sendOTP,
      data: {
        "phone": phone,
        "forgot_password ": isForgot == true ? 1 : 0,
      },
    );
    return response;
  }

  @override
  Future<Response> login(
      {required String phone, required String password}) async {
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (e) {
      // Continue login even if FCM token fails
      debugPrint('⚠️ FCM token error (continuing login): $e');
      fcmToken = null;
    }

    final response = await ref.read(apiClientProvider).post(
      AppConstants.loginUrl,
      data: {
        "phone": phone,
        "password": password,
        "device_key": fcmToken,
        "device_type": Platform.isIOS ? 'ios' : 'android',
      },
    );
    return response;
  }

  @override
  Future<Response> verifyOTP(
      {required String phone, required String otp}) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.verifyOtp,
      data: {
        "phone": phone,
        "otp": otp,
      },
    );
    return response;
  }

  @override
  Future<Response> resetPassword({
    required String password,
    required String confirmPassword,
    required String forgotPasswordToken,
  }) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.resetPassword,
      data: {
        "password": password,
        "password_confirmation": confirmPassword,
        "token": forgotPasswordToken,
      },
    );
    return response;
  }

  @override
  Future<Response> logout() async {
    final response =
        await ref.read(apiClientProvider).post(AppConstants.logout);

    return response;
  }

  @override
  Future<Response> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.changePassword,
      data: {
        "current_password": oldPassword,
        "password": newPassword,
        "password_confirmation": confirmNewPassword,
      },
    );
    return response;
  }

  @override
  Future<Response> updateProfile(
      {required User userInfo, required File? file}) async {
    FormData formData = FormData.fromMap({
      "profile_photo": file != null
          ? await MultipartFile.fromFile(file.path,
              filename: 'profile_photo.jpg')
          : null,
      ...userInfo.toMap(),
    });
    final response = await ref.read(apiClientProvider).post(
          AppConstants.updateProfile,
          data: formData,
        );
    return response;
  }

  Future<Response> sendLoginOtp({required String emailOrPhone}) async {
    final isEmail = emailOrPhone.contains('@');
    final response = await ref.read(apiClientProvider).post(
      AppConstants.sendLoginOtp,
      data: {
        if (isEmail) "email": emailOrPhone else "phone": emailOrPhone,
      },
    );
    return response;
  }

  Future<Response> loginWithOtp(
      {required String emailOrPhone, required String otp}) async {
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('⚠️ FCM token error (continuing login): $e');
      fcmToken = null;
    }

    final isEmail = emailOrPhone.contains('@');

    final response = await ref.read(apiClientProvider).post(
      AppConstants.loginWithOtp,
      data: {
        if (isEmail) "email": emailOrPhone else "phone": emailOrPhone,
        "otp": otp,
        "device_key": fcmToken,
        "device_type": Platform.isIOS ? 'ios' : 'android',
      },
    );
    return response;
  }

  Future<Response> sendRegistrationOtp({required String email}) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.sendRegisterOtp,
      data: {
        "email": email,
      },
    );
    return response;
  }

  Future<Response> verifyRegistrationOtp(
      {required String email, required String otp}) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.verifyRegisterOtp,
      data: {
        "email": email,
        "otp": otp,
      },
    );
    return response;
  }

  /// Check if a phone number is registered
  Future<Response> checkPhoneRegistration({required String phone}) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.checkPhoneRegistration,
      data: {
        "phone": phone,
      },
    );
    return response;
  }

  /// Verify Firebase OTP and complete login (passwordless)
  Future<Response> verifyFirebaseLogin({
    required String firebaseIdToken,
    required String phone,
  }) async {
    String? fcmToken;
    try {
      fcmToken = await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('⚠️ FCM token error (continuing login): $e');
      fcmToken = null;
    }

    final response = await ref.read(apiClientProvider).post(
      AppConstants.verifyFirebaseLogin,
      data: {
        "firebase_id_token": firebaseIdToken,
        "phone": phone,
        "device_key": fcmToken,
        "device_type": Platform.isIOS ? 'ios' : 'android',
      },
    );
    return response;
  }

  /// Update device token (FCM) on backend
  Future<void> updateDeviceToken() async {
    try {
      String? fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken != null) {
        await ref.read(apiClientProvider).post(
          AppConstants.updateDeviceToken,
          data: {
            "device_key": fcmToken,
            "device_type": Platform.isIOS ? 'ios' : 'android',
          },
        );
        debugPrint('✅ Device token updated successfully');
      }
    } catch (e) {
      debugPrint('⚠️ Failed to update device token: $e');
      // Don't throw error as this is a background task
    }
  }
}
