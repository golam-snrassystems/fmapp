import 'package:connectivity_wrapper/connectivity_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/components/ecommerce/offline.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/notification_handler.dart';
import 'package:fishmongers/views/common/onboarding/onboarding_view.dart';

class SplashLayout extends ConsumerStatefulWidget {
  const SplashLayout({super.key});

  @override
  ConsumerState<SplashLayout> createState() => _SplashLayoutState();
}

class _SplashLayoutState extends ConsumerState<SplashLayout> {
  bool _hasNavigated = false;
  
  @override
  void initState() {
    super.initState();
    debugPrint('🚀 SPLASH: initState called');
    
    // Check connectivity immediately, then also listen for changes
    _checkConnectivityAndNavigate();
    
    ConnectivityWrapper.instance.onStatusChange.listen((event) {
      debugPrint('🌐 Connectivity changed: $event');
      if (event == ConnectivityStatus.CONNECTED && !_hasNavigated) {
        _loadDataAndNavigate();
      }
    });
  }
  
  Future<void> _checkConnectivityAndNavigate() async {
    // Small delay to let the widget fully mount
    await Future.delayed(const Duration(milliseconds: 500));
    
    final isConnected = await ConnectivityWrapper.instance.isConnected;
    debugPrint('🌐 Initial connectivity check: $isConnected');
    
    if (isConnected && !_hasNavigated) {
      _loadDataAndNavigate();
    }
  }
  
  @override
  void dispose() {
    debugPrint('🚀 SPLASH: dispose called, _hasNavigated=$_hasNavigated');
    super.dispose();
  }
  
  void _loadDataAndNavigate() {
    if (_hasNavigated) {
      debugPrint('⚠️ SPLASH: Already navigated, skipping');
      return;
    }
    if (!mounted) {
      debugPrint('⚠️ SPLASH: Widget not mounted, cannot load data');
      return;
    }
    _hasNavigated = true; // Set flag immediately to prevent duplicate calls
    
    debugPrint('📡 SPLASH: Loading master data...');
    ref
            .read(masterControllerProvider.notifier)
            .getMasterData()
            .then((response) => {
                  if (response?.data.themeColors.primaryColor != null)
                    {
                      ref.read(hiveServiceProvider).setPrimaryColor(
                          color: response!.data.themeColors.primaryColor),
                    },
                  if (response?.data.appLogo != null)
                    {
                      ref
                          .read(hiveServiceProvider)
                          .setAppLogo(logo: response!.data.appLogo)
                    },
                  if (response?.data.appName != null)
                    {
                      ref
                          .read(hiveServiceProvider)
                          .setAppName(name: response!.data.appName),
                    },
                  if (response?.data.splashLogo != null)
                    {
                      ref
                          .read(hiveServiceProvider)
                          .setSplashLogo(splashLogo: response!.data.splashLogo),
                    }
                });
        Future.wait([
          ref.read(hiveServiceProvider).loadTokenAndUser(),
        ]).then((data) async {
          debugPrint('✅ Future.wait completed successfully');
          final firstOpenStatus = data.first![0];
          final authToken = data.first![1];
          final user = data.first![2];
          
          debugPrint('🚀 Splash Navigation Decision:');
          debugPrint('   firstOpenStatus: $firstOpenStatus (type: ${firstOpenStatus.runtimeType})');
          debugPrint('   authToken: ${authToken != null ? "present" : "null"}');
          debugPrint('   user: ${user != null ? "present" : "null"}');
          debugPrint('   mounted: $mounted');
          
          // Add minimal delay to show splash screen briefly
          await Future.delayed(const Duration(milliseconds: 1500));
          
          debugPrint('⏰ Delay completed, ready to navigate');
          debugPrint('   mounted after delay: $mounted');
          
          if (!mounted) {
            debugPrint('⚠️ SPLASH: Widget not mounted after delay, skipping navigation');
            return;
          }
          
          // Check conditions explicitly
          // Show onboarding if user is not logged in, regardless of whether it's the first open
          final shouldShowOnboarding = (authToken == null || user == null);
          final isAuthenticated = (authToken != null) && (user != null);
          debugPrint('   shouldShowOnboarding: $shouldShowOnboarding');
          debugPrint('   isAuthenticated: $isAuthenticated');
          
          if (shouldShowOnboarding) {
            debugPrint('   → Going to ONBOARDING');
            if (!mounted) {
              debugPrint('   ⚠️ Lost mounted state, aborting navigation');
              return;
            }
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: ((context, animation, secondaryAnimation) =>
                    const OnboardingView()),
                transitionDuration: const Duration(milliseconds: 600),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(
                    opacity: animation,
                    child: child,
                  );
                },
              ),
            );
            debugPrint('   ✅ Onboarding navigation initiated');
          } else if (isAuthenticated) {
            debugPrint('   → Going to HOME (authenticated)');
            if (!mounted) return;
            ref.read(apiClientProvider).updateToken(token: authToken!);
            context.nav.pushNamedAndRemoveUntil(
              Routes.getCoreRouteName(AppConstants.appServiceName),
              (route) => false,
            );
            
            // Handle any pending notification after navigation is complete
            Future.delayed(const Duration(milliseconds: 800), () {
              handlePendingNotification();
            });
          } else {
            debugPrint('   → Going to HOME (returning user, no auth)');
            if (!mounted) return;
            context.nav.pushNamedAndRemoveUntil(
              Routes.getCoreRouteName(AppConstants.appServiceName),
              (route) => false,
            );
            
            // Handle any pending notification after navigation is complete
            Future.delayed(const Duration(milliseconds: 800), () {
              handlePendingNotification();
            });
          }
        }).catchError((error, stackTrace) {
          debugPrint('❌ ERROR in Future.wait: $error');
          debugPrint('Stack trace: $stackTrace');
          // Navigate to home as fallback
          if (mounted) {
            context.nav.pushNamedAndRemoveUntil(
              Routes.getCoreRouteName(AppConstants.appServiceName),
              (route) => false,
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return ConnectivityWidgetWrapper(
      offlineWidget: const OfflineScreen(),
      child: Scaffold(
        body: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                flex: 1,
                child: Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Container(
                      height: 100.r,
                      width: 100.r,
                      color: GlobalFunction.getContainerColor(),
                    ).animate(delay: 1500.ms).moveX(duration: 500.ms, begin: 0.0, end: -200.0)
                  ],
                ),
              ),
              Gap(12.w),
              Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ValueListenableBuilder(
                          valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
                          builder: (context, settingsBox, _) {
                            // final String? splashLogo = settingsBox.get(
                            //   AppConstants.splashLogo,
                            // );
                            // if (splashLogo != null) {
                            //   log("------------------------->> url: $splashLogo");
                            //   return CachedNetworkImage(
                            //     imageUrl: splashLogo,
                            //     height: 100.h,
                            //     width: 200.w,
                            //   );
                            // }
                            return Assets.png.splashLogo.image(height: 100.h, width: 200.w);
                          })
                    ],
                  ),
                  Container(
                    color: GlobalFunction.getContainerColor(),
                    height: 100.r,
                    width: 280.r,
                  )
                      .animate(delay: 1000.ms)
                      .moveX(duration: 500.ms, begin: 0.0, end: 280.0)
                      .callback(callback: (value) {})
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color hexToColor(String hexString) {
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}
