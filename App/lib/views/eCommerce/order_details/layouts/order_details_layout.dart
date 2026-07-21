import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/components/ecommerce/loading_wrapper_widget.dart';
import 'package:fishmongers/components/ecommerce/confirmation_dialog.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/components/ecommerce/custom_transparent_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/message/message_controller.dart';
import 'package:fishmongers/controllers/eCommerce/order/order_controller.dart';
import 'package:fishmongers/controllers/eCommerce/payment/payment_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/authentication/user.dart';
import 'package:fishmongers/models/eCommerce/order/order_details_model.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart' as om;
import 'package:fishmongers/models/eCommerce/shop_message_model/shop.dart'
    as shop;
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_card.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/build_payment_card.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/order_placed_dialog.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/pay_card.dart';
import 'package:fishmongers/views/eCommerce/checkout/layouts/checkout_layout.dart';
import 'package:fishmongers/views/eCommerce/checkout/layouts/web_payment_page.dart';
import 'package:fishmongers/views/eCommerce/order_details/components/order_details_card.dart';
import 'package:fishmongers/views/eCommerce/order_details/components/order_product_card.dart';

class OrderDetailsLayout extends ConsumerStatefulWidget {
  final int orderId;
  const OrderDetailsLayout({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailsLayout> createState() => _OrderDetailsLayoutState();
}

class _OrderDetailsLayoutState extends ConsumerState<OrderDetailsLayout> with WidgetsBindingObserver {
  bool isConfirmLoading = false;
  PaymentType selectedPaymentType = PaymentType.none;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh order details when app comes back to foreground
      ref.invalidate(orderDetailsControllerProvider(widget.orderId));
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        title: Text(S.of(context).orderDetails),
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      bottomNavigationBar:
          ref.watch(orderDetailsControllerProvider(widget.orderId)).when(
                data: (orderDetails) => _buildBottomNavigationWidget(
                  context: context,
                  orderId: orderDetails.data.order.id,
                  orderCode: orderDetails.data.order.orderCode,
                  orderStatus: orderDetails.data.order.orderStatus,
                ),
                error: (error, s) => null,
                loading: () => const SizedBox(),
              ),
      body: Consumer(
        builder: (context, ref, _) {
          final asyncValue =
              ref.watch(orderDetailsControllerProvider(widget.orderId));
          return asyncValue.when(
            data: (orderDetails) => SingleChildScrollView(
              child: Column(
                children: [
                  Gap(8.h),
                  _buildServiceItemsWidget(
                    context,
                    orderDetails.data.order.products,
                    orderDetails.data.order.orderStatus,
                  ),
                  Gap(8.h),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    child: AddressCard(
                      address: orderDetails.data.order.address,
                      cardColor: GlobalFunction.getContainerColor(),
                    ),
                  ),
                  OrderDetailsCard(
                    orderDetails: orderDetails,
                  ),
                  Gap(8.h),
                  Visibility(
                    visible:
                        orderDetails.data.order.paymentStatus == 'Pending' &&
                            orderDetails.data.order.paymentMethod ==
                                'Online Payment',
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: CustomTransparentButton(
                            buttonTextColor: colors(context).primaryColor,
                            borderColor: colors(context).primaryColor,
                            buttonText: 'Pay Now',
                            onTap: () {
                              showModalBottomSheet(
                                showDragHandle: true,
                                isScrollControlled: true,
                                backgroundColor: EcommerceAppColor.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(12.r),
                                    topRight: Radius.circular(12.r),
                                  ),
                                ),
                                barrierColor: colors(context)
                                    .accentColor!
                                    .withOpacity(0.8),
                                context: context,
                                builder: (context) {
                                  return _buildPaymentBottomSheet();
                                },
                              );
                            },
                          ),
                        ),
                        Gap(8.h),
                      ],
                    ),
                  )
                ],
              ),
            ),
            error: ((error, stackTrace) => Center(
                  child: Text(error.toString()),
                )),
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceItemsWidget(
      BuildContext context, List<Products> products, String orderStatus) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 14.h,
      ),
      color: GlobalFunction.getContainerColor(),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              '${S.of(context).serviceItem} (${products.length})',
              style: AppTextStyle(context).subTitle.copyWith(fontSize: 16.sp),
            ),
          ),
          Gap(14.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            itemBuilder: (context, index) => OrderProductCard(
              orderId: widget.orderId,
              product: products[index],
              orderStatus: orderStatus,
              index: index,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildShopCardWidget({
    required BuildContext context,
    required OrderDetails orderDetails,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      color: GlobalFunction.getContainerColor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).shoppingFrom,
              style: AppTextStyle(context).bodyTextSmall),
          Gap(10.h),
          Row(
            children: [
              Expanded(
                child: Material(
                  borderRadius: BorderRadius.circular(8.r),
                  color: EcommerceAppColor.offWhite,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8.r),
                    onTap: () {
                      // showDialog(
                      //   context: context,
                      //   builder: (context) => const SellerReviewDialog(),
                      // );
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: colors(context).accentColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            flex: 7,
                            child: SizedBox(
                              child: Row(
                                children: [
                                  Flexible(
                                    flex: 2,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(5.r),
                                      child: CachedNetworkImage(
                                        imageUrl:
                                            orderDetails.data.order.shop.logo,
                                        height: 24.h,
                                        width: 24.w,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Gap(10.w),
                                  Flexible(
                                    flex: 5,
                                    child: Text(
                                      orderDetails.data.order.shop.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle(context)
                                          .bodyTextSmall
                                          .copyWith(
                                              fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          Flexible(
                            flex: 2,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  color: EcommerceAppColor.carrotOrange,
                                  size: 20.sp,
                                ),
                                Gap(5.w),
                                Text(
                                  orderDetails.data.order.shop.rating
                                      .toString(),
                                  style: AppTextStyle(context)
                                      .bodyTextSmall
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Gap(10.w),
              GestureDetector(
                onTap: () async {
                  final saveUser =
                      await ref.read(hiveServiceProvider).getUserInfo();
                  final shopModel = shop.Shop(
                    id: orderDetails.data.order.shop.id,
                    name: orderDetails.data.order.shop.name,
                    logo: orderDetails.data.order.shop.logo,
                  );

                  ref
                      .read(storeMessageControllerProvider.notifier)
                      .storeMessage(
                        shopId: orderDetails.data.order.shop.id,
                        userId: saveUser!.id!,

                        // productId: productDetails.product.id,
                      );

                  context.nav.pushNamed(
                    Routes.getChatViewRouteName(AppConstants.appServiceName),
                    arguments: shopModel,
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(6.r),
                  decoration: BoxDecoration(
                    color: colors(context).primaryColor!.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: SvgPicture.asset(
                    Assets.svg.message,
                    color: colors(context).primaryColor,
                    // width: 16.w,
                    // height: 16.h,
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBottomNavigationWidget(
      {required BuildContext context,
      required int orderId,
      required String orderCode,
      required String orderStatus}) {
    return Consumer(builder: (context, ref, _) {
      return ValueListenableBuilder(
        valueListenable: Hive.box(AppConstants.userBox).listenable(),
        builder: (context, box, _) {
          bool hasValidEmail = false;
          final userData = box.get(AppConstants.userData);
          
          if (userData != null) {
            final user = User.fromMap(userData.cast<String, dynamic>());
            hasValidEmail = GlobalFunction.isEmailValid(user.email ?? '');
          }

          final bool isPending = orderStatus.toLowerCase() == 'pending';
          final bool canTrack = orderStatus.toLowerCase() != 'delivered' &&
                                orderStatus.toLowerCase() != 'cancelled' &&
                                orderStatus.toLowerCase() != 'expired';
          
          if (!isPending && !hasValidEmail && !canTrack) {
            return const SizedBox.shrink();
          }

          return Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            height: 86.h,
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Row(
              children: [
                if (isPending)
                  Expanded(
                    child: CustomTransparentButton(
                      buttonText: S.of(context).cancelOrder,
                      borderColor: colors(context).accentColor,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => ConfirmationDialog(
                            title: S.of(context).areYouSureWantToCancelOrder,
                            confirmButtonText: S.of(context).confirm,
                            isLoading: ref.watch(orderControllerProvider),
                            onPressed: () {
                              ref
                                  .read(orderControllerProvider.notifier)
                                  .cancelOrder(orderId: orderId)
                                  .then((response) {
                                final data = ref.refresh(
                                    orderDetailsControllerProvider(orderId));
                                debugPrint(data.toString());
                                return context.nav.pop();
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
                
                if (isPending && canTrack) Gap(12.w),

                if (canTrack)
                  Expanded(
                    child: CustomButton(
                      buttonText: 'Track Order',
                      buttonColor: const Color(0xFFFF8322),
                      onPressed: () {
                        final orderDetailsAsync = ref.read(orderDetailsControllerProvider(orderId));
                        orderDetailsAsync.whenData((details) {
                          final o = details.data.order;
                          final orderModel = om.OrderModel(
                            id: o.id,
                            orderCode: o.orderCode,
                            quantity: o.quantity,
                            amount: o.payableAmount,
                            currencySymbol: details.data.order.currencySymbol ?? '₹',
                            orderStatus: o.orderStatus,
                            createdAt: o.createdAt,
                            address: om.Address.fromJson(o.address.toMap()),
                            deliverySlot: o.deliverySlot,
                            trackingOtp: o.trackingOtp,
                            contactNumber: o.contactNumber,
                            products: o.products.map((p) => om.Products.fromJson(p.toJson())).toList(),
                          );
                          context.nav.pushNamed(
                            Routes.getDeliveryTrackingViewRouteName(AppConstants.appServiceName),
                            arguments: orderModel,
                          );
                        });
                      },
                    ),
                  ),

                if ((isPending || canTrack) && hasValidEmail) Gap(12.w),
                
                if (hasValidEmail)
                  (isPending || canTrack)
                      ? GestureDetector(
                          onTap: () {
                            context.nav.pushNamed(
                              Routes.supportView,
                              arguments: [orderId, orderCode],
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(14.r),
                            decoration: BoxDecoration(
                              color: colors(context).primaryColor!.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: colors(context).primaryColor!,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.support_agent,
                              color: colors(context).primaryColor,
                              size: 24.sp,
                            ),
                          ),
                        )
                      : Expanded(
                          child: CustomButton(
                            buttonText: 'Customer Support',
                            buttonColor: colors(context).primaryColor,
                            onPressed: () {
                              context.nav.pushNamed(
                                Routes.supportView,
                                arguments: [orderId, orderCode],
                              );
                            },
                          ),
                        ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildPaymentBottomSheet() {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Consumer(builder: (context, ref, _) {
            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              shrinkWrap: true,
              itemCount: ref
                  .read(masterControllerProvider.notifier)
                  .materModel
                  .data
                  .paymentGateways
                  .length,
              itemBuilder: ((context, index) {
                final paymentGateway = ref
                    .read(masterControllerProvider.notifier)
                    .materModel
                    .data
                    .paymentGateways[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 7.h),
                  child: PaymentCard(
                    paymentGateways: paymentGateway,
                    isActive: ref.watch(selectedPayment) == paymentGateway.name,
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierColor:
                            colors(context).accentColor!.withOpacity(0.8),
                        builder: (_) => LoadingWrapperWidget(
                          isLoading: ref.watch(paymentControllerProvider),
                          child: Container(),
                        ),
                      );
                      ref.read(selectedPayment.notifier).state =
                          paymentGateway.name;

                      ref
                          .read(paymentControllerProvider.notifier)
                          .orderPayment(
                            orderId: widget.orderId,
                            paymentMethod: ref.read(selectedPayment),
                          )
                          .then((paymentUrl) {
                        ref.refresh(selectedPayment.notifier).state;
                        if (paymentUrl != null) {
                          context.nav.pop();
                          context.nav.popAndPushNamed(
                            Routes.webPaymentScreen,
                            arguments: WebPaymentScreenArg(
                              paymentUrl: paymentUrl,
                              orderId: widget.orderId,
                            ),
                          );
                        } else {
                          Navigator.of(context)
                            ..pop()
                            ..pop();
                          
                        }
                      });
                    },
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildToBePaidWidget({
    required PaymentType selectedPaymentType,
    required Function(PaymentType) onPaymentTypeChanged,
    bool isReorder = false, // Add parameter to identify reorder flow
  }) {
    final masterData = ref.watch(masterControllerProvider.notifier).materModel;
    bool isCashonDeliveryEnable = masterData.data.cashOnDelivery;
    // Disable online payment for reorder
    bool isOnlinePaymentEnable = isReorder ? false : masterData.data.onlinePayment;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              child: Row(
                children: [
                  SvgPicture.asset(Assets.svg.receipt),
                  Gap(8.w),
                  Text(
                    S.of(context).toBePaid,
                    style: AppTextStyle(context).subTitle,
                  ),
                ],
              ),
            ),
            Text(
              GlobalFunction.price(
                ref: ref,
                price:
                    ref.read(cartSummeryController)['payableAmount'].toString(),
              ),
              style: AppTextStyle(context).subTitle,
            )
          ],
        ),
        Gap(10.h),
        Row(
          children: [
            if (isCashonDeliveryEnable)
              Flexible(
                flex: 1,
                child: PayCard(
                  isActive: selectedPaymentType == PaymentType.cash,
                  type: S.of(context).cashOnDelivery,
                  image: Assets.png.cash.image(),
                  onTap: () {
                    if (selectedPaymentType != PaymentType.cash) {
                      onPaymentTypeChanged(PaymentType.cash);
                    }
                  },
                ),
              ),
            Gap(10.w),
            if (isOnlinePaymentEnable)
              Flexible(
                flex: 1,
                child: PayCard(
                  isActive: selectedPaymentType == PaymentType.online,
                  type: S.of(context).creditOrDebitCard,
                  image: Assets.png.card.image(),
                  onTap: () {
                    if (selectedPaymentType != PaymentType.online) {
                      onPaymentTypeChanged(PaymentType.online);
                    }
                  },
                ),
              )
          ],
        ),
      ],
    );
  }

  void _showPaymentBottomSheet(BuildContext context, int orderId) {
    showModalBottomSheet(
      // isScrollControlled: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return SizedBox(
            //  height: 400.h,
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildToBePaidWidget(
                            selectedPaymentType: selectedPaymentType,
                            onPaymentTypeChanged: (PaymentType newType) {
                              setModalState(() {
                                selectedPaymentType = newType;
                                debugPrint(
                                    'selectedPaymentType: $selectedPaymentType');
                              });
                            },
                            isReorder: true, // Disable online payment for reorder
                          ),
                          if (selectedPaymentType == PaymentType.online) ...[
                            _buildPaymentMethodsWidget(setModalState)
                            // const CircularProgressIndicator(),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Gap(8.h),
                  isConfirmLoading
                      ? CircularProgressIndicator()
                      : AbsorbPointer(
                          absorbing: selectedPaymentType == PaymentType.none,
                          child: CustomButton(
                            buttonColor: selectedPaymentType == PaymentType.none
                                ? ColorTween(
                                    begin: colors(context).primaryColor,
                                    end: colors(context).light,
                                  ).lerp(0.5)
                                : colors(context).primaryColor,
                            buttonText: S.of(context).placeOrder,
                            onPressed: () {
                            // Validate payment method is selected
                            if (selectedPaymentType == PaymentType.none) {
                              
                              return;
                            }
                            
                            // Validate online payment gateway is selected
                            if (selectedPaymentType == PaymentType.online && 
                                (ref.read(selectedPayment).isEmpty)) {
                              
                              return;
                            }
                            
                            setModalState(() {
                                isConfirmLoading = true;
                              });
                              ref
                                  .read(orderControllerProvider.notifier)
                                  .orderAgain(
                                    orderId: orderId,
                                    paymentMethod: selectedPaymentType ==
                                            PaymentType.online
                                        ? ref.read(selectedPayment)
                                        : selectedPaymentType.name,
                                  )
                                  .then(
                                (response) {
                                  setModalState(() {
                                    isConfirmLoading = false;
                                  });
                                  debugPrint(
                                      "responseSuccess ${response.message}");
                                  debugPrint("🔍 Order Again - isSuccess: ${response.isSuccess}, message: ${response.message}, hasData: ${response.data != null}");
                                  if (response.isSuccess == true) {
                                    ref.invalidate(isProfileVefifySuccess);
                                    ref
                                        .read(cartController.notifier)
                                        .getAllCarts();
                                    ref
                                        .refresh(
                                            selectedTabIndexProvider.notifier)
                                        .state;
                                    ref.invalidate(selectedPayment);
                                    
                                    // Close the bottom sheet modal first
                                    Navigator.of(context).pop();
                                    
                                    // Then show the success dialog in the parent context
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      barrierColor: colors(context)
                                          .accentColor!
                                          .withOpacity(0.8),
                                      builder: (dialogContext) => OrderPlacedDialog(
                                        customButton: response.data == null
                                            ? null
                                            : CustomButton(
                                                buttonText:
                                                    S.of(context).makePayment,
                                                onPressed: () {
                                                  Navigator.of(dialogContext).pop();
                                                  context.nav
                                                   .pushNamedAndRemoveUntil(
                                                    Routes.webPaymentScreen,
                                                    (route) => false,
                                                    arguments:
                                                        WebPaymentScreenArg(
                                                      paymentUrl: response.data,
                                                      orderId: null,
                                                    ),
                                                  );
                                                }),
                                      ),
                                    );
                                  } else {
                                    // Show error message
                                    
                                    // Close modal only on error
                                    if (context.mounted) {
                                      Navigator.of(context).pop();
                                    }
                                  }
                                },
                              ).catchError((error) {
                                // Reset loading state on error
                                setModalState(() {
                                  isConfirmLoading = false;
                                });
                                
                                debugPrint('Order again error: $error');
                              });
                             
                           },
                        ),
                      ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Widget _buildPaymentMethodsWidget(
      void Function(void Function()) setModalState) {
    final selectedPaymentMethod = ref.watch(selectedPayment);
    return SizedBox(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 16.h),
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
                setModalState(() {
                  ref.read(selectedPayment.notifier).state = paymentMethod.name;
                });
              },
              isActive: selectedPaymentMethod == paymentMethod.name,
              paymentGateways: paymentMethod,
            ),
          );
        },
      ),
    );
  }
}
