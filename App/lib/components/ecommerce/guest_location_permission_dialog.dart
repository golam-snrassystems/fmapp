import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:fishmongers/views/eCommerce/location/pincode_entry_view.dart';

class GuestLocationPermissionDialog extends StatefulWidget {
  final Function(String address, double latitude, double longitude,
      {String? pincode, String? area}) onLocationSelected;
  final VoidCallback? onDismissed;

  const GuestLocationPermissionDialog({
    super.key,
    required this.onLocationSelected,
    this.onDismissed,
  });

  @override
  State<GuestLocationPermissionDialog> createState() =>
      _GuestLocationPermissionDialogState();
}

class _GuestLocationPermissionDialogState
    extends State<GuestLocationPermissionDialog> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        // Prevent back button from dismissing the dialog
        if (didPop) return;
        
        // Optionally show a message that location is required
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select a location to continue'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on,
                size: 64.sp,
                color: colors(context).primaryColor,
              ),
              Gap(16.h),
              Text(
                'Enable Location',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Gap(12.h),
              Text(
                'We need your location to show you nearby shops and products available for delivery in your area.',
                textAlign: TextAlign.center,
                style: AppTextStyle(context).bodyText.copyWith(
                      color: colors(context).bodyTextSmallColor,
                    ),
              ),
              Gap(24.h),
              CustomButton(
                buttonText: _isLoading ? 'Getting location...' : 'Allow',
                onPressed: _isLoading
                    ? null
                    : () async {
                        setState(() => _isLoading = true);
                        await _getCurrentLocation(context);
                      },
              ),
              Gap(12.h),
              Center(
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          // Navigate to pincode entry screen WITHOUT popping this dialog yet
                          // This ensures the home view's await _checkAndShowLocationDialog() 
                          // continues to wait until the entire flow is complete.
                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PincodeEntryView(
                                onPincodeSelected:
                                    (address, area, pincode, lat, lng) {
                                  // For pincode location, pass the pincode value and area
                                  widget.onLocationSelected(
                                    address, 
                                    lat, 
                                    lng, 
                                    pincode: pincode,
                                    area: area,
                                  );
                                },
                              ),
                            ),
                          );

                          // If pincode was successfully selected and popped the PincodeEntryView with true,
                          // then we pop this dialog as well.
                          if (result == true && context.mounted) {
                            Navigator.pop(context, true);
                          }
                        },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'or use ',
                        style: AppTextStyle(context).bodyText.copyWith(
                              color: colors(context).bodyTextSmallColor,
                              fontSize: 14.sp,
                            ),
                      ),
                      Text(
                        'Pincode',
                        style: AppTextStyle(context).bodyText.copyWith(
                              color: colors(context).primaryColor,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _getCurrentLocation(BuildContext context) async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          setState(() => _isLoading = false);
          _showError(context,
              'Location services are disabled. Please enable them in settings.');
        }
        return;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (context.mounted) {
            setState(() => _isLoading = false);
            _showError(context, 'Location permission denied');
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (context.mounted) {
          setState(() => _isLoading = false);
          _showError(context, 'Location permissions are permanently denied');
        }
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Get address from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (context.mounted) {
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          
          // Extract city/locality from the placemark with better fallbacks
          String city = place.locality ?? 
                        place.subAdministrativeArea ?? 
                        place.administrativeArea ?? 
                        place.subLocality ?? 
                        '';
          
          // If still empty, try postal code or place name as last resort
          if (city.isEmpty) {
            city = place.postalCode ?? place.name ?? '';
          }
          
          // Build a more complete address
          List<String> addressParts = [];
          if (place.street != null && place.street!.isNotEmpty) {
            addressParts.add(place.street!);
          }
          if (city.isNotEmpty) {
            addressParts.add(city);
          }
          if (place.country != null && place.country!.isNotEmpty) {
            addressParts.add(place.country!);
          }
          
          String address = addressParts.join(', ');
          
          // If address is empty, use a fallback
          if (address.isEmpty) {
            address = 'Current Location';
          }

          // Close the dialog
          Navigator.pop(context);

          // Call the callback to save location with city
          widget.onLocationSelected(
            address, 
            position.latitude, 
            position.longitude,
            area: city, // Pass the extracted city as area
          );

          // Show success message with city name if available
          String successMessage = city.isNotEmpty 
              ? 'Location set to $city'
              : 'Location updated successfully';
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(successMessage),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          setState(() => _isLoading = false);
          _showError(context, 'Could not determine address from location');
        }
      }
    } catch (e) {
      if (context.mounted) {
        setState(() => _isLoading = false);
        _showError(context, 'Failed to get location: $e');
      }
    }
  }

  void _showError(BuildContext context, String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
