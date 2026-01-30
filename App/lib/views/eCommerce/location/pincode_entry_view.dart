import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/services/common/pincode_geocoding_service.dart';

class PincodeEntryView extends StatefulWidget {
  final Function(String address, String area, String pincode, double latitude,
      double longitude) onPincodeSelected;

  const PincodeEntryView({
    super.key,
    required this.onPincodeSelected,
  });

  @override
  State<PincodeEntryView> createState() => _PincodeEntryViewState();
}

class _PincodeEntryViewState extends State<PincodeEntryView> {
  final TextEditingController _pincodeController = TextEditingController();
  final PincodeGeocodingService _geocodingService = PincodeGeocodingService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    // Clear previous error
    setState(() {
      _errorMessage = null;
    });

    final pincode = _pincodeController.text.trim();

    // Validate pincode format
    if (!_geocodingService.isValidPincodeFormat(pincode)) {
      setState(() {
        _errorMessage = 'Please enter a valid 6-digit pincode';
      });
      return;
    }

    // Show loading
    setState(() {
      _isLoading = true;
    });

    try {
      // Geocode the pincode
      final result = await _geocodingService.geocodePincode(pincode);

      final latitude = double.parse(result['latitude']);
      final longitude = double.parse(result['longitude']);
      final address = result['address'] as String;
      final area = result['area'] as String;
      final pincodeValue = result['pincode'] as String;

      if (mounted) {
        // Call the callback with the results
        widget.onPincodeSelected(
            address, area, pincodeValue, latitude, longitude);

        // Close the screen
        Navigator.pop(context, true);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location set to pincode $pincodeValue'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        // Prevent back button from dismissing the screen
        if (didPop) return;
        
        // Show confirmation dialog before allowing user to go back
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Location Required'),
            content: Text('You need to provide a location to continue. Are you sure you want to go back?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Close pincode screen
                },
                child: Text('Go Back'),
              ),
            ],
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Enter Pincode',
            style: AppTextStyle(context).title,
          ),
          backgroundColor: colors(context).primaryColor,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false, // Remove default back button
        ),
        body: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(20.h),
              Icon(
                Icons.pin_drop,
                size: 64.sp,
                color: colors(context).primaryColor,
              ),
              Gap(24.h),
              Text(
                'Enter Your Pincode',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Gap(12.h),
              Text(
                'We\'ll use your pincode to show you nearby shops and products available for delivery.',
                style: AppTextStyle(context).bodyText.copyWith(
                      color: colors(context).bodyTextSmallColor,
                    ),
              ),
              Gap(32.h),
              TextField(
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                enabled: !_isLoading,
                style: AppTextStyle(context).bodyText.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                decoration: InputDecoration(
                  labelText: 'Pincode',
                  hintText: 'Enter 6-digit pincode',
                  prefixIcon: Icon(Icons.location_on),
                  errorText: _errorMessage,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: colors(context).primaryColor!,
                      width: 2,
                    ),
                  ),
                ),
                onSubmitted: (_) => _handleSubmit(),
              ),
              Gap(24.h),
              CustomButton(
                buttonText: _isLoading ? 'Locating...' : 'Confirm',
                onPressed: _isLoading ? null : _handleSubmit,
              ),
              Gap(16.h),
              Center(
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          // Show confirmation dialog before canceling
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Location Required'),
                              content: Text(
                                  'You need to provide a location to continue. Are you sure you want to cancel?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text('No'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context); // Close dialog
                                    Navigator.pop(context); // Close pincode screen
                                  },
                                  child: Text('Yes'),
                                ),
                              ],
                            ),
                          );
                        },
                  child: Text(
                    'Cancel',
                    style: AppTextStyle(context).bodyText.copyWith(
                          color: colors(context).bodyTextSmallColor,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
