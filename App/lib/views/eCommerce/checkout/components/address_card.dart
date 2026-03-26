import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

class AddressCard extends StatefulWidget {
  final AddAddress? address;
  final bool showEditButton;
  final void Function()? onTap;
  final void Function()? editTap;
  final void Function()? onDelete;

  final Color? cardColor;
  final Color? borderColor;
  final bool isSelected;
  final void Function()? onSetDefault;
  final VoidCallback? onAddLocation;

  const AddressCard(
      {super.key,
      required this.address,
      this.showEditButton = false,
      this.onTap,
      this.editTap,
      this.onDelete,
      this.cardColor,
      this.borderColor,
      this.isSelected = false,
      this.onSetDefault,
      this.onAddLocation});

  @override
  State<AddressCard> createState() => _AddressCardState();
}

class _AddressCardState extends State<AddressCard> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
        builder: (context, box, _) {
          final appLocal = box.get(AppConstants.appLocal);
          return Stack(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(10.r),
                onTap: widget.onTap,
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  padding: EdgeInsets.only(
                      top: 14.h,
                      bottom: widget.showEditButton ? 55.h : 14.h,
                      left: 40.w,
                      right: appLocal == 'ar' ? 40.w : 14.w),
                  decoration: ShapeDecoration(
                    color: widget.isSelected
                        ? colors(context).primaryColor?.withOpacity(0.05)
                        : (widget.cardColor ??
                            colors(context)
                                .primaryColor
                                ?.withValues(alpha: 0.1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      side: BorderSide(
                          color: widget.isSelected
                              ? colors(context).primaryColor!
                              : (widget.borderColor ??
                                  colors(context)
                                      .primaryColor!
                                      .withValues(alpha: 0.2)),
                          width: widget.isSelected ? 2 : 1.5),
                    ),
                  ),
                  width: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAddressTagCard(context: context),
                      Gap(10.h),
                      _buildAddressInfoWidget(context: context),
                    ],
                  ),
                ),
              ),
              if (widget.showEditButton)
                Positioned(
                  bottom: 14.h,
                  right: appLocal == 'ar' ? null : 14.w,
                  left: appLocal == 'ar' ? 14.w : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onDelete != null) ...[
                        _buildDeleteButton(context: context),
                        SizedBox(width: 8.w),
                      ],
                      _buildEditButton(context: context),
                    ],
                  ),
                ),
              Positioned(
                top: 16.h,
                left: appLocal == 'ar' ? null : 14.w,
                right: appLocal == 'ar' ? 16.w : null,
                child: Icon(
                  widget.isSelected ? Icons.check_circle : Icons.location_on,
                  color: colors(context).primaryColor,
                  size: 24.sp,
                ),
              ),
              if (widget.isSelected)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: colors(context).primaryColor,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(10.r),
                        bottomLeft: Radius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'SELECTED',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          );
        });
  }

  Widget _buildAddressTagCard({required BuildContext context}) {
    // Hide tag card for pincode-based addresses
    if ((widget.address?.pincode != null &&
            widget.address!.pincode!.isNotEmpty) ||
        (widget.address?.postCode != null &&
            widget.address!.postCode!.isNotEmpty &&
            (widget.address?.addressLine == null ||
                widget.address!.addressLine.isEmpty))) {
      return const SizedBox.shrink();
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: ShapeDecoration(
                    color: isDarkMode() ? Colors.white : Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  child: Text(
                    widget.address!.addressType.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              if (widget.address!.isDefault) ...[
                Gap(8.w),
                Flexible(
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                        color: colors(context).primaryColor?.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(
                            color: colors(context).primaryColor!, width: 0.5)),
                    child: Text(
                      S.of(context).defaultAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 10.sp,
                            color: colors(context).primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                )
              ]
            ],
          ),
        ),

        // Show "Set Default" button if not default
        if (!widget.address!.isDefault && widget.onSetDefault != null)
          Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: InkWell(
              onTap: widget.onSetDefault,
              child: Text(
                'Set as Default',
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: colors(context).primaryColor,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEditButton({required BuildContext context}) {
    return InkWell(
      borderRadius: BorderRadius.circular(30.r),
      onTap: widget.editTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.r),
            side: BorderSide(color: EcommerceAppColor.primary),
          ),
          color: Colors.white,
        ),
        child: Center(
          child: Text(
            S.of(context).edit,
            style: AppTextStyle(context).bodyText.copyWith(
                color: EcommerceAppColor.primary,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton({required BuildContext context}) {
    return InkWell(
      borderRadius: BorderRadius.circular(30.r),
      onTap: widget.onDelete,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: ShapeDecoration(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.r),
            side: BorderSide(color: Colors.red),
          ),
          color: Colors.white,
        ),
        child: Center(
          child: Text(
            'Delete',
            style: AppTextStyle(context).bodyText.copyWith(
                color: Colors.red,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressInfoWidget({required BuildContext context}) {
    // Check if this is a pincode-based location
    // Either it has an explicit pincode, OR it has a postCode but no street address (which happens for stored pincode addresses)
    final bool hasPincode = widget.address?.addressId == null &&
        ((widget.address?.pincode != null &&
                widget.address!.pincode!.isNotEmpty) ||
            (widget.address?.postCode != null &&
                widget.address!.postCode!.isNotEmpty &&
                (widget.address?.addressLine == null ||
                    widget.address!.addressLine.isEmpty)));

    final fullAddress = [
      widget.address?.addressLine,
      widget.address?.flatNo,
      widget.address?.addressLine2,
      widget.address?.area,
      widget.address?.postCode != null ? "-${widget.address!.postCode}" : null
    ].where((element) => element != null && element.isNotEmpty).join(", ");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hasPincode) ...[
          Text(
            widget.address!.name,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: isDarkMode() ? Colors.white : Colors.black),
          ),
          Gap(5.h),
          Text(
            widget.address!.phone,
            style: AppTextStyle(context)
                .bodyTextSmall
                .copyWith(fontSize: 12.sp, fontWeight: FontWeight.w400),
          ),
          Gap(5.h),
        ],
        // Show pincode if available, otherwise show full address
        if (hasPincode)
          Text(
            'Pincode: ${widget.address!.pincode ?? widget.address!.postCode}',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: colors(context).primaryColor,
                ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fullAddress,
                maxLines: isExpanded ? null : 1,
                overflow: isExpanded ? null : TextOverflow.ellipsis,
                style: AppTextStyle(context)
                    .bodyTextSmall
                    .copyWith(fontSize: 12.sp, fontWeight: FontWeight.w400),
              ),
              if (fullAddress.length >
                  40) // Simple length check to show Read More
                InkWell(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(
                      isExpanded ? 'Read Less' : 'Read More',
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: colors(context).primaryColor,
                          ),
                    ),
                  ),
                ),
            ],
          ),
        if (widget.onAddLocation != null) ...[
          Gap(10.h),
          SizedBox(
            height: 35.h,
            child: OutlinedButton(
              onPressed: widget.onAddLocation,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors(context).primaryColor!),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
              ),
              child: Text(
                'Add Location',
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: colors(context).primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
