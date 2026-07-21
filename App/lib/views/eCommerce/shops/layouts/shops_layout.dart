import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard.dart';
import 'package:fishmongers/models/eCommerce/shop/shop.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/common/google_distance_service_provider.dart';
import 'package:fishmongers/views/eCommerce/shops/components/shop_card.dart';

class EcommerceShopsLayout extends ConsumerStatefulWidget {
  final String? cityName;
  const EcommerceShopsLayout({super.key, this.cityName});

  @override
  ConsumerState<EcommerceShopsLayout> createState() =>
      _EcommerceShopsLayoutState();
}

class _EcommerceShopsLayoutState extends ConsumerState<EcommerceShopsLayout> {
  final ScrollController _scrollController = ScrollController();

  late String? _selectedCity;
  int _page = 1;
  final int _perPage = 20;

  double? _userLat;
  double? _userLng;
  final Map<int, double> _shopDistances = {};

  @override
  void initState() {
    super.initState();
    _selectedCity = widget.cityName;
    _loadUserLocation();
    ref.read(shopControllerProvider.notifier).clearShops();
    _fetchShops(isPagination: false);
    _scrollController.addListener(_scrollListener);
  }

  Future<void> _loadUserLocation() async {
    final addr = await ref.read(hiveServiceProvider).getDefaultAddress();
    if (mounted) {
      setState(() {
        _userLat = double.tryParse(addr?.latitude ?? '');
        _userLng = double.tryParse(addr?.longitude ?? '');
      });
    }
  }

  Future<void> _calculateDistances() async {
    if (_userLat == null || _userLng == null) return;
    final shops = ref.read(shopControllerProvider.notifier).shops;
    final svc = ref.read(googleDistanceServiceProvider);
    for (final shop in shops) {
      if (shop.latitude != null &&
          shop.longitude != null &&
          !_shopDistances.containsKey(shop.id)) {
        final d = await svc.calculateDistance(
          originLat: _userLat!,
          originLng: _userLng!,
          destLat: shop.latitude!,
          destLng: shop.longitude!,
        );
        if (d != null && mounted) setState(() => _shopDistances[shop.id] = d);
      }
    }
  }

  bool _isNearby(Shop shop) {
    if (_userLat == null || _userLng == null || shop.latitude == null || shop.longitude == null) return true;
    final d = _shopDistances[shop.id];
    if (d == null) { _calculateDistances(); return true; }
    return d <= 10.0;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset >= _scrollController.position.maxScrollExtent &&
        ref.read(shopControllerProvider.notifier).shops.length <
            (ref.read(shopControllerProvider.notifier).total ?? 0) &&
        !ref.read(shopControllerProvider)) {
      _page++;
      _fetchShops(isPagination: true);
    }
  }

  void _fetchShops({required bool isPagination}) {
    ref.read(shopControllerProvider.notifier).getShops(
      page: _page,
      perPage: _perPage,
      isPagination: isPagination,
      useLocation: _selectedCity == null,
      city: _selectedCity,
    ).then((_) => _calculateDistances());
  }

  void _switchCity(String cityName) {
    if (_selectedCity == cityName) return;
    setState(() {
      _selectedCity = cityName;
      _page = 1;
      _shopDistances.clear();
    });
    ref.read(shopControllerProvider.notifier).clearShops();
    _fetchShops(isPagination: false);
  }

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(dashboardControllerProvider);
    final cities = dashState.valueOrNull?.cities ?? [];

    // Find the image for the selected city
    final CityStatus? currentCityData = cities.isEmpty
        ? null
        : cities.cast<CityStatus?>().firstWhere(
            (c) => c?.name == _selectedCity,
            orElse: () => cities.isNotEmpty ? cities.first : null,
          );

    return Scaffold(
      backgroundColor: colors(context).accentColor,
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _CityHeroSliver(
            cityName: _selectedCity,
            cityImage: currentCityData?.image,
          ),
          if (cities.length > 1)
            _CitySwitcherSliver(
              cities: cities,
              selectedCity: _selectedCity,
              onCitySelected: _switchCity,
            ),
        ],
        body: _ShopListBody(
          selectedCity: _selectedCity,
          isNearby: (_) => true, // Backend already filters by delivery radius
          onRefresh: () async {
            _page = 1;
            _fetchShops(isPagination: false);
          },
        ),
      ),
    );
  }
}

// ─── Hero sliver ────────────────────────────────────────────────────────────

class _CityHeroSliver extends StatelessWidget {
  final String? cityName;
  final String? cityImage;
  const _CityHeroSliver({this.cityName, this.cityImage});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200.h,
      pinned: true,
      stretch: true,
      backgroundColor: EcommerceAppColor.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground, StretchMode.fadeTitle],
        titlePadding: EdgeInsets.only(left: 16.w, bottom: 14.h),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              cityName != null ? 'Stores in' : 'All Stores',
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 11.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
            if (cityName != null)
              Text(
                cityName!,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (cityImage != null)
              CachedNetworkImage(
                imageUrl: cityImage!,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: EcommerceAppColor.primary),
                errorWidget: (_, __, ___) => _GradientFallback(),
              )
            else
              _GradientFallback(),
            // Dark gradient overlay for text legibility
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.15),
                    Colors.black.withOpacity(0.55),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientFallback extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            EcommerceAppColor.primary,
            EcommerceAppColor.primaryDark,
          ],
        ),
      ),
      child: Center(
        child: Icon(Icons.location_city, color: Colors.white.withOpacity(0.3), size: 80.sp),
      ),
    );
  }
}

// ─── City switcher sliver ────────────────────────────────────────────────────

class _CitySwitcherSliver extends StatelessWidget {
  final List<CityStatus> cities;
  final String? selectedCity;
  final ValueChanged<String> onCitySelected;

  const _CitySwitcherSliver({
    required this.cities,
    required this.selectedCity,
    required this.onCitySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 16.w, bottom: 8.h),
              child: Text(
                'Browse by city',
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: EcommerceAppColor.gray,
                    ),
              ),
            ),
            SizedBox(
              height: 80.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: cities.length,
                separatorBuilder: (_, __) => Gap(10.w),
                itemBuilder: (context, i) {
                  final city = cities[i];
                  final isSelected = city.name == selectedCity;
                  return GestureDetector(
                    onTap: () => onCitySelected(city.name),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 64.w,
                      child: Column(
                        children: [
                          Container(
                            width: 48.w,
                            height: 48.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? EcommerceAppColor.primary
                                    : Colors.grey.shade300,
                                width: isSelected ? 2.5 : 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: EcommerceAppColor.primary.withOpacity(0.25),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      )
                                    ]
                                  : [],
                            ),
                            child: ClipOval(
                              child: city.image != null
                                  ? CachedNetworkImage(
                                      imageUrl: city.image!,
                                      fit: BoxFit.cover,
                                      errorWidget: (_, __, ___) => _CityIconFallback(isSelected: isSelected),
                                    )
                                  : _CityIconFallback(isSelected: isSelected),
                            ),
                          ),
                          Gap(4.h),
                          Text(
                            city.name,
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                              color: isSelected
                                  ? EcommerceAppColor.primary
                                  : EcommerceAppColor.gray,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityIconFallback extends StatelessWidget {
  final bool isSelected;
  const _CityIconFallback({this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isSelected
          ? EcommerceAppColor.primary.withOpacity(0.1)
          : Colors.grey.shade100,
      child: Icon(
        Icons.location_city,
        color: isSelected ? EcommerceAppColor.primary : Colors.grey,
        size: 22.sp,
      ),
    );
  }
}

// ─── Shop list body ──────────────────────────────────────────────────────────

class _ShopListBody extends ConsumerWidget {
  final String? selectedCity;
  final bool Function(Shop) isNearby;
  final Future<void> Function() onRefresh;

  const _ShopListBody({
    required this.selectedCity,
    required this.isNearby,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(shopControllerProvider);
    final shops = ref.watch(shopControllerProvider.notifier).shops;

    if (loading && shops.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (shops.isEmpty) {
      return _EmptyState(cityName: selectedCity);
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: AnimationLimiter(
        child: ListView.builder(
          padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
          itemCount: shops.length + (loading ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == shops.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            return AnimationConfiguration.staggeredList(
              position: index,
              duration: const Duration(milliseconds: 350),
              child: SlideAnimation(
                verticalOffset: 30,
                child: FadeInAnimation(
                  child: ShopCard(shop: shops[index], isNearby: isNearby(shops[index])),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String? cityName;
  const _EmptyState({this.cityName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_outlined, size: 64.sp, color: Colors.grey.shade400),
          Gap(16.h),
          Text(
            cityName != null ? 'No stores in $cityName' : 'No stores nearby',
            style: AppTextStyle(context).subTitle.copyWith(
                  color: Colors.grey.shade600,
                  fontSize: 16.sp,
                ),
          ),
          Gap(8.h),
          Text(
            'Try selecting a different city above',
            style: AppTextStyle(context).bodyTextSmall,
          ),
        ],
      ),
    );
  }
}
