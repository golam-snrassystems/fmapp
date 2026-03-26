import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/authentication/authentication_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/views/common/authentication/layouts/firebase_otp_layout.dart';
import 'package:fishmongers/components/ecommerce/signup_bottom_sheet.dart';

class LoginBottomSheet extends ConsumerStatefulWidget {
  const LoginBottomSheet({super.key});

  @override
  ConsumerState<LoginBottomSheet> createState() => _LoginBottomSheetState();
}

class _LoginBottomSheetState extends ConsumerState<LoginBottomSheet> {
  final TextEditingController phoneController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();

  @override
  void dispose() {
    phoneController.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SafeArea(
          child: FormBuilder(
            key: formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Logo
                        Image.asset(
                          "assets/png/splash_logo.png",
                          width: 70.w,
                          height: 70.h,
                        ),
                        Gap(16.h),

                        Text(
                          S.of(context).welcomeBack,
                          textAlign: TextAlign.center,
                          style: AppTextStyle(context).title.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 24.sp,
                                letterSpacing: -0.5,
                              ),
                        ),
                        Gap(8.h),
                        Text(
                          'Login with your phone number',
                          textAlign: TextAlign.center,
                          style: AppTextStyle(context).bodyText.copyWith(
                                color: colors(context).hintTextColor?.withOpacity(0.7),
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                              ),
                        ),
                        Gap(24.h),

                        // Phone Number Input
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Phone Number',
                              style: AppTextStyle(context).bodyText.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.sp,
                                    color: colors(context).bodyTextColor?.withOpacity(0.8),
                                  ),
                            ),
                            Gap(8.h),
                            Container(
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE5E7EB),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 70.w,
                                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                                    child: Text(
                                      '+91',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyle(context).bodyText.copyWith(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15.sp,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 30.h,
                                    color: isDark 
                                        ? Colors.grey.withValues(alpha: 0.3)
                                        : Colors.grey.withValues(alpha: 0.2),
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: phoneController,
                                      focusNode: phoneFocusNode,
                                      keyboardType: TextInputType.phone,
                                      textInputAction: TextInputAction.done,
                                      style: AppTextStyle(context).bodyText.copyWith(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15.sp,
                                          ),
                                      decoration: InputDecoration(
                                        hintText: 'Enter your phone number',
                                        hintStyle: AppTextStyle(context).bodyText.copyWith(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 14.sp,
                                              color: colors(context)
                                                  .hintTextColor
                                                  ?.withOpacity(0.6),
                                            ),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 16.h,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        Gap(24.h),

                        // Send OTP Button
                        Consumer(builder: (context, ref, _) {
                          final isLoading = ref.watch(authControllerProvider);
                          return isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : CustomButton(
                                  buttonColor: EcommerceAppColor.blue,
                                  buttonText: 'Send OTP',
                                  onPressed: () async {
                                    if (isLoading) return;

                                    FocusScope.of(context).unfocus();
                                    if (formKey.currentState!.validate()) {
                                      String phone = phoneController.text.trim();
                                      if (!phone.startsWith('+')) {
                                        phone = '+91$phone';
                                      }

                                      final isRegistered = await ref
                                          .read(authControllerProvider.notifier)
                                          .checkPhoneRegistration(phone: phone);

                                      if (!isRegistered) {
                                        if (context.mounted) {
                                          // Show dialog asking if user wants to register
                                          final shouldRegister = await showDialog<bool>(
                                            context: context,
                                            builder: (BuildContext dialogContext) {
                                              return AlertDialog(
                                                title: Text(
                                                  'Number Not Registered',
                                                  style: AppTextStyle(dialogContext).title.copyWith(
                                                    fontSize: 18.sp,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                content: Text(
                                                  'This phone number is not registered. Would you like to create a new account?',
                                                  style: AppTextStyle(dialogContext).bodyText,
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.of(dialogContext).pop(false);
                                                    },
                                                    child: Text(
                                                      'Cancel',
                                                      style: TextStyle(
                                                        color: colors(dialogContext).bodyTextColor,
                                                      ),
                                                    ),
                                                  ),
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      Navigator.of(dialogContext).pop(true);
                                                    },
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: EcommerceAppColor.blue,
                                                    ),
                                                    child: const Text(
                                                      'Register',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          );

                                          // If user chose to register, show signup modal
                                          if (shouldRegister == true && context.mounted) {
                                            Navigator.pop(context);
                                            
                                            // Extract phone number without country code for pre-filling
                                            String phoneWithoutCode = phone.replaceFirst('+91', '');
                                            
                                            showModalBottomSheet(
                                              context: context,
                                              isScrollControlled: true,
                                              backgroundColor: Colors.transparent,
                                              builder: (context) => SignUpBottomSheet(
                                                initialPhone: phoneWithoutCode,
                                                initialCountryCode: '+91',
                                              ),
                                            );
                                          }
                                        }
                                        return;
                                      }

                                      await ref
                                          .read(authControllerProvider.notifier)
                                          .sendFirebaseOtp(
                                            phone: phone,
                                            onCodeSent: (verificationId) {
                                              if (context.mounted) {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => FirebaseOtpLayout(
                                                      verificationId: verificationId,
                                                      phone: phone,
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            onError: (error) {},
                                            onAutoVerifySuccess: (response) {
                                              if (context.mounted) {
                                                Navigator.pop(context);
                                                context.nav.pushNamedAndRemoveUntil(
                                                  Routes.getCoreRouteName(AppConstants.appServiceName),
                                                  (route) => false,
                                                );
                                              }
                                            },
                                            onAutoVerifyError: (error) {
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Login failed: $error')),
                                                );
                                              }
                                            },
                                          );
                                    }
                                  },
                                );
                        }),

                        Gap(16.h),

                        // Sign Up Link
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                S.of(context).dontHaveAccount,
                                style: AppTextStyle(context).bodyText.copyWith(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14.sp,
                                    ),
                              ),
                              Gap(5.w),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) => const SignUpBottomSheet(),
                                  );
                                },
                                child: Text(
                                  S.of(context).signUp,
                                  style: AppTextStyle(context).bodyText.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.sp,
                                        color: colors(context).primaryColor,
                                      ),
                                ),
                              )
                            ],
                          ),
                        ),

                        Gap(12.h),

                        // Info text
                        Center(
                          child: Text(
                            'We will send you a 6-digit verification code via SMS',
                            textAlign: TextAlign.center,
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  color: colors(context).hintTextColor?.withOpacity(0.6),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                        ),

                        Gap(24.h),
                      ],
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
