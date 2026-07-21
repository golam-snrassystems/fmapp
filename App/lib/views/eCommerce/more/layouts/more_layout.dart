import 'package:fishmongers/views/eCommerce/more/components/modern_theme_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/components/ecommerce/confirmation_dialog.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/authentication/authentication_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/authentication/user.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/auth_modal_helper.dart';

class EcommerceMoreLayout extends ConsumerStatefulWidget {
  const EcommerceMoreLayout({super.key});

  @override
  ConsumerState<EcommerceMoreLayout> createState() =>
      _EcommerceMoreLayoutState();
}

class _EcommerceMoreLayoutState extends ConsumerState<EcommerceMoreLayout> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // COMMENTED OUT: Chat/unread messages feature not currently in use - this was causing 404 errors
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   ref
    //       .read(getTotalUnreadMessagesControllerProvider.notifier)
    //       .getTotalUnreadMessages();
    // });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: colors(context).accentColor,
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: GlobalFunction.getContainerColor(),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(24.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h)
                        .copyWith(top: 31.h),
                    child: ref.read(hiveServiceProvider).userIsLoggedIn()
                        ? _buildProfileContainer(context)
                        : _userInfoWidget(
                            User(
                                id: null,
                                name: S.of(context).guest,
                                phone: '01472*****',
                                email: '',
                                isActive: true,
                                profilePhoto:
                                    'https://m.media-amazon.com/images/I/31jPSK41kEL._AC_UF1000,1000_QL80_.jpg',
                                gender: 'Male',
                                dateOfBirth: ''),
                            context),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w).copyWith(
                      top: ref.read(hiveServiceProvider).userIsLoggedIn()
                          ? 20.h
                          : 40.h,
                    ),
                    child: AnimationLimiter(
                      child: Column(
                        children: AnimationConfiguration.toStaggeredList(
                          duration: const Duration(milliseconds: 375),
                          childAnimationBuilder: (widget) => SlideAnimation(
                              verticalOffset: 50.h,
                              child: FadeInAnimation(child: widget)),
                          children: [
                            // Section 1: My Account
                            _buildSection(
                              children: [
                                Visibility(
                                  visible: ref
                                      .read(hiveServiceProvider)
                                      .userIsLoggedIn(),
                                  child: _buildProfileItem(
                                    context: context,
                                    icon: Assets.svg.inactiveProfile,
                                    text: S.of(context).myProfile,
                                    onTap: () {
                                      context.nav.pushNamed(
                                          Routes.getProfileViewRouteName(
                                              AppConstants.appServiceName));
                                    },
                                  ),
                                ),
                                Visibility(
                                  visible: ref
                                      .read(hiveServiceProvider)
                                      .userIsLoggedIn(),
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 8.h),
                                    child: _buildProfileItem(
                                      context: context,
                                      icon: Assets.svg.inactiveBag,
                                      text: S.of(context).orders,
                                      onTap: () {
                                        context.nav.pushNamed(
                                            Routes.getMyOrderViewRouteName(
                                                AppConstants.appServiceName));
                                      },
                                    ),
                                  ),
                                ),
                                Visibility(
                                  visible: ref
                                      .read(hiveServiceProvider)
                                      .userIsLoggedIn(),
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 8.h),
                                    child: _buildProfileItem(
                                      context: context,
                                      icon: 'assets/svg/wallet.svg',
                                      text: 'My Wallet',
                                      onTap: () {
                                        context.nav.pushNamed(
                                            Routes.getWalletViewRouteName(
                                                AppConstants.appServiceName));
                                      },
                                    ),
                                  ),
                                ),
                                Visibility(
                                  visible: ref
                                      .read(hiveServiceProvider)
                                      .userIsLoggedIn(),
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 8.h),
                                    child: _buildProfileItem(
                                      context: context,
                                      icon: 'assets/svg/referral.svg',
                                      text: 'Referral',
                                      onTap: () {
                                        context.nav
                                            .pushNamed(Routes.referralView);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Section 2: Settings & Support
                            _buildSection(
                              children: [
                                Visibility(
                                  visible: ref
                                      .read(hiveServiceProvider)
                                      .userIsLoggedIn(),
                                  child: _buildProfileItem(
                                    context: context,
                                    icon: 'assets/svg/location-new.svg',
                                    text: S.of(context).manageAddress,
                                    onTap: () {
                                      context.nav.pushNamed(
                                          Routes.getManageAddressViewRouteName(
                                              AppConstants.appServiceName));
                                    },
                                  ),
                                ),
                                ValueListenableBuilder(
                                  valueListenable:
                                      Hive.box(AppConstants.userBox)
                                          .listenable(),
                                  builder: (context, box, _) {
                                    final userData =
                                        box.get(AppConstants.userData);
                                    bool hasValidEmail = false;
                                    if (userData != null) {
                                      final user = User.fromMap(
                                          userData.cast<String, dynamic>());
                                      hasValidEmail =
                                          GlobalFunction.isEmailValid(
                                              user.email ?? '');
                                    }
                                    return Visibility(
                                      visible: ref
                                              .read(hiveServiceProvider)
                                              .userIsLoggedIn() &&
                                          hasValidEmail,
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 8.h),
                                        child: _buildProfileItem(
                                          context: context,
                                          icon: Assets.svg.support,
                                          text: S.of(context).support,
                                          onTap: () {
                                            context.nav.pushNamed(
                                                Routes.supportView);
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: _buildProfileItem(
                                    context: context,
                                    icon: 'assets/svg/coupon.svg',
                                    text: S.of(context).availableCoupons,
                                    onTap: () {
                                      context.nav.pushNamed(
                                          Routes.availableCouponsView);
                                    },
                                  ),
                                ),
                              ],
                            ),

                            // Section 3: Information
                            _buildSection(
                              children: [
                                _buildProfileItem(
                                  context: context,
                                  icon: Assets.svg.refund,
                                  text: S.of(context).refundPolicy,
                                  onTap: () {
                                    context.nav
                                        .pushNamed(Routes.refundPolicyView);
                                  },
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                    child: _buildProfileItem(
                                      context: context,
                                      icon: 'assets/svg/t-and-c.svg',
                                      iconSize: 17.w,
                                      text: S.of(context).termsCondistions,
                                    onTap: () {
                                      context.nav.pushNamed(
                                          Routes.termsAndConditionsView);
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: _buildProfileItem(
                                    context: context,
                                    icon: Assets.svg.privacy,
                                    text: S.of(context).privacyPolicy,
                                    onTap: () {
                                      context.nav
                                          .pushNamed(Routes.privacyPolicyView);
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: _buildProfileItem(
                                    context: context,
                                    icon: Assets.svg
                                        .terms, // Or a different icon if available
                                    text: 'Seller Information',
                                    onTap: () {
                                      context.nav.pushNamed(
                                          Routes.sellerInformationView);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            // Section 4: Authentication
                            _buildSection(
                              children: [
                                ref.read(hiveServiceProvider).userIsLoggedIn() ==
                                        false
                                    ? CustomButton(
                                        buttonText: S.of(context).login,
                                        onPressed: () {
                                          AuthModalHelper.showLoginModal(context);
                                        },
                                      )
                                    : Column(
                                        children: [
                                          _buildProfileItem(
                                            context: context,
                                            icon: Assets.svg.logout,
                                            text: S.of(context).logout,
                                            isRightIcon: false,
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                barrierColor: colors(context)
                                                    .accentColor!
                                                    .withOpacity(0.8),
                                                builder: (context) => Consumer(
                                                    builder: (context, ref, _) {
                                                  return ConfirmationDialog(
                                                    title: S.of(context)
                                                        .logoutDialogTitle,
                                                    des: S.of(context)
                                                        .logoutDialogDes,
                                                    confirmButtonText:
                                                        S.of(context).confirm,
                                                    onPressed: () {
                                                      // Clear cart completely (server and local) first
                                                      ref
                                                          .read(cartController
                                                              .notifier)
                                                          .clearLocalCart()
                                                          .then((_) {
                                                        // Then call logout API
                                                        return ref
                                                            .read(
                                                                authControllerProvider
                                                                    .notifier)
                                                            .logout();
                                                      }).then((response) {
                                                        if (response
                                                            .isSuccess) {
                                                          ref
                                                              .read(
                                                                  hiveServiceProvider)
                                                              .removeAllData()
                                                              .then(
                                                            (value) async {
                                                              ref
                                                                  .watch(
                                                                      cartController)
                                                                  .cartItems
                                                                  .clear();

                                                              // Reset to home tab
                                                              ref
                                                                  .read(
                                                                      selectedTabIndexProvider
                                                                          .notifier)
                                                                  .state = 0;

                                                              // Navigate to home page
                                                              final pageController =
                                                                  ref.read(
                                                                      bottomTabControllerProvider);
                                                              pageController
                                                                  .jumpToPage(
                                                                      0);

                                                              // Refresh dashboard data for guest mode
                                                              ref.invalidate(
                                                                  dashboardControllerProvider);
                                                              ref.invalidate(
                                                                  shopControllerProvider);

                                                              // Close the logout confirmation dialog
                                                              // ignore: use_build_context_synchronously
                                                              context.nav.pop();

                                                              // Wait a bit for the page to settle
                                                              await Future.delayed(
                                                                  const Duration(
                                                                      milliseconds: 300));

                                                              // Optional: Show login modal (user can dismiss to continue as guest)
                                                              // ignore: use_build_context_synchronously
                                                              if (context
                                                                  .mounted) {
                                                                AuthModalHelper
                                                                    .showLoginModal(
                                                                        context);
                                                              }
                                                            },
                                                          );
                                                        }
                                                      });
                                                    },
                                                    isLoading: ref.watch(
                                                        authControllerProvider),
                                                  );
                                                }),
                                              );
                                            },
                                          ),
                                          Padding(
                                            padding: EdgeInsets.only(top: 8.h),
                                            child: _buildProfileItem(
                                              context: context,
                                               icon: Assets.svg.trash,
                                              text: S.of(context).deleteAccount,
                                              isRightIcon: false,
                                              onTap: () {
                                                showDialog(
                                                  context: context,
                                                  barrierColor: colors(context)
                                                      .accentColor!
                                                      .withOpacity(0.8),
                                                  builder: (context) => Consumer(
                                                      builder:
                                                          (context, ref, _) {
                                                    return ConfirmationDialog(
                                                      title: S.of(context)
                                                          .deleteAccount,
                                                      des: S.of(context)
                                                          .deleteAccountDes,
                                                      confirmButtonText:
                                                          S.of(context).confirm,
                                                      onPressed: () =>
                                                          _confirmDeleteAccount(
                                                              context),
                                                      isLoading: ref.watch(
                                                          authControllerProvider),
                                                    );
                                                  }),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                              ],
                            ),
                            Gap(20.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Positioned(
            //   top: 30.h,
            //   left: 20.w,
            //   right: 20.w,
            //   child: _buildProfileContainer(context),
            // )
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8.w),
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: GlobalFunction.getContainerColor(),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildProfileContainer(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: Hive.box(AppConstants.userBox).listenable(),
        builder: (context, box, _) {
          Map<dynamic, dynamic>? userInfo = box.get(AppConstants.userData);
          Map<String, dynamic> userInfoStringKeys =
              userInfo!.cast<String, dynamic>();
          final User user = User.fromMap(userInfoStringKeys);
          return _userInfoWidget(user, context);
        });
  }

  Widget _userInfoWidget(User user, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name!,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: AppTextStyle(context).subTitle,
              ),
              Gap(4.h),
              Text(
                user.phone!,
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: colors(context).primaryColor,
                      fontWeight: FontWeight.w400,
                    ),
              )
            ],
          ),
        ),
        SizedBox(
          width: 160.w,
          child: const ModernThemeSlider(),
        ),
      ],
    );
  }

  Widget _buildProfileItem({
    required BuildContext context,
    required String icon,
    required String text,
    required void Function()? onTap,
    bool isRightIcon = true,
    double? iconSize,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    icon,
                    width: iconSize ?? 20.w,
                    colorFilter: ColorFilter.mode(
                        colors(context).primaryColor!, BlendMode.srcIn),
                  ),
                  Gap(12.w),
                  Text(
                    text,
                    style: AppTextStyle(context)
                        .bodyText
                        .copyWith(fontWeight: FontWeight.w400),
                  )
                ],
              ),
              if (isRightIcon)
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14.sp,
                  color: EcommerceAppColor.lightGray,
                ),
            ],
          ),
        ),
      ),
    );
  }

  final String profieImge =
      'https://media.istockphoto.com/id/1336647287/photo/portrait-of-handsome-indian-businessman-with-mustache-wearing-hat-against-plain-wall.jpg?s=612x612&w=0&k=20&c=XOuLIyFb2DBO8voUXecWkYNxwRrIMYcTRU4QlK9ILks=';

  void _confirmDeleteAccount(BuildContext context) async {
    try {
      // Call the delete account API
      final response = await ref.read(apiClientProvider).delete(
            AppConstants.deleteAccount,
          );

      Navigator.of(context).pop(); // Dismiss the confirmation dialog

      if (response.data['status'] == 'success' || response.statusCode == 200) {
        // Clear local auth data
        await ref.read(hiveServiceProvider).removeUserAuthToken();

        // Show success message
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Account Deleted'),
              content: const Text('Your account has been permanently deleted.'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Reset tab index to home
                    ref.read(selectedTabIndexProvider.notifier).state = 0;

                    // Navigate to home page
                    final pageController =
                        ref.read(bottomTabControllerProvider);
                    pageController.jumpToPage(0);

                    // Optional: Show login modal (user can dismiss to continue as guest)
                    AuthModalHelper.showLoginModal(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      } else {}
    } catch (e) {
      Navigator.of(context).pop(); // Dismiss the confirmation dialog
    }
  }
}
