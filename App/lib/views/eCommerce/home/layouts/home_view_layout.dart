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
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/categories/components/sub_categories_bottom_sheet.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_modal_bottom_sheet.dart';
import 'package:fishmongers/views/eCommerce/home/components/category_card.dart';
import 'package:fishmongers/views/eCommerce/home/components/home_shimmer_loader.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/views/eCommerce/home/components/special_category_section.dart';
import 'package:fishmongers/views/eCommerce/home/components/story_section.dart';
import 'package:fishmongers/views/eCommerce/home/components/view_more.dart';
import 'package:slide_countdown/slide_countdown.dart';

import '../../../../controllers/eCommerce/dashboard/dashboard_controller.dart';
import '../../../../controllers/eCommerce/shop/shop_controller.dart';
import '../../../../controllers/eCommerce/bulk_enquiry/bulk_cart_controller.dart';
import '../../../../controllers/eCommerce/cart/cart_controller.dart';
import '../../../../models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import '../components/banner_widget.dart';
import '../components/blogs_section.dart';
import '../components/cities_we_serve_section.dart';
import '../../../../models/eCommerce/dashboard/dashboard.dart' as dash;
import '../components/ads_carousel_widget.dart';
import '../components/flash_sales_section.dart';
import '../components/ad_popup_dialog.dart';
import '../components/floating_ad_bubble.dart';
import '../../../../models/eCommerce/ad/featured_ad.dart';
import 'package:cached_network_image/cached_network_image.dart';

class EcommerceHomeViewLayout extends ConsumerStatefulWidget {
  const EcommerceHomeViewLayout({super.key});

  @override
  ConsumerState<EcommerceHomeViewLayout> createState() =>
      _EcommerceHomeViewLayoutState();
}

class _EcommerceHomeViewLayoutState
    extends ConsumerState<EcommerceHomeViewLayout> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController productSearchController = TextEditingController();
  PageController pageController = PageController();
  final ScrollController scrollController = ScrollController();
  bool isLocationHeaderHovered = false;

  final List<cat.SubCategory> subCategories = [];
  static final List<FeaturedAd> _bubbleAds = [];
  static bool _hasClosedInitialPopup = false;
  bool _isLocationDialogActive = false;

  @override
  void initState() {
    super.initState();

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
        debugPrint('📍 selectedLocationAddress became null, checking for prompt...');
        // Small delay to ensure state settles
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _checkAndShowLocationDialog();
        });
      }
    });

    pageController.addListener(_pageListener);
  }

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
              final userInfo = await ref.read(hiveServiceProvider).getUserInfo();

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
            maxWidth: 1920,
            maxHeight: 1920,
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
    pageController.removeListener(_pageListener);
    if (mounted) scrollController.dispose();
    pageController.dispose();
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
    return LoadingWrapperWidget(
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
          controller: scrollController,
          headerSliverBuilder: (context, value) {
            return [
              SliverAppBar(
                pinned: false,
                floating: true,
                snap: false,
                automaticallyImplyLeading: false,
                surfaceTintColor: Colors.transparent,
                backgroundColor: colors(context).primaryColor,
                titleSpacing: 0,
                collapsedHeight: 70.h,
                toolbarHeight: 70.h,
                title: _buildAppBarWidget(context),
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
                        child:
                            _buildHomeContent(dashboardData, shops, isLoading),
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
                  // Give enough space to not overlap with bottom navbar (100.h) or cart bubble (additional 75.h)
                  final double bottomPos = hasCartItems ? 185.h : 110.h;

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
          child: Column(
            children: AnimationConfiguration.toStaggeredList(
              duration: const Duration(milliseconds: 375),
              childAnimationBuilder: (widget) => SlideAnimation(
                verticalOffset: 50.h,
                child: FadeInAnimation(child: widget),
              ),
              children: [
                // Ads Carousel (if available) - no gap before
                if (dashboardData.ads != null && dashboardData.ads!.isNotEmpty)
                  AdsCarouselWidget(ads: dashboardData.ads!),
                // Gap after ads or at start if no ads
                Gap(dashboardData.ads != null && dashboardData.ads!.isNotEmpty
                    ? 8.h
                    : 16.h),
                BannerWidget(dashboardData: dashboardData),
                Gap(20.h),

                // Flash Sales Section (if active)
                if (dashboardData.runningFlashSale != null &&
                    dashboardData.runningFlashSale!.isNotEmpty)
                  ...dashboardData.runningFlashSale!.map(
                    (flashSale) => FlashSalesSection(
                      flashSale: flashSale,
                    ),
                  ),

                // Categories section
                if (dashboardData.categories != null)
                  _buildCategoriesWidget(context, dashboardData),
                // Deal of the day section commented out
                // _buildPopularProductWidget(
                //     context, dashboardData.popularProducts),

                // Special Category Sections
                if (dashboardData.specialCategories != null &&
                    dashboardData.specialCategories!.isNotEmpty)
                  ...dashboardData.specialCategories!.map(
                    (category) =>
                        SpecialCategorySection(specialCategory: category),
                  ),

                // Story Sections
                if (dashboardData.storySections != null &&
                    dashboardData.storySections!.isNotEmpty)
                  ...dashboardData.storySections!.map(
                    (section) => StorySection(
                      title: section.title,
                      stories: section.stories,
                    ),
                  ),

                // Cities We Serve Section
                Gap(10.h),
                const CitiesWeServeSection(),

                // Blogs Section
                Gap(10.h),
                const BlogsSection(),

                Gap(100.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBeautyProductWidget({required List<ProductVariant> products}) {
    return Column(
      children: [
        viewMore(
          context,
          title: S.of(context).justForYou,
          onTap: () => context.nav.pushNamed(
            Routes.getProductsViewRouteName(AppConstants.appServiceName),
            arguments: [
              null,
              'Just For You',
              'just_for_you',
              null,
              null,
              subCategories
            ],
          ),
        ),
        GridView.builder(
            padding:
                EdgeInsets.only(left: 16.w, right: 16.w, top: 0, bottom: 16.h),
            // PERFORMANCE: Remove NeverScrollableScrollPhysics to enable lazy loading
            // Only render visible items + a small cache
            physics: const ClampingScrollPhysics(),
            shrinkWrap: true,
            // PERFORMANCE: Limit cache extent to reduce memory usage
            cacheExtent: 500, // Only cache ~2-3 screens worth of items
            // PERFORMANCE: Don't keep alive off-screen items
            addAutomaticKeepAlives: false,
            addRepaintBoundaries: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _calculateCrossAxisCount(context),
              crossAxisSpacing: 16.w,
              mainAxisSpacing: 16.w,
              mainAxisExtent: 180.h,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) => PopularProductCard(
                  width: double.infinity,
                  paddingRight: 0,
                  variant: products[index],
                  onTap: () => context.nav.pushNamed(
                    Routes.getParentProductViewRouteName(
                        AppConstants.appServiceName),
                    arguments: products[index].productId,
                  ),
                )
            // ProductCard(
            //   product: products[index],
            //   onTap: () => context.nav.pushNamed(
            //     Routes.getProductDetailsRouteName(AppConstants.appServiceName),
            //     arguments: products[index].id,
            //   ),
            // ),
            ),

        _buildViewMoreButton(context, 'Just For You', 'just_for_you')
        // Positioned(
        //     left: 20.w,
        //     child: viewMore(context, title: S.of(context).justForYou, onTap: () => context.nav.pushNamed(
        //       Routes.getProductsViewRouteName(AppConstants.appServiceName),
        //       arguments: [null, 'Just For You', 'just_for_you', null, null, subCategories],
        //     ),),
        //     // child: Text(S.of(context).justForYou,
        //     //     style: AppTextStyle(context).subTitle)
        // ),
        // Positioned(
        //   bottom: 20.h,
        //   left: 20.w,
        //   right: 20.w,
        //   child: _buildViewMoreButton(context, 'Just For You', 'just_for_you'),
        // ),
      ],
    );
  }

  Widget _buildCategoriesWidget(
      BuildContext context, dash.Dashboard dashboardData) {
    final categories = dashboardData.categories ?? [];
    bool isDark = isDarkMode();

    // Fixed to 4 columns as requested
    final columnCount = 4;

    return Column(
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
                  ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Builder(builder: (context) {
            final itemWidth = (MediaQuery.of(context).size.width -
                    32.w -
                    (8.w * (columnCount - 1))) /
                columnCount;
            // To handle precision issues and ensure 4 items always fit without wrapping
            final safeItemWidth = itemWidth - 0.1;

            return Wrap(
              alignment: WrapAlignment.start, // Align to left unconditionally
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                ...categories.map((category) {
                  return SizedBox(
                    width: safeItemWidth,
                    child: CategoryCard(
                      maxLines: 2,
                      category: category,
                      padding: EdgeInsets.zero,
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
                        color: isDarkMode() ? Colors.white : Color(0xFF06161C)),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height / 3.4,
            child: ListView.builder(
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

        return Container(
          color: colors(context).primaryColor,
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
                          ? Colors.white.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: _buildHeaderRow(context, isLoggedIn, guestLocation),
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
          backgroundColor: colors(context).primaryColor?.withValues(alpha: 0.1),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          side: BorderSide(
            color: colors(context).primaryColor!,
            width: 1,
          ),
          minimumSize: Size(MediaQuery.of(context).size.width, 45.h),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
        ),
        child: Text(S.of(context).viewMore,
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                fontSize: 14,
                color: colors(context).primaryColor,
                fontWeight: FontWeight.w500)),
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
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Consumer(
            builder: (context, ref, _) {
              final dashboard = ref.watch(dashboardControllerProvider).value;
              final currentCity = dashboard?.currentCity;
              final deliveryWindow = dashboard?.deliveryWindow;

              if (currentCity == null || currentCity.isEmpty) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: EdgeInsets.only(bottom: 4.h), // Add some spacing
                child: Row(
                  children: [
                    Text(
                      currentCity.toUpperCase(),
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.7),
                            letterSpacing: 1.5,
                          ),
                    ),
                    if (deliveryWindow != null) ...[
                      Gap(8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.blue, // Solid blue background
                          borderRadius: BorderRadius.circular(4.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          deliveryWindow.timeRange, // Only time range
                          style: AppTextStyle(context).bodyTextSmall.copyWith(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold, // Bolder text
                                color: Colors.white,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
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
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLoggedIn)
                Consumer(
                  builder: (context, ref, _) {
                    final selectedAddress = ref.watch(selectedLocationAddress);

                    if (selectedAddress != null) {
                      // Check if this is a pincode-based address
                      if (selectedAddress.pincode != null &&
                          selectedAddress.pincode!.isNotEmpty) {
                        // Show "Pincode: XXXXXX" for pincode-based locations
                        return Text(
                          'Pincode: ${selectedAddress.pincode}',
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                        );
                      }

                      // Normal address display
                      // Primary: Area (bold white)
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
                      final secondaryAddress = secondaryComponents
                          .where((element) =>
                              element != null && element.isNotEmpty)
                          .join(', ');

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
                                      color: Colors.white,
                                    ),
                              ),
                              if (secondaryAddress.isNotEmpty) ...[
                                TextSpan(
                                  text: ' - ',
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                ),
                                TextSpan(
                                  text: secondaryAddress,
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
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
                            color: Colors.white),
                      );
                    }

                    return Text(
                      "Select your location",
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(context).bodyText.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.white),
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
                              color: Colors.white),
                        );
                      }

                      final userBox = Hive.box(AppConstants.userBox);
                      final selectedAddressData =
                          userBox.get('selected_location_address');

                      if (selectedAddressData != null &&
                          selectedAddressData is Map) {
                        // Check if this is a pincode-based address
                        final pincode =
                            selectedAddressData['pincode']?.toString();
                        if (pincode != null && pincode.isNotEmpty) {
                          // Show "Pincode: XXXXXX" for pincode-based locations
                          return Text(
                            'Pincode: $pincode',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle(context).bodyText.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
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
                        final secondaryAddress = secondaryComponents
                            .where((element) =>
                                element != null && element.isNotEmpty)
                            .join(', ');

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
                                            color: Colors.white,
                                          ),
                                ),
                                if (secondaryAddress.isNotEmpty) ...[
                                  TextSpan(
                                    text: ' - ',
                                    style:
                                        AppTextStyle(context).bodyText.copyWith(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.white
                                                  .withValues(alpha: 0.85),
                                            ),
                                  ),
                                  TextSpan(
                                    text: secondaryAddress,
                                    style:
                                        AppTextStyle(context).bodyText.copyWith(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.white
                                                  .withValues(alpha: 0.85),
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
                                color: Colors.white),
                          );
                        }
                      }
                    } catch (e) {
                      debugPrint('🔴 Guest Location Error: $e');
                    }

                    // Fallback to guest_location (from location permission)
                    if (guestLocation != null) {
                      final address = guestLocation['address'] ?? '';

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
                        final secondaryAddress =
                            parts.sublist(0, parts.length - 1).join(', ');

                        return RichText(
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: primaryAddress,
                                style: AppTextStyle(context).bodyText.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                              ),
                              if (secondaryAddress.isNotEmpty) ...[
                                TextSpan(
                                  text: ' - ',
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
                                          ),
                                ),
                                TextSpan(
                                  text: secondaryAddress,
                                  style:
                                      AppTextStyle(context).bodyText.copyWith(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white
                                                .withValues(alpha: 0.85),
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
                            color: Colors.white),
                      );
                    }

                    // No location set at all
                    return Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                        Gap(6.w),
                        Text(
                          "Tap to select your location",
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle(context).bodyText.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white),
                        ),
                      ],
                    );
                  },
                ),
            ],
          )),
          Gap(8.w),
          Icon(Icons.expand_more, color: colors(context).light),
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
