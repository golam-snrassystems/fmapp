import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapDirectionsService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/directions/json';
  
  // Static Cache to persist across screens
  static final Map<String, Map<String, dynamic>> _cache = {};
  static final Map<String, DateTime> _cacheTime = {};
  static const _cacheTTL = Duration(minutes: 60);

  Future<Map<String, dynamic>?> getDirections({
    required LatLng origin,
    required LatLng destination,
  }) async {
    final cacheKey = '${origin.latitude},${origin.longitude}_${destination.latitude},${destination.longitude}';

    // Check Cache
    if (_cache.containsKey(cacheKey)) {
      final cacheTime = _cacheTime[cacheKey];
      if (cacheTime != null && DateTime.now().difference(cacheTime) < _cacheTTL) {
        debugPrint('Using cached Map Directions for: $cacheKey');
        return _cache[cacheKey];
      }
    }

    try {
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      if (apiKey == null) {
        debugPrint('Error: GOOGLE_MAPS_API_KEY not found in .env');
        return null;
      }

      final response = await Dio().get(_baseUrl, queryParameters: {
        'origin': '${origin.latitude},${origin.longitude}',
        'destination': '${destination.latitude},${destination.longitude}',
        'key': apiKey,
      });

      if (response.statusCode == 200 && response.data['status'] == 'OK') {
        final route = response.data['routes'][0];
        final leg = route['legs'][0];
        
        final polylinePoints = _decodePolyline(route['overview_polyline']['points']);
        
        final result = {
          'polyline_points': polylinePoints,
          'distance': leg['distance']['text'],
          'duration': leg['duration']['text'],
          'bounds': _getBounds(route['bounds']),
        };

        // Update Cache
        _cache[cacheKey] = result;
        _cacheTime[cacheKey] = DateTime.now();

        return result;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching directions: $e');
      return null;
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      polyline.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return polyline;
  }

  LatLngBounds _getBounds(Map<String, dynamic> bounds) {
    return LatLngBounds(
      southwest: LatLng(bounds['southwest']['lat'], bounds['southwest']['lng']),
      northeast: LatLng(bounds['northeast']['lat'], bounds['northeast']['lng']),
    );
  }
}
