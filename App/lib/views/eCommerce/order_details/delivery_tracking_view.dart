import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/models/eCommerce/order/order_details_model.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/controllers/eCommerce/order/order_controller.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/services/eCommerce/order/order_service.dart';
import 'package:fishmongers/models/eCommerce/shop/shop_details.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:gap/gap.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/services/eCommerce/order/tracking_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';


final String googleMapsKey = dotenv.env['GOOGLE_MAPS_API_KEY'] ?? "";

class DeliveryTrackingView extends ConsumerStatefulWidget {
  final OrderModel order;
  const DeliveryTrackingView({super.key, required this.order});

  @override
  ConsumerState<DeliveryTrackingView> createState() => _DeliveryTrackingViewState();
}

class _DeliveryTrackingViewState extends ConsumerState<DeliveryTrackingView> {
  GoogleMapController? _mapController;
  late final TrackingService _trackingService;
  bool _isPusherInitialized = false;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  
  BitmapDescriptor? _deliveryIcon;
  BitmapDescriptor? _homeIcon;
  BitmapDescriptor? _storeIcon;

  LatLng? _currentDriverLocation;
  LatLng? _destinationLocation;
  LatLng? _shopLocation;
  
  String _estimatedTime = "Calculating...";
  String _distanceStr = "";
  bool _isLoading = true;
  bool _isFirebaseConnected = false;
  bool _isUpdatingContact = false;
  bool _isRouteFetchedForPending = false;
  bool _isRouteFetchedForRider = false;
  String? _currentSubscribedChannel;
  DateTime? _targetArrivalTimeIST;
  Timer? _statusPollingTimer;
  bool _isCurrentOrderPending = true;
  bool _hasShownCompletionModal = false;

  String _formatTime(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String ampm = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    String minuteStr = minute.toString().padLeft(2, '0');
    return "$hour:$minuteStr $ampm";
  }

  bool _checkIsPending(String status) => 
    status.toLowerCase() == 'pending' || 
    status.toLowerCase() == 'confirm';

  @override
  void initState() {
    super.initState();
    _trackingService = TrackingService();
    _setupDestination();
    _updateMarkers(); 
    _loadMapAssets();
    _startTracking(widget.order.trackingOtp ?? widget.order.id.toString());
    _initStatusPolling();
  }

  void _initStatusPolling() {
    _statusPollingTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        ref.read(orderDetailsControllerProvider(widget.order.id).notifier)
           .getOrderDetails(orderId: widget.order.id);
      }
    });
  }


  void _setupDestination() {
    if (widget.order.address.latitude != null && widget.order.address.longitude != null) {
      _destinationLocation = LatLng(widget.order.address.latitude!, widget.order.address.longitude!);
    }
  }

  Future<void> _loadMapAssets() async {
    // Rider Marker (App Orange)
    _deliveryIcon = await _createMarkerImage(Icons.delivery_dining, 100, color: const Color(0xFFFF8322)); 
    
    // Home Marker (Red)
    _homeIcon = await _createMarkerImage(Icons.home, 100, color: const Color(0xFFE53935));

    // Store Marker (Azure/Blue)
    _storeIcon = await _createMarkerImage(Icons.storefront, 100, color: const Color(0xFF1E88E5));
    
    setState(() {});
  }

  Future<BitmapDescriptor?> _createMarkerImage(IconData icon, int width, {Color color = const Color(0xFFFF8322)}) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), width.toDouble()));
      
      // Pin shape shadow
      final path = Path();
      path.moveTo(width / 2, width.toDouble());
      path.quadraticBezierTo(width * 0.8, width * 0.7, width * 0.9, width * 0.4);
      path.arcToPoint(Offset(width * 0.1, width * 0.4), radius: Radius.circular(width * 0.4));
      path.quadraticBezierTo(width * 0.2, width * 0.7, width / 2, width.toDouble());
      
      final paint = Paint()..color = color;
      canvas.drawPath(path, paint);
      
      // White border for the icon area
      final whitePaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(width / 2, width * 0.4), width * 0.3, whitePaint);

      // Draw Icon
      final TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: width * 0.45,
          fontFamily: icon.fontFamily,
          color: color,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(width / 2 - textPainter.width / 2, width * 0.4 - textPainter.height / 2));

      final img = await recorder.endRecording().toImage(width, width);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return null;
      return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
    } catch (e) {
      return null;
    }
  }

  void _startTracking(String trackingOtp) {
    if (_currentSubscribedChannel == trackingOtp) return;
    
    if (_currentSubscribedChannel != null) {
      _trackingService.unsubscribeFromOrder(_currentSubscribedChannel!);
    }
    
    print("DEBUG: [CONNECTION] Starting Pusher tracking for OTP: $trackingOtp");
    _currentSubscribedChannel = trackingOtp;

    _trackingService.initPusher().then((_) {
      if (mounted) setState(() => _isPusherInitialized = true);
      
      _trackingService.subscribeToOrder(trackingOtp, (data) {
        if (data.isEmpty) {
          if (mounted) setState(() => _isLoading = false);
          return;
        }

        final lat = _toDouble(data['latitude']);
        final lng = _toDouble(data['longitude']);

        if (lat != null && lng != null) {
          final lastLoc = LatLng(lat, lng);
          print("DEBUG: [COORDINATES] Lat: $lat, Lng: $lng | Pusher Update");

          if (mounted) {
            setState(() {
              _currentDriverLocation = lastLoc;
              _isLoading = false;
              _updateMarkers();
              
              if (_mapController != null && _destinationLocation != null) {
                _fitCamera();
              }
              
              if (_destinationLocation != null && !_isRouteFetchedForRider) {
                _isRouteFetchedForRider = true;
                _fetchRoute(_currentDriverLocation!, _destinationLocation!);
              }
            });
          }
        }
      });
    }).catchError((error) {
      print("DEBUG ERROR: $error");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _estimatedTime = "Connection Error";
        });
      }
    });
  }

  LatLng? _getLatLngFromData(dynamic item) {
    if (item is Map) {
      final lat = _toDouble(item['latitude'] ?? item['lat']);
      final lng = _toDouble(item['longitude'] ?? item['lng']);
      if (lat != null && lng != null) return LatLng(lat, lng);
    }
    return null;
  }

  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  Future<void> _fetchRoute(LatLng start, LatLng end) async {
    try {
      final dio = Dio();
      final response = await dio.get(
        'https://maps.googleapis.com/maps/api/directions/json',
        queryParameters: {
          'origin': '${start.latitude},${start.longitude}',
          'destination': '${end.latitude},${end.longitude}',
          'key': googleMapsKey,
        },
      );

      if (response.data['status'] == 'OK') {
        final route = response.data['routes'][0];
        final leg = route['legs'][0];
        final num distanceInMeters = leg['distance']['value'] ?? 0;
        
        // Simple estimation: 2 mins per km
        final int minutes = (distanceInMeters / 1000 * 2).ceil();

        setState(() {
          if (_targetArrivalTimeIST == null) {
            _targetArrivalTimeIST = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30)).add(Duration(minutes: minutes));
            _estimatedTime = _formatTime(_targetArrivalTimeIST!);
          }
          
          final points = _decodePolyline(route['overview_polyline']['points']);
          _polylines.add(Polyline(
            polylineId: const PolylineId('road_route'),
            points: points,
            color: Colors.black54,
            width: 4,
            patterns: [PatternItem.dash(15), PatternItem.gap(10)],
            jointType: JointType.round,
          ));
        });
      } else {
        print("DEBUG ERROR: Directions API returned status: ${response.data['status']}");
        if (response.data['error_message'] != null) {
          print("DEBUG ERROR MSG: ${response.data['error_message']}");
        }
      }
    } catch (e) {
      print("Route error: $e");
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;
    while (index < len) {
      int b, shift = 0, result = 0;
      do { b = encoded.codeUnitAt(index++) - 63; result |= (b & 0x1f) << shift; shift += 5; } while (b >= 0x20);
      lat += ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      shift = 0; result = 0;
      do { b = encoded.codeUnitAt(index++) - 63; result |= (b & 0x1f) << shift; shift += 5; } while (b >= 0x20);
      lng += ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      poly.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return poly;
  }

  void _fitCamera() {
    if (_currentDriverLocation == null || _destinationLocation == null) return;
    
    final bounds = LatLngBounds(
      southwest: LatLng(
        min(_currentDriverLocation!.latitude, _destinationLocation!.latitude),
        min(_currentDriverLocation!.longitude, _destinationLocation!.longitude),
      ),
      northeast: LatLng(
        max(_currentDriverLocation!.latitude, _destinationLocation!.latitude),
        max(_currentDriverLocation!.longitude, _destinationLocation!.longitude),
      ),
    );
    
    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100.w));
  }

  void _updateMarkers() {
    _markers.clear();
    if (_currentDriverLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('driver'),
        position: _currentDriverLocation!,
        icon: _deliveryIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        anchor: const Offset(0.5, 0.5),
        zIndex: 10,
      ));
    }
    if (_destinationLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('destination'),
        position: _destinationLocation!,
        icon: _homeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        zIndex: 5,
      ));
    }
    if (_shopLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('shop'),
        position: _shopLocation!,
        icon: _storeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        zIndex: 5,
        infoWindow: const InfoWindow(title: 'Store Location'),
      ));
    }
    setState(() {});

    if (_mapController != null) {
      if (_currentDriverLocation != null && _destinationLocation != null) {
        _mapController?.animateCamera(CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(
              min(_currentDriverLocation!.latitude, _destinationLocation!.latitude),
              min(_currentDriverLocation!.longitude, _destinationLocation!.longitude),
            ),
            northeast: LatLng(
              max(_currentDriverLocation!.latitude, _destinationLocation!.latitude),
              max(_currentDriverLocation!.longitude, _destinationLocation!.longitude),
            ),
          ),
          100.w,
        ));
      } else if (_shopLocation != null && _destinationLocation != null && _isCurrentOrderPending) {
        _mapController?.animateCamera(CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(
              min(_shopLocation!.latitude, _destinationLocation!.latitude),
              min(_shopLocation!.longitude, _destinationLocation!.longitude),
            ),
            northeast: LatLng(
              max(_shopLocation!.latitude, _destinationLocation!.latitude),
              max(_shopLocation!.longitude, _destinationLocation!.longitude),
            ),
          ),
          100.w,
        ));
      } else if (_currentDriverLocation != null) {
        _mapController?.animateCamera(CameraUpdate.newLatLng(_currentDriverLocation!));
      }
    }
  }

  @override
  void dispose() {
    if (_currentSubscribedChannel != null) {
      _trackingService.unsubscribeFromOrder(_currentSubscribedChannel!);
    }
    _statusPollingTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  void _showEditPhoneDialog(dynamic currentOrder) {
    final controller = TextEditingController(text: currentOrder.contactNumber ?? currentOrder.address.phone);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Contact Number', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'New Contact Number',
            hintText: 'Enter phone number',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newPhone = controller.text.trim();
              if (newPhone.isEmpty) return;
              
              Navigator.pop(context);
              
              setState(() => _isUpdatingContact = true);
              try {
                final response = await ref.read(orderServiceProvider).updateOrderContact(
                  orderId: widget.order.id,
                  contactNumber: newPhone,
                );
                
                if (response.statusCode == 200) {
                  // Refresh the page or update local state
                  ref.refresh(orderDetailsControllerProvider(widget.order.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Contact number updated successfully'))
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update: ${response.data['message'] ?? 'Unknown error'}'))
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e'))
                );
              } finally {
                setState(() => _isUpdatingContact = false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
              foregroundColor: Colors.white,
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderDetailsAsync = ref.watch(orderDetailsControllerProvider(widget.order.id));
    
    final shopId = orderDetailsAsync.value?.data.order.shop.id;
    final shopDetailsAsync = shopId != null 
        ? ref.watch(shopDetailsControllerProvider(shopId))
        : const AsyncValue<ShopDetails>.loading();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: _buildAppBar(),
      body: orderDetailsAsync.when(
        data: (orderDetails) {
          final order = orderDetails.data.order;
          final shop = order.shop;
          final isPending = _checkIsPending(order.orderStatus);
          
          final statusLower = order.orderStatus.toLowerCase();
          if ((statusLower == 'delivered' || statusLower == 'cancelled' || statusLower == 'expired') && !_hasShownCompletionModal) {
            _hasShownCompletionModal = true;
            _statusPollingTimer?.cancel();
            if (_currentSubscribedChannel != null) {
              _trackingService.unsubscribeFromOrder(_currentSubscribedChannel!);
            }
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _showCompletionModal(order.orderStatus);
              }
            });
          }
          
          if (_isCurrentOrderPending && !isPending) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _polylines.clear();
                  _isCurrentOrderPending = isPending;
                });
              }
            });
          } else {
            _isCurrentOrderPending = isPending;
          }
          final currentOtp = order.trackingOtp ?? order.id.toString();
          if (_currentSubscribedChannel != currentOtp) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _startTracking(currentOtp);
            });
          }
          
          // Initial setup for Pending state
          if (isPending && !_isRouteFetchedForPending && shop.latitude != null && shop.longitude != null) {
            _shopLocation = LatLng(shop.latitude!, shop.longitude!);
            _isRouteFetchedForPending = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _updateMarkers();
              if (_destinationLocation != null) {
                _fetchRoute(_shopLocation!, _destinationLocation!);
              }
            });
          }

          // Initial setup for Out for Delivery state from MongoDB CurrentLocation
          if (!isPending && order.currentLocation != null) {
            final loc = order.currentLocation!;
            final lastLoc = LatLng(loc.latitude, loc.longitude);
            if (_currentDriverLocation == null || _currentDriverLocation!.latitude != lastLoc.latitude || _currentDriverLocation!.longitude != lastLoc.longitude) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _currentDriverLocation = lastLoc;
                    _isLoading = false;
                    _updateMarkers();
                    
                    if (_mapController != null && _destinationLocation != null) {
                      _fitCamera();
                    }
                    
                    if (_destinationLocation != null && !_isRouteFetchedForRider) {
                      _isRouteFetchedForRider = true;
                      _fetchRoute(_currentDriverLocation!, _destinationLocation!);
                    }
                  });
                }
              });
            }
          }

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Column(
                  children: [
                    _buildStatusHeader(order),
                    Gap(16.h),
                    // 1. Map Section
                    _buildMapSection(isPending, shop),
                    Gap(16.h),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w).copyWith(bottom: 10.h),
                  child: Column(
                    children: [
                      // 2. Arrival Card
                      _buildArrivalCard(order.deliverySlot, order.deliveryDate, isPending),
                      Gap(16.h),

                      // 3. OTP Card
                      _buildOtpCard(order),
                      Gap(16.h),

                      // 4. Store Card
                      _buildStoreCard(order.shop, shopDetailsAsync.value),
                      Gap(16.h),

                      // 5. Delivery Address Card
                      _buildAddressCard(order),
                      Gap(16.h),

                      // 6. Order Summary
                      _buildOrderSummaryCard(order),
                      Gap(40.h),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFFF8322))),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Track Order',
        style: GoogleFonts.outfit(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildStatusHeader(Order order) {
    String statusText = order.orderStatus.toUpperCase();
    Color statusColor = const Color(0xFFFF8322);
    
    if (order.orderStatus.toLowerCase() == 'confirm') {
      statusText = "CONFIRMED";
      statusColor = Colors.green;
    } else if (order.orderStatus.toLowerCase() == 'pickup') {
      statusText = "OUT FOR DELIVERY";
      statusColor = Colors.blue;
    } else if (order.orderStatus.toLowerCase() == 'delivered') {
      statusText = "DELIVERED";
      statusColor = Colors.green;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order ${order.orderCode}',
              style: GoogleFonts.outfit(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.black54),
            ),
            Text(
              'Live Tracking',
              style: GoogleFonts.outfit(fontSize: 20.sp, fontWeight: FontWeight.w900, color: Colors.black),
            ),
          ],
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: statusColor.withOpacity(0.2)),
          ),
          child: Text(
            statusText,
            style: GoogleFonts.outfit(fontSize: 12.sp, fontWeight: FontWeight.bold, color: statusColor),
          ),
        ),
      ],
    );
  }

  Widget _buildMapSection(bool isPending, dynamic shop) {
    return Container(
      height: 280.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          _buildMapLayer(isPending, shop),
        ],
      ),
    );
  }

  Widget _buildArrivalCard(String? deliverySlot, String? deliveryDate, bool isPending) {
    String timeText = _estimatedTime;
    String labelText = isPending ? 'ARRIVING BETWEEN' : 'ARRIVING BY';

    if (!isPending && _targetArrivalTimeIST != null) {
      DateTime nowIST = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
      if (nowIST.isAfter(_targetArrivalTimeIST!)) {
        labelText = 'STATUS';
        timeText = 'Sorry, your order is delayed';
      } else {
        labelText = 'ARRIVING BY';
        timeText = _estimatedTime;
      }
    } else if (isPending) {
      timeText = _formatDeliveryLabel(deliveryDate, deliverySlot);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B00), Color(0xFFFF8322)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  labelText,
                  style: GoogleFonts.outfit(fontSize: 11.sp, fontWeight: FontWeight.bold, color: Colors.white.withOpacity(0.8), letterSpacing: 0.5),
                ),
                Gap(2.h),
                Text(
                  timeText,
                  style: GoogleFonts.outfit(fontSize: 22.sp, fontWeight: FontWeight.w900, color: Colors.white),
                ),
              ],
            ),
          ),
          Icon(isPending ? Icons.schedule : Icons.delivery_dining, color: Colors.white, size: 32),
        ],
      ),
    );
  }

  String _formatDeliveryLabel(String? deliveryDate, String? deliverySlot) {
    if (deliveryDate == null) return deliverySlot ?? 'Scheduled Time';
    
    final date = DateTime.tryParse(deliveryDate);
    if (date == null) return deliverySlot ?? 'Scheduled Time';
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final targetDate = DateTime(date.year, date.month, date.day);
    
    String prefix = "";
    if (targetDate == today) {
      prefix = "";
    } else if (targetDate == tomorrow) {
      prefix = "Tomorrow ";
    } else {
      final day = targetDate.day;
      final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final month = monthNames[targetDate.month - 1];
      
      String suffix = 'th';
      if (day < 11 || day > 13) {
        switch (day % 10) {
          case 1: suffix = 'st'; break;
          case 2: suffix = 'nd'; break;
          case 3: suffix = 'rd'; break;
        }
      }
      prefix = "$day$suffix $month ";
    }
    
    return "$prefix${deliverySlot ?? ''}".trim();
  }

  Widget _buildOtpCard(Order order) {
    final otp = order.trackingOtp ?? "----";
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Delivery OTP', style: GoogleFonts.outfit(fontSize: 15.sp, fontWeight: FontWeight.bold, color: Colors.black87)),
                Text('Share with partner', style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.black54)),
              ],
            ),
          ),
          Row(
            children: otp.split('').map((digit) => Container(
              margin: EdgeInsets.only(left: 6.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              decoration: BoxDecoration(color: const Color(0xFFF1F5FF), borderRadius: BorderRadius.circular(8.r)),
              child: Text(digit, style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.w900, color: const Color(0xFF1A1A1A))),
            )).toList().cast<Widget>(),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreCard(dynamic shop, ShopDetails? shopDetails) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48.w, height: 48.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                  imageUrl: shop.logo,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Icon(Icons.storefront_outlined, color: Color(0xFFFF8322)),
                ),
              ),
              Gap(16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shop.name, style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87)),
                    Text(
                      shopDetails?.address ?? 'Verified Partner Store',
                      style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Gap(16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final phone = shop.phone ?? "";
                if (phone.isNotEmpty) {
                  launchUrl(Uri.parse("tel:$phone"));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Contact number not available")));
                }
              },
              icon: const Icon(Icons.call, size: 18),
              label: const Text("Call Store Manager"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5FF),
                foregroundColor: const Color(0xFF3B82F6),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                padding: EdgeInsets.symmetric(vertical: 14.h),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(dynamic currentOrder) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, color: Color(0xFFFF6B00)),
                  Gap(8.w),
                  Text('Delivery Address', style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              GestureDetector(
                onTap: () => _showEditPhoneDialog(currentOrder),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12.r)),
                  child: Text('Edit Contact Number', style: GoogleFonts.outfit(fontSize: 11.sp, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B00))),
                ),
              ),
            ],
          ),
          Gap(16.h),
          Text(currentOrder.address.name, style: GoogleFonts.outfit(fontSize: 14.sp, fontWeight: FontWeight.w600)),
          Text(currentOrder.contactNumber ?? currentOrder.address.phone, style: GoogleFonts.outfit(fontSize: 14.sp, color: Colors.black54)),
          Gap(8.h),
          Text(
            '${widget.order.address.flatNo}, ${widget.order.address.addressLine}, ${widget.order.address.area}\n${widget.order.address.postCode}',
            style: GoogleFonts.outfit(fontSize: 14.sp, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard(dynamic fullOrder) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order Summary', style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87)),
                  Text(fullOrder.orderCode, style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.black54)),
                ],
              ),
              Text(
                '${widget.order.currencySymbol ?? '₹'}${fullOrder.payableAmount.toStringAsFixed(0)}',
                style: GoogleFonts.outfit(fontSize: 18.sp, fontWeight: FontWeight.w900, color: const Color(0xFFFF6B00)),
              ),
            ],
          ),
          const Divider(height: 32),
          if (fullOrder.products != null)
            ...fullOrder.products.map((p) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                children: [
                  Container(
                    width: 40.w, height: 40.w,
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CachedNetworkImage(
                      imageUrl: p.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Icon(Icons.fastfood_outlined, color: Colors.black12),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: GoogleFonts.outfit(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                        Text('${p.orderQty} items', style: GoogleFonts.outfit(fontSize: 12.sp, color: Colors.black54)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
        ],
      ),
    );
  }

  Widget _buildMapLayer(bool isPending, dynamic shop) {
    final markers = <Marker>{};
    
    // 1. Always add Destination (Home)
    if (_destinationLocation != null) {
      markers.add(Marker(
        markerId: const MarkerId('destination'),
        position: _destinationLocation!,
        icon: _homeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ));
    }

    if (isPending) {
      // 2. Add Shop Marker
      if (shop.latitude != null && shop.longitude != null) {
        markers.add(Marker(
          markerId: const MarkerId('shop'),
          position: LatLng(shop.latitude!, shop.longitude!),
          icon: _storeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ));
      }
    } else {
      // 3. Add Driver Marker
      if (_currentDriverLocation != null) {
        markers.add(Marker(
          markerId: const MarkerId('driver'),
          position: _currentDriverLocation!,
          icon: _deliveryIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        ));
      }
    }

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: isPending && shop.latitude != null 
            ? LatLng(shop.latitude!, shop.longitude!)
            : (_currentDriverLocation ?? _destinationLocation ?? const LatLng(0,0)),
        zoom: 15,
      ),
      markers: markers,
      polylines: _polylines,
      onMapCreated: (controller) => _mapController = controller,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
        Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
      },
    );
  }

  void _showCompletionModal(String status) {
    final bool isDelivered = status.toLowerCase() == 'delivered';
    final bool isCancelled = status.toLowerCase() == 'cancelled';
    final String title = isDelivered ? 'Order Delivered!' : (isCancelled ? 'Order Cancelled' : 'Order Expired');
    final String message = isDelivered 
        ? 'Your order has been successfully delivered. Thank you for shopping with us!' 
        : (isCancelled ? 'This order has been cancelled.' : 'This order has expired.');
    final Color iconColor = isDelivered ? Colors.green : Colors.red;
    final IconData iconData = isDelivered ? Icons.check_circle_outline : Icons.cancel_outlined;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(iconData, size: 72.sp, color: iconColor),
                Gap(16.h),
                Text(
                  title,
                  style: GoogleFonts.outfit(fontSize: 22.sp, fontWeight: FontWeight.bold, color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
                Gap(8.h),
                Text(
                  message,
                  style: GoogleFonts.outfit(fontSize: 14.sp, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                Gap(24.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: iconColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                      elevation: 0,
                    ),
                    child: Text(
                      'OK',
                      style: GoogleFonts.outfit(fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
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
