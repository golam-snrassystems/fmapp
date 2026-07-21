import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide FormData, MultipartFile, Response;
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/location_service/location_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp();
  Get.put(LocationServicePlugin());
  runApp(const DeliveryApp());
}

// Global API URL
const String apiUrl = "https://staging-retail.fishmongers.biz/api/v1";
final String googleMapsKey = dotenv.env['GOOGLE_MAPS_API_KEY'] ?? "";

class DeliveryApp extends StatelessWidget {
  const DeliveryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FM Delivery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blueAccent,
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  void _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final String? orderDataJson = prefs.getString('saved_order');
    
    if (orderDataJson != null) {
      final data = json.decode(orderDataJson);
      Get.offAll(() => DashboardScreen(
            orderId: data['orderId'] as String,
            orderCode: data['orderCode'] as String,
            customerName: data['customerName'] as String,
            customerPhone: data['customerPhone'] as String,
            customerAddress: data['customerAddress'] as String,
            customerLat: data['customerLat'] as double?,
            customerLng: data['customerLng'] as double?,
            storeName: data['storeName'] as String,
            storeAddress: data['storeAddress'] as String,
            storeLat: data['storeLat'] as double?,
            storeLng: data['storeLng'] as double?,
            orderStatus: (data['orderStatus'] ?? 'Pending') as String,
            otp: data['otp'] as String,
          ));
    } else {
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: Colors.blueAccent)),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _stopAnyActiveTracking();
  }

  Future<void> _stopAnyActiveTracking() async {
    try {
      bool isRunning = await LocationServicePlugin.isServiceRunning();
      if (isRunning) {
        await LocationServicePlugin.stopLocationService();
      }
    } catch (e) {
      print("Error stopping location service on login screen: $e");
    }
  }

  Future<void> _login() async {
    if (_otpController.text.length != 4) {
      Get.snackbar('Invalid OTP', 'Please enter a 4-digit code',
          backgroundColor: Colors.redAccent.withOpacity(0.8), colorText: Colors.white);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ));

      final response = await dio.post('$apiUrl/delivery/verify-otp', data: {
        'otp': _otpController.text,
      });

      if (response.data['success'] == true) {
        final data = response.data['data'] ?? {};
        
        final orderDetails = {
          'orderId': (data['order_id'] ?? '').toString(),
          'orderCode': (data['full_order_code'] ?? 'No Code').toString(),
          'customerName': (data['customer_name'] ?? 'Unknown').toString(),
          'customerPhone': (data['customer_phone'] ?? '').toString(),
          'customerAddress': (data['customer_address'] ?? 'No Address').toString(),
          'customerLat': (data['customer_lat'] != null) ? double.parse(data['customer_lat'].toString()) : null,
          'customerLng': (data['customer_lng'] != null) ? double.parse(data['customer_lng'].toString()) : null,
          'storeName': (data['store_name'] ?? 'Store').toString(),
          'storeAddress': (data['store_address'] ?? 'Store Address').toString(),
          'storeLat': (data['store_lat'] != null) ? double.parse(data['store_lat'].toString()) : null,
          'storeLng': (data['store_lng'] != null) ? double.parse(data['store_lng'].toString()) : null,
          'orderStatus': (data['order_status'] ?? 'Pending').toString(),
          'otp': _otpController.text,
        };

        // Persist data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('saved_order', json.encode(orderDetails));

        Get.offAll(() => DashboardScreen(
              orderId: orderDetails['orderId'] as String,
              orderCode: orderDetails['orderCode'] as String,
              customerName: orderDetails['customerName'] as String,
              customerPhone: orderDetails['customerPhone'] as String,
              customerAddress: orderDetails['customerAddress'] as String,
              customerLat: orderDetails['customerLat'] as double?,
              customerLng: orderDetails['customerLng'] as double?,
              storeName: orderDetails['storeName'] as String,
              storeAddress: orderDetails['storeAddress'] as String,
              storeLat: orderDetails['storeLat'] as double?,
              storeLng: orderDetails['storeLng'] as double?,
              orderStatus: orderDetails['orderStatus'] as String,
              otp: orderDetails['otp'] as String,
            ));
      } else {
        Get.snackbar('Verification Failed', response.data['message'] ?? 'Invalid OTP',
            backgroundColor: Colors.redAccent.withOpacity(0.8), colorText: Colors.white);
      }
    } catch (e) {
      String errorMsg = "Connectivity issue";
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout) {
          errorMsg = "Server connection timed out";
        } else if (e.response != null) {
          errorMsg = e.response?.data['message'] ?? "Error ${e.response?.statusCode}";
        }
      }
      Get.snackbar('Error', errorMsg,
          backgroundColor: Colors.redAccent.withOpacity(0.8), colorText: Colors.white);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0F172A),
              Colors.blueAccent.withOpacity(0.1),
              const Color(0xFF0F172A),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
                  ),
                  child: const Icon(Icons.delivery_dining, size: 80, color: Colors.blueAccent),
                ),
                const SizedBox(height: 32),
                Text(
                  'FM Delivery Tracker',
                  style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter Order OTP to Begin',
                  style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: 250,
                  child: TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontSize: 32, letterSpacing: 12, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      counterText: "",
                      hintText: "0000",
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.1)),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: Colors.blueAccent.withOpacity(0.3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: Colors.blueAccent.withOpacity(0.1)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                _isLoading
                    ? const CircularProgressIndicator(color: Colors.blueAccent)
                    : SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 8,
                            shadowColor: Colors.blueAccent.withOpacity(0.4),
                          ),
                          child: const Text('VERIFY & LOGIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  final String orderId;
  final String orderCode;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final double? customerLat;
  final double? customerLng;
  final String storeName;
  final String storeAddress;
  final double? storeLat;
  final double? storeLng;
  final String orderStatus;
  final String otp;

  const DashboardScreen({
    Key? key,
    required this.orderId,
    required this.orderCode,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    this.customerLat,
    this.customerLng,
    required this.storeName,
    required this.storeAddress,
    this.storeLat,
    this.storeLng,
    required this.orderStatus,
    required this.otp,
  }) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isTracking = false;
  bool _isUploading = false;
  File? _evidenceFile;
  final ImagePicker _picker = ImagePicker();
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  late String _currentStatus;

  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.orderStatus;
    _checkTrackingStatus();
    _initMarkersAndRoute();
    _fetchInitialRiderLocation();
    
    // Periodic check to keep UI in sync
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkTrackingStatus());
    
    // Listen to rider location updates
    Get.find<LocationServicePlugin>().positionStream.listen((location) {
      if (location != null && mounted) {
        _updateRiderMarker(location.latitude, location.longitude);
      }
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _fetchInitialRiderLocation() async {
    try {
      final status = await Permission.location.request();
      if (status.isGranted) {
        final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        _updateRiderMarker(position.latitude, position.longitude);
      }
    } catch (e) {
      print("Error fetching initial location: $e");
    }
  }

  Future<void> _initMarkersAndRoute() async {
    if (widget.storeLat != null && widget.storeLng != null) {
      _markers.add(Marker(
        markerId: const MarkerId('store'),
        position: LatLng(widget.storeLat!, widget.storeLng!),
        infoWindow: InfoWindow(title: widget.storeName, snippet: 'Pickup Point'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ));
    }
    
    if (widget.customerLat != null && widget.customerLng != null) {
      _markers.add(Marker(
        markerId: const MarkerId('customer'),
        position: LatLng(widget.customerLat!, widget.customerLng!),
        infoWindow: InfoWindow(title: widget.customerName, snippet: 'Delivery Point'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ));
    }

    if (widget.storeLat != null && widget.customerLat != null) {
      await _fetchRoadRoute();
    }
  }

  Future<void> _fetchRoadRoute() async {
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://maps.googleapis.com/maps/api/directions/json',
        queryParameters: {
          'origin': '${widget.storeLat},${widget.storeLng}',
          'destination': '${widget.customerLat},${widget.customerLng}',
          'key': googleMapsKey,
          'mode': 'driving',
        },
      );

      if (response.data['status'] == 'OK') {
        final points = _decodePolyline(response.data['routes'][0]['overview_polyline']['points']);
        setState(() {
          _polylines.add(Polyline(
            polylineId: const PolylineId('route'),
            points: points,
            color: Colors.blueAccent,
            width: 6,
            jointType: JointType.round,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
          ));
        });
      }
    } catch (e) {}
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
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

      poly.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return poly;
  }

  void _updateRiderMarker(double lat, double lng) {
    setState(() {
      _markers.removeWhere((m) => m.markerId.value == 'rider');
      _markers.add(Marker(
        markerId: const MarkerId('rider'),
        position: LatLng(lat, lng),
        infoWindow: const InfoWindow(title: 'You', snippet: 'Rider Location'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ));
    });
  }

  void _checkTrackingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Auto-restore tracking if the order was already marked as Pickup
    if (_currentStatus.toLowerCase() == 'pickup' || _currentStatus.toLowerCase() == 'out for delivery') {
      await prefs.setBool('is_tracking_active', true);
    }

    bool savedTracking = prefs.getBool('is_tracking_active') ?? false;
    bool running = await LocationServicePlugin.isServiceRunning();
    
    // If the service is running but not saved, or vice versa, sync them
    if (running && !savedTracking) {
      print("DEBUG: Zombie service detected. Stopping...");
      await LocationServicePlugin.stopLocationService();
      running = false;
    } else if (!running && savedTracking) {
      // Service was killed by OS, try to restart it!
      print("DEBUG: Tracking should be active but service is not running. Restarting...");
      Get.find<LocationServicePlugin>().startLocationStream(tripOTP: widget.otp);
      running = true;
    }
    
    if (mounted) {
      setState(() => _isTracking = running);
    }
  }

  Future<void> _startTracking() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      status = await Permission.locationAlways.request();
      await Permission.notification.request();

      if (status.isGranted) {
        Get.find<LocationServicePlugin>().startLocationStream(tripOTP: widget.otp);
        _updateOrderStatus('Pickup'); // Update status to Pickup
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_tracking_active', true);
        setState(() => _isTracking = true);
        Get.snackbar('Tracking Live', 'Customer can now see your location',
            backgroundColor: Colors.green.withOpacity(0.8), colorText: Colors.white);
      } else {
        Get.snackbar('Permission Required', 'Please set Location to "Allow all the time" in settings for background tracking',
            backgroundColor: Colors.orange, colorText: Colors.white, duration: const Duration(seconds: 5));
      }
    } else {
      Get.snackbar('Permission Denied', 'Location access is needed to start delivery',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    try {
      final dio = Dio();
      final response = await dio.post('$apiUrl/delivery/update-status', data: {
        'order_id': widget.orderId,
        'status': newStatus,
      });

      if (response.data['success']) {
        setState(() => _currentStatus = newStatus);
        
        // Update local storage too
        final prefs = await SharedPreferences.getInstance();
        final String? orderDataJson = prefs.getString('saved_order');
        if (orderDataJson != null) {
          final data = json.decode(orderDataJson);
          data['orderStatus'] = newStatus;
          await prefs.setString('saved_order', json.encode(data));
        }
      }
    } catch (e) {
      print("Error updating status: $e");
    }
  }

  Future<void> _pickEvidence() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (photo != null) {
      setState(() => _evidenceFile = File(photo.path));
    }
  }

  Future<void> _logout() async {
    _statusTimer?.cancel();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_order');
    await prefs.setBool('is_tracking_active', false);
    
    // Unconditionally try to stop service
    try {
      await LocationServicePlugin.stopLocationService();
    } catch(e) {}
    
    Get.offAll(() => const LoginScreen());
  }

  Future<void> _completeDelivery() async {
    if (_evidenceFile == null) {
      Get.snackbar('Photo Required', 'Please capture delivery evidence photo',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    setState(() => _isUploading = true);

    try {
      FormData formData = FormData.fromMap({
        "order_id": widget.orderId,
        "evidence": await MultipartFile.fromFile(_evidenceFile!.path, filename: "evidence.jpg"),
      });

      final dio = Dio(BaseOptions(headers: {'Accept': 'application/json'}));
      final response = await dio.post('$apiUrl/delivery/complete', data: formData);

      if (response.data['success']) {
        _statusTimer?.cancel();
        setState(() => _currentStatus = 'Delivered');
        // Unconditionally try to stop service to prevent zombies
        try {
          await LocationServicePlugin.stopLocationService();
        } catch(e) {}
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('saved_order');
        await prefs.setBool('is_tracking_active', false);

        Get.dialog(
          AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
            content: const Text('Delivery successfully completed and recorded!', textAlign: TextAlign.center),
            actions: [
              TextButton(
                onPressed: () => Get.offAll(() => const LoginScreen()),
                child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
              )
            ],
          ),
          barrierDismissible: false,
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload delivery data',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Details'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: 'Logout',
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Order Header Card
            _buildInfoCard(
              title: widget.orderCode,
              subtitle: 'Status: $_currentStatus • OTP: ${widget.otp}',
              icon: Icons.inventory_2,
              color: _currentStatus == 'Pickup' ? Colors.orange : Colors.blueAccent,
            ),
            const SizedBox(height: 24),

            // Map Section
            if (widget.customerLat != null)
              Container(
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: LatLng(widget.customerLat!, widget.customerLng!),
                      zoom: 13,
                    ),
                    markers: _markers,
                    polylines: _polylines,
                    onMapCreated: (controller) {
                      _mapController = controller;
                      _fetchInitialRiderLocation();
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    zoomControlsEnabled: true,
                    mapToolbarEnabled: true,
                    style: _mapStyle,
                    gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                      Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                    },
                  ),
                ),
              ),
            const SizedBox(height: 24),
            
            // Route Details (Addresses)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  _buildAddressRow(
                    label: 'PICKUP FROM',
                    address: widget.storeAddress,
                    icon: Icons.store_rounded,
                    iconColor: Colors.blueAccent,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(color: Colors.white10),
                  ),
                  _buildAddressRow(
                    label: 'DELIVER TO',
                    address: widget.customerAddress,
                    icon: Icons.location_on_rounded,
                    iconColor: Colors.redAccent,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Customer Contact Info
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text(widget.customerPhone, style: TextStyle(color: Colors.blueAccent.withOpacity(0.8))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // OTP Badge for Rider
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('DELIVERY OTP', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orangeAccent)),
                  Text(widget.otp, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: 4, color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Step 1: Tracking
            _buildStepHeader(1, 'Live Tracking', _isTracking),
            const SizedBox(height: 16),
            if (!_isTracking)
              ElevatedButton.icon(
                onPressed: _startTracking,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('START TRACKING & MOVE'),
                style: _buttonStyle(Colors.blueAccent),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.satellite_alt, color: Colors.greenAccent, size: 20),
                    SizedBox(width: 12),
                    Text('Rider location is now public', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            
            const SizedBox(height: 40),

            // Step 2: Evidence
            _buildStepHeader(2, 'Delivery Evidence', _evidenceFile != null),
            const SizedBox(height: 16),
            if (_evidenceFile == null)
              OutlinedButton.icon(
                onPressed: _isTracking ? _pickEvidence : null,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('CAPTURE DELIVERY PHOTO'),
                style: _outlinedButtonStyle(Colors.white),
              )
            else
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(_evidenceFile!, height: 200, width: double.infinity, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8, right: 8,
                    child: IconButton(
                      onPressed: () => setState(() => _evidenceFile = null),
                      icon: const CircleAvatar(backgroundColor: Colors.black54, child: Icon(Icons.close, color: Colors.white)),
                    ),
                  )
                ],
              ),

            const SizedBox(height: 48),

            // Final Action
            _isUploading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    height: 65,
                    child: ElevatedButton(
                      onPressed: (_isTracking && _evidenceFile != null) ? _completeDelivery : null,
                      style: _buttonStyle(Colors.green),
                      child: const Text('COMPLETE DELIVERY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressRow({required String label, required String address, required IconData icon, required Color iconColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.outfit(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(address, style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({required String title, required String subtitle, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader(int step, String title, bool isDone) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: isDone ? Colors.green : Colors.blueAccent.withOpacity(0.2),
          child: isDone 
            ? const Icon(Icons.check, size: 16, color: Colors.white)
            : Text(step.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: isDone ? Colors.greenAccent : Colors.white)),
      ],
    );
  }

  ButtonStyle _buttonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
    );
  }

  ButtonStyle _outlinedButtonStyle(Color color) {
    return OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color.withOpacity(0.3)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(vertical: 16),
    );
  }

  static const String _mapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#242f3e"
      }
    ]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#746855"
      }
    ]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [
      {
        "color": "#242f3e"
      }
    ]
  },
  {
    "featureType": "administrative.locality",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#d59563"
      }
    ]
  },
  {
    "featureType": "poi",
    "elementType": "labels.text.fill",
    "stylers": [
      {
        "color": "#d59563"
      }
    ]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#38414e"
      }
    ]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#746855"
      }
    ]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [
      {
        "color": "#17263c"
      }
    ]
  }
]
''';
}
