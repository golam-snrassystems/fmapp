import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';

/// Service to handle pincode to coordinates conversion
class PincodeGeocodingService {
  /// Convert pincode to latitude and longitude coordinates
  ///
  /// Returns a map with 'latitude', 'longitude', and 'address' keys
  /// Throws exception if pincode is invalid or geocoding fails
  Future<Map<String, dynamic>> geocodePincode(String pincode) async {
    try {
      // Validate pincode format (basic validation for Indian pincodes - 6 digits)
      if (pincode.trim().isEmpty) {
        throw Exception('Pincode cannot be empty');
      }

      final cleanPincode = pincode.trim();

      // Basic validation for 6 digit pincode
      if (!RegExp(r'^\d{6}$').hasMatch(cleanPincode)) {
        throw Exception(
            'Invalid pincode format. Please enter a 6-digit pincode');
      }

      debugPrint('🔍 Geocoding pincode: $cleanPincode');

      // Use geocoding package to get location from pincode
      // Add "India" to improve accuracy
      final locations = await locationFromAddress('$cleanPincode, India');

      if (locations.isEmpty) {
        throw Exception('Pincode not found. Please check and try again');
      }

      // Use the first result
      final location = locations.first;

      debugPrint(
          '✅ Geocoded pincode $cleanPincode to: lat=${location.latitude}, lng=${location.longitude}');

      // Get address details from coordinates (reverse geocoding)
      String addressLine = 'Pincode: $cleanPincode';
      String area = cleanPincode;

      try {
        final placemarks = await placemarkFromCoordinates(
          location.latitude,
          location.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;

          // Build area from locality with better fallbacks
          area = place.locality ?? 
                 place.subLocality ?? 
                 place.subAdministrativeArea ?? 
                 place.administrativeArea ?? 
                 place.postalCode ?? 
                 cleanPincode;

          // Build address line
          List<String> addressParts = [];
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            addressParts.add(place.subLocality!);
          }
          if (place.locality != null &&
              place.locality!.isNotEmpty &&
              place.locality != place.subLocality) {
            addressParts.add(place.locality!);
          }
          if (place.administrativeArea != null &&
              place.administrativeArea!.isNotEmpty) {
            addressParts.add(place.administrativeArea!);
          }

          if (addressParts.isNotEmpty) {
            addressLine = addressParts.join(', ');
          }

          debugPrint('📍 Address for pincode: $addressLine (Area: $area)');
        }
      } catch (e) {
        debugPrint('⚠️ Could not get address details from coordinates: $e');
        // Continue with basic pincode info
      }

      return {
        'latitude': location.latitude.toString(),
        'longitude': location.longitude.toString(),
        'address': addressLine,
        'area': area,
        'pincode': cleanPincode,
      };
    } catch (e) {
      debugPrint('❌ Pincode geocoding error: $e');
      rethrow;
    }
  }

  /// Validate if a pincode format is correct
  bool isValidPincodeFormat(String pincode) {
    final cleanPincode = pincode.trim();
    return RegExp(r'^\d{6}$').hasMatch(cleanPincode);
  }
}
