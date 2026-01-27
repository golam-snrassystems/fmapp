import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirebasePhoneAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _verificationId;
  int? _resendToken;

  /// Verify phone number and send OTP
  ///
  /// [phoneNumber] must include country code (e.g., +91xxxxxxxxxx)
  /// [onCodeSent] called when OTP is sent successfully
  /// [onError] called when verification fails
  /// [onAutoVerified] called when phone is auto-verified (instant login)
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
    Function()? onAutoVerified,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 120),

        // Called when phone is auto-verified (instant login without OTP)
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('🔥 Firebase: Phone auto-verified');
          try {
            await _auth.signInWithCredential(credential);
            if (onAutoVerified != null) {
              onAutoVerified();
            }
          } catch (e) {
            debugPrint('🔥 Firebase: Auto-verification sign-in failed: $e');
            onError('Auto-verification failed: ${e.toString()}');
          }
        },

        // Called when verification fails
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('🔥 Firebase: Verification failed: ${e.message}');
          String errorMessage = 'Verification failed';

          if (e.code == 'invalid-phone-number') {
            errorMessage = 'Invalid phone number format';
          } else if (e.code == 'too-many-requests') {
            errorMessage = 'Too many requests. Please try again later';
          } else if (e.code == 'quota-exceeded') {
            errorMessage = 'SMS quota exceeded. Please try again later';
          } else {
            errorMessage = e.message ?? 'Verification failed';
          }

          onError(errorMessage);
        },

        // Called when OTP is sent successfully
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('🔥 Firebase: Code sent. Verification ID: $verificationId');
          _verificationId = verificationId;
          _resendToken = resendToken;
          onCodeSent(verificationId);
        },

        // Called when auto-retrieval timeout occurs
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('🔥 Firebase: Auto-retrieval timeout');
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      debugPrint('🔥 Firebase: verifyPhoneNumber error: $e');
      onError('Failed to send OTP: ${e.toString()}');
    }
  }

  /// Verify OTP code
  ///
  /// [verificationId] from onCodeSent callback
  /// [smsCode] 6-digit OTP code entered by user
  /// Returns UserCredential after successful verification
  Future<UserCredential> verifyOtp(
    String verificationId,
    String smsCode,
  ) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      debugPrint('🔥 Firebase: OTP verified successfully');
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('🔥 Firebase: OTP verification failed: ${e.message}');
      if (e.code == 'invalid-verification-code') {
        throw Exception('Invalid OTP code. Please try again.');
      } else if (e.code == 'session-expired') {
        throw Exception('OTP expired. Please request a new code.');
      }
      throw Exception(e.message ?? 'OTP verification failed');
    } catch (e) {
      debugPrint('🔥 Firebase: OTP verification error: $e');
      throw Exception('Failed to verify OTP: ${e.toString()}');
    }
  }

  /// Get Firebase ID token for current user
  ///
  /// Required to send to backend for verification
  Future<String> getIdToken() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        String? token = await user.getIdToken();
        if (token != null) {
          debugPrint('🔥 Firebase: ID token retrieved');
          return token;
        }
      }
      throw Exception('No authenticated user found');
    } catch (e) {
      debugPrint('🔥 Firebase: Failed to get ID token: $e');
      throw Exception('Failed to get authentication token');
    }
  }

  /// Resend OTP (using stored resend token)
  Future<void> resendOtp({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    await verifyPhoneNumber(
      phoneNumber: phoneNumber,
      onCodeSent: onCodeSent,
      onError: onError,
    );
  }

  /// Sign out current user
  Future<void> signOut() async {
    await _auth.signOut();
    debugPrint('🔥 Firebase: User signed out');
  }

  /// Get current Firebase user
  User? get currentUser => _auth.currentUser;

  /// Check if user is signed in with Firebase
  bool get isSignedIn => _auth.currentUser != null;
}
