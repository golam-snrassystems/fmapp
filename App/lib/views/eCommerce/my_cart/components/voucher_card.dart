import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/voucher/voucher_model.dart';

class VoucherCard extends ConsumerStatefulWidget {
  final VoucherModel voucher;
  const VoucherCard({
    super.key,
    required this.voucher,
  });

  @override
  ConsumerState<VoucherCard> createState() => _VoucherCardState();
}

class _VoucherCardState extends ConsumerState<VoucherCard> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        DottedBorder(
          color: widget.voucher.isCollected ||
                  ref.watch(couponIdsProvider).contains(widget.voucher.id)
              ? Colors.transparent
              : EcommerceAppColor.primary,
          dashPattern: const [5, 4],
          borderType: BorderType.RRect,
          radius: Radius.circular(12.r),
          strokeWidth: 2,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1A365D) // Dark blueish shade for dark mode
                  : const Color(0xFFE0F2FE), // Light sky blue for light mode
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.voucher.discountType != 'Percentage') ...[
                  Text(
                    "${ref.read(masterControllerProvider.notifier).materModel.data.currency.symbol}${widget.voucher.discount}",
                    style: AppTextStyle(context).title.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : EcommerceAppColor.black,
                        ),
                  ),
                ] else ...[
                  Text(
                    "${widget.voucher.discount}%",
                    style: AppTextStyle(context).title.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : EcommerceAppColor.black,
                        ),
                  ),
                ],
                Gap(8.h),
                Text(
                  "${S.of(context).minimumSpend} ${ref.read(masterControllerProvider.notifier).materModel.data.currency.symbol}${widget.voucher.minOrderAmount}",
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontSize: 12.sp,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white70
                            : EcommerceAppColor.gray,
                      ),
                ),
                Gap(8.h),
                Text(
                  '${S.of(context).validity}: ${widget.voucher.validity}',
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontSize: 12.sp,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? EcommerceAppColor
                                .primary // Keeps primary colored validity text
                            : colors(context).primaryColor,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
