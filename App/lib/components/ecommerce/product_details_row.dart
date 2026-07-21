import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_color.dart';

class ProductDetailsRow extends StatelessWidget {
  final String? weight;
  final String? pieces;
  final String? serves;

  const ProductDetailsRow({
    super.key,
    this.weight,
    this.pieces,
    this.serves,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> details = [];

    if (weight != null && weight!.isNotEmpty) {
      details.add(_buildDetailItem(context, Icons.scale_outlined, weight!));
    }
    if (pieces != null && pieces!.isNotEmpty) {
      details.add(_buildDetailItem(context, Icons.shopping_bag_outlined, pieces!));
    }
    if (serves != null && serves!.isNotEmpty) {
      details.add(_buildDetailItem(context, Icons.people_outline, serves!));
    }

    if (details.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.symmetric(vertical: 5.h),
      child: Wrap(
        spacing: 10.w,
        runSpacing: 5.h,
        children: details,
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14.sp,
          color: EcommerceAppColor.primary.withOpacity(0.7),
        ),
        SizedBox(width: 5.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 12.sp,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
