import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/wallet/wallet_controller.dart';
import 'package:fishmongers/utils/global_function.dart';

class WalletLayout extends ConsumerStatefulWidget {
  const WalletLayout({super.key});

  @override
  ConsumerState<WalletLayout> createState() => _WalletLayoutState();
}

class _WalletLayoutState extends ConsumerState<WalletLayout> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => ref.read(walletControllerProvider.notifier).getWalletDetails());

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        final state = ref.read(walletControllerProvider);
        if (state.value?.hasMore ?? false) {
          ref
              .read(walletControllerProvider.notifier)
              .getWalletDetails(isPagination: true);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final walletState = ref.watch(walletControllerProvider);

    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        title: const Text('My Wallet'),
      ),
      body: walletState.when(
        data: (state) => RefreshIndicator(
          onRefresh: () =>
              ref.read(walletControllerProvider.notifier).getWalletDetails(),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: _buildBalanceCard(state.balance),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Recent Transactions',
                    style: AppTextStyle(context).subTitle.copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              if (state.transactions.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: Text('No transactions found.')),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == state.transactions.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child:
                              const Center(child: CircularProgressIndicator()),
                        );
                      }
                      final transaction = state.transactions[index];
                      return _buildTransactionItem(transaction);
                    },
                    childCount:
                        state.transactions.length + (state.hasMore ? 1 : 0),
                  ),
                ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildBalanceCard(double balance) {
    return Container(
      margin: EdgeInsets.all(16.r),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
      decoration: BoxDecoration(
        color: const Color(0xFF00B4DB), // Plain Sky Blue
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00B4DB).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              GlobalFunction.price(
                ref: ref,
                price: balance.toString(),
              ),
              style: AppTextStyle(context).title.copyWith(
                    color: Colors.white,
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ),
          Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.white,
            size: 32.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(dynamic transaction) {
    final bool isCredit = transaction.type.toLowerCase() == 'credit';
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors(context).accentColor!),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: (isCredit ? Colors.green : Colors.red).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.add_circle_outline : Icons.remove_circle_outline,
              color: isCredit ? Colors.green : Colors.red,
              size: 24.sp,
            ),
          ),
          Gap(12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.purpose,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                ),
                Gap(4.h),
                Text(
                  transaction.createdAt,
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                        color: colors(context).hintTextColor,
                        fontSize: 12.sp,
                      ),
                ),
              ],
            ),
          ),
          Text(
            '${isCredit ? "+" : "-"} ${GlobalFunction.price(ref: ref, price: transaction.amount.toString())}',
            style: AppTextStyle(context).bodyText.copyWith(
                  color: isCredit ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
          ),
        ],
      ),
    );
  }
}
