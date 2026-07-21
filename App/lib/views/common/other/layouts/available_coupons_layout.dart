import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:fishmongers/views/eCommerce/order_now/components/voucher_card.dart';
import 'package:fishmongers/controllers/eCommerce/voucher/voucher_controller.dart';
import 'package:fishmongers/generated/l10n.dart';

class AvailableCouponsLayout extends ConsumerStatefulWidget {
  const AvailableCouponsLayout({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AvailableCouponsLayoutState();
}

class _AvailableCouponsLayoutState
    extends ConsumerState<AvailableCouponsLayout> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(voucherControllerProvider.notifier).getAllVouchers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(voucherControllerProvider);
    final voucherController = ref.watch(voucherControllerProvider.notifier);

    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : voucherController.voucherList.isEmpty
            ? Center(child: Text(S.of(context).voucherNotAvailable))
            : AnimationLimiter(
                child: ListView.builder(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                  itemCount: voucherController.voucherList.length,
                  itemBuilder: (context, index) {
                    final voucher = voucherController.voucherList[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 20.h),
                            child: VoucherCard(
                              voucher: voucher,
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
