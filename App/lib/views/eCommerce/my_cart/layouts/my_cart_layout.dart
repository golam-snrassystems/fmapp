import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/controllers/common/other_controller.dart';
import 'package:fishmongers/components/ecommerce/loading_wrapper_widget.dart';
import 'package:fishmongers/components/ecommerce/confirmation_dialog.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/message/message_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:fishmongers/models/eCommerce/shop_message_model/shop.dart'
    as shop;
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/auth_modal_helper.dart';
import 'package:fishmongers/views/eCommerce/my_cart/components/cart_product_card.dart';
import 'package:fishmongers/views/eCommerce/my_cart/components/voucher_bottom_sheet.dart';
import 'package:fishmongers/views/eCommerce/my_cart/components/delivery_window_dropdown.dart';

class EcommerceMyCartLayout extends ConsumerStatefulWidget {
  final bool isRoot;
  final bool isBuynow;
  const EcommerceMyCartLayout({
    super.key,
    required this.isRoot,
    this.isBuynow = false,
  });

  @override
  ConsumerState<EcommerceMyCartLayout> createState() =>
      _EcommerceMyCartLayoutState();
}

class _EcommerceMyCartLayoutState extends ConsumerState<EcommerceMyCartLayout> {
  final TextEditingController promoCodeController = TextEditingController();

  bool isCouponApply = false;
  @override
  void initState() {
    init();
    super.initState();
  }

  @override
  void dispose() {
    promoCodeController.dispose();
    super.dispose();
  }

  init() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (ref.watch(cartController).cartItems.isNotEmpty) {
        debugPrint("init: ${ref.watch(cartController).cartItems.length}");
        calculateCartSummery();
      }
    });
  }

  void calculateCartSummery() {
    debugPrint('calculateCartSummery');

    // Always ensure all shop IDs are added before calculating
    // This is crucial since checkboxes are hidden and all shops should be selected
    ref.read(shopIdsProvider.notifier).addAllShopIds();

    // Add a small delay to ensure state is updated
    Future.microtask(() {
      debugPrint(
          "sopids: ${ref.read(shopIdsProvider).toList().toString()} ${promoCodeController.text}}");
      ref.read(cartSummeryController.notifier).calculateCartSummery(
            couponCode: promoCodeController.text,
            shopIds: ref.read(shopIdsProvider).toList(),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return LoadingWrapperWidget(
      isLoading: ref.watch(cartController).isLoading,
      child: Scaffold(
        appBar: ref.watch(cartController).cartItems.isEmpty
            ? null
            : _buildAppBar(context: context, cartItems: [], isRoot: true),
        backgroundColor: colors(context).accentColor,
        body: ref.watch(cartController).cartItems.isEmpty
            ? Center(child: _buildEmptyCartWidget())
            : Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: AnimationLimiter(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: AnimationConfiguration.toStaggeredList(
                          duration: const Duration(milliseconds: 375),
                          childAnimationBuilder: (widget) => SlideAnimation(
                            verticalOffset: 50.h,
                            child: FadeInAnimation(child: widget),
                          ),
                          children: [
                            Gap(6.h),
                            Column(
                              children: List.generate(
                                ref.watch(cartController).cartItems.length,
                                (index) => Padding(
                                  padding: EdgeInsets.only(bottom: 16.h),
                                  child: _buildCartProductList(
                                    cartItem: ref
                                        .watch(cartController)
                                        .cartItems[index],
                                  ),
                                ),
                              ),
                            ),
                            Gap(12.h),
                            const DeliveryWindowDropdown(),
                            Gap(12.h),
                            _buildSummaryWidget(context: context),
                            Gap(12.h),
                             _buildBottomNavigationBar(context: context),
                             Gap(16.h),
                             _buildCartPoliciesWidget(),
                             Gap(MediaQuery.of(context).size.height / 6),
                           ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyCartWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Assets.png.emptyCart.image(width: 200.w),
          Gap(34.h),
          Text(
            S.of(context).yourCartIsEmpty,
            style: AppTextStyle(context)
                .subTitle
                .copyWith(color: EcommerceAppColor.gray),
          ),
          Gap(30.h),
          _buildShoppingButton(),
        ],
      ),
    );
  }

  Widget _buildShoppingButton() {
    return Material(
      borderRadius: BorderRadius.circular(50.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(50.r),
        onTap: () {
          if (widget.isRoot) {
            ref.read(bottomTabControllerProvider).jumpToPage(0);
            ref.read(selectedTabIndexProvider.notifier).state = 0;
          } else {
            context.nav.pushNamedAndRemoveUntil(
                Routes.getCoreRouteName(AppConstants.appServiceName),
                (route) => false);
          }
        },
        child: Container(
          width: double.infinity,
          height: 50.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50.r),
            border: Border.all(color: EcommerceAppColor.blue),
          ),
          child: Center(
            child: Text(
              S.of(context).continueShopping,
              style: AppTextStyle(context)
                  .buttonText
                  .copyWith(color: EcommerceAppColor.blue),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCartProductList({
    required CartItem cartItem,
  }) {
    // Debug: Log delivery window info
    debugPrint(
        '🛒 Building cart for Shop ${cartItem.shopId} (${cartItem.shopName}):');
    debugPrint(
        '   Delivery Window: ${cartItem.deliveryWindow ?? "NULL"} (isEmpty: ${cartItem.deliveryWindow?.isEmpty ?? "N/A"})');
    debugPrint('   Delivery Charge: ${cartItem.deliveryCharge ?? "NULL"}');

    return Container(
      color: GlobalFunction.getContainerColor(),
      padding: EdgeInsets.symmetric(horizontal: 16.w).copyWith(top: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Visibility(
            visible: false, // Hide checkbox for shop selection
            child: Row(
              children: [
                Checkbox(
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  activeColor: colors(context).primaryColor,
                  value: ref.watch(shopIdsProvider).contains(cartItem.shopId),
                  onChanged: (v) {
                    ref
                        .read(shopIdsProvider.notifier)
                        .toggleShopId(cartItem.shopId);
                    ref
                        .read(cartSummeryController.notifier)
                        .calculateCartSummery(
                          couponCode: promoCodeController.text,
                          shopIds: ref.read(shopIdsProvider).toList(),
                        );
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
                Expanded(
                  child: Text(
                    cartItem.shopName,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle(context)
                        .bodyText
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    final saveUser =
                        await ref.read(hiveServiceProvider).getUserInfo();
                    final shopModel = shop.Shop(
                      id: cartItem.shopId,
                      logo: cartItem.shopLogo,
                      name: cartItem.shopName,
                    );

                    ref
                        .read(storeMessageControllerProvider.notifier)
                        .storeMessage(
                          shopId: cartItem.shopId,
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
            ),
          ),

          ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: cartItem.cartProduct.length,
            itemBuilder: (context, index) => CartProductCard(
              product: cartItem.cartProduct[index],
              hasGift: cartItem.hasGift,
              increment: () async {
                await ref.read(cartController.notifier).increment(
                      productId: cartItem.cartProduct[index].id,
                      productVariantId:
                          cartItem.cartProduct[index].productVariantId,
                    );
                calculateCartSummery();
              },
              decrement: () async {
                await ref.read(cartController.notifier).decrement(
                      productId: cartItem.cartProduct[index].id,
                      productVariantId:
                          cartItem.cartProduct[index].productVariantId,
                    );
                calculateCartSummery();
              },
              onRemove: () async {
                // Show confirmation dialog
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Remove Item'),
                    content: Text(
                        'Are you sure you want to remove this item from cart?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child:
                            Text('Remove', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await ref.read(cartController.notifier).removeFromCart(
                        productId: cartItem.cartProduct[index].id,
                        productVariantId:
                            cartItem.cartProduct[index].productVariantId,
                      );
                  calculateCartSummery();
                }
              },
            ),
          ),
          // Store Voucher removed as per user request
          // Visibility(
          //   visible: checkMultivendor(),
          //   child: _buildVoucherWidget(
          //     context: context,
          //     shopId: cartItem.shopId,
          //     shopName: cartItem.shopName,
          //   ),
          // ),
          // Visibility(visible: checkMultivendor(), child: Gap(8.h)),
          Visibility(
            visible: checkMultivendor(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                40,
                (index) => Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  width: 3.w,
                  height: 2.h,
                  color: EcommerceAppColor.lightGray,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildVoucherWidget({
    required BuildContext context,
    required int shopId,
    required String shopName,
  }) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          isScrollControlled: false,
          backgroundColor: GlobalFunction.getContainerColor(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12.r),
              topRight: Radius.circular(12.r),
            ),
          ),
          context: context,
          builder: (context) {
            return VoucherBottomSheet(
              shopId: shopId,
              shopName: shopName,
            );
          },
        );
      },
      child: Row(
        children: [
          SvgPicture.asset(
            Assets.svg.ticket,
            height: 30.h,
            width: 30.w,
          ),
          Gap(10.w),
          Text(
            S.of(context).storeVoucher,
            style: AppTextStyle(context).bodyTextSmall,
          ),
          const Spacer(),
          Icon(
            Icons.arrow_forward_ios,
            size: 18.sp,
            color: colors(context).bodyTextSmallColor,
          )
        ],
      ),
    );
  }

  AppBar _buildAppBar(
      {required BuildContext context,
      required List<HiveCartModel> cartItems,
      required bool isRoot}) {
    return AppBar(
      elevation: 0,
      leading: !isRoot
          ? IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      title: Text(
        S.of(context).myCart,
        style: AppTextStyle(context).appBarText,
      ),
      actions: [
        Visibility(
          visible: false, // Hide "Select All" checkbox
          child: Row(
            children: [
              Text(
                S.of(context).all,
                style: AppTextStyle(context).bodyText.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              Checkbox(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.r),
                ),
                activeColor: colors(context).primaryColor,
                value: ref.watch(shopIdsProvider).length ==
                    ref.watch(cartController).cartItems.length,
                onChanged: (v) {
                  ref.read(shopIdsProvider.notifier).toogleAllShopId();
                  ref.read(cartSummeryController.notifier).calculateCartSummery(
                        couponCode: promoCodeController.text,
                        shopIds: ref.read(shopIdsProvider).toList(),
                      );
                },
              ),
              Gap(8.w)
            ],
          ),
        ),
      ],
    );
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
                    onTap: promoCodeController.text.isEmpty
                        ? null
                        : () {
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
          color: EcommerceAppColor.blue, // Blue border
          width: 1.5,
        ),
        color: colors(context).accentColor, // Fill color
      ),
      child: FormBuilderTextField(
        // readOnly: ref.watch(cartSummeryController)['applyCoupon'],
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

  Widget _buildSummaryWidget({required BuildContext context}) {
    final allVatTaxes = ref.watch(cartSummeryController)['allVatTaxes'] as List;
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
            S.of(context).orderSummary,
            style: AppTextStyle(context).bodyText.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          Gap(8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: ShapeDecoration(
              color: colors(context).accentColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryRow(
                  context: context,
                  title: S.of(context).subTotal,
                  value: ref.watch(cartSummeryController)['totalAmount'],
                ),
                Gap(10.h),
                _buildSummaryRow(
                  context: context,
                  title: S.of(context).discount,
                  value: ref.watch(cartSummeryController)['discount'],
                  isDiscount: true,
                ),
                Gap(10.h),
                _buildSummaryRow(
                  context: context,
                  title: S.of(context).deliveryCharge,
                  value: ref.watch(cartSummeryController)['deliveryCharge'],
                ),
                // Show estimated delivery note for guests
                if (!ref.read(hiveServiceProvider).userIsLoggedIn() &&
                    ref.watch(cartSummeryController)['deliveryCharge'] > 0) ...[
                  Gap(4.h),
                  Padding(
                    padding: EdgeInsets.only(left: 4.w),
                    child: Text(
                      '* Estimated delivery charge',
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 10.sp,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ),
                ],
                Gap(10.h),
                Text(
                  S
                      .of(context)
                      .orderSummary
                      .replaceAll("Order", S.of(context).vatTax),
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Gap(6.h),
                Column(
                    children: List.generate(allVatTaxes.length, (index) {
                  final tax = allVatTaxes[index];
                  return _buildSummaryRow(
                    context: context,
                    title: "${tax['name'] ?? ''} (${tax['percentage']}%)",
                    value: double.parse(tax['amount'].toString()),
                  );
                })),
                Gap(10.h),
                _buildSummaryRow(
                  isPayable: true,
                  context: context,
                  title: S.of(context).totalVatTaxAmount,
                  value: ref.watch(cartSummeryController)['orderTaxAmount'],
                ),
                Gap(10.h),
                const Divider(
                  thickness: 1,
                ),
                Gap(5.h),
                _buildSummaryRow(
                  context: context,
                  title: S.of(context).payableAmount,
                  value: ref.watch(cartSummeryController)['payableAmount'],
                  isPayable: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartPoliciesWidget() {
    return Consumer(
      builder: (context, ref, child) {
        final cartPolicies = ref.watch(cartPoliciesControllerProvider);

        return cartPolicies.when(
          data: (data) {
            if (data.data.content.description.isEmpty) {
              return const SizedBox.shrink();
            }
            return Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: GlobalFunction.getContainerColor(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Text(
                      'Policies',
                      style: AppTextStyle(context).bodyText.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Html(
                    data: data.data.content.description,
                    shrinkWrap: true,
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildSummaryRow({
    required String title,
    required double value,
    required BuildContext context,
    bool isDiscount = false,
    bool isPayable = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyle(context).bodyText.copyWith(
              fontWeight: isPayable ? FontWeight.bold : FontWeight.w500),
        ),
        Text(
          "${isDiscount ? '-' : ''}${GlobalFunction.price(
            ref: ref,
            price: value.toString(),
          )}",
          style: AppTextStyle(context).bodyText.copyWith(
              fontWeight: isPayable ? FontWeight.bold : FontWeight.w500,
              color: isDiscount ? EcommerceAppColor.primary : null),
        ),
      ],
    );
  }

  Widget _buildBottomNavigationBar({required BuildContext context}) {
    return ValueListenableBuilder(
        valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
        builder: (context, box, _) {
          return Container(
              height: 90.h,
              color: Theme.of(context).scaffoldBackgroundColor,
              padding: EdgeInsets.only(
                bottom: 14.h,
                top: 16.h,
              ),
              child: Row(
                children: [
                  Gap(20.w), // Left padding for the text
                  Flexible(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          S.of(context).totalAmount,
                          style: AppTextStyle(context).bodyText,
                        ),
                        Gap(4.h),
                        Text(
                          GlobalFunction.price(
                            ref: ref,
                            price: ref
                                .watch(cartSummeryController)['payableAmount']
                                .toString(),
                          ),
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    flex: 3,
                    child: AbsorbPointer(
                      absorbing: ref.watch(shopIdsProvider).isEmpty,
                      child: CustomButton(
                        buttonText: S.of(context).checkout,
                        onPressed: () {
                          // Check if user is logged in before checkout
                          if (!ref.read(hiveServiceProvider).userIsLoggedIn()) {
                            showDialog(
                              barrierColor: colors(context)
                                  .accentColor!
                                  .withValues(alpha: 0.8),
                              context: context,
                              builder: (_) => ConfirmationDialog(
                                title: 'Login Required',
                                confirmButtonText: S.of(context).login,
                                onPressed: () {
                                  // Close the dialog first
                                  Navigator.of(context).pop();
                                  // Show login modal
                                  AuthModalHelper.showLoginModal(context);
                                },
                              ),
                            );
                            return;
                          }

                          context.nav.pushNamed(
                            Routes.getCheckoutViewRouteName(
                              AppConstants.appServiceName,
                            ),
                            arguments: [
                              double.parse(
                                _getPayableAmount(),
                              ),
                              null, // No coupon from cart
                              null,
                            ],
                          );
                        },
                        buttonColor: ref.watch(shopIdsProvider).isNotEmpty
                            ? colors(context).primaryColor
                            : ColorTween(
                                begin: colors(context).primaryColor,
                                end: colors(context).light,
                              ).lerp(0.5),
                      ),
                    ),
                  ),
                  Gap(10.w), // Right padding for the button
                ],
              ));
        });
  }

  Widget radioWidget({required bool isActive, void Function()? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 18.h,
        width: 18.w,
        padding: EdgeInsets.all(2.sp),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: EcommerceAppColor.primary,
            width: 2.2,
          ),
        ),
        child: isActive
            ? Container(
                height: 8.h,
                width: 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: EcommerceAppColor.primary,
                ),
              )
            : null,
      ),
    );
  }

  Widget get fullWidthPath {
    return DottedBorder(
      customPath: (size) {
        return Path()
          ..moveTo(0, 20)
          ..lineTo(size.width, 20);
      },
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(),
      ),
    );
  }

  String _getPayableAmount() {
    double payableAmount = 0.0;
    payableAmount = ref.watch(subTotalProvider.notifier).getSubTotal() != 0.0
        ? ref.watch(subTotalProvider.notifier).getSubTotal()! +
            ref.watch(subTotalProvider.notifier).getDeliveryCharge()!
        : 0.0;
    return payableAmount.toStringAsFixed(2);
  }

  bool checkMultivendor() {
    return ref
        .read(masterControllerProvider.notifier)
        .materModel
        .data
        .isMultiVendor;
  }
}
