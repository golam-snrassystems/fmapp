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

class LoginLayout extends StatefulWidget {
  const LoginLayout({super.key});

  @override
  State<LoginLayout> createState() => _LoginLayoutState();
}

class _LoginLayoutState extends State<LoginLayout> {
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
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        bottomNavigationBar: Container(
          height: 50.h,
          decoration: const BoxDecoration(
            color: Colors.transparent,
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  S.of(context).dontHaveAccount,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w400,
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
                Gap(5.w),
                GestureDetector(
                  onTap: () => context.nav.pushNamed(Routes.singUp),
                  child: Text(
                    S.of(context).signUp,
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.sp,
                          color: Colors.white,
                        ),
                  ),
                )
              ],
            ),
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF5F7EE4), // High-saturation blue
                Color(0xFFF97316), // Sunset Orange
              ],
            ),
          ),
          child: SafeArea(
            child: FormBuilder(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildHeader(context),
                  Expanded(
                    child: buildBody(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Container buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 40.h, bottom: 5.h),
      child: Center(
        child: Image.asset(
          "assets/png/splash_logo.png",
          width: 90.w,
          height: 90.h,
        ),
      ),
    );
  }

  Widget buildBody(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w).copyWith(top: 10.h, bottom: 10.h),
      child: SingleChildScrollView(
        child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        decoration: BoxDecoration(
          color: isDark 
              ? Colors.black.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              S.of(context).welcomeBack,
              textAlign: TextAlign.center,
              style: AppTextStyle(context).title.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 26.sp,
                    letterSpacing: -0.5,
                  ),
            ),
            Gap(10.h),
            Text(
              'Login with your phone number',
              textAlign: TextAlign.center,
              style: AppTextStyle(context).bodyText.copyWith(
                    color: colors(context).hintTextColor?.withValues(alpha: 0.7),
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                  ),
            ),
            Gap(32.h),

          // Phone Number Input with Country Code
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Phone Number',
                style: AppTextStyle(context).bodyText.copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
                      color: colors(context).bodyTextColor?.withValues(alpha: 0.8),
                    ),
              ),
              Gap(8.h),
              Container(
                decoration: BoxDecoration(
                  color: colors(context).accentColor,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: colors(context).hintTextColor?.withValues(alpha: 0.2) ?? Colors.grey.withValues(alpha: 0.2),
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
                      color: colors(context).hintTextColor?.withValues(alpha: 0.2) ?? Colors.grey.withValues(alpha: 0.2),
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
                                    ?.withValues(alpha: 0.6),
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

          Gap(32.h),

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
                            context.nav.pushNamed(Routes.singUp);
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

          // Skip Button - Continue as Guest
          Center(
            child: TextButton(
              onPressed: () {
                context.nav.pushNamedAndRemoveUntil(
                  Routes.getCoreRouteName('ecommerce'),
                  (route) => false,
                );
              },
              child: Text(
                'Skip & Continue as Guest',
                style: AppTextStyle(context).bodyText.copyWith(
                      color: colors(context).primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
              ),
            ),
          ),

          const Spacer(),

          // Info text
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                'We will send you a 6-digit verification code via SMS',
                textAlign: TextAlign.center,
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: colors(context).hintTextColor?.withValues(alpha: 0.6),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
              ),
            ),
          ),
        ],
      ),
    ),
    ),
    );
  }
}
