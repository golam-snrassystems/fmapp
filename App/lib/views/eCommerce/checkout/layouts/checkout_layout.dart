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
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/order/order_place_model.dart';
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
  // String selectedPayment = '';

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

    // Set the currently selected location address as the initial delivery address
    // BUT: Skip if it's a pincode-based location (user must create proper address)
    Future.microtask(() async {
      AddAddress? addressToSet;

      final currentLocationAddress = ref.read(selectedLocationAddress);

      if (currentLocationAddress != null) {
        // We have a selected location. Check if it is a Pincode location.
        final bool isCurrentPincode = currentLocationAddress.pincode != null &&
            currentLocationAddress.pincode!.isNotEmpty;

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

        final bool isSavedPincode = savedLocationAddress?.pincode != null &&
            savedLocationAddress!.pincode!.isNotEmpty;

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

            final bool isDefaultPincode = defaultAddress?.pincode != null &&
                defaultAddress!.pincode!.isNotEmpty;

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
    });
    super.initState();
  }

  void init() {
    ref.watch(hiveServiceProvider).getDefaultAddress().then((address) {
      ref.read(selectedDeliveryAddress.notifier).state = address;
    });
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
                    price: ref
                        .read(cartSummeryController)['payableAmount']
                        .toString(),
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
              Gap(10.w),
              // Online payment option commented out - only COD available
              // if (isOnlinePaymentEnable)
              //   Flexible(
              //     flex: 1,
              //     child: PayCard(
              //       isActive: false, // Disabled for now
              //       type: S.of(context).creditOrDebitCard,
              //       image: Assets.png.card.image(width: 24.w),
              //       onTap: () {
              //         // Disabled for now
              //         // if (selectedPaymentType != PaymentType.online) {
              //         //   setState(() {
              //         //     selectedPaymentType = PaymentType.online;
              //         //   });
              //         // }
              //       },
              //     ),
              //   )
            ],
          ),
        ],
      ),
    );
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
                                    GlobalFunction.showCustomSnackbar(
                                        message:
                                            "Please update your profile with email to verify your account",
                                        isSuccess: false);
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
                                    GlobalFunction.showCustomSnackbar(
                                        message:
                                            "Please update your profile with phone number to verify your account",
                                        isSuccess: false);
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
            ref.watch(orderControllerProvider)
                ? const Center(child: CircularProgressIndicator())
                : AbsorbPointer(
                    absorbing: selectedPaymentType == PaymentType.none,
                    child: CustomButton(
                      buttonColor: selectedPaymentType == PaymentType.none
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
                          GlobalFunction.showCustomSnackbar(
                            message: 'Please verify your account first!',
                            isSuccess: false,
                          );
                        } else if (selectedAddr == null) {
                          GlobalFunction.showCustomSnackbar(
                            message: 'Please add your delivery address!',
                            isSuccess: false,
                          );
                        } else if (selectedPaymentType == PaymentType.online &&
                            ref.read(selectedPayment) == '') {
                          GlobalFunction.showCustomSnackbar(
                            message: 'Please select your payment method!',
                            isSuccess: false,
                          );
                        } else {
                          if (selectedPaymentType == PaymentType.cash) {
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
      GlobalFunction.showCustomSnackbar(
        message: 'Please select a delivery address',
        isSuccess: false,
      );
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
          GlobalFunction.showCustomSnackbar(
            message:
                response.message ?? 'Failed to save address. Please try again.',
            isSuccess: false,
          );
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
          } else {
            GlobalFunction.showCustomSnackbar(
              message: 'Failed to get saved address. Please try again.',
              isSuccess: false,
            );
          }
        }
      } catch (e) {
        debugPrint('❌ Error saving current location: $e');
        GlobalFunction.showCustomSnackbar(
          message: 'Failed to save address: ${e.toString()}',
          isSuccess: false,
        );
      }
    } else if (selectedAddr.addressId != null) {
      // Normal flow - address already has valid ID
      debugPrint('✅ Using existing address ID: ${selectedAddr.addressId}');
      _placeOrderWithAddress(selectedAddr.addressId!);
    } else {
      GlobalFunction.showCustomSnackbar(
        message: 'Invalid address. Please select a different address.',
        isSuccess: false,
      );
    }
  }

  void _placeOrderWithAddress(int addressId) {
    // Only use coupon if it's been validated (applyCoupon flag is true)
    final cartSummary = ref.read(cartSummeryController);
    final validatedCoupon = cartSummary['applyCoupon'] == true
        ? promoCodeController.text.trim()
        : null;

    final OrderPlaceModel order = OrderPlaceModel(
      addressId: addressId,
      couponId: validatedCoupon,
      note: additionalTextEditingController.text,
      paymentMethod: selectedPaymentType == PaymentType.online
          ? ref.read(selectedPayment)
          : selectedPaymentType.name,
      shopIds: ref.read(shopIdsProvider).toList(),
      isBuyNow: widget.isBuyNow == true ? 1 : null,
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
        if (mounted) {
          GlobalFunction.showCustomSnackbar(
            message:
                response.message ?? 'Failed to place order. Please try again.',
            isSuccess: false,
          );
        }
      }
    });
  }

  Widget _buildPromoCodeApplyWidget({required BuildContext context}) {
    final bool isCouponApplied =
        ref.watch(cartSummeryController)['applyCoupon'];

    return Container(
      color: GlobalFunction.getContainerColor(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  flex: 3,
                  child: _buildPromoTextField(context: context),
                ),
                Gap(10.w),
                Material(
                  color: EcommerceAppColor.blue,
                  borderRadius: BorderRadius.circular(10.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10.r),
                    onTap: () {
                      if (promoCodeController.text.isEmpty) {
                        GlobalFunction.showCustomSnackbar(
                          message: 'Please enter a promo code',
                          isSuccess: false,
                        );
                        return;
                      }
                      ref
                          .read(cartSummeryController.notifier)
                          .calculateCartSummery(
                            couponCode: promoCodeController.text.trim(),
                            shopIds: ref.read(shopIdsProvider).toList(),
                            showSnackbar: true,
                          );
                    },
                    child: Container(
                      height: 58.h,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            isCouponApplied
                                ? S.of(context).applied
                                : S.of(context).apply,
                            style: AppTextStyle(context)
                                .subTitle
                                .copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Show remove button when coupon is applied
            if (isCouponApplied) ...[
              Gap(12.h),
              Material(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10.r),
                  onTap: () {
                    // Clear the coupon code
                    promoCodeController.clear();
                    // Recalculate cart without coupon
                    ref
                        .read(cartSummeryController.notifier)
                        .calculateCartSummery(
                          couponCode: null,
                          shopIds: ref.read(shopIdsProvider).toList(),
                          showSnackbar: false,
                        );
                    // Show feedback
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Coupon removed'),
                        backgroundColor: colors(context).primaryColor,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    height: 48.h,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: ShapeDecoration(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.close,
                          color: Colors.red,
                          size: 18.sp,
                        ),
                        Gap(8.w),
                        Text(
                          'Remove Coupon',
                          style: AppTextStyle(context).bodyText.copyWith(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPromoTextField({required BuildContext context}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: EcommerceAppColor.blue,
          width: 1.5,
        ),
        color: colors(context).accentColor,
      ),
      child: FormBuilderTextField(
        textAlign: TextAlign.start,
        name: 'promoCode',
        controller: promoCodeController,
        style: AppTextStyle(context).bodyText.copyWith(
              fontWeight: FontWeight.w600,
            ),
        cursorColor: colors(context).primaryColor,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16),
          alignLabelWithHint: true,
          hintText: S.of(context).promoCode,
          hintStyle: AppTextStyle(context).bodyText.copyWith(
                fontWeight: FontWeight.w700,
                color: colors(context).hintTextColor,
              ),
          prefixIcon: Padding(
            padding: EdgeInsets.all(8.sp),
            child: SvgPicture.asset(
              colorFilter: ColorFilter.mode(
                  colors(context).primaryColor!, BlendMode.srcIn),
              Assets.svg.cuppon,
            ),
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
            borderSide: BorderSide.none,
          ),
        ),
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.done,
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
          Gap(12.h),
          Divider(color: colors(context).hintTextColor?.withOpacity(0.3)),
          Gap(12.h),
          _buildSummaryRow(
            title: 'Total',
            value: GlobalFunction.price(
              ref: ref,
              price:
                  ref.watch(cartSummeryController)['payableAmount'].toString(),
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

enum PaymentType { cash, online, none }
