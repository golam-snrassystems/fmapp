import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fishmongers/models/update_policy.dart';

class VersionCheckService {
  static final VersionCheckService _instance = VersionCheckService._internal();
  factory VersionCheckService() => _instance;
  VersionCheckService._internal();

  final Dio _dio = Dio();

  /// Check backend for force_update flag only
  /// Returns true/false, defaults to false if backend unavailable
  Future<UpdatePolicy> checkBackendPolicy({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    try {
      final platform = Platform.isAndroid ? 'android' : 'ios';
      final baseUrl = 'https://staging-retail.fishmongers.biz';
      
      final response = await _dio.get(
        '$baseUrl/api/v1/app-version',
        queryParameters: {'platform': platform},
        options: Options(
          sendTimeout: timeout,
          receiveTimeout: timeout,
        ),
      ).timeout(timeout);

      if (response.statusCode == 200 && response.data['success'] == true) {
        final forceUpdate = response.data['data']['force_update'] ?? false;
        debugPrint('✅ Backend: force_update=$forceUpdate');
        return UpdatePolicy.fromJson(response.data['data']);
      }
    } catch (e) {
      debugPrint('⚠️ Backend unavailable, using default (force_update=false)');
    }
    
    return UpdatePolicy.defaults();
  }
}
