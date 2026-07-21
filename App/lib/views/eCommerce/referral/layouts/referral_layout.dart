import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/referral/referral_controller.dart';
import 'package:share_plus/share_plus.dart';

class ReferralLayout extends ConsumerStatefulWidget {
  const ReferralLayout({super.key});

  @override
  ConsumerState<ReferralLayout> createState() => _ReferralLayoutState();
}

class _ReferralLayoutState extends ConsumerState<ReferralLayout> {
  final TextEditingController _codeController = TextEditingController();
  bool _isClaiming = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(referralControllerProvider.notifier).getReferralStatus();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String _getRemainingTime(String? expiresAtIso) {
    if (expiresAtIso == null) return '';
    try {
      final expiresAt = DateTime.parse(expiresAtIso);
      final now = DateTime.now();
      if (expiresAt.isBefore(now)) return 'Expired';

      final difference = expiresAt.difference(now);
      if (difference.inDays > 0) {
        return '${difference.inDays} days ${difference.inHours % 24} hours remaining';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hours remaining';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} minutes remaining';
      } else {
        return 'Less than a minute remaining';
      }
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final referralState = ref.watch(referralControllerProvider);

    return referralState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48.sp, color: Colors.red),
            Gap(16.h),
            Text(
              'Failed to load referral info',
              style: AppTextStyle(context).bodyText,
            ),
            Gap(8.h),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(referralControllerProvider.notifier)
                    .getReferralStatus();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (state) {
        if (!state.isActive) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.block, size: 64.sp, color: Colors.grey),
                  Gap(16.h),
                  Text(
                    'Referral system is currently unavailable',
                    style: AppTextStyle(context).bodyText,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () =>
              ref.read(referralControllerProvider.notifier).getReferralStatus(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info card
                _buildInfoCard(context, state),
                Gap(20.h),

                // My Referral Code section (always shown)
                _buildMyReferralCode(context, state),
                Gap(20.h),

                // Claim referral code section
                if (state.hasClaimedReferral) ...[
                  _buildClaimedStatus(context, state),
                ] else if (state.status != 'claimed' &&
                    state.status != 'completed') ...[
                  _buildClaimSection(context, state),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(BuildContext context, ReferralState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            EcommerceAppColor.primary,
            EcommerceAppColor.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.card_giftcard, color: Colors.white, size: 28.sp),
              Gap(8.w),
              Text(
                'Refer & Earn',
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          Gap(12.h),
          Text(
            'Refer a friend and both of you get ₹${state.cashbackAmount.toStringAsFixed(0)} cashback!',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  color: Colors.white.withOpacity(0.95),
                  fontSize: 14.sp,
                ),
          ),
          Gap(8.h),
          Text(
            '• Minimum order amount: ₹${state.minOrderAmount.toStringAsFixed(0)}',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 12.sp,
                ),
          ),
          Text(
            '• Code valid for ${state.validityDays} days after your order',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 12.sp,
                ),
          ),
          Text(
            '• Each user can refer one person',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 12.sp,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyReferralCode(BuildContext context, ReferralState state) {
    final hasCode = state.referral != null;
    final code = state.referralCode ?? '';
    final status = state.status ?? 'active';
    final isExpired = status == 'expired' ||
        (state.expiresAt != null &&
            _getRemainingTime(state.expiresAt!) == 'Expired');
    final isCodeActive = status == 'active' && !isExpired;

    Color statusColor;
    String statusText;
    switch (status) {
      case 'active':
        statusColor = Colors.green;
        statusText = 'Active';
        break;
      case 'claimed':
        statusColor = Colors.orange;
        statusText = 'Claimed by someone';
        break;
      case 'completed':
        statusColor = Colors.blue;
        statusText = 'Completed — Cashback credited!';
        break;
      case 'expired':
        statusColor = Colors.red;
        statusText = 'Expired';
        break;
      default:
        statusColor = Colors.grey;
        statusText = status;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        border:
            Border.all(color: colors(context).bodyTextColor!.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Referral Code',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
          ),
          Gap(12.h),
          if (!hasCode) ...[
            // No referral code yet
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: Colors.grey.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 32.sp,
                    color: Colors.grey,
                  ),
                  Gap(8.h),
                  Text(
                    'Place a qualifying order of ₹${state.minOrderAmount.toStringAsFixed(0)} or more to get your referral code!',
                    textAlign: TextAlign.center,
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                          fontSize: 13.sp,
                          color:
                              colors(context).bodyTextColor!.withOpacity(0.6),
                        ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Code display
            if (state.hasReferredSomeone) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                decoration: BoxDecoration(
                  color: EcommerceAppColor.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: EcommerceAppColor.primary.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 32.sp,
                      color: EcommerceAppColor.primary,
                    ),
                    Gap(8.h),
                    Text(
                      'You have already referred to someone.',
                      textAlign: TextAlign.center,
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: EcommerceAppColor.primary,
                          ),
                    ),
                  ],
                ),
              ),
            ] else if (isExpired) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.timer_off,
                      size: 32.sp,
                      color: Colors.red,
                    ),
                    Gap(8.h),
                    Text(
                      'Your referral code has expired.',
                      textAlign: TextAlign.center,
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: EcommerceAppColor.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: EcommerceAppColor.primary.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      code,
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                            color: EcommerceAppColor.primary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
            Gap(12.h),
            // Status badge
            Row(
              children: [
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Gap(6.w),
                      Text(
                        statusText,
                        style: AppTextStyle(context).bodyTextSmall.copyWith(
                              fontSize: 12.sp,
                              color: statusColor,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (state.expiresAt != null &&
                status != 'completed' &&
                !isExpired) ...[
              Gap(8.h),
              Text(
                'Expires on: ${_formatDate(state.expiresAt!)}',
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      fontSize: 12.sp,
                      color: colors(context).bodyTextColor!.withOpacity(0.6),
                    ),
              ),
              if (_getRemainingTime(state.expiresAt!).isNotEmpty) ...[
                Gap(4.h),
                Text(
                  _getRemainingTime(state.expiresAt!),
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                ),
              ],
            ],
            Gap(16.h),
            // Copy & Share buttons
            if (isCodeActive)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Referral code copied!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        side: BorderSide(color: EcommerceAppColor.primary),
                        foregroundColor: EcommerceAppColor.primary,
                      ),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Share.share(
                          'Use my referral code $code on Fishmongers and get ₹${state.cashbackAmount.toStringAsFixed(0)} cashback on your first qualifying order! 🎉',
                        );
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        backgroundColor: EcommerceAppColor.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildClaimSection(BuildContext context, ReferralState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        border:
            Border.all(color: colors(context).bodyTextColor!.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Have a Referral Code?',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
          ),
          Gap(8.h),
          Text(
            'Enter a referral code from your friend to earn cashback.',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  fontSize: 13.sp,
                  color: colors(context).bodyTextColor!.withOpacity(0.6),
                ),
          ),
          Gap(12.h),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'e.g. FM-ABC123',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            ),
          ),
          Gap(12.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isClaiming
                  ? null
                  : () async {
                      final code = _codeController.text.trim();
                      if (code.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Please enter a referral code')),
                        );
                        return;
                      }
                      setState(() => _isClaiming = true);
                      final message = await ref
                          .read(referralControllerProvider.notifier)
                          .claimReferralCode(code);
                      setState(() => _isClaiming = false);
                      if (message != null && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(message)),
                        );
                        _codeController.clear();
                      }
                    },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                backgroundColor: EcommerceAppColor.primary,
                foregroundColor: Colors.white,
              ),
              child: _isClaiming
                  ? SizedBox(
                      height: 20.h,
                      width: 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Claim Cashback'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClaimedStatus(BuildContext context, ReferralState state) {
    final claimedStatus = state.claimedReferralStatus ?? '';
    String message;
    IconData icon;
    Color color;

    switch (claimedStatus) {
      case 'claimed':
        message =
            'You\'ve claimed a referral code! Place an order of ₹${state.minOrderAmount.toStringAsFixed(0)} or more to earn your cashback.';
        icon = Icons.hourglass_bottom;
        color = Colors.orange;
        if (state.claimExpiresAt != null) {
          final remaining = _getRemainingTime(state.claimExpiresAt);
          if (remaining.isNotEmpty && remaining != 'Expired') {
            message += '\n\nTime left: $remaining';
          } else if (remaining == 'Expired') {
            message =
                'Your referral claim has expired. You can claim a new referral code.';
            color = Colors.red;
            icon = Icons.timer_off;
          }
        }
        break;
      case 'completed':
        message =
            'Referral cashback of ₹${state.cashbackAmount.toStringAsFixed(0)} has been credited to your wallet! 🎉';
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      default:
        message = 'You\'ve already used a referral code.';
        icon = Icons.info_outline;
        color = Colors.grey;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32.sp),
          Gap(12.w),
          Expanded(
            child: Text(
              message,
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontSize: 13.sp,
                    color: colors(context).bodyTextColor,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso8601) {
    try {
      final date = DateTime.parse(iso8601);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return iso8601;
    }
  }
}
