import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  Future<void> init() async {
    // 1. Handle incoming links when the app is already open (Foreground/Background)
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      debugPrint('Deep Link received: $uri');
      _handleDeepLink(uri);
    }, onError: (err) {
      debugPrint('Deep Link Error: $err');
    });

    // 2. Handle the link that opened the app (Cold Start)
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        debugPrint('Initial Deep Link: $initialUri');
        _handleDeepLink(initialUri);
      }
    } catch (e) {
      debugPrint('Failed to receive initial link: $e');
    }
  }

  void _handleDeepLink(Uri uri) {
    // We are currently supporting https://fishmongers.biz/app
    if (uri.host == 'fishmongers.biz' && uri.path.startsWith('/app')) {
      debugPrint('Valid Deep Link detected for app home.');
      // For now, simply bringing the app to foreground is enough as requested.
      // Flutter handles bringing the app to foreground automatically when an App Link is clicked.
      
      // If special navigation is needed later (e.g. products), it will go here.
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
