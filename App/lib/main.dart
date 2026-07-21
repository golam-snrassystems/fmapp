import 'package:connectivity_wrapper/connectivity_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:upgrader/upgrader.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/image_cache_config.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/firebase_options.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:fishmongers/models/update_policy.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/app_update_service.dart';
import 'package:fishmongers/services/version_check_service.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/notification_handler.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/deep_link_service.dart';
import 'package:fishmongers/views/common/splash/layouts/splash_layout.dart';
import 'package:fishmongers/views/common/onboarding/onboarding_view.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:io';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // 1. Critical parallel initializations (Phase 1)
    // These are essential for the app to even start the first frame correctly
    await Future.wait([
      dotenv.load(fileName: ".env"),
      Hive.initFlutter().then((_) async {
        await Hive.openBox(AppConstants.appSettingsBox);
        await Hive.openBox(AppConstants.authBox);
      }),
      // Only initialize Firebase if not already initialized
      if (Firebase.apps.isEmpty)
        Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).catchError((e) {
          if (e.toString().contains('duplicate-app')) {
            debugPrint('Firebase already initialized natively: $e');
            return Firebase.app(); // Return existing app
          } else {
            throw e;
          }
        }),
    ]);

    // 2. Secondary initializations (Phase 2) - Run asynchronously in background!
    Future.microtask(() async {
      try {
        // Open remaining Hive boxes
        await Hive.openBox(AppConstants.userBox);
        Hive.registerAdapter(HiveCartModelAdapter());
        await Hive.openBox<HiveCartModel>(AppConstants.cartModelBox);

        // Initialize secondary services
        setupFlutterNotifications();
        FlutterDownloader.initialize(debug: false, ignoreSsl: false);
        ImageCacheConfig.initialize();
        DeepLinkService().init();

        // Background Firebase messaging setup
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
        firebaseMessagingForgroundHandler();
        FirebaseMessaging.instance.getToken().then((token) {
          debugPrint("FCM Token: $token");
        }).catchError((e) {
          debugPrint("Error getting FCM token: $e");
          return null;
        });

        // Check backend for update policy
        VersionCheckService()
            .checkBackendPolicy(timeout: const Duration(seconds: 2))
            .then((policy) {
          debugPrint('Update policy loaded: force=${policy.forceUpdate}');
          if (Platform.isAndroid) {
            AppUpdateService().checkForUpdates(
              isFlexible: !policy.forceUpdate,
            );
          }
        }).catchError((e) {
          debugPrint('Using default update policy: $e');
          if (Platform.isAndroid) {
            AppUpdateService().checkForUpdates(
              isFlexible: true,
            );
          }
        });
      } catch (e) {
        debugPrint("Error in background microtask: $e");
      }
    });

    runApp(ProviderScope(child: MyApp(updatePolicy: UpdatePolicy.defaults())));
  } catch (e, stack) {
    debugPrint("Error during initialization: $e");
    debugPrint(stack.toString());
    // Run a simple error app so we don't get a black screen if something failed
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child:
              Text("Initialization Failed:\n$e", textAlign: TextAlign.center),
        ),
      ),
    ));
  }
}

class MyApp extends ConsumerWidget {
  final UpdatePolicy updatePolicy;

  const MyApp({super.key, required this.updatePolicy});

  Locale resolveLocal({required String langCode}) {
    return Locale(langCode);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      useInheritedMediaQuery: false,
      builder: (context, child) {
        return ValueListenableBuilder(
            valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
            builder: (context, box, _) {
              final isDark = box.get(AppConstants.isDarkTheme,
                  defaultValue: false) as bool;
              final primaryColor = box.get(AppConstants.primaryColor);
              if (primaryColor != null) {
                EcommerceAppColor.primary = hexToColor(primaryColor);
              }
              GlobalFunction.changeStatusBarTheme(isDark: isDark);
              final appLocal = box.get(AppConstants.appLocal);
              final appName =
                  box.get(AppConstants.appName, defaultValue: 'App');

              // Platform-specific update handling:
              // - iOS: Use UpgradeAlert (opens App Store)
              // - Android: Use in_app_update (native dialog, handled in main())
              final app = MaterialApp(
                showPerformanceOverlay: false,
                debugShowCheckedModeBanner: false,
                title: appName,
                navigatorKey: GlobalFunction.navigatorKey,
                locale: resolveLocal(langCode: appLocal ?? 'en'),
                localizationsDelegates: const [
                  S.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: S.delegate.supportedLocales,
                theme: getAppTheme(context: context, isDarkTheme: isDark),
                onGenerateRoute: generatedRoutes,
                home: OnboardingView(),
                // Global SafeArea wrapper to prevent content from going under system UI
                builder: (context, child) {
                  return Listener(
                    onPointerDown: (_) {
                      ref
                          .read(globalInteractionSignalProvider.notifier)
                          .state++;
                    },
                    child: SafeArea(
                    child: child ?? const SizedBox.shrink(),
                    ),
                  );
                },
              );

              return ConnectivityAppWrapper(
                app: Platform.isIOS
                    ? UpgradeAlert(
                        upgrader: Upgrader(
                          durationUntilAlertAgain: Duration(days: 3),
                        ),
                        child: app,
                      )
                    : app,
              );
            });
      },
    );
  }
}
