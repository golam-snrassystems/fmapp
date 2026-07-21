// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/components/ecommerce/custom_text_field.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';

class UberStyleAddressModal extends ConsumerStatefulWidget {
  final AddAddress? address;
  const UberStyleAddressModal({
    super.key,
    required this.address,
  });

  @override
  ConsumerState<UberStyleAddressModal> createState() =>
      _UberStyleAddressModalState();
}

class _UberStyleAddressModalState extends ConsumerState<UberStyleAddressModal> {
  final GlobalKey<FormBuilderState> _formkey = GlobalKey<FormBuilderState>();

  // Controllers
  final TextEditingController nameControler = TextEditingController();
  final TextEditingController phoneNumController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController flatNumController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController addressLine1Controller = TextEditingController();
  final TextEditingController addressLine2Controller = TextEditingController();

  // Map related
  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  String? latitude;
  String? longitude;

  // Track the source of the selected location
  bool _isUsingCurrentLocation = false;
  String _selectedLocationSource = 'Unknown';
  bool _isManualAddressEntry = false;
  bool _isLoadingLocation = false;

  // Address form related
  int activeIndex = 0;
  List<String> addressTags = ['Home', 'Office', 'other'];
  String addressTag = '';
  bool isDefaultAddress = false;

  // Bottom sheet controller
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  // Search related
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<dynamic> _searchSuggestions = [];
  bool _isSearching = false;
  Timer? _debounceTimer;
  bool _showSuggestions = false;

  // Google Maps API Key - loaded from .env file
  String get _googleApiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  @override
  void initState() {
    super.initState();

    // Listen to search changes
    _searchController.addListener(_onSearchChanged);

    // Listen to address field changes to detect manual entry
    areaController.addListener(_onManualEntry);
    flatNumController.addListener(_onManualEntry);
    postalCodeController.addListener(_onManualEntry);
    addressLine1Controller.addListener(_onManualEntry);
    addressLine2Controller.addListener(_onManualEntry);

    if (widget.address != null) {
      nameControler.text = widget.address!.name;
      phoneNumController.text = widget.address!.phone;
      areaController.text = widget.address!.area ?? '';
      flatNumController.text = widget.address!.flatNo ?? '';
      postalCodeController.text = widget.address!.postCode ?? '';
      addressLine1Controller.text = widget.address!.addressLine;
      addressLine2Controller.text = widget.address!.addressLine2 ?? '';
      addressTag = widget.address!.addressType;
      isDefaultAddress = widget.address!.isDefault;
      activeIndex = addressTags.indexOf(widget.address!.addressType);
      latitude = widget.address!.latitude;
      longitude = widget.address!.longitude;

      if (latitude != null &&
          latitude!.isNotEmpty &&
          longitude != null &&
          longitude!.isNotEmpty) {
        try {
          _selectedLocation = LatLng(
            double.parse(latitude!),
            double.parse(longitude!),
          );
          _selectedLocationSource = 'Saved Address';
          _isUsingCurrentLocation = false;
          debugPrint(
              '📍 Initialized with saved coordinates: $latitude, $longitude');
          _getAddressFromLatLng(_selectedLocation!);
        } catch (e) {
          debugPrint('⚠️ Error parsing saved coordinates: $e');
          _selectedLocation = null;
          _selectedLocationSource = 'Error';
          // If parsing fails, fall back to current location
          _getCurrentLocation();
        }
      } else {
        debugPrint('ℹ️ Saved address has no coordinates. Fetching current...');
        _getCurrentLocation();
      }
    } else {
      addressTag = addressTags.first;
      _getCurrentLocation();
      _preFillUserData();
    }
  }

  Future<void> _preFillUserData() async {
    try {
      final user = await ref.read(hiveServiceProvider).getUserInfo();
      if (user != null) {
        if (nameControler.text.isEmpty && user.name != null) {
          nameControler.text = user.name!;
        }
        if (phoneNumController.text.isEmpty && user.phone != null) {
          phoneNumController.text = user.phone!;
        }
      }
    } catch (e) {
      debugPrint('Error pre-filling user data: $e');
    }
  }

  @override
  void dispose() {
    nameControler.dispose();
    phoneNumController.dispose();
    areaController.dispose();
    flatNumController.dispose();
    postalCodeController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    _mapController?.dispose();
    _sheetController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onManualEntry() {
    if (!_isManualAddressEntry) {
      setState(() {
        _isManualAddressEntry = true;
      });
      debugPrint('✍️ Manual address entry detected');
    }
  }

  void _onSearchChanged() {
    // Debounce search
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchPlaces(_searchController.text);
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoadingLocation = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoadingLocation = false;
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
        latitude = position.latitude.toString();
        longitude = position.longitude.toString();
        _isUsingCurrentLocation = true;
        _isManualAddressEntry = false;
        _selectedLocationSource = 'GPS (Current Location)';
        _isLoadingLocation = false;
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(location, 16),
      );

      await _getAddressFromLatLng(location);
    } catch (e) {
      debugPrint('Error getting location: $e');
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _getAddressFromLatLng(LatLng location,
      {bool forceUpdate = false}) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        // Temp storage to check if we should suppress the manual entry trigger during auto-fill
        final oldArea = areaController.text;
        final oldPostal = postalCodeController.text;
        final oldLine1 = addressLine1Controller.text;

        setState(() {
          // Auto-fill address fields from geocoded location
          final String street = place.street ?? '';
          final String subLocality = place.subLocality ?? '';
          final String locality = place.locality ?? '';
          final String postalCode = place.postalCode ?? '';
          final String subThoroughfare = place.subThoroughfare ?? '';
          final String thoroughfare = place.thoroughfare ?? '';

          // Update area with subLocality or locality
          if (forceUpdate || areaController.text.isEmpty) {
            areaController.text =
                subLocality.isNotEmpty ? subLocality : locality;
          }

          // Update postal code
          if (forceUpdate ||
              (postalCodeController.text.isEmpty && postalCode.isNotEmpty)) {
            postalCodeController.text = postalCode;
          }

          // Update address line 1 with street address
          if (forceUpdate || addressLine1Controller.text.isEmpty) {
            final addressLine1Parts = <String>[];
            if (subThoroughfare.isNotEmpty)
              addressLine1Parts.add(subThoroughfare);
            if (thoroughfare.isNotEmpty) addressLine1Parts.add(thoroughfare);
            if (street.isNotEmpty && addressLine1Parts.isEmpty) {
              addressLine1Parts.add(street);
            }

            if (addressLine1Parts.isNotEmpty) {
              addressLine1Controller.text = addressLine1Parts.join(', ');
            }
          }

          // Update address line 2
          if (forceUpdate || addressLine2Controller.text.isEmpty) {
            addressLine2Controller.text = '';
          }
        });

        // Notify FormBuilder of manual changes to ensure validation state is updated
        Future.microtask(() {
          _formkey.currentState?.fields[S.of(context).area]
              ?.didChange(areaController.text);
          _formkey.currentState?.fields[S.of(context).postalCode]
              ?.didChange(postalCodeController.text);
          _formkey.currentState?.fields[S.of(context).addressLine1]
              ?.didChange(addressLine1Controller.text);
          _formkey.currentState?.fields[S.of(context).addressLine2]
              ?.didChange(addressLine2Controller.text);
        });

        // If something changed during auto-fill, reset the manual entry flag
        // because these changes were initiated by the system/map
        if (areaController.text != oldArea ||
            postalCodeController.text != oldPostal ||
            addressLine1Controller.text != oldLine1) {
          setState(() {
            _isManualAddressEntry = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
      latitude = location.latitude.toString();
      longitude = location.longitude.toString();
      _isUsingCurrentLocation = false;
      _isManualAddressEntry = false;
      _selectedLocationSource = 'Map Tap';
      _showSuggestions = false;
    });
    _searchFocusNode.unfocus();
    _getAddressFromLatLng(location, forceUpdate: true);
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchSuggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      String urlString =
          'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=$_googleApiKey&components=country:in';

      // Add location bias based on current pointer (10km radius)
      if (_selectedLocation != null) {
        urlString +=
            '&locationbias=circle:10000@${_selectedLocation!.latitude},${_selectedLocation!.longitude}';
      }

      final url = Uri.parse(urlString);

      debugPrint('🔍 Searching places for: $query');
      if (_selectedLocation != null) {
        debugPrint(
            '📍 Biasing results near: ${_selectedLocation!.latitude}, ${_selectedLocation!.longitude}');
      }
      debugPrint('🔗 URL: $url');

      final response = await http.get(url);

      debugPrint('📡 Response status: ${response.statusCode}');
      debugPrint('📦 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Check if Google API returned an error
        if (data['status'] != 'OK' && data['status'] != 'ZERO_RESULTS') {
          debugPrint(
              '❌ Google API Error: ${data['status']} - ${data['error_message'] ?? "No error message"}');
          setState(() {
            _isSearching = false;
            _showSuggestions = false;
          });
          return;
        }

        setState(() {
          _searchSuggestions = data['predictions'] ?? [];
          _showSuggestions = _searchSuggestions.isNotEmpty;
          _isSearching = false;
        });

        debugPrint('✅ Found ${_searchSuggestions.length} suggestions');
      } else {
        debugPrint('❌ HTTP Error: ${response.statusCode}');
        setState(() {
          _isSearching = false;
          _showSuggestions = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error searching places: $e');
      setState(() {
        _isSearching = false;
        _showSuggestions = false;
      });
    }
  }

  Future<void> _selectPlace(String placeId) async {
    setState(() {
      _isLoadingLocation = true;
      _showSuggestions = false;
    });

    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$_googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final location = data['result']['geometry']['location'];
        final lat = location['lat'];
        final lng = location['lng'];

        final selectedLocation = LatLng(lat, lng);

        setState(() {
          _selectedLocation = selectedLocation;
          latitude = lat.toString();
          longitude = lng.toString();
          _isUsingCurrentLocation = false;
          _isManualAddressEntry = false;
          _selectedLocationSource = 'Search';
          _isLoadingLocation = false;
        });

        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(selectedLocation, 16),
        );

        await _getAddressFromLatLng(selectedLocation);

        // Update controllers with specific place details (overriding generic geocoding if needed)
        setState(() {
          // Use place name as Area (e.g., "Ergo Tower")
          if (data['result']['name'] != null) {
            areaController.text = data['result']['name'];
          }

          // Use formatted address as Address Line 1
          if (data['result']['formatted_address'] != null) {
            addressLine1Controller.text = data['result']['formatted_address'];
          }

          // Ensure Line 2 is empty
          addressLine2Controller.text = '';
        });

        // Notify FormBuilder of manual changes
        Future.microtask(() {
          _formkey.currentState?.fields[S.of(context).area]
              ?.didChange(areaController.text);
          _formkey.currentState?.fields[S.of(context).addressLine1]
              ?.didChange(addressLine1Controller.text);
          _formkey.currentState?.fields[S.of(context).addressLine2]
              ?.didChange(addressLine2Controller.text);
        });

        // Update search field with selected place name
        _searchController.clear();
        _searchFocusNode.unfocus();
      }
    } catch (e) {
      debugPrint('Error selecting place: $e');
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  void _saveAddress() {
    _formkey.currentState?.save();
    if (_formkey.currentState?.validate() ?? false) {
      // Validate location is set
      if (latitude == null || longitude == null) {
        return;
      }

      final AddAddress address = AddAddress(
        addressId: widget.address?.addressId,
        name: nameControler.text,
        phone: phoneNumController.text,
        area: areaController.text,
        flatNo: flatNumController.text,
        postCode: postalCodeController.text,
        addressLine: addressLine1Controller.text,
        addressLine2: addressLine2Controller.text,
        addressType: addressTag,
        latitude: latitude,
        longitude: longitude,
        isDefault: isDefaultAddress,
      );

      if (widget.address != null) {
        ref
            .read(addressControllerProvider.notifier)
            .updateAddress(addAddress: address)
            .then((response) {
          if (response.isSuccess) {
            ref.read(addressControllerProvider.notifier).getAddress();
            context.nav.pop();
          }
        });
      } else {
        ref
            .read(addressControllerProvider.notifier)
            .addAddress(addAddress: address)
            .then((response) {
          if (response.isSuccess) {
            ref.read(addressControllerProvider.notifier).getAddress();
            context.nav.pop();
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final materModelData =
        ref.watch(masterControllerProvider.notifier).materModel.data;
    final isPhoneRequired = materModelData.phoneRequired;
    int? phoneMinLength = materModelData.phoneMinLength;
    int? phoneMaxLength = materModelData.phoneMaxLength;

    final initialCamera = _selectedLocation ??
        const LatLng(22.5726, 88.3639); // Default: Kolkata, India

    return Scaffold(
      body: Stack(
        children: [
          // Full-screen map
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
                          latitude = newPosition.latitude.toString();
                          longitude = newPosition.longitude.toString();
                          _isManualAddressEntry = false;
                        });
                        _getAddressFromLatLng(newPosition, forceUpdate: true);
                      },
                    ),
                  }
                : {},
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),

          // Search bar at the top
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.black),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            style: AppTextStyle(context)
                                .bodyTextSmall
                                .copyWith(color: Colors.black, fontSize: 16.sp),
                            cursorColor: Colors.black,
                            decoration: InputDecoration(
                              hintText: 'Search location...',
                              border: InputBorder.none,
                              hintStyle: AppTextStyle(context)
                                  .bodyTextSmall
                                  .copyWith(
                                      color: Colors.grey, fontSize: 16.sp),
                            ),
                            onTap: () {
                              setState(() {
                                _showSuggestions =
                                    _searchSuggestions.isNotEmpty;
                              });
                            },
                          ),
                        ),
                        if (_isSearching)
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: const CircularProgressIndicator(
                                  strokeWidth: 2),
                            ),
                          )
                        else if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(Icons.clear, color: Colors.black),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _showSuggestions = false;
                              });
                            },
                          ),
                      ],
                    ),
                  ),

                  // Search suggestions dropdown
                  if (_showSuggestions) ...[
                    Gap(8.h),
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: 300.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _searchSuggestions.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          color: Colors.grey[200],
                        ),
                        itemBuilder: (context, index) {
                          final suggestion = _searchSuggestions[index];
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.location_on,
                              color: colors(context).primaryColor,
                              size: 20.sp,
                            ),
                            title: Text(
                              suggestion['structured_formatting'] != null
                                  ? (suggestion['structured_formatting']
                                          ['main_text'] ??
                                      suggestion['description'] ??
                                      '')
                                  : (suggestion['description'] ?? ''),
                              style:
                                  AppTextStyle(context).bodyTextSmall.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                            ),
                            subtitle: Text(
                              suggestion['structured_formatting'] != null
                                  ? (suggestion['structured_formatting']
                                          ['secondary_text'] ??
                                      '')
                                  : '',
                              style:
                                  AppTextStyle(context).bodyTextSmall.copyWith(
                                        fontSize: 11.sp,
                                        color: Colors.grey[600],
                                      ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () {
                              _selectPlace(suggestion['place_id']);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Current location button
          Positioned(
            top: _showSuggestions ? 350.h : 100.h,
            right: 16.w,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: _isLoadingLocation ? null : _getCurrentLocation,
              child: _isLoadingLocation
                  ? SizedBox(
                      width: 20.w,
                      height: 20.h,
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.my_location,
                      color: colors(context).primaryColor,
                    ),
            ),
          ),

          // Draggable bottom sheet with address form
          DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.4,
            minChildSize: 0.25,
            maxChildSize: 0.9,
            snap: true,
            snapSizes: const [0.25, 0.4, 0.9],
            builder: (context, scrollController) {
              return Container(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Drag handle
                    GestureDetector(
                      onTap: () {
                        _sheetController.animateTo(
                          _sheetController.size < 0.4 ? 0.4 : 0.9,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        color: Colors.transparent,
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Center(
                          child: Container(
                            width: 60.w,
                            height: 6.h,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Scrollable content
                    Expanded(
                      child: FormBuilder(
                        key: _formkey,
                        child: ListView(
                          controller: scrollController,
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          children: [
                            // Selected location preview
                            if (_selectedLocation != null) ...[
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: colors(context).primaryColor,
                                    size: 24.sp,
                                  ),
                                  Gap(8.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Selected Location',
                                              style: AppTextStyle(context)
                                                  .bodyTextSmall
                                                  .copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: colors(context)
                                                        .primaryColor,
                                                  ),
                                            ),
                                            Gap(8.w),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 6.w,
                                                  vertical: 2.h),
                                              decoration: BoxDecoration(
                                                color: colors(context)
                                                    .primaryColor
                                                    ?.withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(4.r),
                                              ),
                                              child: Text(
                                                _selectedLocationSource,
                                                style: TextStyle(
                                                  fontSize: 9.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: colors(context)
                                                      .primaryColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (_isManualAddressEntry &&
                                            _isUsingCurrentLocation)
                                          Padding(
                                            padding: EdgeInsets.only(top: 4.h),
                                            child: Text(
                                              '⚠️ Pointer is at current location, but you edited the address. Match it on map.',
                                              style: TextStyle(
                                                fontSize: 10.sp,
                                                color: Colors.orange[800],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        Gap(4.h),
                                        if (areaController.text.isNotEmpty)
                                          Text(
                                            areaController.text,
                                            style: AppTextStyle(context)
                                                .bodyTextSmall
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        if (flatNumController.text.isNotEmpty)
                                          Text(
                                            flatNumController.text,
                                            style: AppTextStyle(context)
                                                .bodyTextSmall,
                                          ),
                                        Text(
                                          addressLine1Controller.text.isNotEmpty
                                              ? addressLine1Controller.text
                                              : 'Tap on map to select',
                                          style: AppTextStyle(context)
                                              .bodyTextSmall,
                                        ),
                                        if (addressLine2Controller
                                            .text.isNotEmpty)
                                          Text(
                                            addressLine2Controller.text,
                                            style: AppTextStyle(context)
                                                .bodyTextSmall,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Gap(20.h),
                            ],

                            // Name field
                            CustomTextFormField(
                              name: S.of(context).name,
                              hintText: S.of(context).name,
                              textInputType: TextInputType.text,
                              controller: nameControler,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  GlobalFunction.commonValidator(
                                context: context,
                                value: value!,
                                hintText: S.of(context).name,
                              ),
                              onTap: () => _sheetController.animateTo(0.9,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut),
                            ),
                            Gap(14.h),

                            // Phone field
                            CustomTextFormField(
                              name: S.of(context).phone,
                              hintText: S.of(context).phone,
                              textInputType: TextInputType.number,
                              controller: phoneNumController,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  GlobalFunction.phoneValidator(
                                isPhoneRequired: isPhoneRequired,
                                context: context,
                                value: value!,
                                hintText: S.of(context).phone,
                                minLength: phoneMinLength,
                                maxLength: phoneMaxLength,
                              ),
                              onTap: () => _sheetController.animateTo(0.9,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut),
                            ),
                            Gap(14.h),

                            // Area, Flat, Postal Code row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  flex: 1,
                                  child: CustomTextFormField(
                                    name: S.of(context).area,
                                    hintText: S.of(context).area,
                                    textInputType: TextInputType.text,
                                    controller: areaController,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) => null,
                                    onTap: () => _sheetController.animateTo(0.9,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeOut),
                                  ),
                                ),
                                Gap(5.w),
                                Flexible(
                                  flex: 1,
                                  child: CustomTextFormField(
                                    name: S.of(context).flat,
                                    hintText: S.of(context).flat,
                                    textInputType: TextInputType.text,
                                    controller: flatNumController,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) => null,
                                    onTap: () => _sheetController.animateTo(0.9,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeOut),
                                  ),
                                ),
                                Gap(5.w),
                                Flexible(
                                  flex: 1,
                                  child: CustomTextFormField(
                                    name: S.of(context).postalCode,
                                    hintText: '1200',
                                    textInputType: TextInputType.text,
                                    controller: postalCodeController,
                                    textInputAction: TextInputAction.next,
                                    validator: (value) => null,
                                    onTap: () => _sheetController.animateTo(0.9,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeOut),
                                  ),
                                ),
                              ],
                            ),
                            Gap(14.h),

                            // Address Line 1
                            CustomTextFormField(
                              name: S.of(context).addressLine1,
                              hintText: S.of(context).addressLine1,
                              textInputType: TextInputType.text,
                              controller: addressLine1Controller,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  GlobalFunction.commonValidator(
                                context: context,
                                value: value!,
                                hintText: S.of(context).addressLine1,
                              ),
                              onTap: () => _sheetController.animateTo(0.9,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut),
                            ),
                            Gap(14.h),

                            // Address Line 2
                            CustomTextFormField(
                              name: S.of(context).addressLine2,
                              hintText: S.of(context).addressLine2,
                              textInputType: TextInputType.text,
                              controller: addressLine2Controller,
                              textInputAction: TextInputAction.next,
                              validator: (value) => null,
                              onTap: () => _sheetController.animateTo(0.9,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOut),
                            ),
                            Gap(14.h),

                            // Address Tag
                            _buildAddressTag(),
                            Gap(14.h),

                            // Default address checkbox and delete button
                            Row(
                              children: [
                                Checkbox(
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  activeColor: colors(context).primaryColor,
                                  value: isDefaultAddress,
                                  onChanged: (defult) {
                                    setState(() {
                                      isDefaultAddress = defult!;
                                    });
                                  },
                                ),
                                Text(S.of(context).makeItDefault,
                                    style: AppTextStyle(context).bodyTextSmall),
                                const Spacer(),
                                if (widget.address?.addressId != null)
                                  TextButton(
                                    onPressed: () {
                                      ref
                                          .read(addressControllerProvider
                                              .notifier)
                                          .deleteAddress(
                                            addressId:
                                                widget.address?.addressId ?? 0,
                                          )
                                          .then((response) {
                                        if (response.isSuccess) {
                                          ref
                                              .read(addressControllerProvider
                                                  .notifier)
                                              .getAddress();
                                          context.nav.pop();
                                        }
                                      });
                                    },
                                    child: Text(
                                      S.of(context).deleteThis,
                                      style: AppTextStyle(context)
                                          .bodyText
                                          .copyWith(
                                              color: EcommerceAppColor.red),
                                    ),
                                  ),
                              ],
                            ),
                            Gap(14.h),
                          ],
                        ),
                      ),
                    ),

                    // Fixed Save Button at Bottom
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 16.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -5),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        top: false,
                        child: ref.watch(addressControllerProvider)
                            ? const Center(
                                child: CircularProgressIndicator(),
                              )
                            : CustomButton(
                                buttonText: S.of(context).save,
                                onPressed: _saveAddress,
                              ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAddressTag() {
    final textStyle = AppTextStyle(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).addressTag,
          style: AppTextStyle(context)
              .bodyTextSmall
              .copyWith(fontWeight: FontWeight.w500),
        ),
        Gap(14.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: addressTags.asMap().entries.map(
            (entry) {
              int index = entry.key;
              String tag = entry.value;
              return InkWell(
                borderRadius: BorderRadius.circular(8.sp),
                onTap: () {
                  setState(() {
                    activeIndex = index;
                    addressTag = tag;
                  });
                },
                child: Container(
                  height: 50.h,
                  width: 110.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.sp),
                    border: Border.all(
                      color: activeIndex == index
                          ? colors(context).primaryColor ??
                              EcommerceAppColor.primary
                          : colors(context).bodyTextColor!.withOpacity(0.5),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _getTagTranslation(tag: tag),
                      style: textStyle.bodyTextSmall.copyWith(
                          color: activeIndex == index
                              ? colors(context).primaryColor ??
                                  EcommerceAppColor.primary
                              : colors(context).bodyTextColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          ).toList(),
        ),
      ],
    );
  }

  String _getTagTranslation({required String tag}) {
    switch (tag.toUpperCase()) {
      case 'HOME':
        return S.of(context).home;
      case 'OFFICE':
        return S.of(context).office;
      default:
        return S.of(context).other;
    }
  }
}
