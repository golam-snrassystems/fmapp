import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/components/ecommerce/confirmation_dialog.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/routes.dart';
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

class EcommerceDashboardLayout extends ConsumerStatefulWidget {
  const EcommerceDashboardLayout({super.key});

  @override
  ConsumerState<EcommerceDashboardLayout> createState() =>
      _EcommerceDashboardLayoutState();
}

class _EcommerceDashboardLayoutState
    extends ConsumerState<EcommerceDashboardLayout> {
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

        // Check if address has changed since last session
        final lastAddressId =
            await ref.read(hiveServiceProvider).getLastSelectedAddressId();
        final currentAddress =
            await ref.read(hiveServiceProvider).getDefaultAddress();
        final currentAddressId = currentAddress?.addressId;

        debugPrint(
            '🔍 Last address ID: $lastAddressId, Current address ID: $currentAddressId');

        // If address has changed, clear the cart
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

        // Update the stored address ID
        if (currentAddressId != null) {
          await ref
              .read(hiveServiceProvider)
              .setLastSelectedAddressId(currentAddressId);
        }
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

    // Check if bulk orders should be shown
    final showBulkOrders = dashboardState.maybeWhen(
      data: (dashboard) {
        if (dashboard.currentCity == null || dashboard.cities == null) {
          return false;
        }
        return dashboard.cities!.any(
          (city) =>
              city.name.trim().toLowerCase() ==
                  dashboard.currentCity!.trim().toLowerCase() &&
              city.hasActiveEnquiry,
        );
      },
      orElse: () => false,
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
        bottomNavigationBar: AppBottomNavbar(
            bottomItem: getBottomItems(context: context, showBulkOrders: showBulkOrders),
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
            }),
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

            // Cart Bubble Widget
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
        ref.refresh(selectedTabIndexProvider.notifier).state;
        GlobalFunction.navigatorKey.currentContext!.nav
            .pushNamedAndRemoveUntil(Routes.login, (route) => false);
      },
    ),
  );
}

List<BottomItem> getBottomItems({required BuildContext context, required bool showBulkOrders}) {
  if (showBulkOrders) {
    // Layout when bulk orders is available: Home, Categories, Search, Account, Bulk Orders
    return [
      BottomItem(
        icon: Assets.svg.inactiveHome,
        activeIcon: Assets.svg.activeHome,
        name: S.of(context).home,
      ),
      BottomItem(
        icon: Assets.svg.inactiveCategories,
        activeIcon: Assets.svg.activeCategories,
        name: S.of(context).categories,
      ),
      BottomItem(
        icon: Assets.svg.searchHome,
        activeIcon: Assets.svg.searchHome,
        name: 'Search',
      ),
      // Account moved to where cart was
      BottomItem(
        icon: Assets.svg.profile,
        activeIcon: Assets.svg.profile,
        name: 'Account',
      ),
      // Bulk Orders button added as rightmost item
      BottomItem(
        icon: Assets.svg.inactiveBag, // Using bag icon as placeholder
        activeIcon: Assets.svg.activeBag,
        name: 'Bulk',
        isBulkOrders: true,
      ),
    ];
  } else {
    // Normal layout when bulk orders is not available: Home, Categories, Search, Cart, Account
    return [
      BottomItem(
        icon: Assets.svg.inactiveHome,
        activeIcon: Assets.svg.activeHome,
        name: S.of(context).home,
      ),
      BottomItem(
        icon: Assets.svg.inactiveCategories,
        activeIcon: Assets.svg.activeCategories,
        name: S.of(context).categories,
      ),
      BottomItem(
        icon: Assets.svg.searchHome,
        activeIcon: Assets.svg.searchHome,
        name: 'Search',
      ),
      // Cart in normal position
      BottomItem(
        icon: Assets.svg.inactiveBag,
        activeIcon: Assets.svg.activeBag,
        name: S.of(context).myCart,
      ),
      // Account in normal position
      BottomItem(
        icon: Assets.svg.profile,
        activeIcon: Assets.svg.profile,
        name: 'Account',
      ),
    ];
  }
}

class BottomItem {
  final String icon;
  final String activeIcon;
  final String name;
  final bool isBulkOrders;
  BottomItem({
    required this.icon,
    required this.activeIcon,
    required this.name,
    this.isBulkOrders = false,
  });
}
