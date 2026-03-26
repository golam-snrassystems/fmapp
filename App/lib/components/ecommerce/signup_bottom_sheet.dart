import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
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
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/components/ecommerce/login_bottom_sheet.dart';

class SignUpBottomSheet extends ConsumerStatefulWidget {
  final String? initialPhone;
  final String? initialCountryCode;
  
  const SignUpBottomSheet({
    super.key,
    this.initialPhone,
    this.initialCountryCode,
  });

  @override
  ConsumerState<SignUpBottomSheet> createState() => _SignUpBottomSheetState();
}

class _SignUpBottomSheetState extends ConsumerState<SignUpBottomSheet> {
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
  void initState() {
    super.initState();
    // Pre-fill phone number if provided
    if (widget.initialPhone != null) {
      phoneController.text = widget.initialPhone!;
    }
    if (widget.initialCountryCode != null) {
      countryCodeController.text = widget.initialCountryCode!;
      countryCode = widget.initialCountryCode;
    }
  }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final materModelData =
        ref.watch(masterControllerProvider.notifier).materModel.data;
    final isPhoneRequired = materModelData.phoneRequired ?? true;
    int? phoneMinLength = materModelData.phoneMinLength;
    int? phoneMaxLength = materModelData.phoneMaxLength;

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
                          S.of(context).signUp,
                          textAlign: TextAlign.center,
                          style: AppTextStyle(context).title.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 24.sp,
                                letterSpacing: -0.5,
                              ),
                        ),
                        Gap(8.h),
                        Text(
                          'Create your account with phone verification',
                          textAlign: TextAlign.center,
                          style: AppTextStyle(context).bodyText.copyWith(
                                color: colors(context).bodyTextSmallColor?.withOpacity(0.7),
                                fontWeight: FontWeight.w400,
                                fontSize: 14.sp,
                              ),
                        ),
                        Gap(16.h),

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
                        Gap(12.h),

                        // Phone Number - Combined Field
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
                                    width: 80.w,
                                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                                    child: TextField(
                                      controller: countryCodeController,
                                      keyboardType: TextInputType.phone,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyle(context).bodyText.copyWith(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15.sp,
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
                                      focusNode: fNodes[1],
                                      keyboardType: TextInputType.phone,
                                      textInputAction: TextInputAction.next,
                                      style: AppTextStyle(context).bodyText.copyWith(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15.sp,
                                          ),
                                      decoration: InputDecoration(
                                        hintText: S.of(context).enterPhoneNumber,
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
                        Gap(12.h),

                        // Email Field (Optional)
                        CustomTextFormField(
                          name: '${S.of(context).email} (Optional)',
                          hintText: S.of(context).email,
                          textInputType: TextInputType.emailAddress,
                          controller: emailController,
                          focusNode: fNodes[2],
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            if (value != null && value.isNotEmpty) {
                              return GlobalFunction.emailValidator(
                                value: value,
                                hintText: S.of(context).email,
                                context: context,
                                isRequired: false,
                              );
                            }
                            return null;
                          },
                        ),

                        Gap(12.h),

                        // Terms & Conditions - Modern Checkbox
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Transform.scale(
                              scale: 1.1,
                              child: Checkbox(
                                value: isChecked,
                                onChanged: (value) {
                                  setState(() {
                                    isChecked = value!;
                                  });
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                activeColor: colors(context).primaryColor,
                              ),
                            ),
                            Gap(8.w),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: 12.h),
                                child: RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: "By signing up, you agree to our ",
                                        style: AppTextStyle(context).bodyText.copyWith(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 13.sp,
                                              color: colors(context)
                                                  .bodyTextColor
                                                  ?.withOpacity(0.7),
                                            ),
                                      ),
                                      TextSpan(
                                        text: 'Terms & Conditions',
                                        style: AppTextStyle(context).bodyText.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: colors(context).primaryColor,
                                              fontSize: 13.sp,
                                            ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () => context.nav
                                              .pushNamed(Routes.termsAndConditionsView),
                                      ),
                                      TextSpan(
                                        text: ' and ',
                                        style: AppTextStyle(context).bodyText.copyWith(
                                              fontWeight: FontWeight.w400,
                                              fontSize: 13.sp,
                                              color: colors(context)
                                                  .bodyTextColor
                                                  ?.withOpacity(0.7),
                                            ),
                                      ),
                                      TextSpan(
                                        text: 'Privacy Policy',
                                        style: AppTextStyle(context).bodyText.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: colors(context).primaryColor,
                                              fontSize: 13.sp,
                                            ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () =>
                                              context.nav.pushNamed(Routes.privacyPolicyView),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Gap(12.h),

                        // Sign Up Button
                        Consumer(builder: (context, ref, _) {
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
                                                    Navigator.pop(context);
                                                    showModalBottomSheet(
                                                      context: context,
                                                      isScrollControlled: true,
                                                      backgroundColor: Colors.transparent,
                                                      builder: (context) => const LoginBottomSheet(),
                                                    );
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        EcommerceAppColor.blue,
                                                  ),
                                                  child: const Text(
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
                                              Navigator.pop(context);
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
                                                Navigator.pop(context);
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

                        Gap(16.h),

                        // Login Link
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                S.of(context).alreadyHaveAnAccount,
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
                                    builder: (context) => const LoginBottomSheet(),
                                  );
                                },
                                child: Text(
                                  S.of(context).login,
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
