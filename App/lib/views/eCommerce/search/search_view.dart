import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/active_orders_bubble_widget.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/search/search_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';

/// Search view showing search suggestions and product discovery
class EcommerceSearchView extends ConsumerStatefulWidget {
  const EcommerceSearchView({super.key});

  @override
  ConsumerState<EcommerceSearchView> createState() =>
      _EcommerceSearchViewState();
}

class _EcommerceSearchViewState extends ConsumerState<EcommerceSearchView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';
  AddAddress? _lastKnownLocation;

  // Animated hint state
  Timer? _hintTimer;
  int _hintIndex = 0;
  final List<String> _hintCategories = ['fishes', 'prawns', 'crabs'];

  @override
  void initState() {
    super.initState();
    _startHintTimer();
    // Load search suggestions when view opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchControllerProvider.notifier).getSearchSuggestions();
      _lastKnownLocation = ref.read(selectedLocationAddress);
    });

    // Add scroll listener for infinite scroll
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    // Check if user has scrolled to 70% of the content
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.7) {
      final searchState = ref.read(searchControllerProvider);

      if (_searchQuery.isEmpty) {
        // Load more random products if there are more and not already loading
        if (searchState.hasMoreRandom && !searchState.isLoadingMore) {
          ref.read(searchControllerProvider.notifier).loadMoreRandomProducts();
        }
      } else {
        // Load more search results if there are more and not already loading
        if (searchState.hasMoreSearchResults && !searchState.isLoadingMoreSearch) {
          ref
              .read(searchControllerProvider.notifier)
              .loadMoreSearchResults(_searchQuery);
        }
      }
    }
  }

  void _startHintTimer() {
    _hintTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted && _searchController.text.isEmpty) {
        setState(() {
          _hintIndex = (_hintIndex + 1) % _hintCategories.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _hintTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    final searchState = ref.watch(searchControllerProvider);
    final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();

    // Watch for location changes by comparing IDs
    final currentLocation = ref.watch(selectedLocationAddress);
    if (_lastKnownLocation?.addressId != currentLocation?.addressId &&
        _lastKnownLocation != null) {
      debugPrint(
          '🔄 Location changed in search view (${_lastKnownLocation?.addressId} -> ${currentLocation?.addressId}), refreshing...');
      // Schedule refresh after build completes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(searchControllerProvider.notifier).refresh();
      });
    }
    _lastKnownLocation = currentLocation;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : EcommerceAppColor.offWhite,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Column(
            children: [
              // Space for floating header
              Gap(MediaQuery.of(context).padding.top + 70.h),

              // Content area
              Expanded(
                child: searchState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : (searchState.errorMessage != null &&
                            searchState.randomVariants.isEmpty &&
                            searchState.searchResults.isEmpty)
                        ? _buildErrorState(isDark, searchState.errorMessage!)
                        : RefreshIndicator(
                            onRefresh: () async {
                              await ref
                                  .read(searchControllerProvider.notifier)
                                  .refresh();
                            },
                            child: _searchQuery.isEmpty
                                ? _buildSuggestionsView(
                                    isDark, searchState, isLoggedIn)
                                : searchState.isSearching
                                    ? const Center(
                                        child: CircularProgressIndicator())
                                    : _buildSearchResults(
                                        isDark, searchState.searchResults),
                          ),
              ),
            ],
          ),
          const CartBubbleWidget(),
          
          // New Floating Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8.h,
                    bottom: 12.h,
                    left: 12.w,
                    right: 16.w,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Modern Back Button
                      IconButton(
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            // If we are in the tab view, switch back to Home index (0)
                            ref.read(selectedTabIndexProvider.notifier).state = 0;
                            ref.read(bottomTabControllerProvider).jumpToPage(0);
                          }
                        },
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20.sp,
                          color: Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50.r),
                          ),
                        ),
                      ),
                      Gap(8.w),
                      // Capsule Search Field
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              // Animated Hint Text
                              if (_searchController.text.isEmpty)
                                Padding(
                                  padding: EdgeInsets.only(left: 48.w),
                                  child: Row(
                                    children: [
                                      Text(
                                        'Search ',
                                        style: TextStyle(
                                          color: Colors.black38,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 150.w, // Fixed width to prevent shifting
                                        child: AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 600),
                                          transitionBuilder: (Widget child, Animation<double> animation) {
                                            final isIncoming = child.key == ValueKey<int>(_hintIndex);
                                            final tween = isIncoming
                                                ? Tween<Offset>(begin: const Offset(0, 1.2), end: Offset.zero)
                                                : Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero);

                                            return FadeTransition(
                                              opacity: animation,
                                              child: SlideTransition(
                                                position: tween.animate(CurvedAnimation(
                                                  parent: animation,
                                                  curve: Curves.easeInOutQuart,
                                                )),
                                                child: child,
                                              ),
                                            );
                                          },
                                          child: Align(
                                            key: ValueKey<int>(_hintIndex),
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              _hintCategories[_hintIndex],
                                              style: TextStyle(
                                                color: Colors.blue.shade700,
                                                fontSize: 16.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              TextField(
                                controller: _searchController,
                                onChanged: (val) {
                                  setState(() {
                                    _searchQuery = val;
                                  });
                                  // Trigger real-time search API call
                                  if (val.trim().length >= 1) {
                                    ref
                                        .read(searchControllerProvider.notifier)
                                        .searchVariants(val);
                                  } else {
                                    ref
                                        .read(searchControllerProvider.notifier)
                                        .clearSearchResults();
                                  }
                                },
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: Colors.black87,
                                ),
                                decoration: InputDecoration(
                                  hintText: '', // Handled by overlay
                                  prefixIcon: Icon(
                                    Icons.search_rounded,
                                    size: 20.sp,
                                    color: Colors.black38,
                                  ),
                                  suffixIcon: _searchQuery.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(
                                            Icons.close_rounded,
                                            size: 18.sp,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {
                                              _searchQuery = '';
                                            });
                                            ref
                                                .read(searchControllerProvider.notifier)
                                                .clearSearchResults();
                                          },
                                        )
                                      : null,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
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
            ),
          ),
        ],
      ),
    );
  }

  /// Build search suggestions view (Recent + Discover sections)
  Widget _buildSuggestionsView(
    bool isDark,
    SearchSuggestionsState searchState,
    bool isLoggedIn,
  ) {
    final hasRecentSearches =
        false; // searchState.latestSearched.isNotEmpty; // Disabling search history
    final hasRandomVariants = searchState.randomVariants.isNotEmpty;

    if (!hasRecentSearches && !hasRandomVariants) {
      return _buildEmptyState(isDark);
    }

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(16.h),

          // Recent Searches Section (only for logged-in users with history)
          if (isLoggedIn && hasRecentSearches) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Searches',
                    style: AppTextStyle(context).title.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  TextButton(
                    onPressed: () async {
                      // Show confirmation dialog
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Clear Search History'),
                          content: const Text(
                              'Are you sure you want to clear your search history?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true && mounted) {
                        await ref
                            .read(searchControllerProvider.notifier)
                            .clearSearchHistory();
                      }
                    },
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: EcommerceAppColor.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Gap(12.h),
            _buildProductGrid(searchState.latestSearched),
            Gap(24.h),
          ],

          // Discover Products Section
          if (hasRandomVariants) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                hasRecentSearches ? 'Discover More' : 'Discover Products',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Gap(12.h),
            _buildProductGrid(searchState.randomVariants),
            // Loading indicator for infinite scroll
            if (searchState.isLoadingMore) ...[
              Gap(16.h),
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: const CircularProgressIndicator(),
                ),
              ),
            ],
            Gap(120
                .h), // Extra padding to avoid ribbon banner and bottom navbar
          ],
        ],
      ),
    );
  }

  /// Build search results view (filtered products)
  Widget _buildSearchResults(bool isDark, List variants) {
    if (variants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64.sp,
              color: isDark ? Colors.white24 : Colors.black26,
            ),
            Gap(16.h),
            Text(
              'No products found',
              style: TextStyle(
                fontSize: 16.sp,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            Gap(8.h),
            Text(
              'Try searching with different keywords',
              style: TextStyle(
                fontSize: 14.sp,
                color: isDark ? Colors.white54 : Colors.black38,
              ),
            ),
          ],
        ),
      );
    }

    final searchState = ref.watch(searchControllerProvider);

    return SingleChildScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          Gap(16.h),
          _buildProductGrid(variants),
          // Loading indicator for infinite scroll
          if (searchState.isLoadingMoreSearch) ...[
            Gap(16.h),
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: const CircularProgressIndicator(),
              ),
            ),
          ],
          Gap(100.h), // Bottom padding
        ],
      ),
    );
  }

  /// Build product grid
  Widget _buildProductGrid(List variants) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.64,
      ),
      itemCount: variants.length,
      itemBuilder: (context, index) {
        return PopularProductCard(
          variant: variants[index],
          width: double.infinity,
          paddingRight: 0,
          margin: EdgeInsets.zero,
          hideCartButton: false, // Show add button for variant selection
          onTap: () {
            context.nav.pushNamed(
              Routes.getParentProductViewRouteName(
                  AppConstants.appServiceName),
              arguments: variants[index].productId,
            );
          },
        );
      },
    );
  }

  /// Build empty state - matches dashboard "not delivering" message
  Widget _buildEmptyState(bool isDark) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 200,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_off,
                  size: 80.sp,
                  color: (isDark ? Colors.white : Colors.black)
                      .withValues(alpha: 0.3),
                ),
                Gap(24.h),
                Text(
                  'We are not delivering to this location currently',
                  textAlign: TextAlign.center,
                  style: AppTextStyle(context).title.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Gap(12.h),
                Text(
                  'Please try a different location or check back later',
                  textAlign: TextAlign.center,
                  style: AppTextStyle(context).bodyText.copyWith(
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build error state
  Widget _buildErrorState(bool isDark, String errorMessage) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48.sp,
              color: Colors.red,
            ),
            SizedBox(height: 16.h),
            Text(
              'Failed to load suggestions',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              errorMessage,
              style: TextStyle(
                fontSize: 12.sp,
                color: isDark ? Colors.white54 : Colors.black38,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () {
                ref.read(searchControllerProvider.notifier).refresh();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
