import 'package:connectivity_wrapper/connectivity_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/firebase_options.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/notification_handler.dart';
import 'package:fishmongers/views/common/splash/layouts/splash_layout.dart';
import 'package:fishmongers/views/common/onboarding/onboarding_view.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Load environment variables
    await dotenv.load(fileName: ".env");
    
    // Only initialize Firebase if not already initialized
    if (Firebase.apps.isEmpty) {
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } catch (e) {
        if (e.toString().contains('duplicate-app')) {
          debugPrint('Firebase already initialized natively: $e');
        } else {
          rethrow;
        }
      }
    }
    await setupFlutterNotifications();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    firebaseMessagingForgroundHandler();
    try {
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint("FCM Token: $fcmToken");
    } catch (e) {
      debugPrint("Error getting FCM token: $e");
    }
    
    await FlutterDownloader.initialize(
      debug: true,
      ignoreSsl: false,
    );

    await Hive.initFlutter();
    await Hive.openBox(AppConstants.appSettingsBox);
    await Hive.openBox(AppConstants.authBox); // ← CRITICAL: Must open authBox so interceptor can access token
    await Hive.openBox(AppConstants.userBox);
    Hive.registerAdapter(HiveCartModelAdapter());

    await Hive.openBox<HiveCartModel>(AppConstants.cartModelBox);
    runApp(const ProviderScope(child: MyApp()));
  } catch (e, stack) {
    debugPrint("Error during initialization: $e");
    debugPrint(stack.toString());
    // Run a simple error app so we don't get a black screen if something failed
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text("Initialization Failed:\n$e", textAlign: TextAlign.center),
        ),
      ),
    ));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Locale resolveLocal({required String langCode}) {
    return Locale(langCode);
  }

  @override
  Widget build(BuildContext context) {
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
              final appName = box.get(AppConstants.appName, defaultValue: 'App');
              return ConnectivityAppWrapper(
                app: MaterialApp(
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
                    return SafeArea(
                      child: child ?? const SizedBox.shrink(),
                    );
                  },
                  // home: OnboardingLayout(),
                ),
              );
            });
      },
    );
  }
}
