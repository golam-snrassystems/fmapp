import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/controllers/eCommerce/order/active_orders_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

class UnifiedBubbleItem {
  final String type; // 'cart' or 'order'
  final dynamic data;
  UnifiedBubbleItem(this.type, this.data);
}

class UnifiedBubbleWidget extends ConsumerStatefulWidget {
  const UnifiedBubbleWidget({super.key});

  @override
  ConsumerState<UnifiedBubbleWidget> createState() => _UnifiedBubbleWidgetState();
}

class _UnifiedBubbleWidgetState extends ConsumerState<UnifiedBubbleWidget> {
  late PageController _pageController;
  int _currentIndex = 0;
  bool _showClearConfirmation = false;

  /// The last physical page the PageController was on.
  /// We persist this so rebuilds never reset the scroll position.
  int _lastPhysicalPage = _kInitialPage;

  static const int _kInitialPage = 10080; // Large multiple so % always starts at 0

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _kInitialPage);
    debugPrint('🔘 UnifiedBubble: Initialized with page $_kInitialPage');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeOrdersState = ref.watch(activeOrdersProvider);
    final cartState = ref.watch(cartController);
    final selectedTab = ref.watch(selectedTabIndexProvider);

    final cartProducts = <CartProduct>[];
    for (var cartItem in cartState.cartItems) {
      cartProducts.addAll(cartItem.cartProduct);
    }

    final List<OrderModel> orders = activeOrdersState.maybeWhen(
      data: (orders) => orders,
      orElse: () => [],
    );

    final List<UnifiedBubbleItem> slides = [];
    for (var p in cartProducts) {
      slides.add(UnifiedBubbleItem('cart', p));
    }
    for (var o in orders) {
      slides.add(UnifiedBubbleItem('order', o));
    }

    if (slides.isEmpty) {
      debugPrint('🔘 UnifiedBubble: No slides to show');
      return const SizedBox.shrink();
    }
    
    debugPrint('🔘 UnifiedBubble: Building with ${slides.length} slides, current index: $_currentIndex');

    // Safety check: clamp _currentIndex without touching the physical page.
    // The PageController already knows the real physical page; we only fix
    // the logical index used for decorations when the list shrinks.
    if (_currentIndex >= slides.length) {
      _currentIndex = slides.length - 1;
    }

    final navigator = Navigator.maybeOf(context);
    final canPop = navigator?.canPop() ?? false;
    if (selectedTab == 3 && !canPop) {
      return const SizedBox.shrink();
    }

    final modalRoute = ModalRoute.of(context);
    final isModal = modalRoute != null && modalRoute.settings.name == null;
    final bottomPosition = isModal ? 100.h : (canPop ? 24.h : 100.h);

    return Positioned(
      bottom: bottomPosition,
      left: 16.w,
      right: 16.w,
      child: AnimatedSlide(
        offset: slides.isEmpty ? const Offset(0, 2) : Offset.zero,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: AnimatedOpacity(
          opacity: slides.isEmpty ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: AnimatedContainer(
            // Key only on slide count — NOT on type. Keying on type caused the
            // PageView to be destroyed & recreated every time the current page
            // crossed a cart↔order boundary, which reset the physical page and
            // produced the visible snap-back on the next swipe.
            key: ValueKey('bubble_${slides.length}'),
            duration: const Duration(milliseconds: 400),
            height: slides.length > 1 ? 75.h : 65.h,
            decoration: const BoxDecoration(
              color: Colors.transparent,
            ),
            padding: EdgeInsets.zero,
            child: slides.length == 1
                ? Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    decoration: BoxDecoration(
                      color: slides[0].type == 'order'
                          ? colors(context).primaryColor!.withOpacity(0.95)
                          : (isDarkMode() ? Colors.black.withOpacity(0.85) : Colors.white.withOpacity(0.95)),
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: slides[0].type == 'order'
                              ? colors(context).primaryColor!.withOpacity(0.3)
                              : Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: slides[0].type == 'order'
                            ? Colors.white.withOpacity(0.2)
                            : (isDarkMode() ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: _buildSlideItem(context, slides.first)),
                        Gap(8.w),
                        Container(
                          width: 1,
                          height: 35.h,
                          color: slides[0].type == 'order'
                              ? Colors.white.withOpacity(0.3)
                              : (isDarkMode() ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.2)),
                        ),
                        Gap(8.w),
                        _buildActionButton(context, slides[0]),
                      ],
                    ),
                  )
                : PageView.builder(
                    // Stable key — only recreate when slide count changes so
                    // the PageController attachment is never dropped mid-scroll.
                    key: ValueKey('pageview_${slides.length}'),
                    controller: _pageController,
                    onPageChanged: (index) {
                      final actualIndex = index % slides.length;
                      debugPrint('🔘 UnifiedBubble: Page changed to $index (Actual: $actualIndex)');
                      setState(() {
                        _lastPhysicalPage = index;
                        _currentIndex = actualIndex;
                        _showClearConfirmation = false;
                      });
                    },
                    itemBuilder: (context, index) {
                      final actualIndex = index % slides.length;
                      final item = slides[actualIndex];
                      return Container(
                        margin: EdgeInsets.symmetric(horizontal: 4.w), // Slight gap between sliding cards
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          color: item.type == 'order'
                              ? colors(context).primaryColor!.withOpacity(0.95)
                              : (isDarkMode() ? Colors.black.withOpacity(0.85) : Colors.white.withOpacity(0.95)),
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: item.type == 'order'
                                  ? colors(context).primaryColor!.withOpacity(0.3)
                                  : Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: item.type == 'order'
                                ? Colors.white.withOpacity(0.2)
                                : (isDarkMode() ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05)),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: _buildSlideItem(context, item)),
                            Gap(8.w),
                            Container(
                              width: 1,
                              height: 35.h,
                              color: item.type == 'order'
                                  ? Colors.white.withOpacity(0.3)
                                  : (isDarkMode() ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.2)),
                            ),
                            Gap(8.w),
                            _buildActionButton(context, item),
                          ],
                        ),
                      );
                    },
                  ),

          ),
        ),
      ),
    );
  }

  Widget _buildSlideItem(BuildContext context, UnifiedBubbleItem item) {
    if (item.type == 'cart') {
      return _buildCartItemSlide(context, item.data as CartProduct);
    } else {
      return _buildOrderItemSlide(context, item.data as OrderModel);
    }
  }

  Widget _buildCartItemSlide(BuildContext context, CartProduct product) {
    return Row(
      children: [
        Container(
          width: 36.w,
          height: 36.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDarkMode() ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
          ),
          child: ClipOval(
            child: product.thumbnail != null && product.thumbnail!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.thumbnail!,
                    width: 36.w,
                    height: 36.h,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: Colors.grey.withOpacity(0.1)),
                    errorWidget: (context, url, error) => Icon(Icons.shopping_bag_outlined, size: 18.sp),
                  )
                : Icon(Icons.shopping_bag_outlined, size: 18.sp),
          ),
        ),
        Gap(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                product.name.isEmpty ? 'Cart Item' : product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle(context).bodyText.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w700),
              ),
              Gap(2.h),
              Row(
                children: [
                  Text(
                    'x ${product.quantity}',
                    style: AppTextStyle(context).bodyTextSmall.copyWith(fontSize: 11.sp, color: colors(context).primaryColor, fontWeight: FontWeight.w800),
                  ),
                  Gap(10.w),
                  GestureDetector(
                    onTap: () {
                      context.nav.pushNamed(Routes.getParentProductViewRouteName(AppConstants.appServiceName), arguments: product.id);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(
                        color: colors(context).primaryColor!.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: colors(context).primaryColor!.withOpacity(0.2),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'View Product',
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                              fontSize: 10.sp,
                              color: colors(context).primaryColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Gap(2.w),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 8.sp,
                            color: colors(context).primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItemSlide(BuildContext context, OrderModel order) {
    return Row(
      children: [
        Container(
          width: 36.w,
          height: 36.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors(context).primaryColor?.withOpacity(0.1),
          ),
          child: ClipOval(
            child: order.products != null && order.products!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: order.products!.first.thumbnail,
                    width: 36.w,
                    height: 36.h,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(color: Colors.white.withOpacity(0.1)),
                    errorWidget: (context, url, error) => Icon(Icons.delivery_dining, size: 18.sp),
                  )
                : Icon(Icons.delivery_dining, size: 18.sp),
          ),
        ),
        Gap(10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(
                    '${order.currencySymbol ?? '₹'}${order.amount.toStringAsFixed(0)}',
                    style: AppTextStyle(context).bodyText.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  Gap(8.w),
                  Expanded(
                    child: Text(
                      order.deliverySlot ?? order.orderStatus,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(context).bodyTextSmall.copyWith(fontSize: 12.sp, color: Colors.white.withOpacity(0.95), fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (order.products != null && order.products!.length > 1)
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: Row(
                    children: [
                      ...order.products!.skip(1).take(3).map((p) => Container(
                        margin: EdgeInsets.only(right: 4.w),
                        width: 18.w,
                        height: 18.h,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 0.5),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: CachedNetworkImage(imageUrl: p.thumbnail, fit: BoxFit.cover),
                        ),
                      )),
                      if (order.products!.length > 4)
                        Text('+${order.products!.length - 4}', style: TextStyle(fontSize: 8.sp, color: Colors.white)),
                    ],
                  ),
                )
              else
                Text(
                  'Tracking active order...',
                  style: AppTextStyle(context).bodyTextSmall.copyWith(fontSize: 9.sp, color: Colors.white.withOpacity(0.8)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context, UnifiedBubbleItem item) {
    if (item.type == 'cart') {
      return _buildCartActions(context);
    } else {
      return _buildTrackButton(context, item.data as OrderModel);
    }
  }


  Widget _buildCartActions(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _showClearConfirmation
          ? Row(
              key: const ValueKey(2),
              children: [
                GestureDetector(
                  onTap: () async {
                    await ref.read(cartController.notifier).clearLocalCart();
                    setState(() { _showClearConfirmation = false; });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8.r)),
                    child: Text('Clear', style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w900)),
                  ),
                ),
                Gap(6.w),
                GestureDetector(
                  onTap: () { setState(() { _showClearConfirmation = false; }); },
                  child: Icon(Icons.close, size: 18.sp, color: Colors.grey),
                ),
              ],
            )
          : Row(
              key: const ValueKey(1),
              children: [
                GestureDetector(
                  onTap: () {
                    context.nav.pushNamed(Routes.getMyCartViewRouteName(AppConstants.appServiceName), arguments: [false, false]);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                    decoration: BoxDecoration(color: colors(context).primaryColor, borderRadius: BorderRadius.circular(8.r)),
                    child: Text('View Cart', style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w900)),
                  ),
                ),
                Gap(6.w),
                GestureDetector(
                  onTap: () { setState(() { _showClearConfirmation = true; }); },
                  child: Icon(Icons.close, size: 18.sp, color: Colors.red.withOpacity(0.5)),
                ),
              ],
            ),
    );
  }

  Widget _buildTrackButton(BuildContext context, OrderModel order) {
    return GestureDetector(
      onTap: () {
        context.nav.pushNamed(Routes.getDeliveryTrackingViewRouteName(AppConstants.appServiceName), arguments: order);
      },
      child: Container(

        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          'Track',
          style: TextStyle(
            color: colors(context).primaryColor,
            fontSize: 12.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
