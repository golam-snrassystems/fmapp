import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/services/eCommerce/referral/referral_service.dart';

final referralControllerProvider =
    StateNotifierProvider<ReferralController, AsyncValue<ReferralState>>(
  (ref) => ReferralController(ref),
);

class ReferralState {
  final Map<String, dynamic>? settings;
  final Map<String, dynamic>? referral;
  final bool hasClaimedReferral;
  final String? claimedReferralStatus;
  final String? claimExpiresAt;

  ReferralState({
    this.settings,
    this.referral,
    this.hasClaimedReferral = false,
    this.claimedReferralStatus,
    this.claimExpiresAt,
  });

  String? get referralCode => referral?['referral_code'];
  String? get status => referral?['status'];
  String? get expiresAt => referral?['code_expires_at'];
  bool get hasReferredSomeone => referral?['has_referred_someone'] ?? false;
  bool get cashbackCredited => referral?['cashback_credited'] ?? false;
  double get cashbackAmount => (settings?['cashback_amount'] ?? 0).toDouble();
  double get minOrderAmount => (settings?['min_order_amount'] ?? 0).toDouble();
  int get validityDays => (settings?['referral_validity_days'] ?? 0).toInt();
  int get claimValidityDays => (settings?['claim_validity_days'] ?? 0).toInt();
  bool get isActive => settings?['is_active'] ?? false;
}

class ReferralController extends StateNotifier<AsyncValue<ReferralState>> {
  final Ref ref;
  ReferralController(this.ref) : super(const AsyncValue.loading());

  Future<void> getReferralStatus() async {
    try {
      state = const AsyncValue.loading();
      final response =
          await ref.read(referralServiceProvider).getReferralStatus();

      final data = response.data['data'];

      state = AsyncValue.data(ReferralState(
        settings: data['settings'],
        referral: data['referral'],
        hasClaimedReferral: data['has_claimed_referral'] ?? false,
        claimedReferralStatus: data['claimed_referral_status'],
        claimExpiresAt: data['claim_expires_at'],
      ));
    } catch (e, stack) {
      debugPrint('❌ Error fetching referral status: $e');
      state = AsyncError(e, stack);
    }
  }

  Future<String?> claimReferralCode(String code) async {
    try {
      final response =
          await ref.read(referralServiceProvider).claimReferralCode(code);

      if (response.statusCode == 200) {
        // Refresh referral status after claiming
        await getReferralStatus();
        return response.data['message'];
      } else {
        return response.data['message'] ?? 'Failed to claim referral code';
      }
    } catch (e) {
      debugPrint('❌ Error claiming referral code: $e');
      return 'An error occurred. Please try again.';
    }
  }
}
