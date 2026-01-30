import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/models/eCommerce/bulk_enquiry/bulk_product.dart';
import 'package:fishmongers/services/eCommerce/bulk_enquiry_service/bulk_enquiry_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Params for fetching variants
class BulkVariantsParams {
  final String city;
  final String? search;
  final int page;

  BulkVariantsParams({
    required this.city,
    this.search,
    this.page = 1,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BulkVariantsParams &&
        other.city == city &&
        other.search == search &&
        other.page == page;
  }

  @override
  int get hashCode => city.hashCode ^ search.hashCode ^ page.hashCode;
}

// Provider for fetching products with variants
final bulkProductsProvider =
    FutureProvider.family<List<BulkProduct>, BulkVariantsParams>(
        (ref, params) async {
  final service = ref.read(bulkEnquiryServiceProvider);
  final response = await service.getVariants(
    params.city,
    search: params.search,
    page: params.page,
  );

  if (response.data['data'] != null) {
    return List<BulkProduct>.from(
      (response.data['data'] as List<dynamic>).map(
        (x) => BulkProduct.fromJson(x as Map<String, dynamic>),
      ),
    );
  }
  return [];
});

// Legacy provider for backward compatibility (deprecated)
final bulkVariantsProvider =
    FutureProvider.family<List<ProductVariant>, BulkVariantsParams>(
        (ref, params) async {
  final service = ref.read(bulkEnquiryServiceProvider);
  final response = await service.getVariants(
    params.city,
    search: params.search,
    page: params.page,
  );

  if (response.data['data'] != null) {
    return List<ProductVariant>.from(
      (response.data['data'] as List<dynamic>).map(
        (x) => ProductVariant.fromMap(x as Map<String, dynamic>),
      ),
    );
  }
  return [];
});

// State for Bulk Enquiry (OTP & Contact)
class BulkEnquiryState {
  final bool isLoading;
  final bool isOtpSent;
  final bool isVerified;
  final String? contactPhone;
  final String? customerPhone; // Verified user phone
  final String? contactEmail;
  final String? error;
  final int? devOtp; // For dev purposes
  final String? verificationId;
  final String? city; // Store the city for API calls

  BulkEnquiryState({
    this.isLoading = false,
    this.isOtpSent = false,
    this.isVerified = false,
    this.contactPhone,
    this.customerPhone,
    this.contactEmail,
    this.error,
    this.devOtp,
    this.verificationId,
    this.city,
  });

  BulkEnquiryState copyWith({
    bool? isLoading,
    bool? isOtpSent,
    bool? isVerified,
    String? contactPhone,
    String? customerPhone,
    String? contactEmail,
    String? error,
    int? devOtp,
    String? verificationId,
    String? city,
  }) {
    return BulkEnquiryState(
      isLoading: isLoading ?? this.isLoading,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      isVerified: isVerified ?? this.isVerified,
      contactPhone: contactPhone ?? this.contactPhone,
      customerPhone: customerPhone ?? this.customerPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      error: error, // Error is cleared if not provided or explicitly null
      devOtp: devOtp ?? this.devOtp,
      verificationId: verificationId ?? this.verificationId,
      city: city ?? this.city,
    );
  }
}

final bulkEnquiryControllerProvider =
    StateNotifierProvider<BulkEnquiryController, BulkEnquiryState>((ref) {
  return BulkEnquiryController(ref);
});

class BulkEnquiryController extends StateNotifier<BulkEnquiryState> {
  final Ref ref;

  BulkEnquiryController(this.ref) : super(BulkEnquiryState());

  Future<void> sendOtp(String phone, String city) async {
    state = state.copyWith(isLoading: true, error: null, city: city);
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$phone',
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-resolution (Android)
          // We can proceed to verify with backend directly
          // But usually we just let the user handle it or sign in.
          // For simplicity, we'll auto-sign in and verify.
          await _signInAndVerifyBackend(credential, phone);
        },
        verificationFailed: (FirebaseAuthException e) {
          state = state.copyWith(
            isLoading: false,
            error: 'Failed to send OTP. Please try again.',
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          state = state.copyWith(
            isLoading: false,
            isOtpSent: true,
            verificationId: verificationId,
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          state = state.copyWith(verificationId: verificationId);
        },
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      if (state.verificationId == null) {
        throw Exception("Verification ID not found");
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: state.verificationId!,
        smsCode: otp,
      );

      await _signInAndVerifyBackend(credential, phone);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Wrong OTP. Please try again.',
      );
    }
  }

  Future<void> _signInAndVerifyBackend(
      PhoneAuthCredential credential, String phone) async {
    try {
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await userCredential.user?.getIdToken();

      if (idToken == null) throw Exception("Failed to get ID Token");
      if (state.city == null) throw Exception("City not set");

      final service = ref.read(bulkEnquiryServiceProvider);
      final response =
          await service.verifyOtp(phone, state.city!, firebaseIdToken: idToken);

      // Use contact_phone from the bulk enquiry form for this city
      final String? supportPhone = response.data['contact_phone']?.toString();

      state = state.copyWith(
        isLoading: false,
        isVerified: true,
        contactPhone: supportPhone, // Support phone for popup
        customerPhone: phone, // Verified user phone for order
        contactEmail: response.data['contact_email'],
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Wrong OTP. Please try again.',
      );
    }
  }

  void reset() {
    state = BulkEnquiryState();
  }
}

// Provider for bulk enquiry metadata (image, description, minimum order quantity)
final bulkEnquiryMetadataProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, city) async {
  final service = ref.read(bulkEnquiryServiceProvider);
  final response = await service.getVariants(city, page: 1);

  // Extract bulk_enquiry metadata from API response
  if (response.data['bulk_enquiry'] != null) {
    return Map<String, dynamic>.from(response.data['bulk_enquiry']);
  }

  // Fallback if no metadata
  return {
    'image': null,
    'description': null,
    'city': city,
    'minimum_order_quantity': 0,
  };
});
