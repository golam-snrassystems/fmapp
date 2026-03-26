import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/wallet/transaction_model.dart';
import 'package:fishmongers/services/eCommerce/wallet/wallet_service.dart';

final walletControllerProvider =
    StateNotifierProvider<WalletController, AsyncValue<WalletState>>(
  (ref) => WalletController(ref),
);

class WalletState {
  final double balance;
  final List<TransactionModel> transactions;
  final bool hasMore;
  final int currentPage;

  WalletState({
    required this.balance,
    required this.transactions,
    this.hasMore = false,
    this.currentPage = 1,
  });

  WalletState copyWith({
    double? balance,
    List<TransactionModel>? transactions,
    bool? hasMore,
    int? currentPage,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class WalletController extends StateNotifier<AsyncValue<WalletState>> {
  final Ref ref;
  WalletController(this.ref) : super(const AsyncValue.loading());

  Future<void> getWalletDetails({bool isPagination = false}) async {
    try {
      if (!isPagination) {
        state = const AsyncValue.loading();
      }

      final page = isPagination ? (state.value?.currentPage ?? 1) + 1 : 1;
      final response =
          await ref.read(walletServiceProvider).getWalletDetails(limit: 15);

      final double balance =
          (response.data['data']['balance'] as num).toDouble();
      final List<dynamic> transData =
          response.data['data']['transactions']['data'];
      final List<TransactionModel> transactions =
          transData.map((e) => TransactionModel.fromJson(e)).toList();

      final bool hasMore =
          response.data['data']['transactions']['next_page_url'] != null;

      if (isPagination) {
        state = AsyncValue.data(state.value!.copyWith(
          transactions: [...state.value!.transactions, ...transactions],
          hasMore: hasMore,
          currentPage: page,
          balance: balance,
        ));
      } else {
        state = AsyncValue.data(WalletState(
          balance: balance,
          transactions: transactions,
          hasMore: hasMore,
          currentPage: page,
        ));
      }
    } catch (e, stack) {
      debugPrint('❌ Error fetching wallet details: $e');
      state = AsyncError(e, stack);
    }
  }

  Future<double> getBalance() async {
    try {
      final response = await ref.read(walletServiceProvider).getWalletBalance();
      final double balance =
          (response.data['data']['balance'] as num).toDouble();
      return balance;
    } catch (e) {
      debugPrint('❌ Error fetching balance: $e');
      return 0.0;
    }
  }
}
