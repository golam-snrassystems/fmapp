import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/services/eCommerce/delivery_windows/delivery_windows_provider.dart';
import 'package:fishmongers/utils/global_function.dart';

/// Dropdown widget for selecting a delivery window slot in the cart
class DeliveryWindowDropdown extends ConsumerStatefulWidget {
  const DeliveryWindowDropdown({super.key});

  @override
  ConsumerState<DeliveryWindowDropdown> createState() => _DeliveryWindowDropdownState();
}

class _DeliveryWindowDropdownState extends ConsumerState<DeliveryWindowDropdown> {
  bool _hasPreselectRun = false;

  @override
  Widget build(BuildContext context) {
    final windowsAsync = ref.watch(availableDeliveryWindowsProvider);
    final selectedWindow = ref.watch(selectedDeliveryWindowProvider);

    // Preselect the earliest delivery window if none is selected
    windowsAsync.whenData((response) {
      if (!_hasPreselectRun && 
          response != null && 
          response.hasAvailableWindows && 
          selectedWindow == null) {
        _hasPreselectRun = true;
        // Select the first (earliest) available window
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && response.availableWindows.isNotEmpty) {
            ref.read(selectedDeliveryWindowProvider.notifier).state = 
                response.availableWindows.first;
            debugPrint('🕐 Auto-selected earliest delivery window: ${response.availableWindows.first.displayName}');
          }
        });
      }
    });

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
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 20.sp,
                color: colors(context).primaryColor,
              ),
              Gap(8.w),
              Text(
                'Select Delivery Time',
                style: AppTextStyle(context).bodyText.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          Gap(12.h),
          windowsAsync.when(
            data: (response) {
              if (response == null || !response.hasAvailableWindows) {
                return _buildNoWindowsMessage(context);
              }

              final availableSlots = response.availableWindows;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date display
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: colors(context).primaryColor?.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 16.sp,
                          color: colors(context).primaryColor,
                        ),
                        Gap(6.w),
                        Text(
                          response.dateFormatted,
                          style: AppTextStyle(context).bodyTextSmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors(context).primaryColor,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Gap(12.h),

                  // Time Slots Chips
                  Wrap(
                    spacing: 12.w,
                    runSpacing: 12.h,
                    children: availableSlots.map((slot) {
                      final isSelected = selectedWindow?.id == slot.id;
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            ref
                                .read(selectedDeliveryWindowProvider.notifier)
                                .state = slot;
                          },
                          borderRadius: BorderRadius.circular(8.r),
                          child: Container(
                            width: (MediaQuery.of(context).size.width - 64.w) /
                                2, // 2 items per row ensuring spacing
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colors(context)
                                      .primaryColor
                                      ?.withOpacity(0.05)
                                  : GlobalFunction.getContainerColor(),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: isSelected
                                    ? colors(context).primaryColor ??
                                        Colors.blue
                                    : colors(context)
                                            .hintTextColor
                                            ?.withOpacity(0.3) ??
                                        Colors.grey.shade300,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      isSelected
                                          ? Icons.radio_button_checked
                                          : Icons.radio_button_unchecked,
                                      size: 16.sp,
                                      color: isSelected
                                          ? colors(context).primaryColor
                                          : colors(context).hintTextColor,
                                    ),
                                    Gap(4.w),
                                    Expanded(
                                      child: Text(
                                        slot.displayName,
                                        style: AppTextStyle(context)
                                            .bodyTextSmall
                                            .copyWith(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12.sp,
                                              color: isSelected
                                                  ? colors(context).primaryColor
                                                  : colors(context)
                                                      .bodyTextColor,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
            loading: () => _buildLoadingState(context),
            error: (error, stack) =>
                _buildErrorState(context, error.toString()),
          ),
        ],
      ),
    );
  }

  Widget _buildNoWindowsMessage(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 20.sp,
            color: Colors.orange.shade700,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              'No delivery slots available at the moment. Please try again later.',
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    color: Colors.orange.shade700,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 20.w,
          height: 20.h,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: colors(context).primaryColor,
          ),
        ),
        Gap(12.w),
        Text(
          'Loading delivery slots...',
          style: AppTextStyle(context).bodyTextSmall.copyWith(
                color: colors(context).hintTextColor,
              ),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            size: 20.sp,
            color: Colors.red.shade700,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              'Unable to load delivery slots',
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    color: Colors.red.shade700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
