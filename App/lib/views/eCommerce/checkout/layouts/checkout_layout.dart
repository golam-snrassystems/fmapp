import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/confirmation_dialog.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/common/other_controller.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/order/order_controller.dart';
import 'package:fishmongers/controllers/eCommerce/wallet/wallet_controller.dart';
import 'package:fishmongers/controllers/eCommerce/voucher/voucher_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/order/order_place_model.dart';
import 'package:fishmongers/models/eCommerce/voucher/voucher_model.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/views/common/authentication/layouts/confirm_otp_layout.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/add_address_button.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_card.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_modal_bottom_sheet.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/build_payment_card.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/order_placed_dialog.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/pay_card.dart';
import 'package:fishmongers/views/eCommerce/checkout/layouts/web_payment_page.dart';
import 'package:shimmer/shimmer.dart';
import 'package:fishmongers/services/eCommerce/delivery_windows/delivery_windows_provider.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart' hide Color;

class EcommerceCheckoutLayout extends ConsumerStatefulWidget {
  final bool? isBuyNow;
  final double payableAmount;
  final String? couponCode;

  const EcommerceCheckoutLayout({
    super.key,
    required this.payableAmount,
    required this.couponCode,
    this.isBuyNow = false,
  });

  @override
  ConsumerState<EcommerceCheckoutLayout> createState() =>
      _EcommerceCheckoutLayoutState();
}

class _EcommerceCheckoutLayoutState
    extends ConsumerState<EcommerceCheckoutLayout> {
  final TextEditingController additionalTextEditingController =
      TextEditingController();
  final TextEditingController promoCodeController = TextEditingController();
  PaymentType selectedPaymentType = PaymentType.none;
  bool _isWalletApplied = false;
  // String selectedPayment = ''

  // Store all available coupons
  Map<int, List<VoucherModel>> _shopCoupons = {};
  bool _couponsLoading = true;

  @override
  void initState() {
    Future.microtask(() => ref.refresh(profileInfoControllerProvider));

    // Initialize cart summary calculation
    Future.microtask(() {
      ref.read(cartSummeryController.notifier).calculateCartSummery(
            couponCode: null,
            shopIds: ref.read(shopIdsProvider).toList(),
            showSnackbar: false,
          );
    });

    // Load all available coupons for shops in cart
    Future.microtask(() => _loadAllCoupons());

    // Auto-apply coupon if eligible
    Future.microtask(() => _checkAndAutoApplyCoupon());

    // Set the currently selected location address as the initial delivery address
    // BUT: Skip if it's a pincode-based location (user must create proper address)
    Future.microtask(() async {
      AddAddress? addressToSet;

      final currentLocationAddress = ref.read(selectedLocationAddress);

      if (currentLocationAddress != null) {
        // We have a selected location. Check if it is a Pincode location.
        final bool isCurrentPincode = currentLocationAddress.addressId == null &&
            ((currentLocationAddress.pincode != null && currentLocationAddress.pincode!.isNotEmpty) ||
             (currentLocationAddress.postCode != null && currentLocationAddress.postCode!.isNotEmpty && currentLocationAddress.addressLine.isEmpty));

        if (isCurrentPincode) {
          // If Pincode location is selected, FORCE EMPTY delivery address.
          // User must manually add/select a full address.
          addressToSet = null;
        } else {
          // If Regular location is selected, use it.
          addressToSet = currentLocationAddress;
        }
      } else {
        // No location selected in state. Attempt to recover from Saved or Default.

        // 1. Try saved selected location (guest persistence)
        final savedLocationAddress =
            await ref.read(hiveServiceProvider).getSelectedLocationAddress();

        final bool isSavedPincode = savedLocationAddress?.addressId == null &&
            ((savedLocationAddress?.pincode != null && savedLocationAddress!.pincode!.isNotEmpty) ||
             (savedLocationAddress?.postCode != null && savedLocationAddress!.postCode!.isNotEmpty && savedLocationAddress.addressLine.isEmpty));

        if (savedLocationAddress != null) {
          if (isSavedPincode) {
            addressToSet = null;
          } else {
            addressToSet = savedLocationAddress;
          }
        } else {
          // 2. Fallback to Default Address (Only if NO location is selected/saved at all)
          final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
          if (isLoggedIn) {
            final defaultAddress =
                await ref.read(hiveServiceProvider).getDefaultAddress();

            final bool isDefaultPincode = defaultAddress?.addressId == null &&
                ((defaultAddress?.pincode != null && defaultAddress!.pincode!.isNotEmpty) ||
                 (defaultAddress?.postCode != null && defaultAddress!.postCode!.isNotEmpty && defaultAddress.addressLine.isEmpty));

            if (defaultAddress != null && !isDefaultPincode) {
              addressToSet = defaultAddress;
            }
          }
        }
      }

      // Explicitly set the state
      if (mounted) {
        ref.read(selectedDeliveryAddress.notifier).state = addressToSet;
      }

      // Fetch wallet details
      ref.read(walletControllerProvider.notifier).getWalletDetails();
    });
    super.initState();
  }

  Future<void> _loadAllCoupons() async {
    setState(() {
      _couponsLoading = true;
    });

    final shopIds = ref.read(shopIdsProvider).toList();
    debugPrint('🎫 Loading coupons for ${shopIds.length} shops: $shopIds');

    // Use a Set to track unique coupon codes to avoid duplicates
    final Set<String> seenCouponCodes = {};
    final List<VoucherModel> allUniqueCoupons = [];

    for (final shopId in shopIds) {
      try {
        await ref
            .read(voucherControllerProvider.notifier)
            .getVoucher(shopId: shopId);
        final coupons =
            ref.read(voucherControllerProvider.notifier).voucherList;

        // Add only unique coupons (avoid duplicates of global coupons)
        for (final coupon in coupons) {
          if (!seenCouponCodes.contains(coupon.code)) {
            seenCouponCodes.add(coupon.code);
            allUniqueCoupons.add(coupon);
          }
        }

        debugPrint('✅ Processed ${coupons.length} coupons for shop $shopId');
      } catch (e) {
        debugPrint('❌ Error loading coupons for shop $shopId: $e');
      }
    }

    // Store all unique coupons in a single list
    if (allUniqueCoupons.isNotEmpty) {
      _shopCoupons[0] = allUniqueCoupons; // Use key 0 for all coupons
    }

    if (mounted) {
      setState(() {
        _couponsLoading = false;
      });
    }

    debugPrint('🎫 Total unique coupons loaded: ${allUniqueCoupons.length}');
  }

  Future<void> _checkAndAutoApplyCoupon() async {
    try {
      debugPrint('🎯 Checking for auto-apply coupon...');

      // Check if user is logged in
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      if (!isLoggedIn) {
        debugPrint('❌ User not logged in, skipping auto-apply');
        return;
      }

      // Wait a bit for coupons to load
      await Future.delayed(Duration(milliseconds: 500));

      // Check if there's already a coupon applied
      final currentCoupon = promoCodeController.text.trim();
      if (currentCoupon.isNotEmpty) {
        debugPrint('ℹ️ Coupon already applied: $currentCoupon');
        return;
      }

      // Get cart total to check minimum order amount
      final cartItems = ref.read(cartController).cartItems;
      double cartTotal = 0.0;
      for (var shopCart in cartItems) {
        for (var product in shopCart.cartProduct) {
          double price =
              product.discountPrice > 0 ? product.discountPrice : product.price;
          cartTotal += (price * product.quantity);
        }
      }

      debugPrint('💰 Cart total for auto-apply check: $cartTotal');

      // Get all loaded coupons
      final allCoupons = _shopCoupons.values.expand((list) => list).toList();

      // Find first coupon with auto-apply condition that meets ALL requirements
      VoucherModel? autoApplyCoupon;
      for (final coupon in allCoupons) {
        if (coupon.autoApplyCondition != null &&
            coupon.autoApplyCondition!.isNotEmpty) {
          // Check if cart total meets minimum order amount
          if (cartTotal >= coupon.minOrderAmount) {
            autoApplyCoupon = coupon;
            debugPrint(
                '✅ Found auto-apply coupon: ${coupon.code} (${coupon.autoApplyCondition})');
            debugPrint(
                '   Min amount: ${coupon.minOrderAmount}, Cart total: $cartTotal');
            break;
          } else {
            debugPrint(
                '⚠️ Coupon ${coupon.code} found but min amount not met (${coupon.minOrderAmount} > $cartTotal)');
          }
        }
      }

      if (autoApplyCoupon != null) {
        // Auto-apply the coupon
        promoCodeController.text = autoApplyCoupon.code;

        // Calculate cart summary with the coupon
        await ref.read(cartSummeryController.notifier).calculateCartSummery(
              couponCode: autoApplyCoupon.code,
              shopIds: ref.read(shopIdsProvider).toList(),
              showSnackbar: false,
            );

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('🎉 Coupon "${autoApplyCoupon.code}" auto-applied!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }

        debugPrint('✅ Auto-applied coupon: ${autoApplyCoupon.code}');
      } else {
        debugPrint('ℹ️ No auto-apply coupon found or conditions not met');
      }
    } catch (e) {
      debugPrint('❌ Error auto-applying coupon: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // debugPrint('couponCode: ${widget.couponCode}');
    // final masterData = ref.watch(masterControllerProvider.notifier).materModel;
    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(S.of(context).checkout),
      ),
      bottomNavigationBar:
          ref.watch(profileInfoControllerProvider).whenOrNull(data: (user) {
        return _buildBottomNavigationBar(isProfileVerify: user.accountVerified);
      }),
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Gap(8.h),
            _buildAddressWidget(),
            Gap(8.h),
            _buildAdditionalInfoTextField(),
            Gap(8.h),
            _buildPromoCodeApplyWidget(context: context),
            Gap(8.h),
            _buildWalletDiscountWidget(),
            Gap(8.h),
            _buildOrderSummaryWidget(),
            Gap(8.h),
            _buildToBePaidWidget(),
            if (selectedPaymentType == PaymentType.online) ...[
              _buildPaymentMethodsWidget()
              // const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAddressWidget() {
    return Consumer(builder: (context, ref, _) {
      return Container(
        color: GlobalFunction.getContainerColor(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.of(context).deliveryAddress,
                  style: AppTextStyle(context)
                      .subTitle
                      .copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
                ref.watch(selectedDeliveryAddress) != null
                    ? GestureDetector(
                        onTap: () {
                          // Get shop data from cart for address filtering
                          final cartItems = ref.read(cartController).cartItems;

                          // Get unique shops with their delivery info
                          final Map<int, Map<String, dynamic>> uniqueShops = {};
                          for (var cartItem in cartItems) {
                            if (!uniqueShops.containsKey(cartItem.shopId)) {
                              uniqueShops[cartItem.shopId] = {
                                'shop_id': cartItem.shopId,
                                'shop_name': cartItem.shopName,
                                'latitude': cartItem.latitude,
                                'longitude': cartItem.longitude,
                                'delivery_radius_km':
                                    cartItem.deliveryRadiusKm ?? 5.0,
                              };
                            }
                          }
                          final List<Map<String, dynamic>> shopsData =
                              uniqueShops.values.toList();

                          debugPrint(
                              '🏪 Shops in cart for address filtering: ${shopsData.length}');
                          for (var shop in shopsData) {
                            debugPrint(
                                '   Shop ${shop['shop_id']}: lat=${shop['latitude']}, lng=${shop['longitude']}, radius=${shop['delivery_radius_km']}km');
                          }

                          showModalBottomSheet(
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(12.r),
                                topRight: Radius.circular(12.r),
                              ),
                            ),
                            context: context,
                            builder: (context) {
                              return AddressModalBottomSheet(
                                  shopsInCart: shopsData);
                            },
                          );
                        },
                        child: Text(
                          S.of(context).changeAddress,
                          style: AppTextStyle(context).bodyTextSmall.copyWith(
                              color: colors(context).primaryColor,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400),
                        ),
                      )
                    : const SizedBox()
              ],
            ),
            Gap(12.h),
            ref.watch(selectedDeliveryAddress) != null
                ? AddressCard(
                    address: ref.watch(selectedDeliveryAddress.notifier).state,
                  )
                : _buildAddAddressCardWidget(),
          ],
        ),
      );
    });
  }

  Widget _buildAddAddressCardWidget() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 14.h,
      ),
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
          side: const BorderSide(color: EcommerceAppColor.offWhite),
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            Assets.svg.locationPurple,
            width: 20.w,
            colorFilter: ColorFilter.mode(
                colors(context).primaryColor!, BlendMode.srcIn),
          ),
          Gap(10.w),
          Expanded(
            child: AddAddressButton(
              onTap: () {
                // Get shop data from cart for address filtering
                final cartItems = ref.read(cartController).cartItems;

                // Get unique shops with their delivery info
                final Map<int, Map<String, dynamic>> uniqueShops = {};
                for (var cartItem in cartItems) {
                  if (!uniqueShops.containsKey(cartItem.shopId)) {
                    uniqueShops[cartItem.shopId] = {
                      'shop_id': cartItem.shopId,
                      'shop_name': cartItem.shopName,
                      'latitude': cartItem.latitude,
                      'longitude': cartItem.longitude,
                      'delivery_radius_km': cartItem.deliveryRadiusKm ?? 5.0,
                    };
                  }
                }
                final List<Map<String, dynamic>> shopsData =
                    uniqueShops.values.toList();

                debugPrint(
                    '🏪 Shops in cart for address filtering: ${shopsData.length}');
                for (var shop in shopsData) {
                  debugPrint(
                      '   Shop ${shop['shop_id']}: lat=${shop['latitude']}, lng=${shop['longitude']}, radius=${shop['delivery_radius_km']}km');
                }

                showModalBottomSheet(
                  isScrollControlled: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12.r),
                      topRight: Radius.circular(12.r),
                    ),
                  ),
                  context: context,
                  builder: (context) {
                    return AddressModalBottomSheet(shopsInCart: shopsData);
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAdditionalInfoTextField() {
    return Container(
      color: GlobalFunction.getContainerColor(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context).additionalInfo,
            style: AppTextStyle(context)
                .bodyText
                .copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600),
          ),
          Gap(8.h),
          FormBuilderTextField(
            textAlign: TextAlign.start,
            name: 'additionalInfo',
            controller: additionalTextEditingController,
            style: AppTextStyle(context).bodyText.copyWith(
                  fontWeight: FontWeight.w600,
                ),
            cursorColor: colors(context).primaryColor,
            maxLines: 5,
            minLines: 3,
            decoration: InputDecoration(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 20.w, vertical: 16),
              alignLabelWithHint: true,
              hintText: 'Write here any additional info',
              hintStyle: AppTextStyle(context).bodyText.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors(context).hintTextColor,
                  ),
              floatingLabelStyle: AppTextStyle(context).bodyText.copyWith(
                    fontWeight: FontWeight.w400,
                    color: colors(context).primaryColor,
                  ),
              filled: true,
              fillColor: colors(context).accentColor,
              errorStyle: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontWeight: FontWeight.w400,
                    color: colors(context).errorColor,
                  ),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                  borderSide: BorderSide.none),
            ),
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }

  Widget _buildToBePaidWidget() {
    final masterData = ref.watch(masterControllerProvider.notifier).materModel;
    bool isCashonDeliveryEnable = masterData.data.cashOnDelivery;
    bool isOnlinePaymentEnable = masterData.data.onlinePayment;
    debugPrint('isCashonDeliveryEnable: $isCashonDeliveryEnable');
    debugPrint('isOnlinePaymentEnable: $isOnlinePaymentEnable');
    return Container(
      color: GlobalFunction.getContainerColor(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    SvgPicture.asset(
                      Assets.svg.receipt,
                      colorFilter: ColorFilter.mode(
                          colors(context).primaryColor!, BlendMode.srcIn),
                      height: 18.h,
                      width: 18.w,
                    ),
                    Gap(8.w),
                    Text(
                      S.of(context).toBePaid,
                      style: AppTextStyle(context).subTitle.copyWith(
                          fontSize: 16.sp, fontWeight: FontWeight.w700),
                    )
                  ],
                ),
              ),
              Flexible(
                child: Text(
                  GlobalFunction.price(
                    ref: ref,
                    price: _getPayableAmountAfterWallet().toString(),
                  ),
                  style: AppTextStyle(context)
                      .subTitle
                      .copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
                ),
              )
            ],
          ),
          Gap(16.h),
          Row(
            children: [
              if (isCashonDeliveryEnable)
                Flexible(
                  flex: 1,
                  child: PayCard(
                    isActive:
                        selectedPaymentType == PaymentType.cash ? true : false,
                    type: S.of(context).cashOnDelivery,
                    image: Assets.png.cash.image(width: 24.w),
                    onTap: () {
                      if (selectedPaymentType != PaymentType.cash) {
                        setState(() {
                          selectedPaymentType = PaymentType.cash;
                        });
                      }
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  double _getPayableAmountAfterWallet() {
    final payableAmountStr =
        ref.read(cartSummeryController)['payableAmount'].toString();
    final originalPayable = double.tryParse(payableAmountStr) ?? 0.0;

    if (!_isWalletApplied) return originalPayable;

    final walletState = ref.read(walletControllerProvider);
    double walletBalance = 0.0;
    walletState.whenData((state) {
      walletBalance = state.balance;
    });

    double remaining = originalPayable - walletBalance;
    return remaining > 0 ? remaining : 0.0;
  }

  double _getWalletAmountApplied() {
    if (!_isWalletApplied) return 0.0;

    final payableAmountStr =
        ref.read(cartSummeryController)['payableAmount'].toString();
    final originalPayable = double.tryParse(payableAmountStr) ?? 0.0;

    final walletState = ref.read(walletControllerProvider);
    double walletBalance = 0.0;
    walletState.whenData((state) {
      walletBalance = state.balance;
    });

    return walletBalance > originalPayable ? originalPayable : walletBalance;
  }

  Widget _buildWalletDiscountWidget() {
    return Consumer(builder: (context, ref, _) {
      final walletState = ref.watch(walletControllerProvider);
      return walletState.when(
        data: (state) {
          double balance = state.balance;
          if (balance <= 0) return const SizedBox.shrink();

          return Container(
            color: GlobalFunction.getContainerColor(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined,
                        size: 20.w, color: colors(context).primaryColor),
                    Gap(8.w),
                    Text(
                      'Wallet Balance',
                      style: AppTextStyle(context).bodyText.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                Gap(12.h),
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: _isWalletApplied
                          ? colors(context).primaryColor!
                          : colors(context).hintTextColor!.withOpacity(0.3),
                      width: _isWalletApplied ? 1.5 : 1.0,
                    ),
                    color: _isWalletApplied
                        ? colors(context).primaryColor?.withOpacity(0.05)
                        : colors(context).accentColor,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            GlobalFunction.price(
                                ref: ref, price: balance.toString()),
                            style: AppTextStyle(context).subTitle.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16.sp,
                                ),
                          ),
                          Gap(4.h),
                          Text(
                            'Available to use',
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  color: colors(context).hintTextColor,
                                ),
                          ),
                        ],
                      ),
                      Material(
                        color: _isWalletApplied
                            ? colors(context).errorColor
                            : colors(context).primaryColor,
                        borderRadius: BorderRadius.circular(8.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8.r),
                          onTap: () {
                            setState(() {
                              _isWalletApplied = !_isWalletApplied;
                              // Reset payment method if wallet covers the whole amount
                              if (_isWalletApplied &&
                                  _getPayableAmountAfterWallet() <= 0) {
                                selectedPaymentType = PaymentType.cash;
                              }
                            });
                          },
                          child: Container(
                            height: 36.h,
                            width: 100.w,
                            alignment: Alignment.center,
                            child: Text(
                              _isWalletApplied ? 'Remove' : 'Apply',
                              style:
                                  AppTextStyle(context).bodyTextSmall.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      );
    });
  }

  Widget _buildBottomNavigationBar({bool? isProfileVerify}) {
    final masterData = ref.watch(masterControllerProvider.notifier).materModel;
    final orderPlaceAccountVerify = masterData.data.orderPlaceAccountVerify;
    final registerOtpType = masterData.data.registerOtpType;
    debugPrint('registerOtpType: $registerOtpType');
    debugPrint('orderPlaceAccountVerify: $orderPlaceAccountVerify');
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.all(16.r).copyWith(top: 8.h),
      child: IntrinsicHeight(
        child: Column(
          children: [
            orderPlaceAccountVerify == true && isProfileVerify == false
                ? Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        side: BorderSide(
                          width: 1.5,
                          color: colors(context).accentColor!,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Shimmer(
                          gradient: LinearGradient(
                            colors: [
                              Colors.deepPurple,
                              Colors.yellow,
                              Colors.red,
                            ],
                            stops: [0.2, 0.5, 0.8],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          child: Text(
                            S.of(context).pleaseVerifyYourAccount,
                            style: AppTextStyle(context).title.copyWith(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            ref
                                .read(hiveServiceProvider)
                                .getUserInfo()
                                .then((userInfo) {
                              if (userInfo != null) {
                                if (registerOtpType == 'email') {
                                  if (userInfo.email == null) {
                                  } else {
                                    context.nav.pushNamed(
                                      Routes.confirmOTP,
                                      arguments: ConfirmOTPScreenArguments(
                                          phoneNumber: userInfo.email!,
                                          isPasswordRecover: false,
                                          isFromCheckoutScreen: true),
                                    );
                                  }
                                } else if (registerOtpType == 'phone') {
                                  if (userInfo.email == null) {
                                  } else {
                                    context.nav.pushNamed(
                                      Routes.confirmOTP,
                                      arguments: ConfirmOTPScreenArguments(
                                          phoneNumber: userInfo.phone!,
                                          isPasswordRecover: false,
                                          isFromCheckoutScreen: true),
                                    );
                                  }
                                }
                              }
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: ShapeDecoration(
                              color: colors(context)
                                  .primaryColor!
                                  .withValues(alpha: 0.1),
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                  width: 1,
                                  color: colors(context).primaryColor!,
                                ),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                            child: Text(
                              S.of(context).verifyNow,
                              style:
                                  AppTextStyle(context).bodyTextSmall.copyWith(
                                        color: colors(context).primaryColor,
                                      ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : SizedBox.shrink(),
            Gap(8.h),
            // Show available coupons message
            if (_shopCoupons.isNotEmpty &&
                _shopCoupons.values.any((list) => list.isNotEmpty))
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 8.h),
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_offer_outlined,
                        color: Colors.blue, size: 18.sp),
                    Gap(8.w),
                    Text(
                      "You have available coupons",
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            Gap(8.h),
            ref.watch(orderControllerProvider)
                ? const Center(child: CircularProgressIndicator())
                : AbsorbPointer(
                    absorbing: (selectedPaymentType == PaymentType.none &&
                        _getPayableAmountAfterWallet() > 0),
                    child: CustomButton(
                      buttonColor: (selectedPaymentType == PaymentType.none &&
                              _getPayableAmountAfterWallet() > 0)
                          ? ColorTween(
                              begin: EcommerceAppColor.orange,
                              end: colors(context).light,
                            ).lerp(0.5)
                          : EcommerceAppColor.orange,
                      buttonText: S.of(context).placeOrder,
                      onPressed: () {
                        final state =
                            ref.read(masterControllerProvider.notifier);
                        final selectedAddr = ref.watch(selectedDeliveryAddress);

                        if (state.materModel.data.orderPlaceAccountVerify ==
                                true &&
                            isProfileVerify == false) {
                        } else if (selectedAddr == null) {
                        } else if (selectedPaymentType == PaymentType.online &&
                            ref.read(selectedPayment) == '') {
                        } else {
                          if (selectedPaymentType == PaymentType.cash &&
                              _getPayableAmountAfterWallet() > 0) {
                            showDialog(
                                context: context,
                                barrierColor: colors(context)
                                    .accentColor!
                                    .withValues(alpha: 0.8),
                                builder: (context) => ConfirmationDialog(
                                      title: S.of(context).pyment,
                                      des: S.of(context).cashPaymentDes,
                                      confirmButtonText: S.of(context).yes,
                                      cancelButtonText: S.of(context).no,
                                      confirmationButtonColor:
                                          colors(context).primaryColor,
                                      onPressed: () {
                                        context.nav.pop();
                                        _placeOrder();
                                      },
                                    ));
                          } else {
                            _placeOrder();
                          }
                        }
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodsWidget() {
    return Container(
      color: GlobalFunction.getContainerColor(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        // padding: EdgeInsets.only(top: 16.h),
        shrinkWrap: true,
        itemCount: ref
            .read(masterControllerProvider.notifier)
            .materModel
            .data
            .paymentGateways
            .length,
        itemBuilder: (context, index) {
          final paymentMethod = ref
              .read(masterControllerProvider.notifier)
              .materModel
              .data
              .paymentGateways[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: PaymentCard(
              onTap: () {
                ref.read(selectedPayment.notifier).state = paymentMethod.name;
              },
              isActive: ref.watch(selectedPayment) == paymentMethod.name,
              paymentGateways: paymentMethod,
            ),
          );
        },
      ),
    );
  }

  void _placeOrder() async {
    final selectedAddr = ref.read(selectedDeliveryAddress);

    // Validate address selection first
    if (selectedAddr == null) {
      return;
    }

    // Check if using current_location - if so, save it first
    if (selectedAddr.addressType == 'current_location') {
      try {
        debugPrint(
            '📍 Saving current location as proper address before checkout...');

        // Create a proper address from current location
        final addressToSave = AddAddress(
          addressId: null,
          name: selectedAddr.name,
          phone: selectedAddr.phone,
          area: selectedAddr.area ?? '',
          flatNo: selectedAddr.flatNo ?? '',
          postCode: selectedAddr.postCode ?? '',
          addressLine: selectedAddr.addressLine ?? '',
          addressLine2: selectedAddr.addressLine2,
          addressType: 'home',
          latitude: selectedAddr.latitude,
          longitude: selectedAddr.longitude,
          isDefault: false,
        );

        // Save to backend
        final response = await ref
            .read(addressControllerProvider.notifier)
            .addAddress(addAddress: addressToSave);

        if (!response.isSuccess) {
          return;
        }

        // Get the address ID - try response first, then refresh list
        int? newAddressId;
        if (response.data != null && response.data is Map) {
          newAddressId = response.data['id'] ?? response.data['address_id'];
        }

        if (newAddressId != null) {
          debugPrint('✅ Got address ID: $newAddressId');
          _placeOrderWithAddress(newAddressId);
        } else {
          // Refresh addresses and get the newly added one
          await ref.read(addressControllerProvider.notifier).getAddress();
          final addresses =
              ref.read(addressControllerProvider.notifier).addressList;
          if (addresses.isNotEmpty) {
            newAddressId = addresses.last.addressId;
            debugPrint('✅ Using address ID from list: $newAddressId');
            if (newAddressId != null) {
              _placeOrderWithAddress(newAddressId);
            }
          } else {}
        }
      } catch (e) {
        debugPrint('❌ Error saving current location: $e');
      }
    } else if (selectedAddr.addressId != null) {
      // Normal flow - address already has valid ID
      debugPrint('✅ Using existing address ID: ${selectedAddr.addressId}');
      _placeOrderWithAddress(selectedAddr.addressId!);
    } else {}
  }

  void _placeOrderWithAddress(int addressId) {
    // Only use coupon if it's been validated (applyCoupon flag is true)
    final cartSummary = ref.read(cartSummeryController);
    final validatedCoupon = cartSummary['applyCoupon'] == true
        ? promoCodeController.text.trim()
        : null;

    // Get the selected delivery window ID
    final selectedWindow = ref.read(selectedDeliveryWindowProvider);

    final OrderPlaceModel order = OrderPlaceModel(
      addressId: addressId,
      couponId: validatedCoupon,
      note: additionalTextEditingController.text,
      paymentMethod: _getPayableAmountAfterWallet() <= 0
          ? 'cash'
          : selectedPaymentType == PaymentType.online
              ? ref.read(selectedPayment)
              : selectedPaymentType == PaymentType.wallet
                  ? 'wallet'
                  : selectedPaymentType.name,
      shopIds: ref.read(shopIdsProvider).toList(),
      isBuyNow: widget.isBuyNow == true ? 1 : null,
      deliveryWindowId: selectedWindow?.id,
      isWalletApplied: _isWalletApplied ? 1 : 0,
    );
    ref
        .read(orderControllerProvider.notifier)
        .placeOrder(orderPlaceModel: order)
        .then((response) {
      if (response.isSuccess) {
        ref.invalidate(isProfileVefifySuccess);
        ref.read(cartController.notifier).getAllCarts();
        ref.refresh(selectedTabIndexProvider.notifier).state;
        if (response.data != null) {
          if (mounted) {
            context.nav.pushNamedAndRemoveUntil(
              Routes.webPaymentScreen,
              (route) => false,
              arguments: WebPaymentScreenArg(
                paymentUrl: response.data,
                orderId: null,
              ),
            );
          }
        } else {
          if (mounted) {
            showDialog(
              barrierDismissible: false,
              context: context,
              builder: (context) => OrderPlacedDialog(),
            );
          }
        }
      } else {
        // Handle failed order placement
        if (mounted) {}
      }
    });
  }

  Widget _buildPromoCodeApplyWidget({required BuildContext context}) {
    final bool isCouponApplied =
        ref.watch(cartSummeryController)['applyCoupon'];

    return Container(
      color: GlobalFunction.getContainerColor(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Row(
            children: [
              SvgPicture.asset(
                Assets.svg.cuppon,
                width: 20.w,
                height: 20.h,
                colorFilter: ColorFilter.mode(
                  colors(context).primaryColor!,
                  BlendMode.srcIn,
                ),
              ),
              Gap(8.w),
              Text(
                'Apply Coupon',
                style: AppTextStyle(context).bodyText.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          Gap(12.h),

          // Show Applied Coupon Card OR Input Field
          if (isCouponApplied)
            _buildAppliedCouponCard(context)
          else
            _buildCouponInputField(context),
        ],
      ),
    );
  }

  // Applied Coupon Success Card
  Widget _buildAppliedCouponCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.shade50,
            Colors.green.shade100.withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.green.shade300,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Success Icon
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
              Gap(12.w),
              // Coupon Code
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Coupon Applied!',
                      style: AppTextStyle(context).bodyText.copyWith(
                            color: Colors.green.shade800,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                    ),
                    Gap(4.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(
                          color: Colors.green.shade300,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        promoCodeController.text.toUpperCase(),
                        style: AppTextStyle(context).bodyText.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.sp,
                              letterSpacing: 1,
                              color: colors(context).primaryColor,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Gap(8.w),
              // Remove Button
              Material(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.r),
                  onTap: () {
                    promoCodeController.clear();
                    ref
                        .read(cartSummeryController.notifier)
                        .calculateCartSummery(
                          couponCode: null,
                          shopIds: ref.read(shopIdsProvider).toList(),
                          showSnackbar: false,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Coupon removed'),
                        backgroundColor: colors(context).primaryColor,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.all(8.r),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.red.shade700,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Gap(12.h),
          // Change Coupon Button
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(8.r),
              onTap: () {
                _showAvailableCouponsModal(context);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: colors(context).primaryColor!.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      Assets.svg.cuppon,
                      width: 16.w,
                      height: 16.h,
                      colorFilter: ColorFilter.mode(
                        colors(context).primaryColor!,
                        BlendMode.srcIn,
                      ),
                    ),
                    Gap(8.w),
                    Text(
                      'Change Coupon',
                      style: AppTextStyle(context).bodyText.copyWith(
                            color: colors(context).primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Coupon Input Field (when no coupon is applied)
  Widget _buildCouponInputField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: colors(context).hintTextColor!.withOpacity(0.3),
          width: 1.5,
        ),
        color: colors(context).accentColor,
      ),
      child: Row(
        children: [
          Expanded(
            child: FormBuilderTextField(
              textAlign: TextAlign.start,
              name: 'promoCode',
              controller: promoCodeController,
              style: AppTextStyle(context).bodyText.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              cursorColor: colors(context).primaryColor,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
                hintText: 'Enter coupon code',
                hintStyle: AppTextStyle(context).bodyText.copyWith(
                      fontWeight: FontWeight.w500,
                      color: colors(context).hintTextColor,
                    ),
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12.sp),
                  child: SvgPicture.asset(
                    Assets.svg.cuppon,
                    colorFilter: ColorFilter.mode(
                      colors(context).primaryColor!,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              onSubmitted: (value) {
                if (value != null && value.isNotEmpty) {
                  ref.read(cartSummeryController.notifier).calculateCartSummery(
                        couponCode: value.trim(),
                        shopIds: ref.read(shopIdsProvider).toList(),
                        showSnackbar: true,
                      );
                }
              },
            ),
          ),
          // Available Coupons Button
          Material(
            color: EcommerceAppColor.blue,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(9.r),
              bottomRight: Radius.circular(9.r),
            ),
            child: InkWell(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(9.r),
                bottomRight: Radius.circular(9.r),
              ),
              onTap: () {
                _showAvailableCouponsModal(context);
              },
              child: Container(
                height: 56.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      Assets.svg.cuppon,
                      width: 18.w,
                      height: 18.h,
                      colorFilter: ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                    Gap(8.w),
                    Text(
                      'Coupons',
                      style: AppTextStyle(context).bodyText.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAvailableCouponsModal(BuildContext context) {
    final allCoupons = _shopCoupons.values.expand((list) => list).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: GlobalFunction.getContainerColor(),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Column(
          children: [
            // Modal Header
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: GlobalFunction.getContainerColor(),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Drag Handle
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: colors(context).hintTextColor!.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  Gap(16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            Assets.svg.cuppon,
                            width: 24.w,
                            height: 24.h,
                            colorFilter: ColorFilter.mode(
                              colors(context).primaryColor!,
                              BlendMode.srcIn,
                            ),
                          ),
                          Gap(12.w),
                          Text(
                            'Available Coupons',
                            style: AppTextStyle(context).title.copyWith(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: colors(context).hintTextColor,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Coupons List
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16.r),
                itemCount: allCoupons.length,
                itemBuilder: (context, index) {
                  return _buildCouponCardForModal(context, allCoupons[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponCardForModal(BuildContext context, VoucherModel coupon) {
    final bool isCouponApplied =
        ref.watch(cartSummeryController)['applyCoupon'] &&
            promoCodeController.text.trim() == coupon.code;

    // Check validity
    bool isValid = true;
    String validationMessage = '';

    // Calculate relevant order amount for this coupon
    double relevantAmount = 0.0;
    final cartItems = ref.read(cartController).cartItems;

    if (coupon.shopId != null) {
      // Shop specific coupon - calculate total for this shop
      final shopCart = cartItems.firstWhere(
        (item) => item.shopId == coupon.shopId,
        orElse: () => CartItem(
            shopId: -1,
            shopName: '',
            shopLogo: '',
            shopRating: '',
            cartProduct: [],
            hasGift: false,
            deliveryRadiusKm: 0,
            deliveryCharge: 0,
            deliveryChargeType: 'fixed',
            deliveryWindow: ''),
      );

      if (shopCart.shopId != -1) {
        for (var product in shopCart.cartProduct) {
          double price =
              product.discountPrice > 0 ? product.discountPrice : product.price;
          relevantAmount += (price * product.quantity);
        }
      }
    } else {
      // Global coupon - calculate total for all shops
      for (var shopCart in cartItems) {
        for (var product in shopCart.cartProduct) {
          double price =
              product.discountPrice > 0 ? product.discountPrice : product.price;
          relevantAmount += (price * product.quantity);
        }
      }
    }

    if (relevantAmount < coupon.minOrderAmount) {
      isValid = false;
      validationMessage =
          'Add ${GlobalFunction.price(ref: ref, price: (coupon.minOrderAmount - relevantAmount).toStringAsFixed(2))} more to use';
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Opacity(
        opacity: isValid ? 1.0 : 0.5,
        child: Material(
          color: isCouponApplied
              ? colors(context).primaryColor?.withOpacity(0.1)
              : colors(context).accentColor,
          borderRadius: BorderRadius.circular(12.r),
          elevation: isCouponApplied ? 0 : 1,
          shadowColor: Colors.black.withOpacity(0.05),
          child: InkWell(
            borderRadius: BorderRadius.circular(12.r),
            onTap: !isValid || isCouponApplied
                ? null
                : () {
                    promoCodeController.text = coupon.code;
                    ref
                        .read(cartSummeryController.notifier)
                        .calculateCartSummery(
                          couponCode: coupon.code,
                          shopIds: ref.read(shopIdsProvider).toList(),
                          showSnackbar: true,
                        );
                    Navigator.pop(context);
                  },
            child: Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isCouponApplied
                      ? colors(context).primaryColor!
                      : colors(context).hintTextColor!.withOpacity(0.15),
                  width: isCouponApplied ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  // Coupon Icon
                  Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: colors(context).primaryColor?.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: SvgPicture.asset(
                      Assets.svg.cuppon,
                      width: 28.w,
                      height: 28.h,
                      colorFilter: ColorFilter.mode(
                        isValid ? colors(context).primaryColor! : Colors.grey,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  Gap(14.w),
                  // Coupon Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Coupon Code and Validation Message
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: colors(context)
                                    .primaryColor
                                    ?.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: colors(context)
                                      .primaryColor!
                                      .withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                coupon.code,
                                style: AppTextStyle(context).bodyText.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.sp,
                                      color: colors(context).primaryColor,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                            ),
                            if (!isValid)
                              Expanded(
                                child: Text(
                                  validationMessage,
                                  textAlign: TextAlign.end,
                                  style: AppTextStyle(context)
                                      .bodyTextSmall
                                      .copyWith(
                                        color: Colors.red,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                        Gap(8.h),
                        // Discount Amount
                        Text(
                          coupon.freeDelivery
                              ? (coupon.discount > 0
                                  ? 'Get ${coupon.discountType == 'percentage' ? '${coupon.discount.toStringAsFixed(0)}%' : GlobalFunction.price(ref: ref, price: coupon.discount.toString())} OFF + Free Delivery'
                                  : 'Get Free Delivery')
                              : coupon.discountType == 'percentage'
                                  ? 'Get ${coupon.discount.toStringAsFixed(0)}% OFF'
                                  : 'Get ${GlobalFunction.price(ref: ref, price: coupon.discount.toString())} OFF',
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,
                              ),
                        ),
                        if (coupon.freeDelivery)
                          Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Text(
                              '(You save extra ${GlobalFunction.price(ref: ref, price: ref.watch(cartSummeryController)['deliveryCharge'].toString())} on delivery)',
                              style:
                                  AppTextStyle(context).bodyTextSmall.copyWith(
                                        color: Colors.green,
                                        fontSize: 10.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                            ),
                          ),
                        Gap(4.h),
                        // Min Order
                        Text(
                          'On orders above ${GlobalFunction.price(ref: ref, price: coupon.minOrderAmount.toString())}',
                          style: AppTextStyle(context).bodyTextSmall.copyWith(
                                color: colors(context).hintTextColor,
                                fontSize: 11.sp,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Gap(8.w),
                  // Apply Button or Applied Badge
                  if (isCouponApplied)
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: colors(context).primaryColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.white,
                            size: 16.sp,
                          ),
                          Gap(6.w),
                          Text(
                            'Applied',
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.sp,
                                ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: colors(context).primaryColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'Apply',
                        style: AppTextStyle(context).bodyTextSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12.sp,
                            ),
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

  Widget _buildOrderSummaryWidget() {
    final allVatTaxes = ref.watch(cartSummeryController)['allVatTaxes'] as List;
    final discount = ref.watch(cartSummeryController)['discount'];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: ShapeDecoration(
        color: GlobalFunction.getContainerColor(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: AppTextStyle(context).subTitle.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Gap(12.h),
          _buildSummaryRow(
            title: 'Subtotal',
            value: GlobalFunction.price(
              ref: ref,
              price: ref.watch(cartSummeryController)['totalAmount'].toString(),
            ),
          ),
          if (discount > 0) ...[
            Gap(8.h),
            _buildSummaryRow(
              title: 'Discount',
              value:
                  '- ${GlobalFunction.price(ref: ref, price: discount.toString())}',
              valueColor: Colors.green,
            ),
          ],
          if (allVatTaxes.isNotEmpty)
            ...allVatTaxes.map((tax) {
              return Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: _buildSummaryRow(
                  title: tax['name'],
                  value: GlobalFunction.price(
                    ref: ref,
                    price: tax['amount'].toString(),
                  ),
                ),
              );
            }),
          Gap(8.h),
          _buildSummaryRow(
            title: 'Delivery Charge',
            value: GlobalFunction.price(
              ref: ref,
              price:
                  ref.watch(cartSummeryController)['deliveryCharge'].toString(),
            ),
          ),
          if (_isWalletApplied && _getWalletAmountApplied() > 0) ...[
            Gap(8.h),
            _buildSummaryRow(
              title: 'Wallet Applied',
              value:
                  '- ${GlobalFunction.price(ref: ref, price: _getWalletAmountApplied().toString())}',
              valueColor: Colors.green,
            ),
          ],
          Gap(12.h),
          Divider(color: colors(context).hintTextColor?.withOpacity(0.3)),
          Gap(12.h),
          _buildSummaryRow(
            title: 'Grand Total',
            value: GlobalFunction.price(
              ref: ref,
              price: _getPayableAmountAfterWallet().toString(),
            ),
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow({
    required String title,
    required String value,
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyle(context).bodyText.copyWith(
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
                fontSize: isBold ? 16.sp : 14.sp,
              ),
        ),
        Text(
          value,
          style: AppTextStyle(context).bodyText.copyWith(
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                fontSize: isBold ? 16.sp : 14.sp,
                color: valueColor,
              ),
        ),
      ],
    );
  }
}

class OrderNowArguments {
  final int productId;
  final int quantity;
  final String? color;
  final String? size;
  OrderNowArguments({
    required this.productId,
    required this.quantity,
    this.color,
    this.size,
  });
}

enum PaymentType { cash, online, wallet, none }
