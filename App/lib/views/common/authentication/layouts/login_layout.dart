import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/app_logo.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/components/ecommerce/custom_text_field.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/authentication/authentication_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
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
        bottomNavigationBar: SizedBox(
          height: 60.h,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  S.of(context).dontHaveAccount,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Gap(5.w),
                GestureDetector(
                  onTap: () => context.nav.pushNamed(Routes.singUp),
                  child: Text(
                    S.of(context).signUp,
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors(context).primaryColor,
                        ),
                  ),
                )
              ],
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: FormBuilder(
            key: formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildHeader(context),
                buildBody(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Container buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 60.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16.0),
          bottomRight: Radius.circular(16.0),
        ),
        boxShadow: [
          BoxShadow(
            color: colors(context).accentColor ?? EcommerceAppColor.offWhite,
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: const Center(
        child: AppLogo(isAnimation: true),
      ),
    );
  }

  Widget buildBody(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w)
          .copyWith(bottom: 20.h, top: 40.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context).welcomeBack,
            style: AppTextStyle(context)
                .title
                .copyWith(fontWeight: FontWeight.bold),
          ),
          Gap(10.h),
          Text(
            'Login with your phone number',
            style: AppTextStyle(context).bodyText.copyWith(
                  color: colors(context).hintTextColor,
                ),
          ),
          Gap(30.h),

          // Phone Number Input
          CustomTextFormField(
            name: 'Phone Number',
            hintText: 'Enter your phone number',
            textInputType: TextInputType.phone,
            controller: phoneController,
            focusNode: phoneFocusNode,
            textInputAction: TextInputAction.done,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your phone number';
              }
              return null; // No length restrictions
            },
          ),

          Gap(20.h),

          // Forgot Password Link - not needed for passwordless
          // Align(
          //   alignment: Alignment.bottomRight,
          //   child: GestureDetector(
          //     onTap: () => context.nav.pushNamed(
          //       Routes.recoverPassword,
          //       arguments: true,
          //     ),
          //     child: Text(
          //       S.of(context).forgotPassword,
          //       style: AppTextStyle(context).bodyText,
          //     ),
          //   ),
          // ),

          Gap(30.h),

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
                        // Format phone number with country code
                        String phone = phoneController.text.trim();
                        if (!phone.startsWith('+')) {
                          phone = '+91$phone'; // Default +91 for India
                        }

                        // Check if phone is registered
                        final isRegistered = await ref
                            .read(authControllerProvider.notifier)
                            .checkPhoneRegistration(phone: phone);

                        if (!isRegistered) {
                          // Phone not registered, redirect to signup
                          if (context.mounted) {
                            // Navigate to signup page
                            context.nav.pushNamed(Routes.singUp);
                          }
                          return;
                        }

                        // Phone is registered, proceed with Firebase OTP
                        await ref
                            .read(authControllerProvider.notifier)
                            .sendFirebaseOtp(
                              phone: phone,
                              onCodeSent: (verificationId) {
                                // Navigate to OTP screen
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
                              onError: (error) {
                                // Error occurred
                              },
                              onAutoVerifySuccess: (response) {
                                // Auto-verified! Navigate to dashboard
                                if (context.mounted) {
                                  context.nav.pushNamedAndRemoveUntil(
                                    Routes.getCoreRouteName(AppConstants.appServiceName),
                                    (route) => false,
                                  );
                                }
                              },
                              onAutoVerifyError: (error) {
                                // Auto-verification failed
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

          Gap(15.h),

          // Skip Button - Continue as Guest
          Center(
            child: TextButton(
              onPressed: () {
                // Navigate to home as guest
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
                    ),
              ),
            ),
          ),

          Gap(20.h),

          // Info text
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                'We will send you a 6-digit verification code via SMS',
                textAlign: TextAlign.center,
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: colors(context).hintTextColor,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
