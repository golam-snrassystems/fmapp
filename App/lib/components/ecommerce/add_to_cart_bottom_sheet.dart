import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/components/ecommerce/loading_wrapper_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/confirmation_dialog.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/components/ecommerce/custom_transparent_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/cart/add_to_cart_model.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';

import '../../models/eCommerce/product/product_variant.dart';

class AddToCartBottomSheet extends StatelessWidget {
  final ProductVariant variant;
  const AddToCartBottomSheet({
    super.key,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, _) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 18.h,
        ).copyWith(right: 8.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(6.r),
            topRight: Radius.circular(16.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.of(context).select,
                  style:
                      AppTextStyle(context).subTitle.copyWith(fontSize: 20.sp),
                ),
                IconButton(
                  onPressed: () {
                    context.nav.pop();
                  },
                  icon: Icon(
                    Icons.close,
                    size: 24.sp,
                  ),
                )
              ],
            ),
            Gap(6.h),
            _buildProductCard(),
            Gap(3.h),
            Visibility(
              visible: false, // TODO: Add colors and productSizeList to ProductVariant model
              child: _buildAttributeWidget(),
            ),
            Gap(16.h),
            _buildBottomRow(),
          ],
        ),
      );
    });
  }

  Widget _buildProductCard() {
    return Consumer(builder: (context, ref, _) {
      return SizedBox(
        height: 126.h,
        width: double.infinity,
        child: Row(
          children: [
            Flexible(
              flex: 1,
              fit: FlexFit.tight,
              child: CachedNetworkImage(
                imageUrl: variant.thumbnail,
                fit: BoxFit.contain,
              ),
            ),
            Flexible(
              flex: 2,
              fit: FlexFit.tight,
              child: Padding(
                padding: EdgeInsets.all(8.dm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${variant.fullName}\n',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(ContextLess.context)
                          .bodyText
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                    Gap(8.h),
                    if (variant.discountPrice > 0) ...[
                      Text(
                        ref
                                .read(masterControllerProvider.notifier)
                                .materModel
                                .data
                                .currency
                                .symbol +
                            (variant.discountPrice +
                                    ref.watch(selectedColorPriceProvider) +
                                    ref.watch(selectedSizePriceProvider))
                                .toString(),
                        style: AppTextStyle(context)
                            .bodyText
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ] else ...[
                      Text(
                        ref
                                .read(masterControllerProvider.notifier)
                                .materModel
                                .data
                                .currency
                                .symbol +
                            (variant.price +
                                    ref.watch(selectedColorPriceProvider) +
                                    ref.watch(selectedSizePriceProvider))
                                .toString(),
                        style: AppTextStyle(context)
                            .bodyText
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                    if (variant.discountPrice > 0) ...[
                      Text(
                        ref
                                .read(masterControllerProvider.notifier)
                                .materModel
                                .data
                                .currency
                                .symbol +
                            variant.price.toString(),
                        style: AppTextStyle(context).bodyText.copyWith(
                              color: EcommerceAppColor.lightGray,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: EcommerceAppColor.lightGray,
                            ),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAttributeWidget() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: colors(ContextLess.context).accentColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          Visibility(
            visible: false, // TODO: Add colors to ProductVariant model
            child: _buildColorPickerWidget(),
          ),
          Gap(4.h),
          Visibility(
            visible: false, // TODO: Add productSizeList to ProductVariant model
            child: _buildSizePicker(),
          ),
        ],
      ),
    );
  }

  Widget _buildColorPickerWidget() {
    return Consumer(builder: (context, ref, _) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.dm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color: GlobalFunction.getContainerColor(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.of(context).color,
              style: AppTextStyle(context).bodyText.copyWith(fontSize: 16.sp),
            ),
            Gap(8.h),
            Row(
              children: [
                Wrap(
                  alignment: WrapAlignment.start,
                  direction: Axis.horizontal,
                  children: List.generate(
                    0, // TODO: Add colors to ProductVariant model
                    (index) => Padding(
                      padding: EdgeInsets.only(right: 8.w),
                      child: Material(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(5.r),
                          onTap: () {
                            ref.read(selectedProductColorIndex.notifier).state =
                                index;
                            ref
                                .read(selectedColorPriceProvider.notifier)
                                .state = 0.0; // TODO: Add colors to ProductVariant model
                          },
                          child: Container(
                            padding: EdgeInsets.all(8.dm),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5.r),
                              border: Border.all(
                                color: ref.watch(selectedProductColorIndex) ==
                                        index
                                    ? EcommerceAppColor.primary
                                    : colors(context).accentColor!,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '', // TODO: Add colors to ProductVariant model
                                style: AppTextStyle(context).bodyText.copyWith(
                                      color: ref.watch(
                                                  selectedProductColorIndex) ==
                                              index
                                          ? EcommerceAppColor.primary
                                          : EcommerceAppColor.gray,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      );
    });
  }

  Widget _buildSizePicker() {
    return Consumer(builder: (context, ref, _) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.dm),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          color: GlobalFunction.getContainerColor(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.of(context).size,
              style: AppTextStyle(context).bodyText.copyWith(
                    fontSize: 16.sp,
                  ),
            ),
            Gap(10.h),
            Wrap(
              alignment: WrapAlignment.start,
              direction: Axis.horizontal,
              runSpacing: 8.w,
              children: List.generate(
                0, // TODO: Add productSizeList to ProductVariant model
                (index) => Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: Material(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(5.r),
                      onTap: () {
                        ref.read(selectedProductSizeIndex.notifier).state =
                            index;
                        ref.read(selectedSizePriceProvider.notifier).state =
                            0.0; // TODO: Add productSizeList to ProductVariant model
                      },
                      child: IntrinsicWidth(
                        child: Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.r),
                            border: Border.all(
                              color:
                                  ref.watch(selectedProductSizeIndex) == index
                                      ? EcommerceAppColor.primary
                                      : colors(context).accentColor!,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '', // TODO: Add productSizeList to ProductVariant model
                              style: AppTextStyle(context).bodyText.copyWith(
                                    color:
                                        ref.watch(selectedProductSizeIndex) ==
                                                index
                                            ? EcommerceAppColor.primary
                                            : EcommerceAppColor.gray,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      );
    });
  }

  Widget _buildBottomRow() {
    return Consumer(builder: (context, ref, _) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: Row(
          children: [
            Flexible(
              flex: 1,
              child: AbsorbPointer(
                absorbing: variant.quantity == 0,
                child: CustomTransparentButton(
                  borderColor: variant.quantity == 0
                      ? ColorTween(
                          begin: colors(context).primaryColor,
                          end: colors(context).light,
                        ).lerp(0.5)
                      : colors(context).primaryColor,
                  buttonTextColor: variant.quantity == 0
                      ? ColorTween(
                          begin: colors(context).primaryColor,
                          end: colors(context).light,
                        ).lerp(0.5)
                      : colors(context).primaryColor,
                  onTap: () {
                    _onTapCart(variant, false, ref, context).then((value) {
                      // Close bottom sheet after adding to cart
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    });
                  },
                  buttonText: S.of(ContextLess.context).addToCart,
                ),
              ),
            ),
            Gap(16.w),
            Flexible(
              flex: 1,
              child: AbsorbPointer(
                absorbing: variant.quantity == 0,
                child: CustomButton(
                  buttonText: S.of(ContextLess.context).buyNow,
                  buttonColor: variant.quantity == 0
                      ? ColorTween(
                          begin: colors(context).primaryColor,
                          end: colors(context).light,
                        ).lerp(0.5)
                      : colors(context).primaryColor,
                  onPressed: () {
                    _onTapCart(variant, true, ref, context);
                  },
                ),
              ),
            )
          ],
        ),
      );
    });
  }

  Future<void> _onTapCart(ProductVariant variant, bool isBuyNow, WidgetRef ref,
      BuildContext context) async {
    // Guest users can add to cart - it will be stored locally in Hive
    // Logged-in users will sync with the server
    
    final AddToCartModel addToCartModel = AddToCartModel(
      productId: variant.productId,
      productVariantId: variant.id,
      quantity: 1,
      size: null, // TODO: Add productSizeList to ProductVariant model
      color: null, // TODO: Add colors to ProductVariant model
    );

    // User is logged in, add to cart
    await ref
        .read(cartControllerProvider.notifier)
        .addToCart(addToCartModel: addToCartModel);
    if (isBuyNow) {
      context.nav.pop();
      context.nav.pushNamed(
          Routes.getMyCartViewRouteName(
            AppConstants.appServiceName,
          ),
          arguments: [false, isBuyNow]);
    }
  }
}
