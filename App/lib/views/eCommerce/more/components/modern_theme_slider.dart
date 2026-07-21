import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';

/// A modern, sliding segmented control for toggling the app theme
class ModernThemeSlider extends ConsumerWidget {
  const ModernThemeSlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder(
      valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
      builder: (context, box, _) {
        final isDark = box.get(AppConstants.isDarkTheme, defaultValue: false) as bool;
        
        return Container(
          height: 48.h,
          decoration: BoxDecoration(
            color: isDark ? Colors.black : Colors.grey[200],
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: isDark ? Colors.grey[800]! : Colors.white,
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              // Sliding highlighted background
              AnimatedAlign(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                alignment: isDark ? Alignment.centerRight : Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: 0.5,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                          blurRadius: 8,
                          spreadRadius: 1,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Option labels (Light / Dark)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (isDark) {
                          ref.read(hiveServiceProvider).setAppTheme(isDarkTheme: false);
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: isDark ? FontWeight.w500 : FontWeight.bold,
                            color: isDark ? Colors.white54 : Colors.black87,
                            fontFamily: 'Roboto', // Assuming default font
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.wb_sunny_rounded,
                                size: 18.sp,
                                color: isDark ? Colors.white54 : Colors.orange[400],
                              ),
                              SizedBox(width: 6.w),
                              const Text('Light'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (!isDark) {
                          ref.read(hiveServiceProvider).setAppTheme(isDarkTheme: true);
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: isDark ? FontWeight.bold : FontWeight.w500,
                            color: isDark ? Colors.white : Colors.black54,
                            fontFamily: 'Roboto', // Assuming default font
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.nightlight_round,
                                size: 18.sp,
                                color: isDark ? Colors.yellow[300] : Colors.black54,
                              ),
                              SizedBox(width: 6.w),
                              const Text('Dark'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
