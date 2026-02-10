import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';

/// Overlay that blocks interaction when no delivery is available to the selected location
/// Shows a message and makes the underlying content non-interactive with reduced opacity
class NoDeliveryOverlay extends StatelessWidget {
  final Widget child;
  final bool showOverlay;
  final String? customMessage;
  final VoidCallback? onChangeLocation;

  const NoDeliveryOverlay({
    super.key,
    required this.child,
    required this.showOverlay,
    this.customMessage,
    this.onChangeLocation,
  });

  @override
  Widget build(BuildContext context) {
    if (!showOverlay) {
      return child;
    }

    return Stack(
      children: [
        // Underlying content with reduced brightness and disabled interaction
        AbsorbPointer(
          absorbing: true, // Blocks all touch events
          child: Opacity(
            opacity: 0.3, // Low brightness/dull effect
            child: child,
          ),
        ),
        
        // Greyish overlay that captures ALL gestures including scrolling
        Positioned.fill(
          child: GestureDetector(
            onVerticalDragUpdate: (_) {}, // Capture vertical scroll gestures
            onHorizontalDragUpdate: (_) {}, // Capture horizontal scroll gestures
            behavior: HitTestBehavior.opaque, // Capture all touch events
            child: Container(
              color: Colors.black.withOpacity(0.5), // Greyish/dark overlay
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon
                    Icon(
                      Icons.location_off_rounded,
                      size: 80.sp,
                      color: Colors.white,
                    ),
                    Gap(24.h),
                    
                    // More apologetic message
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: Text(
                        customMessage ?? 
                        'Sorry, we don\'t deliver to your area yet',
                        textAlign: TextAlign.center,
                        style: AppTextStyle(context).title.copyWith(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                    ),
                    Gap(40.h),
                    
                    // Orange Change Location Button
                    if (onChangeLocation != null)
                      ElevatedButton(
                        onPressed: onChangeLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFFF8C00), // Orange color
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 48.w,
                            vertical: 16.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 4,
                        ),
                        child: Text(
                          'Change Location',
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
