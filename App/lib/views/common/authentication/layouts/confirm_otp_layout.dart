// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/animate_image.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/other_controller.dart';
import 'package:fishmongers/controllers/eCommerce/authentication/authentication_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/models/eCommerce/authentication/sign_up.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/views/common/authentication/components/pin_put.dart';

import '../../../../controllers/common/master_controller.dart';

class ConfirmOTPLayout extends ConsumerStatefulWidget {
  final ConfirmOTPScreenArguments arguments;
  const ConfirmOTPLayout({
    super.key,
    required this.arguments,
  });

  @override
  ConsumerState<ConfirmOTPLayout> createState() => _ConfirmOTPLayoutState();
}

class _ConfirmOTPLayoutState extends ConsumerState<ConfirmOTPLayout> {
  final TextEditingController pinCodeController = TextEditingController();

  Timer? timer;
  int start = 60;
  bool isComplete = false;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      initOTP();
    });
    startTimer();

    pinCodeController.addListener(pinCodeListener);
    super.initState();
  }

  Future initOTP() async {
    if (widget.arguments.shouldSendOtp == false) return;
    
    // Handle different OTP types with appropriate endpoints
    if (widget.arguments.otpType == 'register') {
      // For registration, send registration OTP
      ref
          .read(authControllerProvider.notifier)
          .sendRegistrationOtp(email: widget.arguments.phoneNumber)
          .then((response) {
        GlobalFunction.showCustomSnackbar(
            message: response.message, isSuccess: response.isSuccess);
      });
    } else if (widget.arguments.otpType == 'login') {
      // For login, send login OTP
      ref
          .read(authControllerProvider.notifier)
          .sendLoginOtp(emailOrPhone: widget.arguments.phoneNumber)
          .then((response) {
        GlobalFunction.showCustomSnackbar(
            message: response.message, isSuccess: response.isSuccess);
      });
    } else {
      // Default: forgot password flow
      ref
          .read(authControllerProvider.notifier)
          .sendOTP(
              phone: widget.arguments.phoneNumber,
              isForgot: widget.arguments.isPasswordRecover)
          .then((response) {
        GlobalFunction.showCustomSnackbar(
            message: response.message, isSuccess: response.isSuccess);
      });
    }
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    timer = Timer.periodic(oneSec, (timer) {
      if (start == 0) {
        timer.cancel();
      } else {
        setState(() {
          start--;
        });
      }
    });
  }

  void pinCodeListener() {
    if (pinCodeController.text.length == 4) {
      setState(() {
        isComplete = true;
      });
    } else {
      setState(() {
        isComplete = false;
      });
    }
  }

  @override
  void dispose() {
    timer!.cancel();
    pinCodeController.removeListener(pinCodeListener);

    // pinCodeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedImage(
                      imageSize: 100.w,
                      imageWidget: Assets.png.confirmOtp.image()),
                  Gap(20.h),
                  Text(
                    S.of(context).enterotp,
                    style: AppTextStyle(context)
                        .title
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  Gap(20.h),
                  Column(
                    children: [
                      Text(
                        "We have sent an OTP to your email",
                        textAlign: TextAlign.center,
                      ),
                      Gap(5.h),
                      Text(
                        widget.arguments.phoneNumber,
                        style: AppTextStyle(context).bodyText.copyWith(
                              fontWeight: FontWeight.w500,
                              color: colors(context).primaryColor,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  Gap(40.h),
                  PinPutWidget(
                    pinCodeController: pinCodeController,
                    onCompleted: (pin) {},
                    validator: (value) {
                      return null;
                    },
                  ),
                  Gap(30.h),
                  AbsorbPointer(
                    absorbing: !isComplete,
                    child: ref.watch(authControllerProvider)
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : CustomButton(
                            buttonText: S.of(context).confirmOtp,
                            buttonColor: isComplete
                                ? colors(context).primaryColor
                                : ColorTween(
                                    begin: colors(context).primaryColor,
                                    end: colors(context).light,
                                  ).lerp(0.5),
                            onPressed: () {
                              if (widget.arguments.otpType == 'login') {
                                // Login with OTP
                                ref
                                    .read(authControllerProvider.notifier)
                                    .loginWithOtp(
                                        emailOrPhone: widget.arguments.phoneNumber,
                                        otp: pinCodeController.text)
                                    .then((loginResponse) async {
                                  if (loginResponse.isSuccess) {
                                    // Small delay to ensure state updates complete
                                    await Future.delayed(const Duration(milliseconds: 300));
                                    
                                    if (context.mounted) {
                                      // Force a full cart refresh to ensure shopIds are populated
                                      try {
                                        await ref.read(cartController.notifier).getAllCarts();
                                        // Ensure shop IDs are populated for checkout
                                        ref.read(shopIdsProvider.notifier).addAllShopIds();
                                      } catch (e) {
                                        debugPrint('Cart refresh after login failed: $e');
                                      }
                                      
                                      // Reset tab to Home before navigating to dashboard
                                      ref.read(selectedTabIndexProvider.notifier).state = 0;
                                      
                                      // Navigate to dashboard, clearing all previous routes
                                      context.nav.pushNamedAndRemoveUntil(
                                        Routes.getCoreRouteName(
                                            AppConstants.appServiceName),
                                        (route) => false,
                                      );
                                    }
                                  }
                                  GlobalFunction.showCustomSnackbar(
                                    message: loginResponse.message,
                                    isSuccess: loginResponse.isSuccess,
                                  );
                                });
                              } else if (widget.arguments.otpType ==
                                  'register') {
                                // Verify Registration OTP
                                ref
                                    .read(authControllerProvider.notifier)
                                    .verifyRegistrationOtp(
                                        email: widget.arguments.phoneNumber,
                                        otp: pinCodeController.text)
                                    .then((verifyResponse) {
                                  if (verifyResponse.isSuccess) {
                                    // Verification successful. Now create the account.
                                    if (widget.arguments.signUpData != null) {
                                      ref
                                          .read(authControllerProvider.notifier)
                                          .singUp(
                                              singUpInfo:
                                                  widget.arguments.signUpData!)
                                          .then((signUpResponse) async {
                                        if (signUpResponse.isSuccess) {
                                          // Small delay to ensure state updates complete
                                          await Future.delayed(const Duration(milliseconds: 300));
                                          
                                          if (context.mounted) {
                                            // Force a full cart refresh to ensure shopIds are populated
                                            try {
                                              await ref.read(cartController.notifier).getAllCarts();
                                              // Ensure shop IDs are populated for checkout
                                              ref.read(shopIdsProvider.notifier).addAllShopIds();
                                            } catch (e) {
                                              debugPrint('Cart refresh after signup failed: $e');
                                            }
                                            
                                            // Reset tab to Home before navigating to dashboard
                                            ref.read(selectedTabIndexProvider.notifier).state = 0;
                                            
                                            // Navigate to dashboard, clearing all previous routes
                                            context.nav.pushNamedAndRemoveUntil(
                                              Routes.getCoreRouteName(
                                                  AppConstants.appServiceName),
                                              (route) => false,
                                            );
                                          }
                                        }
                                        GlobalFunction.showCustomSnackbar(
                                          message: signUpResponse.message,
                                          isSuccess: signUpResponse.isSuccess,
                                        );
                                      });
                                    } else {
                                      // Fallback if no data (shouldn't happen in this flow)
                                      if (context.mounted) {
                                        context.nav.pushNamedAndRemoveUntil(
                                          Routes.getCoreRouteName(
                                              AppConstants.appServiceName),
                                          (route) => false,
                                        );
                                      }
                                    }
                                  } else {
                                    GlobalFunction.showCustomSnackbar(
                                      message: verifyResponse.message,
                                      isSuccess: verifyResponse.isSuccess,
                                    );
                                  }
                                });
                              } else {
                                // Default/Forgot Password Flow
                                ref
                                    .read(authControllerProvider.notifier)
                                    .verifyOTP(
                                      phone: widget.arguments.phoneNumber,
                                      otp: pinCodeController.text,
                                    )
                                    .then((response) {
                                  if (response.isSuccess) {
                                    if (widget.arguments.isPasswordRecover) {
                                      context.nav.pushNamed(
                                        Routes.createPassword,
                                        arguments: response.data.toString(),
                                      );
                                    } else if (widget
                                            .arguments.isFromCheckoutScreen ==
                                        true) {
                                      ref
                                          .read(isProfileVefifySuccess.notifier)
                                          .state = true;
                                      final _ = ref
                                          .refresh(profileInfoControllerProvider);
                                      Future.delayed(
                                          Duration(milliseconds: 200), () {
                                        context.nav.pop();
                                      });
                                    } else {
                                      context.nav.pushNamed(
                                        Routes.getCoreRouteName(
                                            AppConstants.appServiceName),
                                      );
                                    }

                                    GlobalFunction.showCustomSnackbar(
                                      message: response.message,
                                      isSuccess: response.isSuccess,
                                    );
                                  }
                                });
                              }
                            },
                          ),
                  ),
                  Gap(30.h),
                  Text(
                    "${S.of(context).resendCode} 00:$start sec",
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  if (start == 0)
                    GestureDetector(
                      onTap: () {
                        start = 60;
                        startTimer();
                        initOTP();
                      },
                      child: Text(
                        S.of(context).resend,
                        style: AppTextStyle(context)
                            .bodyTextSmall
                            .copyWith(color: colors(context).primaryColor),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ConfirmOTPScreenArguments {
  final String phoneNumber;
  final bool isPasswordRecover;
  final bool? isFromCheckoutScreen;
  final String? otpType; // 'login', 'register', null (default/forgot)
  final SingUp? signUpData; 
  final bool shouldSendOtp; // New flag to control auto-send

  ConfirmOTPScreenArguments({
    required this.phoneNumber,
    required this.isPasswordRecover,
    this.isFromCheckoutScreen,
    this.otpType,
    this.signUpData,
    this.shouldSendOtp = true, // Default to true for backward compatibility
  });
}
