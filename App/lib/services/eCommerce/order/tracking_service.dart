import 'dart:convert';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:flutter/foundation.dart';

class TrackingService {
  static final TrackingService _instance = TrackingService._internal();
  factory TrackingService() => _instance;
  TrackingService._internal();

  PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();

  Future<void> initPusher() async {
    try {
      await pusher.init(
        apiKey: "d9516268f53d6d869fe1",
        cluster: "ap2",
        onConnectionStateChange: (currentState, previousState) {
          debugPrint("Pusher Connection State: $currentState");
        },
        onError: (message, code, e) {
          debugPrint("Pusher Error: $message code: $code");
        },
      );
      await pusher.connect();
    } catch (e) {
      debugPrint("Pusher Init Error: $e");
    }
  }

  void subscribeToOrder(String orderId, Function(Map<String, dynamic>) onLocationUpdate) async {
    final channelName = "order-tracking.$orderId";
    
    await pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        if (event.eventName == "location.updated") {
          final data = jsonDecode(event.data);
          onLocationUpdate(Map<String, dynamic>.from(data));
        }
      },
    );
  }

  void unsubscribeFromOrder(String orderId) async {
    await pusher.unsubscribe(channelName: "order-tracking.$orderId");
  }
}
