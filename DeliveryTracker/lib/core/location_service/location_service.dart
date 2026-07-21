import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationData {
  final double latitude;
  final double longitude;
  final double accuracy;
  final int timestamp;
  final double speed;
  final double bearing;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
    required this.speed,
    required this.bearing,
  });

  factory LocationData.fromMap(Map<String, dynamic> map) {
    return LocationData(
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      accuracy: map['accuracy']?.toDouble() ?? 0.0,
      timestamp: map['timestamp']?.toInt() ?? 0,
      speed: map['speed']?.toDouble() ?? 0.0,
      bearing: map['bearing']?.toDouble() ?? 0.0,
    );
  }

  @override
  String toString() {
    return 'LocationData(lat: $latitude, lng: $longitude, accuracy: $accuracy)';
  }
}

class LocationServicePlugin extends GetxService {
  static const MethodChannel _methodChannel = MethodChannel(
    'com.fm.lineman/location',
  );
  static const EventChannel _eventChannel = EventChannel(
    'com.fm.lineman/location_events',
  );

  static Stream<LocationData>? _locationStream;
  static StreamController<LocationData>? _locationController;

  final positionStream = Rxn<LocationData>();
  StreamSubscription<LocationData>? _positionStreamSub;

  Future<void> startLocationStream({String? tripOTP}) async {
    if (!await checkPermission()) return;

    log('CALLED', name: 'LOCATION_STREAM');
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    log('SERVICE STATE ${serviceEnabled}', name: 'LOCATION_STREAM');
    if (!serviceEnabled) {
      await _showEnableLocationDialog();
      // Re-check after dialog
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (Get.overlayContext != null) {
        Get.back();
      }
      if (!serviceEnabled) {
        await _showEnableLocationDialog();
      }
    }
    try {
      startLocationService(tripOTP: tripOTP);
      _positionStreamSub?.cancel();
      _positionStreamSub = null;
      _positionStreamSub = locationStream.listen((event) {
        positionStream.value = event;
      });
    } on PlatformException catch (e) {
    } catch (e) {}
    //  Check permissions
  }

  Future<bool> checkPermission() async {
    if (await Permission.locationAlways.isDenied ||
        await Permission.locationAlways.isPermanentlyDenied) {
      // Show permission dialog
      final PermissionStatus? status = await Get.dialog(
        AlertDialog(
          title: const Text('Location Permission Needed'),
          content: const Text(
            'This app needs location access to track your trip progress',
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text('Deny')),
            TextButton(
              onPressed: () async {
                final permissionStatus = await Permission.locationAlways
                    .request();
                Get.back(result: permissionStatus);
              },
              child: const Text('Allow'),
            ),
          ],
        ),
      );
      if (status != null && (status.isDenied || status.isPermanentlyDenied)) {
        final isGrated = await openAppSettings();
        if (!isGrated) {
          checkPermission();
        }
        return isGrated;
      }
    }
    return await Permission.locationAlways.isGranted;
  }

  Future<bool?> _showEnableLocationDialog() async {
    return await Get.dialog(
      AlertDialog(
        title: const Text('Location Services Disabled'),
        content: const Text(
          'Please enable location services to track your trip progress',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final result = await Geolocator.openLocationSettings();
              Get.back(result: result);
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  @override
  void onClose() {
    positionStream.close();
    super.onClose();
  }

  // Get location stream
  static Stream<LocationData> get locationStream {
    if (_locationStream == null) {
      _locationController = StreamController<LocationData>.broadcast();
      _locationStream = _locationController!.stream;

      _eventChannel.receiveBroadcastStream().distinct().listen(
        (dynamic data) {
          try {
            final locationData = LocationData.fromMap(
              Map<String, dynamic>.from(data['data']),
            );
            print('DEBUG: [LOCATION UPDATE FROM NATIVE] $locationData');
            _locationController!.add(locationData);
          } catch (e) {
            print('Error parsing location data: $e');
          }
        },
        onError: (dynamic error) {
          print('Location stream error: $error');
          _locationController!.addError(error);
        },
      );
    }
    return _locationStream!;
  }

  // Start location service
  static Future<bool> startLocationService({String? tripOTP}) async {
    try {
      final isRunning = await isServiceRunning();
      if (isRunning) return true;
      final result = await _methodChannel.invokeMethod('start_sending', {
        'interval': 5000, // in milliseconds
        'trip_otp': tripOTP,
      });
      return result as bool;
    } on PlatformException catch (e) {
      throw Exception('Failed to start location service: ${e.message}');
    }
  }

  static Future<bool> isServiceRunning() async {
    try {
      final result = await _methodChannel.invokeMethod('is_sending_running');
      return result as bool;
    } on PlatformException catch (e) {
      throw Exception('Failed to start location service: ${e.message}');
    }
  }

  // Stop location service
  static Future<bool> stopLocationService() async {
    try {
      final result = await _methodChannel.invokeMethod('stop_sending');
      return result as bool;
    } on PlatformException catch (e) {
      throw Exception('Failed to stop location service: ${e.message}');
    }
  }

  // Get current location (one-time)
  static Future<LocationData> getCurrentLocation() async {
    try {
      final result = await _methodChannel.invokeMethod('getCurrentLocation');
      return LocationData.fromMap(Map<String, dynamic>.from(result));
    } on PlatformException catch (e) {
      throw Exception('Failed to get current location: ${e.message}');
    }
  }

  // Update location settings
  static Future<void> updateLocationSettings({
    int? interval,
    String? priority,
    double? minDistance,
  }) async {
    try {
      final settings = <String, dynamic>{};
      if (interval != null) settings['interval'] = interval;
      if (priority != null) settings['priority'] = priority;
      if (minDistance != null) settings['minDistance'] = minDistance;

      await _methodChannel.invokeMethod('updateLocationSettings', settings);
    } on PlatformException catch (e) {
      throw Exception('Failed to update location settings: ${e.message}');
    }
  }

  // Send command to location service
  static Future<void> sendCommandToService(
    String command, [
    Map<String, dynamic>? params,
  ]) async {
    try {
      await _methodChannel.invokeMethod('sendCommand', {
        'command': command,
        'params': params ?? {},
      });
    } on PlatformException catch (e) {
      throw Exception('Failed to send command: ${e.message}');
    }
  }

  // Dispose resources
  static void dispose() {
    _locationController?.close();
    _locationController = null;
    _locationStream = null;
  }
}
