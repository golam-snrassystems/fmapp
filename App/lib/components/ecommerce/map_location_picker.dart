import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';

class MapLocationPicker extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const MapLocationPicker({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  State<MapLocationPicker> createState() => _MapLocationPickerState();
}

class _MapLocationPickerState extends State<MapLocationPicker> {
  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  String _address = 'Tap on map to select location';
  bool _isLoading = false;
  
  // Search related
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _placePredictions = [];
  Timer? _debounce;
  final _uuid = const Uuid();
  String? _sessionToken;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _selectedLocation =
          LatLng(widget.initialLatitude!, widget.initialLongitude!);
      _getAddressFromLatLng(_selectedLocation!);
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location services are disabled')),
          );
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied')),
            );
          }
          setState(() {
            _isLoading = false;
          });
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final location = LatLng(position.latitude, position.longitude);
      setState(() {
        _selectedLocation = location;
        _isLoading = false;
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(location, 16),
      );

      await _getAddressFromLatLng(location);
    } catch (e) {
      debugPrint('Error getting location: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get location: $e')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Placemark? _currentPlacemark;

  Future<void> _getAddressFromLatLng(LatLng location) async {
    String? foundPostalCode;
    String? foundAddress;
    Placemark? bestPlacemark;

    try {
      // 1. Try Native Geocoder first (geocoding package)
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        bestPlacemark = placemarks[0];
        foundPostalCode = bestPlacemark.postalCode;
        foundAddress =
            '${bestPlacemark.street}, ${bestPlacemark.subLocality}, ${bestPlacemark.locality}, ${bestPlacemark.postalCode}';

        if (foundPostalCode != null && foundPostalCode.isNotEmpty) {
          setState(() {
            _currentPlacemark = bestPlacemark;
            _address = foundAddress!;
          });
          // If native geocoder found a postal code, we are good to go
          return;
        }
      }
    } catch (e) {
      debugPrint('Native geocoding error: $e');
    }

    // 2. Fallback: Google Reverse Geocoding API (HTTP Call)
    // This is often more reliable than native geocoders for specific point details
    try {
      final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
      if (apiKey != null) {
        final url =
            'https://maps.googleapis.com/maps/api/geocode/json?latlng=${location.latitude},${location.longitude}&key=$apiKey';
        final response = await Dio().get(url);

        if (response.data['status'] == 'OK' &&
            response.data['results'].isNotEmpty) {
          final result = response.data['results'][0];
          foundAddress = result['formatted_address'];

          final components = result['address_components'] as List;
          String getComponent(String type) {
            final comp = components.firstWhere(
              (c) => (c['types'] as List).contains(type),
              orElse: () => null,
            );
            return comp != null ? comp['long_name'] : '';
          }

          foundPostalCode = getComponent('postal_code');

          bestPlacemark = Placemark(
            name: getComponent('point_of_interest') != ''
                ? getComponent('point_of_interest')
                : getComponent('establishment'),
            street: getComponent('route'),
            subLocality: getComponent('sub_locality'),
            locality: getComponent('locality'),
            postalCode: foundPostalCode,
            administrativeArea: getComponent('administrative_area_level_1'),
            subAdministrativeArea: getComponent('administrative_area_level_2'),
            country: getComponent('country'),
          );

          setState(() {
            _currentPlacemark = bestPlacemark;
            _address = foundAddress!;
          });

          if (foundPostalCode != null && foundPostalCode.isNotEmpty) return;
        }
      }
    } catch (e) {
      debugPrint('Google reverse geocoding error: $e');
    }

    // 3. Last Resort Fallback: Regex extract 6-digit pincode from the address string
    if (foundAddress != null &&
        (foundPostalCode == null || foundPostalCode.isEmpty)) {
      final regex = RegExp(r'\b\d{6}\b');
      final match = regex.firstMatch(foundAddress);
      if (match != null) {
        foundPostalCode = match.group(0);
        // Create/Update placemark with the found code
        bestPlacemark = Placemark(
          name: bestPlacemark?.name,
          street: bestPlacemark?.street,
          isoCountryCode: bestPlacemark?.isoCountryCode,
          country: bestPlacemark?.country,
          postalCode: foundPostalCode,
          administrativeArea: bestPlacemark?.administrativeArea,
          subAdministrativeArea: bestPlacemark?.subAdministrativeArea,
          locality: bestPlacemark?.locality,
          subLocality: bestPlacemark?.subLocality,
          thoroughfare: bestPlacemark?.thoroughfare,
          subThoroughfare: bestPlacemark?.subThoroughfare,
        );

        setState(() {
          _currentPlacemark = bestPlacemark;
        });
      }
    }

    // Final fallback UI sync if everything failed
    if (_currentPlacemark == null && foundAddress == null) {
      setState(() {
        _address =
            'Lat: ${location.latitude.toStringAsFixed(6)}, Long: ${location.longitude.toStringAsFixed(6)}';
      });
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
    });
    _getAddressFromLatLng(location);
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (value.isNotEmpty) {
        _searchPlaces(value);
      } else {
        setState(() {
          _placePredictions = [];
          _isSearching = false;
        });
      }
    });
  }

  Future<void> _searchPlaces(String query) async {
    _sessionToken ??= _uuid.v4();

    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    if (apiKey == null) {
      debugPrint('GOOGLE_MAPS_API_KEY is missing');
      return;
    }

    final url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=$apiKey&sessiontoken=$_sessionToken';

    try {
      final response = await Dio().get(url);
      if (response.data['status'] == 'OK') {
        setState(() {
          _placePredictions = response.data['predictions'];
          _isSearching = true;
        });
      } else {
         debugPrint('Place Search Error: ${response.data['status']}');
      }
    } catch (e) {
      debugPrint('Error searching places: $e');
    }
  }

  Future<void> _getPlaceDetails(String placeId, String mainText) async {
    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    if (apiKey == null) return;

    final url =
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=name,geometry,formatted_address,address_components&key=$apiKey&sessiontoken=$_sessionToken';

    try {
      setState(() => _isLoading = true);
      final response = await Dio().get(url);
      
      if (response.data['status'] == 'OK') {
        final result = response.data['result'];
        final location = result['geometry']['location'];
        final lat = location['lat'];
        final lng = location['lng'];
        final latLng = LatLng(lat, lng);

        _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
        
        setState(() {
          _selectedLocation = latLng;
        });

        // Use reverse geocoding to get more accurate placemark details (specifically postal code)
        // which Google Places details often lacks in its address_components.
        await _getAddressFromLatLng(latLng);
        
        // Use Google's formatted address as the primary display address if it was available
        if (result['formatted_address'] != null) {
          setState(() {
            _address = result['formatted_address'];
          });
        }
        
        setState(() {
          // Clear search
          _searchController.clear();
          _placePredictions = [];
          _isSearching = false;
          _sessionToken = null; // Reset session token
          _isLoading = false;
          
          // Hide keyboard
          FocusScope.of(context).unfocus();
        });
      }
    } catch (e) {
      debugPrint('Error getting place details: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initialCamera = _selectedLocation ??
        const LatLng(22.5726, 88.3639); // Default: Kolkata, India

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
        actions: [
          if (_isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SizedBox(
                  width: 20.w,
                  height: 20.h,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialCamera,
              zoom: 16,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: _onMapTap,
            markers: _selectedLocation != null
                ? {
                    Marker(
                      markerId: const MarkerId('selected'),
                      position: _selectedLocation!,
                      draggable: true,
                      onDragEnd: (newPosition) {
                        setState(() {
                          _selectedLocation = newPosition;
                        });
                        _getAddressFromLatLng(newPosition);
                      },
                    ),
                  }
                : {},
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),
          // Search Bar
          Positioned(
            top: 16.h,
            left: 16.w,
            right: 60.w, // Leave space for current location button
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: TextStyle(fontSize: 16.sp, color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Search location...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(fontSize: 16.sp, color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      suffixIcon: _isSearching
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _placePredictions = [];
                                  _isSearching = false;
                                });
                              },
                            )
                          : const Icon(Icons.search),
                    ),
                  ),
                ),
                if (_placePredictions.isNotEmpty)
                  Container(
                    margin: EdgeInsets.only(top: 8.h),
                    constraints: BoxConstraints(maxHeight: 200.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: _placePredictions.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final prediction = _placePredictions[index];
                        final mainText = prediction['structured_formatting']['main_text'];
                        final secondaryText = prediction['structured_formatting']['secondary_text'];
                        
                        return ListTile(
                          title: Text(mainText, style: AppTextStyle(context).bodyTextSmall.copyWith(fontWeight: FontWeight.bold)),
                          subtitle: Text(secondaryText, style: AppTextStyle(context).bodyTextSmall.copyWith(fontSize: 10.sp)),
                          onTap: () {
                            _getPlaceDetails(prediction['place_id'], mainText);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            top: 16.h,
            right: 16.w,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: _isLoading ? null : _getCurrentLocation,
              child: Icon(
                Icons.my_location,
                color: colors(context).primaryColor,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: colors(context).primaryColor,
                        size: 24.sp,
                      ),
                      Gap(8.w),
                      Expanded(
                        child: Text(
                          'Selected Location',
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                  Gap(8.h),
                  Text(
                    _address,
                    style: AppTextStyle(context).bodyTextSmall,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_selectedLocation != null) ...[
                    Gap(4.h),
                    Text(
                      'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, Long: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            color: colors(context).bodyTextSmallColor,
                            fontSize: 10.sp,
                          ),
                    ),
                  ],
                  Gap(16.h),
                  CustomButton(
                    buttonText: 'Confirm Location',
                    onPressed: _selectedLocation == null
                        ? null
                        : () {
                            final placemark = _currentPlacemark;
                            Navigator.pop(context, {
                              'latitude': _selectedLocation!.latitude,
                              'longitude': _selectedLocation!.longitude,
                              'address': _address,
                              'street': placemark?.street ?? '',
                              'subLocality': placemark?.subLocality ?? '',
                              'locality': placemark?.locality ?? '',
                              'postalCode': placemark?.postalCode ?? '',
                              'subAdministrativeArea':
                                  placemark?.subAdministrativeArea ?? '',
                              'thoroughfare': placemark?.thoroughfare ?? '',
                              'subThoroughfare':
                                  placemark?.subThoroughfare ?? '',
                              'name': placemark?.name ?? '', // Add Name (Area)
                            });
                          },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
