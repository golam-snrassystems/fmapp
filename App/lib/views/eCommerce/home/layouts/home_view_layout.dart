import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/components/ecommerce/loading_wrapper_widget.dart';
import 'package:fishmongers/components/ecommerce/guest_location_permission_dialog.dart';
import 'package:fishmongers/components/ecommerce/no_delivery_overlay.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_controller.dart';
import 'package:fishmongers/controllers/eCommerce/flash_sales/flash_sales_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart' as cat;
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/categories/components/sub_categories_bottom_sheet.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_modal_bottom_sheet.dart';
import 'package:fishmongers/views/eCommerce/home/components/category_card.dart';
import 'package:fishmongers/views/eCommerce/home/components/home_shimmer_loader.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/views/eCommerce/home/components/special_category_section.dart';
import 'package:fishmongers/views/eCommerce/home/components/price_category_card.dart';
import 'package:fishmongers/models/eCommerce/category/price_category.dart';
import 'package:fishmongers/views/eCommerce/home/components/story_section.dart';
import 'package:fishmongers/views/eCommerce/home/components/view_more.dart';
import 'package:slide_countdown/slide_countdown.dart';
import 'package:fishmongers/services/eCommerce/delivery_windows/delivery_windows_provider.dart';

import '../../../../controllers/eCommerce/dashboard/dashboard_controller.dart';
import '../../../../controllers/eCommerce/shop/shop_controller.dart';
import '../../../../controllers/eCommerce/bulk_enquiry/bulk_cart_controller.dart';
import '../../../../controllers/eCommerce/cart/cart_controller.dart';
import '../../../../controllers/eCommerce/order/active_orders_controller.dart';
import '../../../../models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import '../components/banner_widget.dart';
import '../components/blogs_section.dart';
import '../components/cities_we_serve_section.dart';
import '../components/our_stores_section.dart';
import '../../../../models/eCommerce/dashboard/dashboard.dart' as dash;
import '../../../../models/eCommerce/dashboard/dashboard_section.dart';
import '../components/ads_carousel_widget.dart';
import '../components/flash_sales_section.dart';
import '../components/ad_popup_dialog.dart';
import '../components/floating_ad_bubble.dart';
import '../../../../models/eCommerce/ad/featured_ad.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../components/informational_tab_ribbon.dart';
import '../components/home_search_suggestion_list.dart';
import '../components/scrolling_sections_widget.dart';
import '../components/bottom_modal_ads_section.dart';
import '../../../../controllers/eCommerce/search/search_controller.dart';

class EcommerceHomeViewLayout extends ConsumerStatefulWidget {
  const EcommerceHomeViewLayout({super.key});

  @override
  ConsumerState<EcommerceHomeViewLayout> createState() =>
      _EcommerceHomeViewLayoutState();
}

class _EcommerceHomeViewLayoutState
    extends ConsumerState<EcommerceHomeViewLayout>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController productSearchController = TextEditingController();
  PageController pageController = PageController();
  final ScrollController scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  final LayerLink _searchLayerLink = LayerLink();
  OverlayEntry? _searchOverlayEntry;
  bool isLocationHeaderHovered = false;

  final List<cat.SubCategory> subCategories = [];
  static final List<FeaturedAd> _bubbleAds = [];
  static bool _hasClosedInitialPopup = false;
  bool _isLocationDialogActive = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.refresh(currentPageController.notifier).state;

      // Initialize selected location address for logged-in users
      if (ref.read(hiveServiceProvider).userIsLoggedIn()) {
        // First check if there's a previously selected location address in Hive
        final savedLocationAddress =
            await ref.read(hiveServiceProvider).getSelectedLocationAddress();

        // If saved location is temporary (no addressId), keep the current location but fetch addresses in background
        if (savedLocationAddress != null &&
            savedLocationAddress.addressId == null) {
          debugPrint(
              'ℹ️ Temporary address detected (current location). Maintaining current location.');
          // Keep the current location (temporary address with lat/lng)
          if (mounted) {
            ref.read(selectedLocationAddress.notifier).state =
                savedLocationAddress;
            debugPrint(
                '✅ Kept current location: lat=${savedLocationAddress.latitude}, lng=${savedLocationAddress.longitude}');

            // Fetch user's addresses in background for later use (don't auto-switch)
            try {
              await ref.read(addressControllerProvider.notifier).getAddress();
              debugPrint('✅ Loaded user addresses in background');

              // If user has no saved addresses, auto-create one from current location
              if (mounted) {
                final addressList =
                    ref.read(addressControllerProvider.notifier).addressList;
                if (addressList.isEmpty) {
                  debugPrint(
                      'ℹ️ No saved addresses found. Auto-creating address from current location...');

                  // Get logged-in user info
                  final userInfo =
                      await ref.read(hiveServiceProvider).getUserInfo();
                  if (userInfo != null) {
                    // Create address from current location with user's name and phone
                    final newAddress = AddAddress(
                      name: userInfo.name ?? 'User',
                      phone: userInfo.phone ?? '',
                      area: savedLocationAddress.area ?? 'Current Location',
                      flatNo: '',
                      postCode: '',
                      addressLine: savedLocationAddress.addressLine ??
                          'Current Location',
                      addressLine2: '',
                      addressType: 'home',
                      latitude: savedLocationAddress.latitude,
                      longitude: savedLocationAddress.longitude,
                      isDefault: true,
                    );

                    // Save the address via API
                    final response = await ref
                        .read(addressControllerProvider.notifier)
                        .addAddress(addAddress: newAddress);

                    if (response.isSuccess && mounted) {
                      debugPrint(
                          '✅ Auto-created address from current location');
                      // Reload addresses to get the newly created address with its ID
                      await ref
                          .read(addressControllerProvider.notifier)
                          .getAddress();

                      // Set the newly created address as selected
                      final updatedAddressList = ref
                          .read(addressControllerProvider.notifier)
                          .addressList;
                      if (updatedAddressList.isNotEmpty && mounted) {
                        final createdAddress = updatedAddressList.first;
                        ref.read(selectedLocationAddress.notifier).state =
                            createdAddress;
                        await ref
                            .read(hiveServiceProvider)
                            .saveSelectedLocationAddress(
                                address: createdAddress);
                        if (createdAddress.addressId != null) {
                          await ref
                              .read(hiveServiceProvider)
                              .setLastSelectedAddressId(
                                  createdAddress.addressId);
                        }
                        debugPrint(
                            '✅ Selected auto-created address: ${createdAddress.addressLine}');
                      }
                    } else {
                      debugPrint(
                          '⚠️ Failed to auto-create address: ${response.message}');
                    }
                  }
                }
              }
            } catch (e) {
              debugPrint('⚠️ Failed to fetch addresses: $e');
            }
          }
        } else if (savedLocationAddress != null) {
          // Normal saved location with addressId
          if (mounted) {
            ref.read(selectedLocationAddress.notifier).state =
                savedLocationAddress;
            debugPrint(
                '✅ Loaded saved location address: ${savedLocationAddress.addressLine}');
          }
        } else if (mounted && ref.read(selectedLocationAddress) == null) {
          // If no saved location, try to use default address
          final defaultAddress =
              await ref.read(hiveServiceProvider).getDefaultAddress();
          if (!mounted) {
            return; // Check if widget is still mounted after async operation
          }

          if (defaultAddress != null) {
            ref.read(selectedLocationAddress.notifier).state = defaultAddress;

            if (!mounted) return; // Check before next async operation
            await ref
                .read(hiveServiceProvider)
                .saveSelectedLocationAddress(address: defaultAddress);

            if (!mounted) return; // Check before accessing ref again
            // Store the address ID for cart synchronization
            if (defaultAddress.addressId != null) {
              await ref
                  .read(hiveServiceProvider)
                  .setLastSelectedAddressId(defaultAddress.addressId);
            }
            debugPrint(
                '✅ Using default address: ${defaultAddress.addressLine}');
          }
        }
      } else {
        // For guest users, prioritize selected_location_address (from modal)
        // Then fall back to guest_location (from initial permission dialog)

        // 1. Try selected_location_address first (most recent selection)
        final savedLocationAddress =
            await ref.read(hiveServiceProvider).getSelectedLocationAddress();

        if (savedLocationAddress != null) {
          if (mounted) {
            ref.read(selectedLocationAddress.notifier).state =
                savedLocationAddress;
            debugPrint(
                '✅ Loaded guest location from selected_location_address: ${savedLocationAddress.addressLine}');
          }
        } else {
          // 2. Fall back to guest_location (legacy storage)
          final box = Hive.box(AppConstants.userBox);
          final guestLocationData = box.get('guest_location');

          if (guestLocationData != null && guestLocationData is Map) {
            try {
              final guestAddress = AddAddress(
                addressId: 0,
                name: 'Guest Location',
                phone: '',
                area: guestLocationData['area'] ?? '', // Load area from Hive
                flatNo: '',
                postCode: '',
                addressLine: guestLocationData['address'] ?? 'Guest Location',
                addressLine2: null,
                addressType: 'guest',
                latitude: guestLocationData['latitude']?.toString(),
                longitude: guestLocationData['longitude']?.toString(),
                isDefault: true,
                pincode: guestLocationData['pincode'],
              );

              if (mounted) {
                ref.read(selectedLocationAddress.notifier).state = guestAddress;
                await ref.read(hiveServiceProvider).saveSelectedLocationAddress(
                      address: guestAddress,
                    );
                debugPrint(
                    '✅ Loaded guest location from guest_location (legacy): ${guestAddress.addressLine}');
              }
            } catch (e) {
              debugPrint('⚠️ Failed to load guest location from Hive: $e');
            }
          }
        }
      }

      // Refresh data only if needed
      if (!mounted) return; // Check before ref usage

      final dashboardState = ref.read(dashboardControllerProvider);
      final hasData = dashboardState.hasValue;

      // Only invalidate and fetch if we don't have data yet (first load)
      if (!hasData) {
        if (!mounted) return;
        ref.read(shopControllerProvider.notifier).clearShops();

        // Only invalidate dashboard if user is logged in (guests don't need it)
        final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
        if (isLoggedIn && mounted) {
          ref.invalidate(dashboardControllerProvider);
        }

        if (!mounted) return;
        ref.invalidate(flashSalesListControllerProvider);

        // Fetch fresh data only if still mounted
        if (mounted) {
          ref
              .read(flashSalesListControllerProvider.notifier)
              .getFlashSalesList();
          ref.read(shopControllerProvider.notifier).getShops(
                page: 1,
                perPage: 10,
                isPagination: false,
              );
        }
      } else {
        // We have cached data, just refresh shops if needed
        if (!mounted) return;
        final shops = ref.read(shopControllerProvider.notifier).shops;
        if (shops.isEmpty && mounted) {
          ref.read(shopControllerProvider.notifier).getShops(
                page: 1,
                perPage: 10,
                isPagination: false,
              );
        }
      }

      // Show location dialog for guest users or authenticated users without location
      if (mounted) {
        await _checkAndShowLocationDialog();
      }

      // Show popup ads (once per session)
      if (mounted) {
        await _showPopupAdsIfNeeded();
      }
    });

    // Handle location prompt when returning to home as guest or after logout
    // using a listener instead of just initState
    ref.listenManual<AddAddress?>(selectedLocationAddress, (previous, next) {
      if (next == null && mounted) {
        debugPrint(
            '📍 selectedLocationAddress became null, checking for prompt...');
        // Small delay to ensure state settles
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _checkAndShowLocationDialog();
        });
      }
    });

    pageController.addListener(_pageListener);
    // _searchFocusNode.addListener(_onSearchFocusChange);
  }

/*
  void _onSearchFocusChange() {
    if (!_searchFocusNode.hasFocus) {
      _hideSearchOverlay();
    }
  }
*/

/*
  void _hideSearchOverlay() {
    _searchOverlayEntry?.remove();
    _searchOverlayEntry = null;
  }
*/

/*
  void _updateSearchOverlay() {
    if (!_searchFocusNode.hasFocus) return;

    if (_searchOverlayEntry == null) {
      _searchOverlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          width: MediaQuery.of(context).size.width - 32.w,
          child: CompositedTransformFollower(
            link: _searchLayerLink,
            showWhenUnlinked: false,
            offset: Offset(0, 50.h),
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(12.r),
              child: Consumer(
                builder: (context, ref, child) {
                  final searchState = ref.watch(searchControllerProvider);

                  if (searchState.isSearching) {
                    return Container(
                      height: 100.h,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(),
                    );
                  }

                  if (searchState.searchResults.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return HomeSearchSuggestionList(
                    results: searchState.searchResults,
                    onSuggestionTap: (variant) {
                      _hideSearchOverlay();
                      _searchFocusNode.unfocus();
                      productSearchController.clear();
                      context.nav.pushNamed(
                        Routes.getParentProductViewRouteName(
                            AppConstants.appServiceName),
                        arguments: variant.productId,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      Overlay.of(context).insert(_searchOverlayEntry!);
    } else {
      _searchOverlayEntry?.markNeedsBuild();
    }
  }
*/

  Future<void> _checkAndShowLocationDialog() async {
    final box = Hive.box(AppConstants.userBox);
    final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
    final hasSelectedLocation = ref.read(selectedLocationAddress) != null;

    // Check if user is not logged in (guest user)
    if (!isLoggedIn) {
      final hasBeenPrompted =
          box.get('guest_location_prompted', defaultValue: false);

      // Only show dialog if user hasn't been prompted before
      if (!hasBeenPrompted && mounted) {
        await _showLocationDialogWithRetry('guest_location_prompted', false);
      }
    }
    // Check if user is logged in but has no selected location (new user without addresses)
    else if (isLoggedIn && !hasSelectedLocation) {
      final hasBeenPrompted =
          box.get('authenticated_location_prompted', defaultValue: false);

      // Only show dialog if user hasn't been prompted before
      if (!hasBeenPrompted && mounted) {
        await _showLocationDialogWithRetry(
            'authenticated_location_prompted', true);
      }
    }
  }

  Future<void> _showLocationDialogWithRetry(
      String promptFlagKey, bool isLoggedIn) async {
    if (_isLocationDialogActive) {
      debugPrint('ℹ️ Location dialog is already active, skipping...');
      return;
    }

    final box = Hive.box(AppConstants.userBox);

    await Future.delayed(Duration(milliseconds: 500));
    if (!mounted) return;

    setState(() => _isLocationDialogActive = true);
    try {
      await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => GuestLocationPermissionDialog(
          onLocationSelected: (address, lat, lng,
              {String? pincode, String? area}) async {
            if (!isLoggedIn) {
              // Guest user
              box.put('guest_location', {
                'address': address,
                'latitude': lat.toString(),
                'longitude': lng.toString(),
                if (pincode != null) 'pincode': pincode,
                if (area != null && area.isNotEmpty) 'area': area,
              });

              final guestAddress = AddAddress(
                addressId: 0,
                name: 'Guest Location',
                phone: '',
                area: area ?? '',
                flatNo: '',
                postCode: '',
                addressLine: address,
                addressLine2: null,
                addressType: 'guest',
                latitude: lat.toString(),
                longitude: lng.toString(),
                isDefault: true,
                pincode: pincode,
              );

              await ref.read(hiveServiceProvider).saveSelectedLocationAddress(
                    address: guestAddress,
                  );
              ref.read(selectedLocationAddress.notifier).state = guestAddress;

              debugPrint(
                  '🗺️ Guest location saved for filtering: $address ($lat, $lng)');
              box.put(promptFlagKey, true);

              // Note: Dashboard refresh is now handled automatically by
              // the listener in dashboard_layout.dart when selectedLocationAddress changes
              debugPrint('✅ Guest location permission granted');
              await Future.delayed(const Duration(milliseconds: 300));
              if (mounted) setState(() {});
            } else {
              // Authenticated user
              final userInfo =
                  await ref.read(hiveServiceProvider).getUserInfo();

              final currentLocationAddress = AddAddress(
                addressId: 0,
                name: userInfo?.name ?? 'Current Location',
                phone: userInfo?.phone ?? '',
                area: area ?? '',
                flatNo: '',
                postCode: '',
                addressLine: address,
                addressLine2: null,
                addressType: 'current_location',
                latitude: lat.toString(),
                longitude: lng.toString(),
                isDefault: true,
                pincode: pincode,
              );

              await ref.read(hiveServiceProvider).saveSelectedLocationAddress(
                    address: currentLocationAddress,
                  );
              ref.read(selectedLocationAddress.notifier).state =
                  currentLocationAddress;

              debugPrint(
                  '🗺️ Current location saved for authenticated user: $address ($lat, $lng)');
              box.put(promptFlagKey, true);

              // Note: Dashboard refresh is now handled automatically by
              // the listener in dashboard_layout.dart when selectedLocationAddress changes
              debugPrint('✅ Authenticated user location permission granted');
              await Future.delayed(const Duration(milliseconds: 300));
              if (mounted) setState(() {});
            }

            // Return true to indicate location was selected
            // Check if context is still valid before popping
            if (context.mounted) {
              Navigator.pop(context, true);
            }
          },
          onDismissed: () {
            debugPrint('🚫 User dismissed location dialog');
          },
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLocationDialogActive = false);
      }
    }
    // Note: If dialog is dismissed without selecting location (dialogResult != true),
    // the user will be prompted again on the next app launch since we don't set the
    // 'prompted' flag unless a location is actually selected
  }

  // Static variable to track popup session state across navigation
  static bool _hasShownPopupThisSession = false;

  /// Show popup ads sequentially, once per app session
  Future<void> _showPopupAdsIfNeeded() async {
    // Only show if popup ads haven't been shown this session
    if (_hasShownPopupThisSession || !mounted) return;

    // This check is performed twice: at the beginning and before each dialog
    // to ensure ads are hidden if location changes or shops are discovered to be empty
    final shopsAtStart = ref.read(shopControllerProvider.notifier).shops;
    final isLoadingAtStart = ref.read(shopControllerProvider);
    final hasLocation = ref.read(selectedLocationAddress) != null;
    final box = Hive.box(AppConstants.userBox);
    final hasGuestLocation = box.get('guest_location') != null;
    final hasAnyLocation = hasLocation || hasGuestLocation;

    final bool showNoDeliveryOverlayAtStart =
        hasAnyLocation && shopsAtStart.isEmpty && !isLoadingAtStart;

    if (showNoDeliveryOverlayAtStart) {
      debugPrint('🚫 Skipping popup ads - no delivery overlay is active');
      return;
    }

    // Wait for ads to be loaded (poll for up to 5 seconds with 100ms intervals)
    List<FeaturedAd>? pushAds =
        ref.read(dashboardControllerProvider).value?.pushAds;

    if (pushAds == null || pushAds.isEmpty) {
      for (int i = 0; i < 50; i++) {
        if (!mounted) return;
        final dashboardData = ref.read(dashboardControllerProvider);
        pushAds = dashboardData.value?.pushAds;
        if (pushAds != null && pushAds.isNotEmpty) break;
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    if (pushAds == null || pushAds.isEmpty || !mounted) return;

    // Mark as shown for this session
    _hasShownPopupThisSession = true;

    debugPrint('🎯 Showing ${pushAds.length} popup ad(s)');

    // Show each popup ad sequentially
    for (final ad in pushAds) {
      if (!mounted) break;

      double? aspectRatio;

      // Preload image and get dimensions if it's an image type
      // We do this to ensure the dialog doesn't pop up with a loading spinner
      if (ad.mediaType != 'video') {
        try {
          // Use exact same dimensions as DashboardController for cache hit
          final imageProvider = CachedNetworkImageProvider(
            ad.mediaUrl,
            maxWidth: 1080,
            maxHeight: 1080,
          );

          // Wait for pre-caching to complete (will be instant if already in background cache)
          await precacheImage(imageProvider, context);

          // Get dimensions for layout stability
          if (mounted) {
            final Completer<ui.Image> completer = Completer<ui.Image>();
            final ImageStream stream =
                imageProvider.resolve(ImageConfiguration.empty);
            final ImageStreamListener listener = ImageStreamListener(
              (ImageInfo frame, bool synchronousCall) {
                if (!completer.isCompleted) {
                  completer.complete(frame.image);
                }
              },
              onError: (dynamic exception, StackTrace? stackTrace) {
                if (!completer.isCompleted) {
                  completer.completeError(exception);
                }
              },
            );

            stream.addListener(listener);
            try {
              final ui.Image image = await completer.future;
              stream.removeListener(listener);
              if (image.width > 0 && image.height > 0) {
                aspectRatio = image.width / image.height;
              }
            } catch (e) {
              stream.removeListener(listener);
              debugPrint('⚠️ Failed to get image dimensions: $e');
            }
          }
        } catch (e) {
          debugPrint('⚠️ Failed to precache popup ad image: $e');
        }
      }

      if (!mounted) break;

      // Re-check no delivery overlay condition before showing EACH popup
      final currentShops = ref.read(shopControllerProvider.notifier).shops;
      final currentIsLoading = ref.read(shopControllerProvider);
      final hasSelectedLocation = ref.read(selectedLocationAddress) != null;
      final guestLocBox = Hive.box(AppConstants.userBox);
      final hasGuestLoc = guestLocBox.get('guest_location') != null;
      final hasAnyLoc = hasSelectedLocation || hasGuestLoc;

      final bool isNoDeliveryActive =
          hasAnyLoc && currentShops.isEmpty && !currentIsLoading;

      if (isNoDeliveryActive) {
        debugPrint('🚫 Skipping popup ad - no delivery overlay became active');
        break; // Stop showing popups
      }

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AdPopupDialog(
          ad: ad,
          aspectRatio: aspectRatio,
          onClose: () {
            Navigator.of(context).pop();
            // Mark that at least one initial popup was closed
            if (mounted) {
              setState(() {
                _hasClosedInitialPopup = true;
                // If it should show as an icon, add it to our bubble list
                if (ad.showAsIcon) {
                  if (!_bubbleAds.contains(ad)) {
                    _bubbleAds.add(ad);
                  }
                }
              });
            }
          },
        ),
      );

      // Small delay between popups
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  @override
  void dispose() {
    // _hideSearchOverlay();
    _searchFocusNode.dispose();
    pageController.removeListener(_pageListener);
    if (mounted) scrollController.dispose();
    pageController.dispose();
    productSearchController.dispose();
    super.dispose();
  }

  void _pageListener() {
    int? newPage = pageController.page?.round();
    if (newPage != ref.read(currentPageController)) {
      setState(() {
        ref.read(currentPageController.notifier).state = newPage!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        // _hideSearchOverlay();
      },
      behavior: HitTestBehavior.translucent,
      child: LoadingWrapperWidget(
        isLoading: ref.watch(subCategoryControllerProvider),
        child: Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(0),
            child: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
            ),
          ),
          body: NestedScrollView(
            clipBehavior: ui.Clip.none,
            controller: scrollController,
            headerSliverBuilder: (context, value) {
              return [
                SliverOverlapAbsorber(
                  handle:
                      NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                  sliver: SliverAppBar(
                    pinned: false,
                    floating: true,
                    snap: false,
                    automaticallyImplyLeading: false,
                    surfaceTintColor: Colors.transparent,
                    backgroundColor: Colors.transparent,
                    flexibleSpace: Container(
                      color: Colors.transparent, // Allow image to show through
                    ),
                    titleSpacing: 0,
                    collapsedHeight: 155.h,
                    toolbarHeight: 155.h,
                    title: _buildAppBarWidget(context),
                  ),
                ),
              ];
            },
            body: Stack(
              children: [
                ref.watch(dashboardControllerProvider).when(
                      data: (dashboardData) {
                        // Check if shops are available
                        final shops =
                            ref.watch(shopControllerProvider.notifier).shops;
                        final isLoading = ref.watch(shopControllerProvider);

                        // Check if user has selected a location yet
                        final hasLocation =
                            ref.watch(selectedLocationAddress) != null;
                        final box = Hive.box(AppConstants.userBox);
                        final hasGuestLocation =
                            box.get('guest_location') != null;
                        final hasAnyLocation = hasLocation || hasGuestLocation;

                        // Only show delivery overlay if user has a location but no shops available
                        // Don't show on first launch before location selection
                        final bool showNoDeliveryOverlay =
                            hasAnyLocation && shops.isEmpty && !isLoading;

                        // Wrap content with NoDeliveryOverlay
                        return NoDeliveryOverlay(
                          showOverlay: showNoDeliveryOverlay,
                          onChangeLocation: () {
                            // Open address modal to change location
                            showModalBottomSheet(
                              isScrollControlled: true,
                              backgroundColor: colors(context)
                                  .accentColor!
                                  .withValues(alpha: 0.8),
                              context: context,
                              builder: (_) => const AddressModalBottomSheet(
                                  isLocationSelection: true),
                            ).then((result) {
                              // Clear bulk cart when location changes
                              if (result == true) {
                                ref
                                    .read(bulkCartControllerProvider.notifier)
                                    .clearCart();
                                debugPrint(
                                    '✅ Location selected from no delivery overlay');
                              }
                            });
                          },
                          child: _buildHomeContent(
                              dashboardData, shops, isLoading),
                        );
                      },
                      error: (error, stackTrace) => Center(
                        child: Text(error.toString(),
                            style: AppTextStyle(context).subTitle),
                      ),
                      loading: () => HomeShimmerLoader(),
                    ),
                // Floating Ad Bubble overlay
                // Suppress bubbles if no delivery overlay is active
                if (_bubbleAds.isNotEmpty)
                  Builder(builder: (context) {
                    // Re-calculate showNoDeliveryOverlay for this section
                    final shops =
                        ref.watch(shopControllerProvider.notifier).shops;
                    final isLoading = ref.watch(shopControllerProvider);
                    final hasLocation =
                        ref.watch(selectedLocationAddress) != null;
                    final box = Hive.box(AppConstants.userBox);
                    final hasGuestLocation = box.get('guest_location') != null;
                    final hasAnyLocation = hasLocation || hasGuestLocation;

                    final bool showNoDeliveryOverlay =
                        hasAnyLocation && shops.isEmpty && !isLoading;

                    if (showNoDeliveryOverlay) return const SizedBox.shrink();

                    final cartState = ref.watch(cartController);
                    bool hasCartItems = false;
                    for (var cartItem in cartState.cartItems) {
                      if (cartItem.cartProduct.isNotEmpty) {
                        hasCartItems = true;
                        break;
                      }
                    }

                    // Check for active orders as well
                    final activeOrdersState = ref.watch(activeOrdersProvider);
                    final hasActiveOrders = activeOrdersState.maybeWhen(
                      data: (orders) => orders.isNotEmpty,
                      orElse: () => false,
                    );

                    // Give enough space to not overlap with bottom navbar (100.h) or unified bubble (cart/orders) (additional 75.h)
                    final double bottomPos =
                        (hasCartItems || hasActiveOrders) ? 185.h : 110.h;

                    return FloatingAdBubble(
                      ads: _bubbleAds,
                      bottomPosition: bottomPos,
                      startCycling: _hasClosedInitialPopup,
                      onTap: (ad) {
                        // Re-open the ad as a popup
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => AdPopupDialog(
                            ad: ad,
                            onClose: () {
                              Navigator.of(context).pop();
                              // Mark that at least one popup was closed manually
                              if (mounted) {
                                setState(() {
                                  _hasClosedInitialPopup = true;
                                });
                              }
                            },
                          ),
                        );
                      },
                      onClose: () {
                        // Remove all bubble ads when the close button is tapped
                        setState(() {
                          _bubbleAds.clear();
                        });
                      },
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the main home content (wrapped by NoDeliveryOverlay when needed)
  Widget _buildHomeContent(dynamic dashboardData, List shops, bool isLoading) {
    return RefreshIndicator(
      onRefresh: () async {
        // Use keepPreviousData to show smooth refresh
        await ref
            .read(dashboardControllerProvider.notifier)
            .refreshDashboard(keepPreviousData: true);

        // Refresh other data
        ref.read(flashSalesListControllerProvider.notifier).getFlashSalesList();
        ref.read(shopControllerProvider.notifier).getShops(
              page: 1,
              perPage: 10,
              isPagination: false,
            );
      },
      child: AnimationLimiter(
        child: SingleChildScrollView(
          clipBehavior: ui.Clip.none,
          child: Stack(
            clipBehavior: ui.Clip.none,
            children: [
              Column(
                children: AnimationConfiguration.toStaggeredList(
                  duration: const Duration(milliseconds: 375),
                  childAnimationBuilder: (widget) => SlideAnimation(
                    verticalOffset: 50.h,
                    child: FadeInAnimation(child: widget),
                  ),
                  children: <Widget>[
                    for (var section in dashboardData.layout ??
                        dash.Dashboard.getDefaultLayout())
                      ..._resolveSection(section, dashboardData, context),
                    Gap(100.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Maps a DashboardSection to its actual Widget implementation
  List<Widget> _resolveSection(
      DashboardSection section, dynamic dashboardData, BuildContext context) {
    switch (section.type) {
      case 'ads':
        if (dashboardData.ads == null || dashboardData.ads!.isEmpty)
          return <Widget>[];
        return <Widget>[
          Stack(
            clipBehavior: ui.Clip.none,
            children: [
              Positioned(
                top: -155.h,
                left: 0,
                right: 0,
                bottom: 0,
                child: Image.asset(
                  'assets/png/app_background.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              AdsCarouselWidget(
                ads: dashboardData.ads!,
                backgroundColor: _getSectionBgColor(
                    dashboardData.homePageSettings, 'sliders'),
              ),
            ],
          ),
        ];

      case 'informational_tabs':
      case 'informational_tab':
        if (dashboardData.informationalTabs == null ||
            dashboardData.informationalTabs!.isEmpty) return <Widget>[];

        final List<dash.InformationalTab> tabs =
            dashboardData.informationalTabs!;

        // Handle specific ID (individual ribbon)
        if (section.id != null) {
          final tab = tabs.where((t) => t.id == section.id).toList();
          if (tab.isEmpty) return <Widget>[];

          final t = tab.first;
          final adaptiveColor = GlobalFunction.getAdaptiveTextColor(
              backgroundColor: _getSectionBgColor(
                  dashboardData.homePageSettings, 'informational_tabs'),
              context: context);

          return <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (t.showHeader)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w)
                        .copyWith(top: 16.h, bottom: 8.h),
                    child: Text(
                      t.title,
                      style: AppTextStyle(context).subTitle.copyWith(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            color: adaptiveColor,
                          ),
                    ),
                  ),
                InformationalTabRibbon(
                  tab: t,
                  backgroundColor: _getSectionBgColor(
                      dashboardData.homePageSettings, 'informational_tabs'),
                ),
              ],
            ),
          ];
        }

        // Generic plural fallback (render all active ones)
        if (section.type == 'informational_tab') return <Widget>[];

        return tabs.map<Widget>((tab) {
          final adaptiveColor = GlobalFunction.getAdaptiveTextColor(
              backgroundColor: _getSectionBgColor(
                  dashboardData.homePageSettings, 'informational_tabs'),
              context: context);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (tab.showHeader)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w)
                      .copyWith(top: 16.h, bottom: 8.h),
                  child: Text(
                    tab.title,
                    style: AppTextStyle(context).subTitle.copyWith(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: adaptiveColor,
                        ),
                  ),
                ),
              InformationalTabRibbon(
                tab: tab,
                backgroundColor: _getSectionBgColor(
                    dashboardData.homePageSettings, 'informational_tabs'),
              ),
            ],
          );
        }).toList();

      case 'banners':
        return <Widget>[
          BannerWidget(
            dashboardData: dashboardData,
            backgroundColor:
                _getSectionBgColor(dashboardData.homePageSettings, 'sliders'),
          ),
        ];

      case 'flash_sales':
      case 'flash_sale':
        if (dashboardData.runningFlashSale == null ||
            dashboardData.runningFlashSale!.isEmpty) return <Widget>[];

        final flashSales = dashboardData.runningFlashSale!;

        // If specific ID is requested
        if (section.id != null) {
          final sale = flashSales.where((s) => s.id == section.id).toList();
          if (sale.isEmpty) return <Widget>[];
          return <Widget>[
            FlashSalesSection(
              flashSale: sale.first,
              backgroundColor: _getSectionBgColor(
                  dashboardData.homePageSettings, 'flash_sales'),
            )
          ];
        }

        // Default plural fallback (don't repeat individual items if only singular 'flash_sale' is in layout)
        if (section.type == 'flash_sale') return <Widget>[];

        return flashSales
            .map<Widget>(
              (flashSale) => FlashSalesSection(
                flashSale: flashSale,
                backgroundColor: _getSectionBgColor(
                    dashboardData.homePageSettings, 'flash_sales'),
              ),
            )
            .toList();

      case 'categories':
        if (dashboardData.categories == null) return <Widget>[];
        return <Widget>[
          _buildCategoriesWidget(context, dashboardData,
              backgroundColor: _getSectionBgColor(
                  dashboardData.homePageSettings, 'categories')),
        ];

      case 'price_categories':
        if (dashboardData.priceCategories == null ||
            dashboardData.priceCategories!.isEmpty) return <Widget>[];
        return <Widget>[
          _buildPriceCategoriesWidget(context, dashboardData,
              backgroundColor: _getSectionBgColor(
                  dashboardData.homePageSettings, 'price_categories')),
        ];

      case 'special_categories':
      case 'special_category':
        if (dashboardData.specialCategories == null ||
            dashboardData.specialCategories!.isEmpty) return <Widget>[];

        final categories = dashboardData.specialCategories!;

        // If specific ID is requested
        if (section.id != null) {
          final matches = categories.where((c) => c.id == section.id).toList();
          if (matches.isEmpty) return <Widget>[];
          final category = matches.first;
          return <Widget>[
            SpecialCategorySection(
              specialCategory: category,
              backgroundColor: _getItemBgColor(dashboardData.homePageSettings,
                      'special_categories', category.id) ??
                  _getSectionBgColor(
                      dashboardData.homePageSettings, 'special_categories'),
            )
          ];
        }

        // Fallback for legacy plural type
        if (section.type == 'special_category') return <Widget>[];

        return categories
            .map<Widget>(
              (category) => SpecialCategorySection(
                specialCategory: category,
                backgroundColor: _getItemBgColor(dashboardData.homePageSettings,
                        'special_categories', category.id) ??
                    _getSectionBgColor(
                        dashboardData.homePageSettings, 'special_categories'),
              ),
            )
            .toList();

      case 'stories':
      case 'story_section':
        if (dashboardData.storySections == null ||
            dashboardData.storySections!.isEmpty) return <Widget>[];

        final stories = dashboardData.storySections!;

        // If specific ID is requested
        if (section.id != null) {
          final matches = stories.where((s) => s.id == section.id).toList();
          if (matches.isEmpty) return <Widget>[];
          final story = matches.first;
          return <Widget>[
            StorySection(
              title: story.title,
              stories: story.stories,
              backgroundColor:
                  _getSectionBgColor(dashboardData.homePageSettings, 'stories'),
            )
          ];
        }

        // Fallback for legacy plural type
        if (section.type == 'story_section') return <Widget>[];

        return stories
            .map<Widget>(
              (story) => StorySection(
                title: story.title,
                stories: story.stories,
                backgroundColor: _getSectionBgColor(
                    dashboardData.homePageSettings, 'stories'),
              ),
            )
            .toList();

      case 'our_stores':
      case 'cities_we_serve':
        return <Widget>[
          OurStoresSection(
            backgroundColor: _getSectionBgColor(
                dashboardData.homePageSettings, 'cities_we_serve'),
          ),
        ];

      case 'blogs':
        return <Widget>[
          BlogsSection(
            backgroundColor:
                _getSectionBgColor(dashboardData.homePageSettings, 'blogs'),
          ),
        ];
      case 'scrolling_sections':
      case 'scrolling_section':
        if (dashboardData.scrollingSections == null ||
            dashboardData.scrollingSections!.isEmpty) return <Widget>[];

        final List<dash.ScrollingSection> sections =
            dashboardData.scrollingSections!;

        // Handle specific ID (individual carousel)
        if (section.id != null) {
          final sMatch = sections.where((s) => s.id == section.id).toList();
          if (sMatch.isEmpty) return <Widget>[];
          return <Widget>[
            ScrollingSectionsWidget(
              dashboardData: dashboardData,
              section: sMatch.first,
              backgroundColor: _getSectionBgColor(
                  dashboardData.homePageSettings, 'scrolling_sections'),
            ),
          ];
        }

        // Generic plural fallback (render all active ones)
        if (section.type == 'scrolling_section') return <Widget>[];

        return sections.map<Widget>((s) {
          return ScrollingSectionsWidget(
            dashboardData: dashboardData,
            section: s,
            backgroundColor: _getSectionBgColor(
                dashboardData.homePageSettings, 'scrolling_sections'),
          );
        }).toList();

      case 'bottom_modal_ad':
      case 'bottom_modal_ads':
        if (dashboardData.bottomModalAds == null ||
            dashboardData.bottomModalAds!.isEmpty) return <Widget>[];

        final ads = dashboardData.bottomModalAds!;

        // Individual ad by ID
        if (section.id != null) {
          final match = ads.where((a) => a.id == section.id).toList();
          if (match.isEmpty) return <Widget>[];
          return <Widget>[BottomModalAdSection(ad: match.first)];
        }

        // Plural fallback: Show all ads stacked vertically if ID is not specified
        if (section.type == 'bottom_modal_ad') return <Widget>[];

        return ads.map<Widget>((ad) => BottomModalAdSection(ad: ad)).toList();

      default:
        return <Widget>[];
    }
  }

  Widget _buildPriceCategoriesWidget(
      BuildContext context, dash.Dashboard dashboardData,
      {Color? backgroundColor}) {
    final categories = dashboardData.priceCategories ?? [];
    final adaptiveColor = GlobalFunction.getAdaptiveTextColor(
        backgroundColor: backgroundColor, context: context);

    return Container(
      color: backgroundColor ?? Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w).copyWith(top: 8.h),
            child: Text(
              'Shop by Price',
              style: AppTextStyle(context).subTitle.copyWith(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: adaptiveColor,
                  ),
            ),
          ),
          Gap(12.h),
          SizedBox(
            height: 180.h,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return PriceCategoryCard(
                  category: category,
                  textColor: adaptiveColor,
                  showTitle: false,
                  onTap: () {
                    // Navigate to specialized price category products view
                    context.nav.pushNamed(
                      Routes.getPriceCategoriesProductsViewRouteName(
                        AppConstants.appServiceName,
                      ),
                      arguments: category,
                    );
                  },
                );
              },
            ),
          ),
          Gap(20.h),
        ],
      ),
    );
  }

  Widget _buildCategoriesWidget(
      BuildContext context, dash.Dashboard dashboardData,
      {Color? backgroundColor}) {
    final categories = dashboardData.categories ?? [];
    bool isDark = isDarkMode();

    // Fixed to 4 columns as requested
    final columnCount = 4;

    final adaptiveColor = GlobalFunction.getAdaptiveTextColor(
        backgroundColor: backgroundColor, context: context);

    return Container(
      color: backgroundColor ?? Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w).copyWith(top: 8.h),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                S.of(context).categories,
                style: AppTextStyle(context).subTitle.copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: adaptiveColor,
                    ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Builder(builder: (context) {
              final itemWidth = (MediaQuery.of(context).size.width -
                      32.w -
                      (4.w * (columnCount - 1))) /
                  columnCount;
              // To handle precision issues and ensure 4 items always fit without wrapping
              final safeItemWidth = itemWidth - 0.1;

              return Wrap(
                alignment: WrapAlignment.start, // Align to left unconditionally
                spacing: 4.w,
                runSpacing: 8.h,
                children: [
                  ...categories.map<Widget>((category) {
                    return SizedBox(
                      width: safeItemWidth,
                      child: CategoryCard(
                        maxLines: 2,
                        category: category,
                        padding: EdgeInsets.zero,
                        textColor: adaptiveColor,
                        onTap: () {
                          if (category.subCategories.isNotEmpty) {
                            showModalBottomSheet(
                              context: context,
                              builder: (context) => SubCategoriesBottomSheet(
                                category: category,
                              ),
                            );
                          } else {
                            GlobalFunction.navigatorKey.currentContext!.nav
                                .pushNamed(
                              Routes.getProductsViewRouteName(
                                AppConstants.appServiceName,
                              ),
                              arguments: [
                                category.id,
                                category.name,
                                null,
                                null,
                                null,
                                category.subCategories,
                              ],
                            );
                          }
                        },
                      ),
                    );
                  }),
                  // Add Recipes virtual category if enabled in settings
                  if (dashboardData.recipeSettings != null &&
                      dashboardData.recipeSettings!.isEnabled)
                    SizedBox(
                      width: safeItemWidth,
                      child: CategoryCard(
                        maxLines: 2,
                        category: cat.Category(
                          id: -1, // Use a negative ID for the virtual Recipes category
                          name: 'Recipes',
                          thumbnail: dashboardData.recipeSettings!.iconUrl,
                          subCategories: [],
                        ),
                        padding: EdgeInsets.zero,
                        textColor: adaptiveColor,
                        onTap: () {
                          context.nav.pushNamed(
                            Routes.getRecipesViewRouteName(
                              AppConstants.appServiceName,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            }),
          ),
          Gap(20.h),
        ],
      ),
    );
  }

  Widget _buildPopularProductWidget(
      BuildContext context, List<ProductVariant> products) {
    return Container(
      decoration: BoxDecoration(color: GlobalFunction.getContainerColor()),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.h)
                .copyWith(right: 4.w, top: 4.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    S.of(context).popularProducts,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle(context).title.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: GlobalFunction.getAdaptiveTextColor(
                            backgroundColor: GlobalFunction.getContainerColor(),
                            context: context)),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height / 3.4,
            child: ListView.builder(
              clipBehavior: Clip.none,
              padding: EdgeInsets.only(left: 16.w, top: 4, bottom: 4),
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              itemBuilder: (context, index) => PopularProductCard(
                variant: products[index],
                onTap: () => context.nav.pushNamed(
                  Routes.getParentProductViewRouteName(
                      AppConstants.appServiceName),
                  arguments: products[index].productId,
                ),
              ),
            ),
          ),
          Gap(20.h),
        ],
      ),
    );
  }

  Widget _buildAppBarWidget(BuildContext context) {
    return ValueListenableBuilder<Box>(
      valueListenable: Hive.box(AppConstants.userBox).listenable(),
      builder: (context, userBox, _) {
        final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
        final guestLocation = userBox.get('guest_location');

        bool isDark = isDarkMode();

        return Container(
          color: Colors.transparent,
          padding: EdgeInsets.only(left: 2.w, bottom: 4.h, top: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Always show location selector for both logged in users and guests
              MouseRegion(
                onEnter: (_) => setState(() => isLocationHeaderHovered = true),
                onExit: (_) => setState(() => isLocationHeaderHovered = false),
                cursor: SystemMouseCursors.click,
                child: InkWell(
                  onTap: () {
                    if (isLoggedIn) {
                      showModalBottomSheet(
                        isScrollControlled: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16.r),
                            topRight: Radius.circular(16.r),
                          ),
                        ),
                        barrierColor:
                            colors(context).accentColor!.withValues(alpha: 0.8),
                        context: context,
                        builder: (_) => const AddressModalBottomSheet(
                            isLocationSelection: true),
                      ).then((result) {
                        // Refresh data ONLY when address is actually selected
                        if (result == true) {
                          // Clear bulk cart when location changes
                          ref
                              .read(bulkCartControllerProvider.notifier)
                              .clearCart();

                          // Note: Dashboard refresh is now handled automatically by
                          // the listener in dashboard_layout.dart when selectedLocationAddress changes
                          debugPrint('✅ Location selected from header modal');
                        }
                      });
                    } else {
                      // Show address modal for guest users (same as logged-in)
                      showModalBottomSheet(
                        isScrollControlled: true,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16.r),
                            topRight: Radius.circular(16.r),
                          ),
                        ),
                        barrierColor:
                            colors(context).accentColor!.withValues(alpha: 0.8),
                        context: context,
                        builder: (_) => const AddressModalBottomSheet(
                            isLocationSelection: true),
                      ).then((result) {
                        // Refresh data ONLY when address is actually selected
                        if (result == true) {
                          // Clear bulk cart when location changes
                          ref
                              .read(bulkCartControllerProvider.notifier)
                              .clearCart();

                          // Note: Dashboard refresh is now handled automatically by
                          // the listener in dashboard_layout.dart when selectedLocationAddress changes
                          debugPrint(
                              '✅ Location selected from header modal (guest)');
                        }
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(8.r),
                  splashColor: Colors.white.withValues(alpha: 0.3),
                  highlightColor: Colors.white.withValues(alpha: 0.2),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
                    decoration: BoxDecoration(
                      color: isLocationHeaderHovered
                          ? (isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.black.withOpacity(0.05))
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: _buildHeaderRow(context, isLoggedIn, guestLocation),
                  ),
                ),
              ),
              Gap(12.h),
              _buildHomeSearchBar(context, isDark),
              Gap(8.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHomeSearchBar(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: GestureDetector(
        onTap: () {
          ref.read(selectedTabIndexProvider.notifier).state = 2;
          ref.read(bottomTabControllerProvider).jumpToPage(2);
        },
        child: CompositedTransformTarget(
          link: _searchLayerLink,
          child: Container(
            height: 48.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFCC80), // Light orange
                  Color(0xFFE65100), // Dark orange
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(1.5), // Inner border width
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(28.5.r),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          TextField(
                            enabled: false, // Make it behave like a button
                            readOnly: true,
                            focusNode: _searchFocusNode,
                            controller: productSearchController,
                            /*
                            onChanged: (val) {
                              if (val.trim().length >= 1) {
                                ref
                                    .read(searchControllerProvider.notifier)
                                    .searchVariants(val);
                              } else {
                                ref
                                    .read(searchControllerProvider.notifier)
                                    .clearSearchResults();
                              }
                              _updateSearchOverlay();
                              setState(() {});
                            },
                            onSubmitted: (val) {
                              if (val.isNotEmpty) {
                                // Jump to search tab with this query
                                // Handle this if needed, for now suggestions handle navigation
                              }
                            },
                            */
                            style: AppTextStyle(context).bodyText.copyWith(
                                  fontWeight: FontWeight.w400,
                                  color: isDark ? Colors.white : Colors.black,
                                  fontSize: 16.sp,
                                ),
                            decoration: InputDecoration(
                              hintText: null,
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 16.w),
                            ),
                          ),
                          if (productSearchController.text.isEmpty)
                            // removed !_searchFocusNode.hasFocus check since it's now readOnly
                            Positioned(
                              left: 16.w,
                              child: AnimatedSearchHint(isDark: isDark),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: Icon(
                        Icons.search,
                        color: colors(context).primaryColor ?? Colors.orange,
                        size: 22.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, String route,
      {List<dynamic>? arguments}) {
    return viewMore(context,
        title: title,
        onTap: () => context.nav.pushNamed(route, arguments: arguments));
  }

  Widget _buildViewMoreButton(
      BuildContext context, String title, String argument) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: OutlinedButton(
        onPressed: () => context.nav.pushNamed(
          Routes.getProductsViewRouteName(AppConstants.appServiceName),
          arguments: [null, title, argument, null, null, subCategories],
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: isDarkMode()
              ? Colors.white.withValues(alpha: 0.05)
              : colors(context).primaryColor?.withValues(alpha: 0.1),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          side: BorderSide(
            color:
                isDarkMode() ? Colors.white30 : colors(context).primaryColor!,
            width: 1,
          ),
          minimumSize: Size(MediaQuery.of(context).size.width, 45.h),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
        ),
        child: Text(S.of(context).viewMore,
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                fontSize: 14,
                color:
                    isDarkMode() ? Colors.white : colors(context).primaryColor,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  Decoration _buildContainerDecoration(BuildContext context) {
    // Color color = Colors.red;
    return BoxDecoration(
      color: colors(context).primaryColor,
      borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      // boxShadow: [
      //   _customShadow(context, color: color),
      // ],
    );
  }

  // BoxShadow _customShadow(BuildContext context, {required Color color,}) {
  //   return BoxShadow(
  //     color: color,
  //     offset: Offset(0, -3), // Negative Y for upward shadow
  //     blurRadius: 8,
  //     spreadRadius: -2, // Negative spread creates inset effect
  //     blurStyle: BlurStyle.inner,
  //   );
  // }

  Widget _buildHeaderRow(
      BuildContext context, bool isLoggedIn, dynamic guestLocation) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 18.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Consumer(
            builder: (context, ref, _) {
              final slots = ref.watch(deliveryWindowSlotsProvider);

              if (slots.isEmpty) {
                return const SizedBox.shrink();
              }

              final firstSlot = slots.first;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Delivery in",
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                          fontSize: 15.sp,
                          color: isDarkMode()
                              ? Colors.white.withValues(alpha: 0.6)
                              : Colors.black.withValues(alpha: 0.5),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    '${firstSlot.startTime} - ${firstSlot.endTime}',
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w900,
                          color: colors(context).primaryColor,
                          letterSpacing: 0.3,
                        ),
                  ),
                  Gap(8.h),
                ],
              );
            },
          ),
          // _buildDeliveryWindowBanner(context),
          // Gap(2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLeftRow(context, isLoggedIn, guestLocation),
            ],
          ),
          // Gap(8.h),
          // _buildStaticDeliveryWindowBanner(context),
        ],
      ),
    );
  }

  Widget _buildDeliveryWindowBanner(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        // Get delivery window from dashboard (backend calculated with 90min buffer)
        final dashboard = ref.watch(dashboardControllerProvider).value;
        final deliveryWindow = dashboard?.deliveryWindow;

        if (deliveryWindow == null) {
          return const SizedBox.shrink();
        }

        // Use exact name and time range from backend
        // Format: Name (StartTime - EndTime)
        final fullText = '${deliveryWindow.name} (${deliveryWindow.timeRange})';

        return Container(
          width: double.infinity,
          padding: EdgeInsets.zero,
          child: Text(
            fullText,
            textAlign: TextAlign.left,
            maxLines: 1, // Lock to one line
            overflow: TextOverflow.ellipsis, // Truncate if too long
            style: AppTextStyle(context).bodyText.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
          )
              .animate(
                  onPlay: (controller) => controller.repeat()) // No reverse
              .fadeIn(duration: 1200.ms, curve: Curves.easeIn) // Slow fade in
              .slideX(
                  begin: 0.1,
                  end: 0,
                  duration: 1200.ms,
                  curve: Curves.easeOut) // Slides left (from right)
              .then(delay: 7000.ms) // Stay visible
              .fadeOut(duration: 300.ms), // Fade out to reset loop smoothly
        );
      },
    );
  }

  Widget _buildStaticDeliveryWindowBanner(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        // Get delivery window from dashboard (backend calculated with 90min buffer)
        final dashboard = ref.watch(dashboardControllerProvider).value;
        final deliveryWindow = dashboard?.deliveryWindow;

        if (deliveryWindow == null) {
          return const SizedBox.shrink();
        }

        // Use exact name and time range from backend
        // Format: Name (StartTime - EndTime)
        final fullText = '${deliveryWindow.name} (${deliveryWindow.timeRange})';

        return Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 2.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.2), // Bluish box
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            fullText,
            textAlign: TextAlign.center,
            maxLines: 1, // Lock to one line
            overflow: TextOverflow.ellipsis, // Truncate if too long
            style: AppTextStyle(context).bodyText.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
          ),
        );
      },
    );
  }

  Widget _buildLeftRow(
      BuildContext context, bool isLoggedIn, dynamic guestLocation) {
    bool isDark = isDarkMode();
    Color textColor = isDark ? Colors.white : Colors.black;
    Color subTextColor =
        isDark ? Colors.white.withOpacity(0.85) : Colors.black.withOpacity(0.85);
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.location_on,
            color: colors(context).primaryColor,
            size: 20.sp,
          ),
          Gap(6.w),
          Flexible(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLoggedIn)
                Consumer(
                  builder: (context, ref, _) {
                    final selectedAddress = ref.watch(selectedLocationAddress);

                    if (selectedAddress != null) {
                      final currentCity = ref
                          .watch(dashboardControllerProvider)
                          .value
                          ?.currentCity;

                      // Check if this is a pincode-based address
                      final bool isPincodeOnly = selectedAddress.addressId == null &&
                          ((selectedAddress.pincode != null &&
                                  selectedAddress.pincode!.isNotEmpty) ||
                              (selectedAddress.postCode != null &&
                                  selectedAddress.postCode!.isNotEmpty &&
                                  (selectedAddress.addressLine.isEmpty)));

                      if (isPincodeOnly) {
                        String pincodeText =
                            'Pincode: ${selectedAddress.pincode ?? selectedAddress.postCode}';
                        if (currentCity != null &&
                            currentCity.isNotEmpty &&
                            !pincodeText
                                .toLowerCase()
                                .contains(currentCity.toLowerCase())) {
                          pincodeText = '$pincodeText, $currentCity';
                        }
                        return Text(
                          pincodeText,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                        );
                      }

                      // Normal address display
                      // Primary: Area (bold textColor)
                      String primaryAddress =
                          selectedAddress.area?.trim() ?? '';

                      // If area is empty, try to extract city from addressLine
                      if (primaryAddress.isEmpty &&
                          selectedAddress.addressLine.isNotEmpty) {
                        final parts = selectedAddress.addressLine.split(',');
                        if (parts.isNotEmpty) {
                          primaryAddress = parts.first.trim();
                        }
                      }

                      // Secondary: Address Line, Flat No, Postcode
                      List<String?> secondaryComponents = [
                        selectedAddress.addressLine,
                        selectedAddress.flatNo,
                        selectedAddress.postCode,
                      ];
                      String secondaryAddress = secondaryComponents
                          .where((element) =>
                              element != null && element.isNotEmpty)
                          .join(', ');

                      // Append city if not already present in primary or secondary address
                      if (currentCity != null && currentCity.isNotEmpty) {
                        bool cityInPrimary = primaryAddress
                            .toLowerCase()
                            .contains(currentCity.toLowerCase());
                        bool cityInSecondary = secondaryAddress
                            .toLowerCase()
                            .contains(currentCity.toLowerCase());

                        if (!cityInPrimary && !cityInSecondary) {
                          secondaryAddress = secondaryAddress.isEmpty
                              ? currentCity
                              : '$secondaryAddress, $currentCity';
                        }
                      }

                      // Build styled text
                      if (primaryAddress.isNotEmpty) {
                        return RichText(
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: primaryAddress,
                                style: AppTextStyle(context).bodyText.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: textColor,
                                    ),
                              ),
                              if (secondaryAddress.isNotEmpty) ...[
                                TextSpan(
                                  text: ' - ',
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: subTextColor,
                                          ),
                                ),
                                TextSpan(
                                  text: secondaryAddress,
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: subTextColor,
                                          ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }

                      // Fallback if no area
                      return Text(
                        secondaryAddress.isNotEmpty
                            ? secondaryAddress
                            : "Select your location",
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle(context).bodyText.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: textColor),
                      );
                    }

                    return Text(
                      "Select your location",
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(context).bodyText.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: textColor),
                    );
                  },
                )
              else
                // Guest location with same styling
                Consumer(
                  builder: (context, ref, _) {
                    try {
                      // First check for selected address (from address modal)
                      if (!Hive.isBoxOpen(AppConstants.userBox)) {
                        return Text(
                          "Select your location",
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle(context).bodyText.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: textColor),
                        );
                      }

                      final userBox = Hive.box(AppConstants.userBox);
                      final selectedAddressData =
                          userBox.get('selected_location_address');

                      if (selectedAddressData != null &&
                          selectedAddressData is Map) {
                        final currentCity = ref
                            .watch(dashboardControllerProvider)
                            .value
                            ?.currentCity;

                        // Check if this is a pincode-based address
                        final pincode =
                            selectedAddressData['pincode']?.toString();
                        final postCode =
                            selectedAddressData['post_code']?.toString();
                        final addressLine =
                            selectedAddressData['address_line']?.toString() ?? selectedAddressData['address']?.toString() ?? '';
                        final addressId = 
                            selectedAddressData['id'] ?? selectedAddressData['address_id'];
                            
                        final bool isPincodeOnly = addressId == null &&
                            ((pincode != null && pincode.isNotEmpty) ||
                                (postCode != null && postCode.isNotEmpty && addressLine.isEmpty));

                        if (isPincodeOnly) {
                          String pincodeText = 'Pincode: ${pincode ?? postCode}';
                          if (currentCity != null &&
                              currentCity.isNotEmpty &&
                              !pincodeText
                                  .toLowerCase()
                                  .contains(currentCity.toLowerCase())) {
                            pincodeText = '$pincodeText, $currentCity';
                          }
                          return Text(
                            pincodeText,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle(context).bodyText.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                          );
                        }

                        // Normal address display
                        // Guest has selected an address from the modal
                        String primaryAddress =
                            selectedAddressData['area']?.toString().trim() ??
                                '';

                        // If area is empty, try to extract city from address_line
                        if (primaryAddress.isEmpty) {
                          final addressLine =
                              selectedAddressData['address_line']?.toString() ??
                                  '';
                          if (addressLine.isNotEmpty) {
                            final parts = addressLine.split(',');
                            if (parts.isNotEmpty) {
                              primaryAddress = parts.first.trim();
                            }
                          }
                        }

                        // Secondary: Address Line, Flat No, Postcode
                        List<String?> secondaryComponents = [
                          selectedAddressData['address_line']?.toString(),
                          selectedAddressData['flat_no']?.toString(),
                          selectedAddressData['post_code']?.toString(),
                        ];
                        String secondaryAddress = secondaryComponents
                            .where((element) =>
                                element != null && element.isNotEmpty)
                            .join(', ');

                        // Append city if not already present in primary or secondary address
                        if (currentCity != null && currentCity.isNotEmpty) {
                          bool cityInPrimary = primaryAddress
                              .toLowerCase()
                              .contains(currentCity.toLowerCase());
                          bool cityInSecondary = secondaryAddress
                              .toLowerCase()
                              .contains(currentCity.toLowerCase());

                          if (!cityInPrimary && !cityInSecondary) {
                            secondaryAddress = secondaryAddress.isEmpty
                                ? currentCity
                                : '$secondaryAddress, $currentCity';
                          }
                        }

                        if (primaryAddress.isNotEmpty) {
                          return RichText(
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: primaryAddress,
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                            color: textColor,
                                          ),
                                ),
                                if (secondaryAddress.isNotEmpty) ...[
                                  TextSpan(
                                    text: ' - ',
                                    style:
                                        AppTextStyle(context).bodyText.copyWith(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: subTextColor,
                                            ),
                                  ),
                                  TextSpan(
                                    text: secondaryAddress,
                                    style:
                                        AppTextStyle(context).bodyText.copyWith(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: subTextColor,
                                            ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }

                        // Fallback if no area but has address line
                        if (secondaryAddress.isNotEmpty) {
                          return Text(
                            secondaryAddress,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle(context).bodyText.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                color: textColor),
                          );
                        }
                      }
                    } catch (e) {
                      debugPrint('🔴 Guest Location Error: $e');
                    }

                    // Fallback to guest_location (from location permission)
                    if (guestLocation != null) {
                      final address = guestLocation['address'] ?? '';
                      final currentCity = ref
                          .watch(dashboardControllerProvider)
                          .value
                          ?.currentCity;

                      // Try to parse area from address (simple approach: take last part after comma)
                      final parts = address
                          .toString()
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList();

                      if (parts.length > 1) {
                        // Last part is likely the main area
                        final primaryAddress = parts.last;
                        String secondaryAddress =
                            parts.sublist(0, parts.length - 1).join(', ');

                        // Append city if not present
                        if (currentCity != null && currentCity.isNotEmpty) {
                          bool cityInPrimary = primaryAddress
                              .toLowerCase()
                              .contains(currentCity.toLowerCase());
                          bool cityInSecondary = secondaryAddress
                              .toLowerCase()
                              .contains(currentCity.toLowerCase());

                          if (!cityInPrimary && !cityInSecondary) {
                            secondaryAddress = secondaryAddress.isEmpty
                                ? currentCity
                                : '$secondaryAddress, $currentCity';
                          }
                        }

                        return RichText(
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: primaryAddress,
                                style: AppTextStyle(context).bodyText.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: textColor,
                                    ),
                              ),
                              if (secondaryAddress.isNotEmpty) ...[
                                TextSpan(
                                  text: ' - ',
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: subTextColor,
                                          ),
                                ),
                                TextSpan(
                                  text: secondaryAddress,
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: subTextColor,
                                          ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }

                      return Text(
                        address.isNotEmpty ? address : "Select your location",
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle(context).bodyText.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: textColor),
                      );
                    }

                    // No location set at all
                    return Text(
                      "Tap to select your location",
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(context).bodyText.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: textColor),
                    );
                  },
                ),
            ],
          )),
          Gap(8.w),
          Icon(Icons.expand_more,
              color: isDark ? Colors.white54 : colors(context).primaryColor),
        ],
      ),
    );
  }

  String _defaultAddress(BuildContext context, dynamic data) {
    if (data == null) return '';

    try {
      Address address = Address.fromJson(data);

      return GlobalFunction.formatDeliveryAddress(
          context: context, address: address);
    } catch (e) {
      debugPrint("Error parsing address data: $e");
      return '';
    }
  }

  Color? _getSectionBgColor(Map<String, dynamic>? settings, String sectionKey) {
    if (settings == null || settings['sections'] is! Map<String, dynamic>)
      return null;
    final Map<String, dynamic> sections = settings['sections'];
    final section = sections[sectionKey] as Map<String, dynamic>?;
    if (section != null && section['bg_color'] != null) {
      final hexColor = section['bg_color'] as String;
      if (hexColor.startsWith('#') && hexColor.length == 7) {
        try {
          return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
        } catch (e) {
          return null;
        }
      }
    }
    return null;
  }

  Color? _getItemBgColor(
      Map<String, dynamic>? settings, String module, int itemId) {
    if (settings == null || settings['items'] is! Map<String, dynamic>)
      return null;
    final Map<String, dynamic> modules = settings['items'];
    final moduleItems = modules[module] as Map<String, dynamic>?;
    if (moduleItems != null && moduleItems[itemId.toString()] != null) {
      final itemSettings =
          moduleItems[itemId.toString()] as Map<String, dynamic>;
      final hexColor = itemSettings['bg_color'] as String?;
      if (hexColor != null &&
          hexColor.startsWith('#') &&
          hexColor.length == 7) {
        try {
          return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
        } catch (e) {
          return null;
        }
      }
    }
    return null;
  }
}

int _calculateCrossAxisCount(BuildContext context) {
  double screenWidth = MediaQuery.of(context).size.width;
  return screenWidth > 600 ? 3 : 2;
}

class FlashInComingSales extends ConsumerWidget {
  const FlashInComingSales({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(flashSalesListControllerProvider.notifier);

    // Only show if there are flash sales
    final hasFlashSales = notifier.inComingFlashSales.isNotEmpty ||
        notifier.runningFlashSales.isNotEmpty;

    if (!hasFlashSales) {
      return SizedBox.shrink();
    }

    return Container(
      color: isDarkMode() ? Colors.black : Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          notifier.inComingFlashSales.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: notifier.inComingFlashSales.length,
                  itemBuilder: (context, index) {
                    final sale = notifier.inComingFlashSales[index];
                    return DealOfTheDayWidget(
                      runningSaleData: sale,
                      showViewMore: true,
                    );
                  })
              : SizedBox.shrink(),
          notifier.runningFlashSales.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: notifier.runningFlashSales.length,
                  itemBuilder: (context, index) {
                    final sale = notifier.runningFlashSales[index];
                    return DealOfTheDayWidget(
                      runningSaleData: sale,
                      showViewMore: true,
                    );
                  })
              : SizedBox.shrink(),
        ],
      ),
    );
  }
}

class DealOfTheDayWidget extends ConsumerWidget {
  final bool showViewMore;
  final RunningFlashSale runningSaleData;
  // final String title;
  const DealOfTheDayWidget({
    super.key,
    this.showViewMore = true,
    required this.runningSaleData,
    // required this.title
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DateTime? endDate;
    if (runningSaleData.endDate != null) {
      endDate = DateTime.parse(runningSaleData.endDate ?? "");
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            margin: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 15.h),
            height: 56.h,
            width: double.infinity,
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(39.r),
                image: DecorationImage(
                    image: Assets.png.flashDealBg.provider(),
                    fit: BoxFit.fill)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          runningSaleData.name ?? '',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: AppTextStyle(context).subTitle.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFFFC107)),
                        ),
                      ),
                      Gap(4.w),
                      SvgPicture.asset(
                        "assets/svg/fire.svg",
                        height: 24.h,
                        width: 24.w,
                      ),
                    ],
                  ),
                ),
                Gap(10.w),
                if (showViewMore)
                  _buildViewMoreButton(
                    context,
                    ref,
                    runningSaleData.id,
                    runningSaleData.name ?? "",
                  ),
              ],
            ),
          ),
          if (endDate != null)
            SlideCountdownSeparated(
              separatorStyle: AppTextStyle(context)
                  .bodyText
                  .copyWith(color: Colors.transparent),
              style: AppTextStyle(context).title.copyWith(
                  color: FoodAppColor.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp),
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 1.w),
                  color: EcommerceAppColor.black,
                  shape: BoxShape.circle),
              duration: endDate.isAfter(DateTime.now())
                  ? endDate.difference(DateTime.now())
                  : Duration.zero,
            ),
        ],
      ),
    );
  }

  Widget _buildViewMoreButton(
      BuildContext context, WidgetRef ref, id, String title) {
    return InkWell(
      onTap: () {
        ref
            .read(flashSaleDetailsControllerProvider.notifier)
            .getFlashSalesDetails(id: id);
        context.nav.pushNamed(Routes.flashSaleDetails, arguments: [id, title]);
      },
      child: Text(
        S.of(context).viewMore,
        textAlign: TextAlign.end,
        style: AppTextStyle(context)
            .bodyTextSmall
            .copyWith(color: colors(context).light),
      ),
    );
  }
}

// Widget _buildScrollingContainers() {
//   return SingleChildScrollView(
//     scrollDirection: Axis.horizontal,
//     physics: const NeverScrollableScrollPhysics(),
//     child: Row(
//       children: List.generate(
//         60,
//         (index) => Container(
//           margin: const EdgeInsets.symmetric(horizontal: 2),
//           height: 2.h,
//           width: 5.w,
//           color: EcommerceAppColor.lightGray.withValues(alpha: 0.5),
//         ),
//       ),
//     ),
//   );
// }

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => 60.h;

  @override
  double get minExtent => 60.h;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}

// Scrolling text widget for delivery window banner
class _ScrollingText extends StatefulWidget {
  final String text;

  const _ScrollingText({required this.text});

  @override
  State<_ScrollingText> createState() => _ScrollingTextState();
}

class _ScrollingTextState extends State<_ScrollingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 8), // 8 seconds for full cycle
      vsync: this,
    )..repeat(reverse: true); // Auto-reverse for back-and-forth motion

    _animation = Tween<Offset>(
      begin: Offset(-0.2, 0), // Start slightly left
      end: Offset(0.2, 0), // End slightly right
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _animation,
      child: Text(
        widget.text,
        textAlign: TextAlign.center,
        style: AppTextStyle(context).bodyText.copyWith(
              fontSize: 15.sp, // Bigger text
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
      ),
    );
  }
}

// Sticky header delegate for delivery window banner
class _DeliveryWindowHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _DeliveryWindowHeaderDelegate({required this.child});

  @override
  double get minExtent => 50.h; // Minimum height when scrolled

  @override
  double get maxExtent => 50.h; // Maximum height

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_DeliveryWindowHeaderDelegate oldDelegate) {
    return true; // Rebuild when data changes
  }
}

class AnimatedSearchHint extends StatefulWidget {
  final bool isDark;
  const AnimatedSearchHint({super.key, required this.isDark});

  @override
  State<AnimatedSearchHint> createState() => _AnimatedSearchHintState();
}

class _AnimatedSearchHintState extends State<AnimatedSearchHint> {
  final List<String> _hints = [
    'fishes',
    'prawns',
    'crabs',
  ];
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _hints.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Search ',
            style: AppTextStyle(context).bodyText.copyWith(
                  fontWeight: FontWeight.w400,
                  color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 16.sp,
                ),
          ),
          ClipRect(
            child: SizedBox(
              height: 20.h,
              width: 100.w, // Fixed width to prevent snapping
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                layoutBuilder:
                    (Widget? currentChild, List<Widget> previousChildren) {
                  return Stack(
                    alignment: Alignment.centerLeft, // Keep left aligned
                    children: <Widget>[
                      ...previousChildren,
                      if (currentChild != null) currentChild,
                    ],
                  );
                },
                transitionBuilder: (Widget child, Animation<double> animation) {
                  final inAnimation = Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(animation);
                  final outAnimation = Tween<Offset>(
                    begin: const Offset(0, -1),
                    end: Offset.zero,
                  ).animate(animation);

                  if (child.key == ValueKey<String>(_hints[_currentIndex])) {
                    return SlideTransition(
                      position: inAnimation,
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  } else {
                    return SlideTransition(
                      position: outAnimation,
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  }
                },
                child: Text(
                  _hints[_currentIndex],
                  key: ValueKey<String>(_hints[_currentIndex]),
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                        fontSize: 16.sp,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
