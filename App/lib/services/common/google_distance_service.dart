import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fishmongers/utils/api_client.dart';

class GoogleDistanceService {
  final ApiClient _apiClient;
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/distancematrix/json';
  
  String get _apiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  GoogleDistanceService(this._apiClient);

  /// Calculate distance between two coordinates using Google Distance Matrix API
  /// Returns distance in kilometers
  Future<double?> calculateDistance({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    try {
      final response = await _apiClient.get(
        _baseUrl,
        query: {
          'origins': '$originLat,$originLng',
          'destinations': '$destLat,$destLng',
          'key': _apiKey,
          'units': 'metric',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data['status'] == 'OK') {
          final rows = data['rows'] as List;
          if (rows.isNotEmpty) {
            final elements = rows[0]['elements'] as List;
            if (elements.isNotEmpty && elements[0]['status'] == 'OK') {
              final distanceInMeters = elements[0]['distance']['value'] as int;
              final distanceInKm = distanceInMeters / 1000.0;
              
              debugPrint('Google Distance API: ${distanceInKm.toStringAsFixed(2)} km');
              return distanceInKm;
            }
          }
        } else {
          debugPrint('Google Distance API error: ${data['status']}');
        }
      }
    } catch (e) {
      debugPrint('Error calculating distance with Google API: $e');
    }
    
    return null;
  }

  /// Calculate distances for multiple destinations from a single origin
  /// Returns a map of destination indices to distances in kilometers
  Future<Map<int, double>> calculateDistanceBatch({
    required double originLat,
    required double originLng,
    required List<Map<String, double>> destinations,
  }) async {
    final Map<int, double> distances = {};
    
    try {
      // Google Distance Matrix API allows up to 25 destinations per request
      const batchSize = 25;
      
      for (int i = 0; i < destinations.length; i += batchSize) {
        final batch = destinations.skip(i).take(batchSize).toList();
        final destinationsParam = batch
            .map((dest) => '${dest['lat']},${dest['lng']}')
            .join('|');

        final response = await _apiClient.get(
          _baseUrl,
          query: {
            'origins': '$originLat,$originLng',
            'destinations': destinationsParam,
            'key': _apiKey,
            'units': 'metric',
          },
        );

        if (response.statusCode == 200) {
          final data = response.data;
          
          if (data['status'] == 'OK') {
            final rows = data['rows'] as List;
            if (rows.isNotEmpty) {
              final elements = rows[0]['elements'] as List;
              
              for (int j = 0; j < elements.length; j++) {
                if (elements[j]['status'] == 'OK') {
                  final distanceInMeters = elements[j]['distance']['value'] as int;
                  final distanceInKm = distanceInMeters / 1000.0;
                  distances[i + j] = distanceInKm;
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error calculating batch distances with Google API: $e');
    }
    
    return distances;
  }
}
