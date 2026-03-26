import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/custom_search_field.dart';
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

  @override
  void initState() {
    super.initState();
    // Load search suggestions when view opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(searchControllerProvider.notifier).getSearchSuggestions();
      _lastKnownLocation = ref.read(selectedLocationAddress);
    });

    // Add scroll listener for infinite scroll
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_searchQuery.isNotEmpty) return; // Only apply to suggestions view

    // Check if user has scrolled to 80% of the content
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final searchState = ref.read(searchControllerProvider);

      // Load more if there are more items and not already loading
      if (searchState.hasMoreRandom && !searchState.isLoadingMore) {
        ref.read(searchControllerProvider.notifier).loadMoreRandomProducts();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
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
      appBar: mainAppbar(
        context,
        title: 'Search Products',
        showLeading: false,
        showCart: false,
      ),
      backgroundColor: isDark ? Colors.black : EcommerceAppColor.offWhite,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Column(
            children: [
              // Search bar at the top
              Container(
                padding: EdgeInsets.all(16.w),
                color: isDark ? Colors.grey[900] : Colors.white,
                child: AbsorbPointer(
                  absorbing: false, // Always allow search input
                  child: Opacity(
                    opacity: 1.0,
                    child: CustomSearchField(
                      name: 'product_search',
                      hintText: 'Search for products...',
                      textInputType: TextInputType.text,
                      controller: _searchController,
                      widget: Container(
                        margin: EdgeInsets.all(10.sp),
                        child: SvgPicture.asset(
                          Assets.svg.searchHome,
                          colorFilter: ColorFilter.mode(
                            isDark
                                ? Colors.white
                                : EcommerceAppColor.primaryDark,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      fillColor: isDark
                          ? Colors.grey[850]
                          : EcommerceAppColor.offWhite,
                      borderColor:
                          isDark ? Colors.grey[700]! : Colors.grey[300]!,
                      borderWidth: 1,
                      suffixWidget: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: isDark ? Colors.white70 : Colors.black54,
                                size: 20.sp,
                              ),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _searchQuery = '';
                                });
                                ref
                                    .read(searchControllerProvider.notifier)
                                    .clearSearchResults();
                              },
                            )
                          : null,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value ?? '';
                        });
                        // Trigger real-time search API call
                        if (_searchQuery.trim().length >= 1) {
                          ref
                              .read(searchControllerProvider.notifier)
                              .searchVariants(_searchQuery);
                        } else {
                          ref
                              .read(searchControllerProvider.notifier)
                              .clearSearchResults();
                        }
                      },
                    ),
                  ),
                ),
              ),

              // Content area
              Expanded(
                child: searchState.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : searchState.errorMessage != null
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

    return GridView.builder(
      padding:
          EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 100.h), // Added bottom padding
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.70,
      ),
      itemCount: variants.length,
      itemBuilder: (context, index) {
        final variant = variants[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: PopularProductCard(
            variant: variant,
            width: double.infinity,
            paddingRight: 0,
            margin: EdgeInsets.zero,
            hideCartButton: false, // Show add button for variant selection
            onTap: () {
              // Track variant view
              // ref
              //     .read(searchControllerProvider.notifier)
              //     .trackVariantView(variant.id); // Disabling search history tracking

              // Navigate to parent product page
              context.nav.pushNamed(
                Routes.getParentProductViewRouteName(
                    AppConstants.appServiceName),
                arguments: variant.productId,
              );
            },
          ),
        );
      },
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
        childAspectRatio: 0.70,
      ),
      itemCount: variants.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: PopularProductCard(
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
          ),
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
