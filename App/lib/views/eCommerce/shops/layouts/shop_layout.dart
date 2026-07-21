import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/models/eCommerce/shop/shop_details.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/models/eCommerce/shop/shop_review.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fishmongers/services/misc/map_directions_service.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';

class EcommerceShopLayout extends ConsumerStatefulWidget {
  final int shopId;
  const EcommerceShopLayout({super.key, required this.shopId});

  @override
  ConsumerState<EcommerceShopLayout> createState() =>
      _EcommerceShopLayoutState();
}

class _EcommerceShopLayoutState extends ConsumerState<EcommerceShopLayout> {
  int _currentCarouselIndex = 0;
  bool _isFetchingReviews = false;
  
  // Map State
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};
  String? _distance;
  bool _isFetchingRoute = false;
  GoogleMapController? _mapController;
  BitmapDescriptor? _distanceMarkerIcon;

  @override
  void initState() {
    super.initState();
    _fetchRecentReviews();
  }

  Future<void> _fetchRecentReviews({String? googlePlaceId}) async {
    if (_isFetchingReviews) return;
    setState(() => _isFetchingReviews = true);
    try {
      if (googlePlaceId != null && googlePlaceId.isNotEmpty) {
        // Fetch from Google Places API
        await ref
            .read(shopControllerProvider.notifier)
            .getGoogleReviews(googlePlaceId: googlePlaceId);
      } else {
        // Fallback to internal reviews
        await ref.read(shopControllerProvider.notifier).getReviews(
              isPagination: false,
              productFilterModel: ProductFilterModel(
                shopId: widget.shopId,
                page: 1,
                perPage: 2,
              ),
            );
      }
    } finally {
      if (mounted) setState(() => _isFetchingReviews = false);
    }
  }

  Future<void> _fetchRoute(ShopDetails shop) async {
    final userAddress = ref.read(selectedLocationAddress);
    if (userAddress == null || 
        userAddress.latitude == null || 
        userAddress.longitude == null ||
        shop.latitude == null || 
        shop.longitude == null) {
      return;
    }

    if (_isFetchingRoute) return;
    setState(() => _isFetchingRoute = true);

    try {
      final origin = LatLng(
        double.parse(userAddress.latitude!), 
        double.parse(userAddress.longitude!)
      );
      final destination = LatLng(shop.latitude!, shop.longitude!);

      final directions = await MapDirectionsService().getDirections(
        origin: origin,
        destination: destination,
      );

      if (directions != null && mounted) {
        final List<LatLng> polylinePoints = directions['polyline_points'];
        final LatLng midpoint = polylinePoints[polylinePoints.length ~/ 2];
        final distanceStr = directions['distance'] as String;

        // Generate Custom Marker Icon for distance
        final BitmapDescriptor distanceIcon = await _getDistanceMarkerIcon(distanceStr);

        setState(() {
          _distance = distanceStr;
          _distanceMarkerIcon = distanceIcon;
          _polylines = {
            Polyline(
              polylineId: const PolylineId('route'),
              color: Colors.blue,
              width: 6,
              points: polylinePoints,
            ),
          };
          _markers = {
            Marker(
              markerId: const MarkerId('origin'),
              position: origin,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
              infoWindow: const InfoWindow(title: 'Your Location'),
            ),
            Marker(
              markerId: const MarkerId('destination'),
              position: destination,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
              infoWindow: InfoWindow(title: shop.name),
            ),
            Marker(
              markerId: const MarkerId('distance_label'),
              position: midpoint,
              icon: distanceIcon,
              anchor: const Offset(0.5, 1.0),
            ),
          };
        });

        // Zoom to fit
        if (_mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLngBounds(directions['bounds'], 50),
          );
        }
      }
    } catch (e) {
      debugPrint('Error in _fetchRoute: $e');
    } finally {
      if (mounted) setState(() => _isFetchingRoute = false);
    }
  }

  Future<BitmapDescriptor> _getDistanceMarkerIcon(String text) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    const double width = 230.0;
    const double height = 110.0; // Increased to accommodate the larger tip
    const double boxHeight = 85.0;
    const double tipHeight = 25.0;
    
    // Draw Bubble Path (Rounded Rect + Triangle Tip)
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    final Path bubblePath = Path();
    // Rounded header
    bubblePath.addRRect(RRect.fromLTRBR(
      0, 0, width, boxHeight, 
      const Radius.circular(boxHeight / 2)
    ));
    
    // Triangle tip pointing down
    bubblePath.moveTo(width / 2 - 20, boxHeight - 2); 
    bubblePath.lineTo(width / 2, boxHeight + tipHeight);
    bubblePath.lineTo(width / 2 + 20, boxHeight - 2);
    bubblePath.close();

    canvas.drawPath(bubblePath, paint);
    
    // Draw Subtle Border
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawPath(bubblePath, borderPaint);
    
    // Draw Text
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 32.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas, 
      Offset((width - textPainter.width) / 2, (boxHeight - textPainter.height) / 2)
    );
    
    final image = await pictureRecorder.endRecording().toImage(width.toInt(), height.toInt());
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(shopDetailsControllerProvider(widget.shopId), (previous, next) {
      if (next is AsyncData<ShopDetails>) {
        final shop = next.value;
        _fetchRecentReviews(googlePlaceId: shop.googlePlaceId);
        _fetchRoute(shop);
      }
    });

    return Scaffold(
      backgroundColor: GlobalFunction.getContainerColor(),
      body: Consumer(
        builder: (context, ref, _) {
          final asyncData =
              ref.watch(shopDetailsControllerProvider(widget.shopId));
          return asyncData.when(
            data: (shop) => _buildBody(context, shop),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ShopDetails shop) {
    // Combine all available images for the carousel
    final List<String> allImages = [];
    
    // We can add the shop banner first if available
    if (shop.banner.isNotEmpty) {
      allImages.add(shop.banner);
    }
    
    // Add any additional images provided
    if (shop.additionalImages.isNotEmpty) {
      allImages.addAll(shop.additionalImages);
    }

    // Default fallback image if nothing is found
    if (allImages.isEmpty) {
      allImages.add('https://placehold.co/1200x800/png');
    }

    return CustomScrollView(
      slivers: [
        // 1. CAROUSEL & HEADER APP BAR
        SliverAppBar(
          expandedHeight: 320.h,
          pinned: true,
          stretch: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          leading: Padding(
            padding: EdgeInsets.all(8.r),
            child: CircleAvatar(
              backgroundColor: Colors.black.withValues(alpha: 0.4),
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 16.sp),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [StretchMode.zoomBackground],
            background: Stack(
              fit: StackFit.expand,
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    height: 380.h,
                    viewportFraction: 1.0,
                    enableInfiniteScroll: allImages.length > 1,
                    autoPlay: allImages.length > 1,
                    autoPlayInterval: const Duration(seconds: 4),
                    autoPlayAnimationDuration: const Duration(milliseconds: 800),
                    pauseAutoPlayOnTouch: true,
                    pauseAutoPlayOnManualNavigate: true,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _currentCarouselIndex = index;
                      });
                    },
                  ),
                  items: allImages.map((imageUrl) {
                    return Builder(
                      builder: (BuildContext context) {
                        return Container(
                          width: MediaQuery.of(context).size.width,
                          decoration: const BoxDecoration(
                            color: EcommerceAppColor.lightGray,
                          ),
                          child: CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                                color: EcommerceAppColor.primary.withValues(alpha: 0.1)),
                            errorWidget: (context, url, error) => const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                // Gradient Overlay for Readability
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.6, 1.0],
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                ),
                // Carousel Indicators
                if (allImages.length > 1)
                  Positioned(
                    bottom: 20.h,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: allImages.asMap().entries.map((entry) {
                          return Container(
                            width: _currentCarouselIndex == entry.key ? 20.w : 8.w,
                            height: 8.h,
                            margin: EdgeInsets.symmetric(horizontal: 4.w),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4.r),
                              color: _currentCarouselIndex == entry.key
                                  ? EcommerceAppColor.primary
                                  : Colors.white.withValues(alpha: 0.5),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // 2. STORE INFO BLOCK
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store Name & Logo
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        shop.name,
                        style: AppTextStyle(context).title.copyWith(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                      ),
                    ),
                    Gap(16.w),
                    if (shop.logo.isNotEmpty)
                      Container(
                        width: 64.w,
                        height: 64.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: EcommerceAppColor.primary.withValues(alpha: 0.2),
                            width: 2,
                          ),
                          image: DecorationImage(
                            image: CachedNetworkImageProvider(shop.logo),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                  ],
                ),
                
                if (shop.description != null && shop.description!.isNotEmpty) ...[
                  Gap(16.h),
                  Text(
                    shop.description!,
                    style: AppTextStyle(context).bodyText.copyWith(
                          color: EcommerceAppColor.gray,
                          height: 1.5,
                          fontSize: 15.sp,
                        ),
                  ),
                ],

                Gap(24.h),

                // Rating & Reviews Block (Google)
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: EcommerceAppColor.offWhite.withValues(alpha: 0.8)),
                    boxShadow: [
                      BoxShadow(
                        color: EcommerceAppColor.primary.withValues(alpha: 0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Google Logo Brand Area
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: EcommerceAppColor.offWhite.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Image.asset(
                          'assets/png/google_logo.png',
                          width: 32.w,
                          height: 32.w,
                        ),
                      ),
                      Gap(16.w),
                      // Rating Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  shop.rating > 0 ? shop.rating.toStringAsFixed(1) : 'N/A',
                                  style: AppTextStyle(context).title.copyWith(
                                        fontSize: 28.sp,
                                        fontWeight: FontWeight.w900,
                                        color: EcommerceAppColor.black,
                                      ),
                                ),
                                Gap(4.w),
                                Text(
                                  'rating',
                                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                                        color: EcommerceAppColor.gray,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                            Gap(4.h),
                            RatingBarIndicator(
                              rating: shop.rating,
                              itemBuilder: (_, __) => const Icon(
                                Icons.star_rounded,
                                color: EcommerceAppColor.carrotOrange,
                              ),
                              itemCount: 5,
                              itemSize: 16.sp,
                              unratedColor: EcommerceAppColor.offWhite,
                            ),
                          ],
                        ),
                      ),
                      
                      // Divider
                      Container(
                        width: 1,
                        height: 40.h,
                        color: EcommerceAppColor.offWhite,
                      ),
                      Gap(20.w),

                      // Review Count Column
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Google Reviews',
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.sp,
                                  color: EcommerceAppColor.gray,
                                ),
                          ),
                          Gap(4.h),
                          Row(
                            children: [
                              Text(
                                '${shop.totalReviews}',
                                style: AppTextStyle(context).bodyText.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16.sp,
                                    ),
                              ),
                              Gap(4.w),
                              Icon(
                                Icons.verified_rounded,
                                size: 14.sp,
                                color: Colors.blue,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Latest 2 Reviews
                _buildRecentReviews(googlePlaceId: shop.googlePlaceId),

                Gap(24.h),

                // Location Block
                Text(
                  'Location Details',
                  style: AppTextStyle(context).title.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Gap(16.h),
                Container(
                  height: 300.h,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: EcommerceAppColor.offWhite),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      if (shop.latitude != null && shop.longitude != null)
                        GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(shop.latitude!, shop.longitude!),
                            zoom: 14,
                          ),
                          onMapCreated: (controller) {
                            _mapController = controller;
                            _fetchRoute(shop);
                          },
                          markers: _markers,
                          polylines: _polylines,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          mapType: MapType.normal,
                          gestureRecognizers: {
                            Factory<OneSequenceGestureRecognizer>(
                              () => EagerGestureRecognizer(),
                            ),
                          },
                        )
                      else
                        const Center(child: Text('Map location not available')),
                    ],
                  ),
                ),
                Gap(16.h),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: EcommerceAppColor.primary.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: EcommerceAppColor.primary.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: EcommerceAppColor.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: EcommerceAppColor.primary,
                          size: 24.sp,
                        ),
                      ),
                      Gap(16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (shop.address.isNotEmpty) ...[
                              Text(
                                shop.address,
                                style: AppTextStyle(context).bodyText.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15.sp,
                                      height: 1.4,
                                    ),
                              ),
                              Gap(8.h),
                            ],
                            Row(
                              children: [
                                if (shop.city.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6.r),
                                      border: Border.all(color: EcommerceAppColor.offWhite),
                                    ),
                                    child: Text(
                                      shop.city,
                                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: EcommerceAppColor.gray,
                                          ),
                                    ),
                                  ),
                                if (shop.city.isNotEmpty && shop.pincode.isNotEmpty)
                                  Gap(8.w),
                                if (shop.pincode.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6.r),
                                      border: Border.all(color: EcommerceAppColor.offWhite),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.location_on_outlined, size: 14.sp, color: EcommerceAppColor.gray),
                                        Gap(4.w),
                                        Text(
                                          shop.pincode,
                                          style: AppTextStyle(context).bodyTextSmall.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: EcommerceAppColor.gray,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            if (shop.address.isEmpty && shop.city.isEmpty && shop.pincode.isEmpty)
                              Text(
                                'Location information is not available.',
                                style: AppTextStyle(context).bodyTextSmall.copyWith(
                                      color: EcommerceAppColor.gray,
                                      fontStyle: FontStyle.italic,
                                    ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                if (shop.banners.isNotEmpty) ...[
                  Gap(32.h),
                  Text(
                    'Promotions & Offers',
                    style: AppTextStyle(context).title.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Gap(16.h),
                  CarouselSlider.builder(
                    itemCount: shop.banners.length,
                    options: CarouselOptions(
                      height: 140.h,
                      viewportFraction: 0.95,
                      enableInfiniteScroll: shop.banners.length > 1,
                      autoPlay: shop.banners.length > 1,
                      autoPlayInterval: const Duration(seconds: 4),
                      autoPlayAnimationDuration: const Duration(milliseconds: 800),
                      pauseAutoPlayOnTouch: true,
                      pauseAutoPlayOnManualNavigate: true,
                      enlargeCenterPage: true,
                      padEnds: true,
                    ),
                    itemBuilder: (context, i, realIndex) => ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: CachedNetworkImage(
                        imageUrl: shop.banners[i].thumbnail,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                            color: EcommerceAppColor.primary.withValues(alpha: 0.1)),
                        errorWidget: (context, url, error) => const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey),
                      ),
                    ),
                  ),
                ],

                Gap(60.h),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentReviews({String? googlePlaceId}) {
    final shopsState = ref.watch(shopControllerProvider);
    final reviews = ref.watch(shopControllerProvider.notifier).review;

    if (_isFetchingReviews && reviews.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 16.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (reviews.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Gap(20.h),
        ...reviews.take(2).map((review) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: EcommerceAppColor.offWhite.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18.r,
                      backgroundColor: EcommerceAppColor.offWhite,
                      backgroundImage: review.customerProfile.isNotEmpty 
                          ? CachedNetworkImageProvider(review.customerProfile)
                          : null,
                      child: review.customerProfile.isEmpty 
                          ? Icon(Icons.person, size: 20.sp, color: EcommerceAppColor.gray)
                          : null,
                    ),
                    Gap(12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                review.customerName,
                                style: AppTextStyle(context).bodyText.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.sp,
                                ),
                              ),
                              if (googlePlaceId != null && googlePlaceId.isNotEmpty) ...[
                                Gap(6.w),
                                Image.asset(
                                  'assets/png/google_logo.png',
                                  width: 10.w,
                                  height: 10.w,
                                ),
                              ],
                            ],
                          ),
                          Text(
                            review.createdAt,
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                              fontSize: 11.sp,
                              color: EcommerceAppColor.gray,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: List.generate(5, (index) => Icon(
                        index < review.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 16.sp,
                        color: index < review.rating ? EcommerceAppColor.carrotOrange : EcommerceAppColor.offWhite,
                      )),
                    ),
                  ],
                ),
                if (review.description != null && review.description!.isNotEmpty) ...[
                  Gap(12.h),
                  Text(
                    review.description!,
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                      fontSize: 14.sp,
                      color: EcommerceAppColor.black.withValues(alpha: 0.8),
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        )),
        
        // Check on Google Link
        if (googlePlaceId != null && googlePlaceId.isNotEmpty) ...[
          Gap(4.h),
          InkWell(
            onTap: () async {
              final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=Google&query_place_id=$googlePlaceId');
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              }
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Check on Google',
                    style: AppTextStyle(context).bodyText.copyWith(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.blue,
                    ),
                  ),
                  Gap(6.w),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 14.sp,
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
