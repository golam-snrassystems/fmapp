import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/order/order_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/utils/global_function.dart';

import '../components/my_order_card_widget.dart';

class MyOrderLayout extends ConsumerStatefulWidget {
  const MyOrderLayout({super.key});

  static TextEditingController nameController = TextEditingController();
  static TextEditingController phoneController = TextEditingController();
  static TextEditingController emailController = TextEditingController();

  @override
  ConsumerState<MyOrderLayout> createState() => _MyOrderLayoutState();

  static List<Map<String, dynamic>> getOrderStatus(BuildContext context) {
    List<Map<String, dynamic>> orderStatus = [
      {'key': 'all', 'value': S.of(context).all},
      {'key': 'Pending', 'value': S.of(context).pending},
      {'key': 'Confirm', 'value': S.of(context).confirm},
      // {'key': 'Processing', 'value': S.of(context).processig},
      // {'key': 'On the Way', 'value': S.of(context).onTheWay},
      {'key': 'Delivered', 'value': S.of(context).delivered},
      {'key': 'Cancelled', 'value': S.of(context).cancelled},
      {'key': 'Expired', 'value': 'Expired'},
    ];

    return orderStatus;
  }
}

class _MyOrderLayoutState extends ConsumerState<MyOrderLayout> {
  ScrollController orderScrollController = ScrollController();

  int page = 1;
  int perPage = 20;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.refresh(selectedMyOrderIndexProvider.notifier).state;
      ref.read(orderControllerProvider.notifier).getOrders(
            orderStatus: null,
            page: page,
            perPage: perPage,
            isPagination: false,
          );
    });
    orderScrollController.addListener(() {
      orderScrollListener();
    });
    super.initState();
  }

  void orderScrollListener() {
    if (orderScrollController.offset >=
        orderScrollController.position.maxScrollExtent) {
      if (ref.watch(orderControllerProvider.notifier).orders.length <
              ref.watch(orderControllerProvider.notifier).totalOrder! &&
          ref.watch(orderControllerProvider) == false) {
        page++;
        ref.read(orderControllerProvider.notifier).getOrders(
              isPagination: true,
              page: page,
              perPage: perPage,
              orderStatus: MyOrderLayout.getOrderStatus(context)[
                  ref.read(selectedMyOrderIndexProvider.notifier).state]['key'],
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        title: Text(S.of(context).myOrder),
        centerTitle: true,
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildTabBarWidget(context, ref),
          _buildOrderListWidget()
        ],
      ),
    );
  }

  Widget _buildOrderListWidget() {
    return Expanded(
      child: ref.watch(orderControllerProvider)
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : AnimationLimiter(
              child: ref.watch(orderControllerProvider.notifier).orders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.assignment_late_outlined,
                            size: 64.sp,
                            color: colors(context).bodyTextSmallColor?.withOpacity(0.2),
                          ),
                          Gap(16.h),
                          Text(
                            'Order not found!',
                            style: AppTextStyle(context).subTitle.copyWith(
                                  color: colors(context).bodyTextSmallColor?.withOpacity(0.5),
                                ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 20.h),
                      itemCount: ref.watch(orderControllerProvider.notifier).orders.length,
                      itemBuilder: ((context, index) {
                        final OrderModel order = ref.watch(orderControllerProvider.notifier).orders[index];
                        return AnimationConfiguration.staggeredList(
                          position: index,
                          duration: const Duration(milliseconds: 375),
                          child: SlideAnimation(
                            verticalOffset: 50.h,
                            child: FadeInAnimation(
                              child: MyOrderCard(
                                order: order,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
            ),
    );
  }

  Widget _buildTabBarWidget(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedMyOrderIndexProvider);
    final statusList = MyOrderLayout.getOrderStatus(context);

    return Container(
      height: 60.h,
      width: double.infinity,
      color: Theme.of(context).appBarTheme.backgroundColor,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        scrollDirection: Axis.horizontal,
        itemCount: statusList.length,
        itemBuilder: (context, index) {
          final isSelected = selectedIndex == index;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10.h),
            child: InkWell(
              onTap: () {
                if (selectedIndex != index) {
                  ref.read(selectedMyOrderIndexProvider.notifier).state = index;
                  page = 1;
                  ref.read(orderControllerProvider.notifier).getOrders(
                        orderStatus: index != 0 ? statusList[index]['key'] : null,
                        page: page,
                        perPage: perPage,
                        isPagination: false,
                      );
                }
              },
              borderRadius: BorderRadius.circular(12.r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors(context).primaryColor
                      : colors(context).primaryColor?.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: colors(context).primaryColor!.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    statusList[index]['value'],
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                          fontSize: 12.sp,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected
                              ? Colors.white
                              : colors(context).bodyTextSmallColor?.withOpacity(0.7),
                        ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum OrderStatus {
  all,
  pending,
  confirm,
  // processing,
  // onTheWay,
  delivered,
  canceled,
}
