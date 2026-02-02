import 'package:flutter/gestures.dart';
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
import 'package:fishmongers/models/eCommerce/authentication/sign_up.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/eCommerce/auth_service/auth_service.dart';
import 'package:fishmongers/services/eCommerce/auth_service/firebase_phone_auth_service.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';

import '../../../../controllers/common/master_controller.dart';

class SignUpLayout extends StatefulWidget {
  const SignUpLayout({super.key});

  @override
  State<SignUpLayout> createState() => _SignUpLayoutState();
}

class _SignUpLayoutState extends State<SignUpLayout> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController countryCodeController =
      TextEditingController(text: '+91');

  final List<FocusNode> fNodes = List.generate(3, (i) => FocusNode());
  final GlobalKey<FormBuilderState> formKey = GlobalKey<FormBuilderState>();

  bool isChecked = false;
  String? countryCode = '+91';

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    countryCodeController.dispose();
    for (var node in fNodes) {
      node.dispose();
    }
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
                  S.of(context).alreadyHaveAnAccount,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Gap(5.w),
                GestureDetector(
                  onTap: () => context.nav.pop(),
                  child: Text(
                    S.of(context).login,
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
    return Consumer(builder: (context, ref, child) {
      final materModelData =
          ref.watch(masterControllerProvider.notifier).materModel.data;
      final isPhoneRequired = materModelData.phoneRequired ?? true;
      int? phoneMinLength = materModelData.phoneMinLength;
      int? phoneMaxLength = materModelData.phoneMaxLength;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w)
            .copyWith(bottom: 20.h, top: 40.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.of(context).signUp,
              style: AppTextStyle(context)
                  .title
                  .copyWith(fontWeight: FontWeight.bold),
            ),
            Gap(10.h),
            Text(
              'Create your account with phone verification',
              style: AppTextStyle(context).bodyText.copyWith(
                  color: colors(context).bodyTextSmallColor,
                  fontWeight: FontWeight.w500),
            ),
            Gap(30.h),

            // Name Field
            CustomTextFormField(
              name: S.of(context).fullName,
              hintText: S.of(context).enFullName,
              textInputType: TextInputType.text,
              controller: nameController,
              focusNode: fNodes[0],
              textInputAction: TextInputAction.next,
              validator: (value) => GlobalFunction.commonValidator(
                value: value!,
                hintText: S.of(context).fullName,
                context: context,
              ),
            ),
            Gap(20.h),

            // Phone Number with Country Code
            Stack(
              children: [
                Text(
                  'Phone Number',
                  style: AppTextStyle(context)
                      .bodyText
                      .copyWith(fontWeight: FontWeight.w500),
                ),
                Row(
                  children: [
                    Flexible(
                      flex: 2,
                      child: Padding(
                        padding: EdgeInsets.only(top: 30.w),
                        child: Container(
                          height: 50.h,
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            border:
                                Border.all(color: colors(context).accentColor!),
                          ),
                          child: TextField(
                            controller: countryCodeController,
                            keyboardType: TextInputType.phone,
                            textAlign: TextAlign.center,
                            style: AppTextStyle(context).bodyText.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (value) {
                              setState(() {
                                countryCode = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    Gap(10.w),
                    Flexible(
                      flex: 7,
                      child: CustomTextFormField(
                        name: '',
                        hintText: S.of(context).enterPhoneNumber,
                        textInputType: TextInputType.phone,
                        controller: phoneController,
                        focusNode: fNodes[1],
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return '${S.of(context).phoneNumber} is required';
                          }
                          return null; // No length restrictions
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Gap(20.h),

            // Email Field (Optional)
            CustomTextFormField(
              name: '${S.of(context).email} (Optional)',
              hintText: S.of(context).email,
              textInputType: TextInputType.emailAddress,
              controller: emailController,
              focusNode: fNodes[2],
              textInputAction: TextInputAction.done,
              validator: (value) {
                // Only validate if something is entered
                if (value != null && value.isNotEmpty) {
                  return GlobalFunction.emailValidator(
                    value: value,
                    hintText: S.of(context).email,
                    context: context,
                    isRequired: false,
                  );
                }
                return null; // Email is optional
              },
            ),

            Gap(24.h),

            // Terms & Conditions
            Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 28.w),
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              "By tapping the 'Sign up' button, you agree with our ",
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 14.sp,
                              ),
                        ),
                        TextSpan(
                          text: 'Terms & Condition',
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.w400,
                                color: colors(context).primaryColor,
                                fontSize: 14.sp,
                              ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => context.nav
                                .pushNamed(Routes.termsAndConditionsView),
                        ),
                        TextSpan(
                          text: ' and ',
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.w400,
                                fontSize: 14.sp,
                              ),
                        ),
                        TextSpan(
                          text: 'Privacy Policy ',
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.w400,
                                color: colors(context).primaryColor,
                                fontSize: 14.sp,
                              ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () =>
                                context.nav.pushNamed(Routes.privacyPolicyView),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: -14,
                  top: -5,
                  child: Checkbox(
                      value: isChecked,
                      onChanged: (value) {
                        setState(() {
                          isChecked = value!;
                        });
                      }),
                )
              ],
            ),
            Gap(30.h),

            // Sign Up Button
            Hero(
              tag: 'otp',
              child: Consumer(builder: (context, ref, _) {
                final isLoading = ref.watch(authControllerProvider);
                return isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CustomButton(
                        buttonColor: EcommerceAppColor.blue,
                        buttonText: S.of(context).signUp,
                        onPressed: () async {
                          if (isLoading) return;

                          FocusScope.of(context).unfocus();
                          if (!formKey.currentState!.validate()) return;

                          if (!isChecked) {
                            return;
                          }

                          // Format phone number with country code
                          String formattedPhone =
                              countryCodeController.text + phoneController.text;

                          // First, check if phone is already registered
                          try {
                            final checkResponse = await ref
                                .read(authServiceProvider)
                                .checkPhoneRegistration(phone: formattedPhone);

                            // If phone is registered, show dialog with login option
                            if (checkResponse.data['data']['is_registered'] ==
                                true) {
                              if (!context.mounted) return;

                              // Show dialog asking user to login
                              await showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) {
                                  return AlertDialog(
                                    title: Text(
                                      'Number Already Registered',
                                      style: AppTextStyle(dialogContext)
                                          .title
                                          .copyWith(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    content: Text(
                                      'This number already exists. Do you want to Log In?',
                                      style:
                                          AppTextStyle(dialogContext).bodyText,
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(dialogContext).pop();
                                        },
                                        child: Text(
                                          'Cancel',
                                          style: TextStyle(
                                            color: colors(dialogContext)
                                                .bodyTextColor,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.of(dialogContext).pop();
                                          // Navigate to login page
                                          context.nav.pop();
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              EcommerceAppColor.blue,
                                        ),
                                        child: Text(
                                          'Log In',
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
                              return;
                            }
                          } catch (e) {
                            // If check fails, return
                            if (!context.mounted) return;
                            return;
                          }

                          // Phone is not registered, proceed with Firebase OTP
                          await ref
                              .read(authControllerProvider.notifier)
                              .sendFirebaseOtp(
                                phone: formattedPhone,
                                onCodeSent: (verificationId) async {
                                  if (!context.mounted) return;

                                  // Navigate to OTP screen
                                  final result =
                                      await Navigator.of(context).push<bool>(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          _FirebaseRegistrationOtpScreen(
                                        verificationId: verificationId,
                                        phone: formattedPhone,
                                        name: nameController.text,
                                        email: emailController.text.isEmpty
                                            ? null
                                            : emailController.text,
                                        phoneCode: countryCodeController.text,
                                      ),
                                    ),
                                  );

                                  // If registration successful, navigate to dashboard
                                  if (result == true && context.mounted) {
                                    context.nav.pushNamedAndRemoveUntil(
                                      Routes.getCoreRouteName(
                                          AppConstants.appServiceName),
                                      (route) => false,
                                    );
                                  }
                                },
                                onError: (error) {
                                  // Error occurred
                                },
                                onAutoVerifySuccess: (response) async {
                                  // Auto-verified! Complete registration
                                  if (!context.mounted) return;
                                  try {
                                    final firebaseAuth = FirebasePhoneAuthService();
                                    final idToken = await firebaseAuth.getIdToken();

                                    final signUpInfo = SingUp(
                                      name: nameController.text,
                                      phone: formattedPhone,
                                      email: emailController.text.isEmpty
                                          ? null
                                          : emailController.text,
                                      firebaseIdToken: idToken,
                                      country: null,
                                      phoneCode: countryCodeController.text,
                                    );

                                    final signUpResponse = await ref
                                        .read(authControllerProvider.notifier)
                                        .singUp(singUpInfo: signUpInfo);

                                    if (!context.mounted) return;

                                    if (signUpResponse.isSuccess) {
                                      context.nav.pushNamedAndRemoveUntil(
                                        Routes.getCoreRouteName(
                                            AppConstants.appServiceName),
                                        (route) => false,
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Registration failed: ${signUpResponse.message}')),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Registration failed: $e')),
                                      );
                                    }
                                  }
                                },
                                onAutoVerifyError: (error) {
                                  // Auto-verification failed
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Verification failed: $error')),
                                    );
                                  }
                                },
                              );
                        },
                      );
              }),
            )
          ],
        ),
      );
    });
  }
}

// Separate OTP screen for registration
class _FirebaseRegistrationOtpScreen extends ConsumerStatefulWidget {
  final String verificationId;
  final String phone;
  final String name;
  final String? email;
  final String phoneCode;

  const _FirebaseRegistrationOtpScreen({
    required this.verificationId,
    required this.phone,
    required this.name,
    this.email,
    required this.phoneCode,
  });

  @override
  ConsumerState<_FirebaseRegistrationOtpScreen> createState() =>
      _FirebaseRegistrationOtpScreenState();
}

class _FirebaseRegistrationOtpScreenState
    extends ConsumerState<_FirebaseRegistrationOtpScreen> {
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      otpFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }

  Future<void> handleVerify() async {
    if (otpController.text.length != 6) {
      return;
    }

    try {
      // Verify OTP with Firebase
      final firebaseAuth = FirebasePhoneAuthService();
      await firebaseAuth.verifyOtp(widget.verificationId, otpController.text);

      // Get Firebase ID token
      final idToken = await firebaseAuth.getIdToken();

      // Create SignUp object with Firebase token
      final signUpInfo = SingUp(
        name: widget.name,
        phone: widget.phone,
        email: widget.email,
        firebaseIdToken: idToken,
        country: null,
        phoneCode: widget.phoneCode,
      );

      // Register user
      final response = await ref
          .read(authControllerProvider.notifier)
          .singUp(singUpInfo: signUpInfo);

      if (!mounted) return;

      if (response.isSuccess) {
        Navigator.of(context).pop(true); // Return success
      }
    } catch (error) {
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify OTP'),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter Verification Code',
              style: AppTextStyle(context).title.copyWith(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Gap(10.h),
            Text(
              'We sent a 6-digit code to ${widget.phone}',
              style: AppTextStyle(context).bodyText,
            ),
            Gap(40.h),
            TextField(
              controller: otpController,
              focusNode: otpFocusNode,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24.sp, letterSpacing: 10),
              decoration: const InputDecoration(
                hintText: '------',
                counterText: '',
              ),
            ),
            const Spacer(),
            Consumer(builder: (context, ref, _) {
              final isLoading = ref.watch(authControllerProvider);
              return isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      buttonText: 'Verify & Create Account',
                      onPressed: handleVerify,
                    );
            }),
            Gap(30.h),
          ],
        ),
      ),
    );
  }
}
