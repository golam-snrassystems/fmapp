import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard.dart';
import 'package:fishmongers/services/eCommerce/dashboard_service/dashboard_service.dart';
import 'package:fishmongers/utils/request_handler.dart';
import 'package:fishmongers/services/eCommerce/auth_service/auth_service.dart';

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, AsyncValue<Dashboard>>((ref) {
  ref.keepAlive(); // Prevent disposal when navigating away
  final controller = DashboardController(ref);
  controller.getDashboardData();
  return controller;
});

class DashboardController extends StateNotifier<AsyncValue<Dashboard>> {
  final Ref ref;
  DashboardController(this.ref) : super(const AsyncLoading());

  Future<void> getDashboardData({bool keepPreviousData = false}) async {
    // If we have previous data and want to keep it, set loading state with previous data
    if (keepPreviousData && state.hasValue) {
      state = AsyncLoading<Dashboard>().copyWithPrevious(state);
    } else if (!keepPreviousData) {
      state = const AsyncLoading();
    }
    // If keepPreviousData is true but no previous data exists, keep current state

    try {
      // Auto-update device token on app start
      ref.read(authServiceProvider).updateDeviceToken();
      
      final response =
          await ref.read(dashboardServiceProvider).getDashboardData();
      final data = response.data['data'];
      state = AsyncData(Dashboard.fromMap(data));
    } catch (error, stackTrace) {
      debugPrint('❌ Dashboard error: $error');
      debugPrint('Stack trace: $stackTrace');

      // Keep previous data on error if available
      if (state.hasValue) {
        state = AsyncError<Dashboard>(
          error is DioException ? ApiInterceptors.handleError(error) : error,
          stackTrace,
        ).copyWithPrevious(state);
      } else {
        state = AsyncError<Dashboard>(
          error is DioException ? ApiInterceptors.handleError(error) : error,
          stackTrace,
        );
      }
    }
  }
}
