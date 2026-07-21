import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';

class MyOrderCard extends StatelessWidget {
  final OrderModel order;
  const MyOrderCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Container(
        decoration: BoxDecoration(
          color: GlobalFunction.getContainerColor(),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16.r),
            onTap: () {
              context.nav.pushNamed(
                Routes.getOrderDetailsViewRouteName(AppConstants.appServiceName),
                arguments: order.id,
              );
            },
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.of(context).orderId,
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  color: colors(context).bodyTextSmallColor?.withOpacity(0.6),
                                  fontSize: 10.sp,
                                ),
                          ),
                          Text(
                            order.orderCode,
                            style: AppTextStyle(context).bodyText.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                ),
                          ),
                        ],
                      ),
                      GlobalFunction.getStatusWidget(
                        context: context,
                        status: order.orderStatus.toLowerCase(),
                      ),
                    ],
                  ),
                  Gap(12.h),
                  const Divider(height: 1, thickness: 0.5),
                  Gap(12.h),
                  Row(
                    children: [
                      _buildInfoItem(
                        context,
                        S.of(context).date,
                        DateFormat('MMM d, yyyy').format(DateTime.parse(order.createdAt)),
                        Icons.calendar_today_outlined,
                      ),
                      const Spacer(),
                      _buildInfoItem(
                        context,
                        S.of(context).amount,
                        order.amount.toString(),
                        Icons.payments_outlined,
                        isAmount: true,
                      ),
                    ],
                  ),
                  Gap(12.h),
                  _buildItemsSection(context),
                  Gap(12.h),
                  _buildAddressSection(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemsSection(BuildContext context) {
    if (order.products == null || order.products!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Items",
          style: AppTextStyle(context).bodyTextSmall.copyWith(
                fontSize: 10.sp,
                color: colors(context).bodyTextSmallColor?.withOpacity(0.6),
              ),
        ),
        Gap(6.h),
        SizedBox(
          height: 36.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: order.products!.length,
            itemBuilder: (context, index) {
              final product = order.products![index];
              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: Container(
                  width: 36.w,
                  height: 36.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: colors(context).accentColor!.withOpacity(0.5),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CachedNetworkImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: colors(context).accentColor,
                      ),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    bool isAmount = false,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.r),
          decoration: BoxDecoration(
            color: colors(context).primaryColor?.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            size: 14.sp,
            color: colors(context).primaryColor,
          ),
        ),
        Gap(8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontSize: 10.sp,
                    color: colors(context).bodyTextSmallColor?.withOpacity(0.6),
                  ),
            ),
            Consumer(builder: (context, ref, _) {
              return Text(
                isAmount ? GlobalFunction.price(ref: ref, price: value) : value,
                style: AppTextStyle(context).bodyText.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                    ),
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors(context).accentColor?.withOpacity(0.4),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 16.sp,
            color: colors(context).bodyTextSmallColor?.withOpacity(0.7),
          ),
          Gap(6.w),
          Expanded(
            child: Text(
              GlobalFunction.formatDeliveryAddress(
                context: context,
                address: order.address,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontSize: 11.sp,
                    color: colors(context).bodyTextSmallColor?.withOpacity(0.8),
                  ),
            ),
          )
        ],
      ),
    );
  }
}
