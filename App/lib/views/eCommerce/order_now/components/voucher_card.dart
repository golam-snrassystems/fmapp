import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencySymbol = ref
        .read(masterControllerProvider.notifier)
        .materModel
        .data
        .currency
        .symbol;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFFFFFFFF), const Color(0xFFF1F5F9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Decorative circles for "ticket" look
            Positioned(
              left: -10.w,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Positioned(
              right: -10.w,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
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
                            widget.voucher.freeDelivery &&
                                    widget.voucher.discount == 0
                                ? "FREE DELIVERY"
                                : widget.voucher.discountType != 'Percentage'
                                    ? "$currencySymbol${widget.voucher.discount}"
                                    : "${widget.voucher.discount.toInt()}% OFF",
                            style: AppTextStyle(context).title.copyWith(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? colors(context).primaryColor
                                      : EcommerceAppColor.primary,
                                ),
                          ),
                          if (widget.voucher.freeDelivery &&
                              widget.voucher.discount > 0)
                            Padding(
                              padding: EdgeInsets.only(top: 4.h),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4.r),
                                  border: Border.all(
                                      color: Colors.green.withOpacity(0.3)),
                                ),
                                child: Text(
                                  "+ FREE DELIVERY",
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          Text(
                            S.of(context).minimumSpend +
                                " $currencySymbol${widget.voucher.minOrderAmount}",
                            style: AppTextStyle(context).bodyText.copyWith(
                                  fontSize: 14.sp,
                                  color: isDark ? Colors.white70 : Colors.grey,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Gap(16.h),
                  CustomPaint(
                    size: Size(double.infinity, 1.h),
                    painter: DashedLinePainter(
                      color: isDark ? Colors.white10 : Colors.black12,
                    ),
                  ),
                  Gap(16.h),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              S.of(context).validity.toUpperCase(),
                              style: AppTextStyle(context).bodyText.copyWith(
                                    fontSize: 10.sp,
                                    letterSpacing: 1.2,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black38,
                                  ),
                            ),
                            Text(
                              widget.voucher.validity,
                              style: AppTextStyle(context).bodyText.copyWith(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.white
                                        : EcommerceAppColor.black,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(
                              ClipboardData(text: widget.voucher.code));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  "Coupon code ${widget.voucher.code} copied!"),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                              backgroundColor: EcommerceAppColor.primary,
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.w, vertical: 10.h),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white10 : Colors.black,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            children: [
                              Text(
                                widget.voucher.code,
                                style: AppTextStyle(context).bodyText.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.sp,
                                      letterSpacing: 1.5,
                                    ),
                              ),
                              Gap(8.w),
                              Icon(
                                Icons.copy_rounded,
                                color: Colors.white,
                                size: 16.sp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  final Color color;
  DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startX = 0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
