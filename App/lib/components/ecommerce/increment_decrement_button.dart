// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/decrement_button.dart';
import 'package:fishmongers/components/ecommerce/increment_button.dart';
import 'package:fishmongers/config/app_text_style.dart';

class IncrementDecrementButton extends StatelessWidget {
  final void Function()? increment;
  final void Function()? decrement;
  final int productQuantity;
  final int? minQuantity;
  final int? maxQuantity;
  const IncrementDecrementButton({
    super.key,
    this.increment,
    this.decrement,
    required this.productQuantity,
    this.minQuantity,
    this.maxQuantity,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAtMaximum = maxQuantity != null && productQuantity >= maxQuantity!;
    
    return Row(
      children: [
        DecrementButton(
          buttonColor: Colors.orange,
          iconColor: Colors.white,
          onTap: decrement,
        ),
        Gap(10.w),
        Text(
          productQuantity.toString(),
          style: AppTextStyle(context)
              .bodyText
              .copyWith(fontWeight: FontWeight.w600),
        ),
        Gap(10.w),
        IncrementButton(
          showPlusIcon: true,
          buttonColor: isAtMaximum ? Colors.blue.shade300 : Colors.orange,
          iconColor: Colors.white,
          onTap: isAtMaximum ? null : increment,
        ),
      ],
    );
  }
}
