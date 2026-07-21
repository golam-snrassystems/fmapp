import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:pinput/pinput.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/authentication/authentication_controller.dart';
import 'package:fishmongers/controllers/eCommerce/stock_notification/stock_notification_controller.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';

class FirebaseOtpLayout extends ConsumerStatefulWidget {
  final String verificationId;
  final String phone;

  const FirebaseOtpLayout({
    super.key,
    required this.verificationId,
    required this.phone,
  });

  @override
  ConsumerState<FirebaseOtpLayout> createState() => _FirebaseOtpLayoutState();
}

class _FirebaseOtpLayoutState extends ConsumerState<FirebaseOtpLayout> {
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  bool isResendEnabled = false;
  int resendCountdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    startResendTimer();
    // Auto-focus OTP input
    WidgetsBinding.instance.addPostFrameCallback((_) {
      otpFocusNode.requestFocus();
    });
  }

  void startResendTimer() {
    setState(() {
      isResendEnabled = false;
      resendCountdown = 60;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (resendCountdown > 0) {
          resendCountdown--;
        } else {
          isResendEnabled = true;
          timer.cancel();
        }
      });
    });
  }

  Future<void> handleResend() async {
    if (!isResendEnabled) return;

    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resending OTP...')),
    );

    // Resend OTP via Firebase
    await ref.read(authControllerProvider.notifier).sendFirebaseOtp(
          phone: widget.phone,
          onCodeSent: (newVerificationId) {
            // Navigate to new OTP screen with new verification ID
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => FirebaseOtpLayout(
                  verificationId: newVerificationId,
                  phone: widget.phone,
                ),
              ),
            );

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('OTP sent successfully')),
            );
          },
          onError: (error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to resend OTP: $error')),
            );
          },
        );
  }

  Future<void> handleVerify() async {
    if (otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter 6-digit OTP')),
      );
      return;
    }

    final authController = ref.read(authControllerProvider.notifier);

    final response = await authController.verifyFirebaseOtpAndCompleteLogin(
      phone: widget.phone,
      verificationId: widget.verificationId,
      otp: otpController.text,
    );

    if (!mounted) return;

    if (response.isSuccess) {
      // Migrate guest stock notification subscriptions to the logged-in user
      try {
        await ref.read(stockNotificationControllerProvider.notifier).migrateGuestSubscriptions();
      } catch (e) {
        debugPrint('Failed to migrate guest subscriptions: $e');
      }

      // Use context navigation with proper route name
      if (mounted) {
        context.nav.pushNamedAndRemoveUntil(
          Routes.getCoreRouteName(AppConstants.appServiceName),
          (route) => false,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.message)),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider);

    final defaultPinTheme = PinTheme(
      width: 56.w,
      height: 56.h,
      textStyle: AppTextStyle(context).bodyText.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: colors(context).bodyTextColor ?? EcommerceAppColor.black,
          ),
      decoration: BoxDecoration(
        border: Border.all(
            color:
                (colors(context).bodyTextSmallColor ?? EcommerceAppColor.gray)
                    .withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8.r),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(
          color: colors(context).primaryColor ?? EcommerceAppColor.orange,
          width: 2),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: (colors(context).primaryColor ?? EcommerceAppColor.orange)
            .withOpacity(0.1),
        border: Border.all(
            color: colors(context).primaryColor ?? EcommerceAppColor.orange),
      ),
    );

    return Scaffold(
      appBar: mainAppbar(
        context,
        title: 'Verify OTP',
        showCart: false,
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(30.h),

              // Header
              Text(
                'Enter Verification Code',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Gap(10.h),

              Text(
                'We sent a 6-digit code to',
                style: AppTextStyle(context).bodyText.copyWith(
                      color: colors(context).bodyTextSmallColor,
                    ),
              ),
              Gap(5.h),

              Text(
                widget.phone,
                style: AppTextStyle(context).bodyText.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors(context).primaryColor,
                    ),
              ),

              Gap(40.h),

              // OTP Input
              Center(
                child: Pinput(
                  controller: otpController,
                  focusNode: otpFocusNode,
                  length: 6,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  submittedPinTheme: submittedPinTheme,
                  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                  showCursor: true,
                  onCompleted: (pin) => handleVerify(),
                  autofillHints: const [AutofillHints.oneTimeCode],
                  keyboardType: TextInputType.number,
                ),
              ),

              Gap(30.h),

              // Resend OTP
              Center(
                child: TextButton(
                  onPressed: isResendEnabled ? handleResend : null,
                  child: Text(
                    isResendEnabled
                        ? 'Resend OTP'
                        : 'Resend in ${resendCountdown}s',
                    style: AppTextStyle(context).bodyText.copyWith(
                          color: isResendEnabled
                              ? colors(context).primaryColor
                              : colors(context).bodyTextSmallColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),

              const Spacer(),

              // Verify Button
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      buttonText: 'Verify',
                      onPressed: handleVerify,
                    ),

              Gap(30.h),
            ],
          ),
        ),
      ),
    );
  }
}
