import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fishmongers/firebase_options.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Only initialize Firebase if not already initialized
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      if (e.toString().contains('duplicate-app')) {
        debugPrint('Firebase already initialized natively: $e');
      } else {
        // If it's another error, we might want to log it but not crash the handler
        debugPrint('Firebase init error in background handler: $e');
      }
    }
  }
  await setupFlutterNotifications();
  showFlutterNotification(message);
  debugPrint('Handling a background message ${message.messageId}');
}

Future<void> firebaseMessagingForgroundHandler() async {
  FirebaseMessaging.onMessage.listen((message) {
    debugPrint(message.data.toString());
    debugPrint(message.data.toString());
    debugPrint(message.toString());
    debugPrint('Handling a ForeGround message ${message.messageId}');
    debugPrint('Handling a ForeGround message ${message.notification}');
    showFlutterNotification(message);
  });

  // Handle notification taps when app is in background/terminated
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('📱 Notification opened app from background');
    debugPrint('Message data: ${message.data}');
    handleMessage(message);
  });

  // Handle notification tap when app was terminated
  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      debugPrint('📱 Notification opened app from terminated state');
      debugPrint('Message data: ${message.data}');
      handleMessage(message);
    }
  });
}

/// Create a [AndroidNotificationChannel] for heads up notifications
late AndroidNotificationChannel channel;

bool isFlutterLocalNotificationsInitialized = false;

Future<void> setupFlutterNotifications() async {
  if (isFlutterLocalNotificationsInitialized) {
    return;
  }
  channel = const AndroidNotificationChannel(
    'high_importance_channel_v2', // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.high,
  );

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  // Create notification channel on Android
  final androidImplementation =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  if (androidImplementation != null) {
    // Request notification permission for Android 13+ (API 33+)
    final bool? permissionGranted =
        await androidImplementation.requestNotificationsPermission();
    debugPrint(
        '🔔 Android notification permission granted: $permissionGranted');

    // Create the notification channel
    await androidImplementation.createNotificationChannel(channel);
    debugPrint('🔔 Notification channel created: ${channel.id}');
  }

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
      ?.requestPermissions(alert: true, badge: true, sound: true);

  const InitializationSettings initializationSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(),
  );
  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveBackgroundNotificationResponse: onDidReceiveLocalNotification,
    onDidReceiveNotificationResponse: onSelectNotification,
  );

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  isFlutterLocalNotificationsInitialized = true;
  debugPrint('🔔 Flutter Local Notifications fully initialized');
}

void showFlutterNotification(RemoteMessage message) {
  RemoteNotification? notification = message.notification;
  AndroidNotification? android = message.notification?.android;
  final AppleNotification? iOS = message.notification?.apple;

  if (notification != null && !kIsWeb) {
    debugPrint('🔔 Showing notification: ${notification.title}');
    debugPrint('🔔 Notification body: ${notification.body}');
    debugPrint('🔔 Message data: ${message.data}');

    try {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel_v2', // Must match channel ID
            'High Importance Notifications', // Hardcoded instead of channel.name
            channelDescription:
                'This channel is used for important notifications.', // Hardcoded
            icon:
                '@mipmap/ic_launcher', // Small icon (will be white silhouette in status bar)
            largeIcon: const DrawableResourceAndroidBitmap(
                '@mipmap/ic_launcher'), // Full-color logo in notification
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            showWhen: true,
            // Professional styling enhancements
            color: const Color(0xFFFF8322), // Your brand orange color
            enableLights: true,
            ledColor: const Color(0xFFFF8322), // LED flash with brand color
            ledOnMs: 1000,
            ledOffMs: 500,
            // Rich text formatting for better readability
            styleInformation: BigTextStyleInformation(
              notification.body ?? '',
              htmlFormatBigText: true,
              contentTitle: notification.title,
              htmlFormatContentTitle: true,
              summaryText: 'Fishmongers', // Your app name
              htmlFormatSummaryText: false,
            ),
            // Better visual presentation
            visibility: NotificationVisibility.public,
            ticker:
                notification.title, // Text shown in status bar on older devices
            autoCancel: true, // Dismiss when tapped
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(
            message.data), // Use JSON encoding so it can be parsed back
      );
      debugPrint('✅ Notification displayed successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error showing notification: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  } else {
    debugPrint('⚠️ Notification is null or running on web - skipping display');
    debugPrint('   notification: $notification, kIsWeb: $kIsWeb');
  }
}

// handle notification navigation
void handleMessage(RemoteMessage? message) {
  if (message == null) return;

  final data = message.data;
  final actionType = data['action_type'] ?? 'none';
  final orderId = data['order_id'];
  final notificationType = data['type'];

  debugPrint(
      'Notification tap - action_type: $actionType, type: $notificationType, order_id: $orderId, data: $data');

  // Handle order notifications
  if (notificationType == 'order' && orderId != null) {
    try {
      final orderIdInt = int.parse(orderId.toString());
      debugPrint('Navigating to order details: $orderIdInt');
      // Navigate to order details page
      ContextLess.context.nav.pushNamed(
        'ecommerce/orderDetailsView',
        arguments: orderIdInt,
      );
      return;
    } catch (e) {
      debugPrint('Error parsing order_id: $e');
    }
  }

  // Handle different action types from notification campaigns
  switch (actionType) {
    case 'dashboard':
      // Navigate to home/dashboard
      ContextLess.context.nav.popUntil((route) => route.isFirst);
      break;

    case 'none':
    default:
      // No specific action, just show the notification
      // Optionally navigate to notifications page or stay on current screen
      break;
  }

  // TODO: Implement other action types based on your app's routing
  // Examples are provided below - uncomment and customize based on your Routes

  /* 
  case 'category':
    final categoryId = data['category_id'];
    if (categoryId != null) {
      ContextLess.navigatorkey.currentState!.pushNamed(
        Routes.categoryPage,
        arguments: {'categoryId': int.parse(categoryId.toString())},
      );
    }
    break;
    
  case 'variant':
    final variantId = data['variant_id'];
    if (variantId != null) {
      ContextLess.navigatorkey.currentState!.pushNamed(
        Routes.productDetailPage,
        arguments: {'variantId': int.parse(variantId.toString())},
      );
    }
    break;
  */
}

// Background notification selection
Future<void> onDidReceiveLocalNotification(
  NotificationResponse notificationResponse,
) async {
  debugPrint('Background notification tapped: ${notificationResponse.payload}');

  // Parse the payload and handle navigation (same as foreground)
  if (notificationResponse.payload != null &&
      notificationResponse.payload!.isNotEmpty) {
    try {
      final Map<String, dynamic> data =
          jsonDecode(notificationResponse.payload!);
      debugPrint('📱 Parsed background notification data: $data');

      final notificationType = data['type'];
      final orderId = data['order_id'];

      if (notificationType == 'order' && orderId != null) {
        try {
          final orderIdInt = int.parse(orderId.toString());
          debugPrint(
              '📦 Navigating to order details from background notification: $orderIdInt');
          ContextLess.context.nav.pushNamed(
            'ecommerce/orderDetailsView',
            arguments: orderIdInt,
          );
          return;
        } catch (e) {
          debugPrint('Error parsing order_id: $e');
        }
      }
    } catch (e) {
      debugPrint('Error parsing background notification payload: $e');
      // Fallback to initial message for terminated state
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      handleMessage(initialMessage);
    }
  } else {
    // Fallback to initial message for terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    handleMessage(initialMessage);
  }
}

// Foreground notification selection
Future<void> onSelectNotification(
  NotificationResponse notificationResponse,
) async {
  debugPrint('Notification tapped: ${notificationResponse.payload}');

  // Parse the payload and handle navigation
  if (notificationResponse.payload != null &&
      notificationResponse.payload!.isNotEmpty) {
    try {
      // Parse the JSON payload
      final Map<String, dynamic> data =
          jsonDecode(notificationResponse.payload!);
      debugPrint('📱 Parsed notification data: $data');

      final notificationType = data['type'];
      final orderId = data['order_id'];

      // Handle order notifications
      if (notificationType == 'order' && orderId != null) {
        try {
          final orderIdInt = int.parse(orderId.toString());
          debugPrint(
              '📦 Navigating to order details from notification tap: $orderIdInt');
          ContextLess.context.nav.pushNamed(
            'ecommerce/orderDetailsView',
            arguments: orderIdInt,
          );
          return;
        } catch (e) {
          debugPrint('Error parsing order_id: $e');
        }
      }

      // Handle other action types
      final actionType = data['action_type'] ?? 'none';
      switch (actionType) {
        case 'dashboard':
          ContextLess.context.nav.popUntil((route) => route.isFirst);
          break;
        default:
          break;
      }
    } catch (e) {
      debugPrint('Error parsing notification payload: $e');
    }
  }
}

// Initialize the [FlutterLocalNotificationsPlugin] package.
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
