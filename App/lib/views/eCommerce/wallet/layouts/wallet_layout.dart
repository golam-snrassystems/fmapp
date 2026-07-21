import 'package:flutter_svg/flutter_svg.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.all(16.r),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 36.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFF1E3A8A), const Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Balance',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              Gap(8.h),
              Text(
                GlobalFunction.price(
                  ref: ref,
                  price: balance.toString(),
                ),
                style: AppTextStyle(context).title.copyWith(
                      color: Colors.white,
                      fontSize: 36.sp,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          SvgPicture.asset(
            'assets/svg/wallet.svg',
            width: 40.w,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(dynamic transaction) {
    final bool isCredit = transaction.type.toLowerCase() == 'credit';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.03),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.purpose,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Gap(4.h),
                Text(
                  transaction.createdAt,
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                        color: Colors.grey,
                        fontSize: 12.sp,
                      ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? "+" : "-"} ${GlobalFunction.price(ref: ref, price: transaction.amount.toString())}',
                style: AppTextStyle(context).bodyText.copyWith(
                      color: isCredit ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.sp,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
