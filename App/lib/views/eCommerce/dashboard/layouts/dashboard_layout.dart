import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/components/ecommerce/confirmation_dialog.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/active_orders_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/ribbon_banner_widget.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/controllers/eCommerce/flash_sales/flash_sales_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/views/eCommerce/dashboard/components/app_bottom_navbar.dart';
import 'package:fishmongers/views/eCommerce/categories/categories_view.dart';
import 'package:fishmongers/views/eCommerce/home/home_view.dart';
import 'package:fishmongers/views/eCommerce/more/more_view.dart';
import 'package:fishmongers/views/eCommerce/my_cart/my_cart_view.dart';
import 'package:fishmongers/views/eCommerce/search/search_view.dart';
import 'package:fishmongers/views/eCommerce/bulk_enquiry/bulk_products_view.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_controller.dart';
import 'package:fishmongers/utils/auth_modal_helper.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';

class EcommerceDashboardLayout extends ConsumerStatefulWidget {
  const EcommerceDashboardLayout({super.key});

  @override
  ConsumerState<EcommerceDashboardLayout> createState() =>
      _EcommerceDashboardLayoutState();
}

class _EcommerceDashboardLayoutState
    extends ConsumerState<EcommerceDashboardLayout> {
  bool _isInitialized = false;
  bool _hasLoadedDashboard = false;

  @override
  void initState() {
    _init();
    super.initState();

    // CRITICAL: Sync PageController with selectedTabIndexProvider
    // This fixes the navbar after "Continue Shopping" navigation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tabIndex = ref.read(selectedTabIndexProvider);
      final pageController = ref.read(bottomTabControllerProvider);
      if (tabIndex != pageController.page?.toInt()) {
        debugPrint('🔄 Syncing PageController to tab index: $tabIndex');
        pageController.jumpToPage(tabIndex);
      }
    });
  }

  _init() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      final token = await ref.read(hiveServiceProvider).getAuthToken();
      if (token != null) {
        debugPrint('This is a token: $token');

        // CRITICAL: Initialize selectedLocationAddress BEFORE dashboard loads
        // This ensures the city is detected on app startup

        // First, check if there's a selected location address (could be pincode or saved address)
        final savedLocationAddress =
            await ref.read(hiveServiceProvider).getSelectedLocationAddress();

        AddAddress? addressToUse;

        if (savedLocationAddress != null) {
          // Use the saved location address (could be pincode-based or a saved address)
          addressToUse = savedLocationAddress;
          debugPrint(
              '📍 Using saved location address: ${savedLocationAddress.pincode != null ? "Pincode: ${savedLocationAddress.pincode}" : savedLocationAddress.addressLine}');
        } else {
          // No saved location, check for last selected address ID
          final lastAddressId =
              await ref.read(hiveServiceProvider).getLastSelectedAddressId();

          if (lastAddressId != null) {
            // Try to find the last selected address
            debugPrint(
                '🔍 Looking for last selected address ID: $lastAddressId');

            // Fetch all addresses to find the matching one
            await ref.read(addressControllerProvider.notifier).getAddress();
            final allAddresses =
                ref.read(addressControllerProvider.notifier).addressList;

            if (allAddresses.isNotEmpty) {
              // Try to find the address with matching ID
              try {
                addressToUse = allAddresses.firstWhere(
                  (addr) => addr.addressId == lastAddressId,
                );
                debugPrint(
                    '✅ Found last selected address: ${addressToUse.addressLine}');
              } catch (e) {
                // Address not found, fall back to default or first
                debugPrint(
                    '⚠️ Last selected address not found, falling back to default');
                try {
                  addressToUse = allAddresses.firstWhere(
                    (addr) => addr.isDefault == true,
                  );
                } catch (e) {
                  // No default, use first address
                  addressToUse = allAddresses.first;
                }
              }
            }
          } else {
            // No last selected ID, use default address
            debugPrint('🔍 No last selected address, using default');
            addressToUse =
                await ref.read(hiveServiceProvider).getDefaultAddress();
          }
        }

        if (addressToUse != null) {
          ref.read(selectedLocationAddress.notifier).state = addressToUse;
          debugPrint(
              '📍 Initialized selectedLocationAddress on startup: ${addressToUse.pincode != null ? "Pincode: ${addressToUse.pincode}" : addressToUse.addressLine} (ID: ${addressToUse.addressId})');

          // Update the stored address ID only if it's a saved address (has an ID)
          if (addressToUse.addressId != null) {
            await ref
                .read(hiveServiceProvider)
                .setLastSelectedAddressId(addressToUse.addressId);
          }
        }

        // Check if address has changed since last session for cart clearing
        final lastAddressId =
            await ref.read(hiveServiceProvider).getLastSelectedAddressId();
        final currentAddressId = addressToUse?.addressId;
        if (lastAddressId != null &&
            currentAddressId != null &&
            lastAddressId != currentAddressId) {
          debugPrint('🗑️ Address changed! Clearing cart...');
          try {
            await ref.read(cartController.notifier).clearLocalCart();
            debugPrint('✅ Cart cleared successfully');
          } catch (e) {
            debugPrint('❌ Error clearing cart: $e');
          }
        }
      } else {
        // For guest users, initialize from saved location address
        final savedLocationAddress =
            await ref.read(hiveServiceProvider).getSelectedLocationAddress();
        if (savedLocationAddress != null) {
          ref.read(selectedLocationAddress.notifier).state =
              savedLocationAddress;
          debugPrint(
              '📍 Initialized guest selectedLocationAddress on startup: ${savedLocationAddress.pincode != null ? "Pincode: ${savedLocationAddress.pincode}" : savedLocationAddress.addressLine}');
        }
      }

      // Mark as initialized
      setState(() {
        _isInitialized = true;
      });

      // NOW load dashboard with address initialized
      if (!_hasLoadedDashboard) {
        _hasLoadedDashboard = true;
        debugPrint('🚀 Starting dashboard load with address initialized');
        await ref
            .read(dashboardControllerProvider.notifier)
            .loadDashboardProgressively();
      }

      // Fetch cart data for both logged-in and guest users
      // For guests, this loads the local cart from Hive storage
      ref.read(cartController.notifier).getAllCarts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pageController = ref.watch(bottomTabControllerProvider);
    final dashboardState = ref.watch(dashboardControllerProvider);

    // Listen for location address changes and refresh dashboard
    ref.listen<AddAddress?>(selectedLocationAddress, (previous, next) {
      // Trigger refresh when location changes or is cleared
      if (previous != next) {
        if (next != null) {
          if (previous != null) {
            debugPrint(
                '📍 Location changed from ${previous.addressLine} to ${next.addressLine}');
          } else {
            debugPrint('📍 Location set for first time: ${next.addressLine}');
          }
          debugPrint('🔄 Refreshing dashboard data silently...');

          // Optimistically update the city name in the UI immediately
          ref
              .read(dashboardControllerProvider.notifier)
              .updateAddressImmediately(next);

          // Full refresh of dashboard data for the new location
          ref.read(dashboardControllerProvider.notifier).refreshDashboard(keepPreviousData: true);
        } else {
          debugPrint('📍 Location cleared (possibly due to logout)');
          // When location is cleared, we should clear dependent data
          ref.read(shopControllerProvider.notifier).clearShops();

          // Refresh dashboard to base/guest state
          ref.read(dashboardControllerProvider.notifier).refreshDashboard(keepPreviousData: true);
        }

        // Refresh shops (clear and re-fetch for new location)
        ref.read(shopControllerProvider.notifier).clearShops();
        ref.read(shopControllerProvider.notifier).getShops(
              page: 1,
              perPage: 10,
              isPagination: false,
            );

        // Refresh flash sales (invalidate and trigger re-fetch)
        ref.invalidate(flashSalesListControllerProvider);
        ref.read(flashSalesListControllerProvider.notifier).getFlashSalesList();

        // Invalidate categories so the Categories tab re-fetches when opened
        ref.invalidate(categoryControllerProvider);
      }
    });

    // Check if bulk orders should be shown
    final showBulkOrders = dashboardState.valueOrNull != null && 
        dashboardState.valueOrNull!.currentCity != null && 
        dashboardState.valueOrNull!.cities != null &&
        dashboardState.valueOrNull!.cities!.any(
          (city) =>
              city.name.trim().toLowerCase() ==
                  dashboardState.valueOrNull!.currentCity!.trim().toLowerCase() &&
              city.hasActiveEnquiry,
        );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (ref.read(selectedTabIndexProvider) != 0) {
          ref.read(selectedTabIndexProvider.notifier).state = 0;
          pageController.jumpToPage(0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        extendBody: true,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ribbon Banner (if available)
            Consumer(
              builder: (context, ref, child) {
                final dashboardState = ref.watch(dashboardControllerProvider);
                return dashboardState.when(
                  data: (dashboard) {
                    if (dashboard.ribbonBanners != null &&
                        dashboard.ribbonBanners!.isNotEmpty) {
                      return RibbonBannerWidget(
                        ribbonBanners: dashboard.ribbonBanners!,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                );
              },
            ),
            // Bottom Navigation Bar
            AppBottomNavbar(
              bottomItem: getBottomItems(
                  context: context, showBulkOrders: showBulkOrders),
              onSelect: (index) {
                if (index != null) {
                  // Handle based on whether bulk orders is shown
                  if (showBulkOrders) {
                    // Layout: Home(0), Categories(1), Search(2), Account(3), BulkOrders(4)
                    if (index == 4) {
                      // Bulk Orders - navigate to bulk orders page
                      dashboardState.whenData((dashboard) {
                        if (dashboard.currentCity != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BulkProductsView(
                                city: dashboard.currentCity!,
                              ),
                            ),
                          );
                        }
                      });
                      return;
                    } else if (index == 3) {
                      // Account (requires login) - navigate to More/Account page (index 4 in PageView)
                      if (!ref.read(hiveServiceProvider).userIsLoggedIn()) {
                        _warningDialog(ref: ref);
                      } else {
                        pageController.jumpToPage(4); // More/Account view
                      }
                      return;
                    }
                  } else {
                    // Layout: Home(0), Categories(1), Search(2), Cart(3), Account(4)
                    if (index == 4) {
                      // Account (requires login) - navigate to More/Account page
                      if (!ref.read(hiveServiceProvider).userIsLoggedIn()) {
                        _warningDialog(ref: ref);
                      } else {
                        pageController.jumpToPage(4); // More/Account view
                      }
                      return;
                    } else if (index == 3) {
                      // Cart - navigate to cart page
                      pageController.jumpToPage(3);
                      return;
                    }
                  }

                  // Common handling for Home, Categories, Search
                  if (index == 2) {
                    // Search button
                    pageController.jumpToPage(index);
                  } else {
                    pageController.jumpToPage(index);
                  }
                }
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            PageView(
              physics: const NeverScrollableScrollPhysics(),
              controller: pageController,
              onPageChanged: (index) {
                ref.read(selectedTabIndexProvider.notifier).state = index;
              },
              children: const [
                EcommerceHomeView(),
                EcommerceCategoriesView(),
                EcommerceSearchView(), // New search view
                EcommerceMyCartView(
                  isRoot: true,
                  isBuyNow: false,
                ),
                EcommerceMoreView()
              ],
            ),

            // Unified Bubble (Handles both Cart and Orders)
            const CartBubbleWidget(),
          ],
        ),
      ),
    );
  }
}

void _warningDialog({required WidgetRef ref}) {
  showDialog(
    barrierColor: colors(GlobalFunction.navigatorKey.currentContext!)
        .accentColor!
        .withOpacity(0.8),
    context: GlobalFunction.navigatorKey.currentContext!,
    builder: (_) => ConfirmationDialog(
      title: S.of(ContextLess.context).youAreNotLoggedIn,
      confirmButtonText:
          S.of(GlobalFunction.navigatorKey.currentContext!).login,
      onPressed: () {
        Navigator.of(GlobalFunction.navigatorKey.currentContext!).pop();
        AuthModalHelper.showLoginModal(
            GlobalFunction.navigatorKey.currentContext!);
      },
    ),
  );
}

List<BottomItem> getBottomItems(
    {required BuildContext context, required bool showBulkOrders}) {
  if (showBulkOrders) {
    // Layout when bulk orders is available: Home, Categories, Search, Account, Bulk Orders
    return [
      BottomItem(
        icon: Assets.svg.inactiveHome,
        activeIcon: Assets.svg.activeHome,
        name: S.of(context).home,
        targetIndex: 0,
      ),
      BottomItem(
        icon: Assets.svg.inactiveCategories,
        activeIcon: Assets.svg.activeCategories,
        name: S.of(context).categories,
        targetIndex: 1,
      ),
      BottomItem(
        icon: Assets.svg.searchHome,
        activeIcon: Assets.svg.searchHome,
        name: 'Search',
        targetIndex: 2,
      ),
      // Account moved to where cart was
      BottomItem(
        icon: Assets.svg.inactiveProfile,
        activeIcon: Assets.svg.activeProfile,
        name: 'More',
        targetIndex: 4,
      ),
      // Bulk Orders button added as rightmost item
      BottomItem(
        icon: Assets.svg.inactiveBag, // Using bag icon as placeholder
        activeIcon: Assets.svg.activeBag,
        name: 'Bulk',
        isBulkOrders: true,
        targetIndex: null, // Doesn't correspond to a page index
      ),
    ];
  } else {
    // Normal layout when bulk orders is not available: Home, Categories, Search, Cart, Account
    return [
      BottomItem(
        icon: Assets.svg.inactiveHome,
        activeIcon: Assets.svg.activeHome,
        name: S.of(context).home,
        targetIndex: 0,
      ),
      BottomItem(
        icon: Assets.svg.inactiveCategories,
        activeIcon: Assets.svg.activeCategories,
        name: S.of(context).categories,
        targetIndex: 1,
      ),
      BottomItem(
        icon: Assets.svg.searchHome,
        activeIcon: Assets.svg.searchHome,
        name: 'Search',
        targetIndex: 2,
      ),
      // Cart in normal position
      BottomItem(
        icon: Assets.svg.inactiveBag,
        activeIcon: Assets.svg.activeBag,
        name: S.of(context).myCart,
        targetIndex: 3,
      ),
      // Account in normal position
      BottomItem(
        icon: Assets.svg.inactiveProfile,
        activeIcon: Assets.svg.activeProfile,
        name: 'More',
        targetIndex: 4,
      ),
    ];
  }
}

class BottomItem {
  final String icon;
  final String activeIcon;
  final String name;
  final bool isBulkOrders;
  final int? targetIndex;
  BottomItem({
    required this.icon,
    required this.activeIcon,
    required this.name,
    this.isBulkOrders = false,
    this.targetIndex,
  });
}
