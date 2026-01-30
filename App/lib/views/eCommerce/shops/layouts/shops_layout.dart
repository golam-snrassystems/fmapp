import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/models/eCommerce/shop/shop.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/common/google_distance_service_provider.dart';
import 'package:fishmongers/views/eCommerce/shops/components/shop_card.dart';

class EcommerceShopsLayout extends ConsumerStatefulWidget {
  const EcommerceShopsLayout({super.key});

  @override
  ConsumerState<EcommerceShopsLayout> createState() =>
      _EcommerceShopsLayoutState();
}

class _EcommerceShopsLayoutState extends ConsumerState<EcommerceShopsLayout> {
  final ScrollController scrollController = ScrollController();

  int page = 1;
  final int perPage = 20;
  bool scrollLoading = false;

  double? userLatitude;
  double? userLongitude;
  final Map<int, double> shopDistances = {};

  @override
  void initState() {
    super.initState();
    _loadUserLocation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchShops(isPagination: false);
    });
    scrollController.addListener(_scrollListener);
  }

  Future<void> _loadUserLocation() async {
    final defaultAddress = await ref.read(hiveServiceProvider).getDefaultAddress();
    setState(() {
      userLatitude = double.tryParse(defaultAddress?.latitude ?? '');
      userLongitude = double.tryParse(defaultAddress?.longitude ?? '');
    });
  }

  Future<void> _calculateShopDistances() async {
    if (userLatitude == null || userLongitude == null) return;
    
    final shops = ref.read(shopControllerProvider.notifier).shops;
    final distanceService = ref.read(googleDistanceServiceProvider);
    
    for (int i = 0; i < shops.length; i++) {
      final shop = shops[i];
      if (shop.latitude != null && shop.longitude != null && !shopDistances.containsKey(shop.id)) {
        final distance = await distanceService.calculateDistance(
          originLat: userLatitude!,
          originLng: userLongitude!,
          destLat: shop.latitude!,
          destLng: shop.longitude!,
        );
        
        if (distance != null && mounted) {
          setState(() {
            shopDistances[shop.id] = distance;
          });
        }
      }
    }
  }

  bool _isNearby(Shop shop) {
    if (userLatitude == null || userLongitude == null || shop.latitude == null || shop.longitude == null) {
      return true; // Assume nearby if no location data
    }
    
    final distance = shopDistances[shop.id];
    if (distance == null) {
      // If distance hasn't been calculated yet, assume nearby and calculate in background
      _calculateShopDistances();
      return true;
    }
    
    return distance <= 10.0; // 10 km radius
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (scrollController.offset >= scrollController.position.maxScrollExtent &&
        ref.read(shopControllerProvider.notifier).shops.length <
            ref.read(shopControllerProvider.notifier).total! &&
        !ref.read(shopControllerProvider)) {
      scrollLoading = true;
      page++;
      _fetchShops(isPagination: true);
    }
  }

  void _fetchShops({required bool isPagination}) {
    ref.read(shopControllerProvider.notifier).getShops(
          page: page,
          perPage: perPage,
          isPagination: isPagination,
          useLocation: true,
        ).then((_) {
          _calculateShopDistances();
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shops'),
      ),
      backgroundColor: colors(context).accentColor,
      body: AnimationLimiter(
        child: Consumer(
          builder: (context, ref, child) {
            final shopProvider = ref.watch(shopControllerProvider);
            final shops = ref.watch(shopControllerProvider.notifier).shops;

            if (shopProvider && !scrollLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (shops.isEmpty && !shopProvider) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.store_outlined, size: 64.sp, color: Colors.grey),
                    SizedBox(height: 16.h),
                    Text(
                      'No shops nearby',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Try changing your delivery address',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                page = 1;
                _fetchShops(isPagination: false);
              },
              child: ListView.builder(
                controller: scrollController,
                padding: EdgeInsets.symmetric(vertical: 10.h),
                itemCount: shops.length,
                itemBuilder: (context, index) {
                  final Shop shop = shops[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      child: FadeInAnimation(
                        child: ShopCard(shop: shop, isNearby: _isNearby(shop)),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
