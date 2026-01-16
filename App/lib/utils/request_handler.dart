import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/global_function.dart';

class ApiInterceptors {
  static void addInterceptors(Dio dio) {
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.options.headers['Accept'] = 'application/json';
    dio.options.headers['Content-Type'] = 'application/json';
    _addLoggerInterceptor(dio);
    _addResponseHandlerInterceptor(dio);
  }

  static void _addLoggerInterceptor(Dio dio) {
    dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));
  }

  static void _addResponseHandlerInterceptor(Dio dio) {
    // Add REQUEST interceptor to inject auth token before each request
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Load token from Hive and inject into request headers
        debugPrint('═══════════════════════════════════════');
        debugPrint('🔍 REQUEST INTERCEPTOR FIRED');
        debugPrint('   📍 URL: ${options.uri}');
        debugPrint('   📌 Method: ${options.method}');
        debugPrint(
            '   📦 AuthBox Open? ${Hive.isBoxOpen(AppConstants.authBox)}');

        try {
          if (Hive.isBoxOpen(AppConstants.authBox)) {
            final authBox = Hive.box(AppConstants.authBox);
            final token = authBox.get(AppConstants.authToken);
            debugPrint('   🔑 Token Found? ${token != null}');
            if (token != null) {
              debugPrint(
                  '   🔑 Token Preview: ${token.toString().substring(0, token.toString().length > 30 ? 30 : token.toString().length)}...');
              options.headers[HttpHeaders.authorizationHeader] =
                  'Bearer $token';
              debugPrint('   ✅ Auth token injected into request');
            } else {
              debugPrint('   ⚠️ No auth token available in authBox');
            }
          } else {
            debugPrint('   ❌ AuthBox is not open! Cannot load token.');
          }
        } catch (e) {
          debugPrint('   ❌ Error loading token: $e');
        }
        debugPrint('═══════════════════════════════════════');
        handler.next(options); // Continue with the request
      },
    ));

    // Add RESPONSE interceptor for error handling
    dio.interceptors.add(InterceptorsWrapper(
      onResponse: (response, handler) {
        final message = response.data['message'];
        switch (response.statusCode) {
          case 401:
            _handleUnauthorized();
            break;
          case 302:
          case 400:
          case 403:
          case 404:
            // Log diagnostic information for 404 errors
            if (response.statusCode == 404) {
              debugPrint('❌ 404 Error Details:');
              debugPrint('   URL: ${response.requestOptions.uri}');
              debugPrint('   Method: ${response.requestOptions.method}');
              debugPrint('   Headers: ${response.requestOptions.headers}');
              debugPrint(
                  '   Has Auth Token: ${response.requestOptions.headers['authorization'] != null}');
            }
            GlobalFunction.showCustomSnackbar(
              message: message,
              isSuccess: false,
            );
            break;
          case 409:
          case 422:
          case 500:
            GlobalFunction.showCustomSnackbar(
              message: message,
              isSuccess: false,
            );
            break;
          default:
            break;
        }
        handler.next(response); // Forward the response
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          _handleUnauthorized();
        } else {
          handleError(error);
        }
        handler.reject(error); // Forward the error
      },
    ));
  }

  static String handleError(DioException exception) {
    String errorMessage;
    switch (exception.type) {
      case DioExceptionType.receiveTimeout:
        errorMessage = 'Receive time out!';
        break;
      case DioExceptionType.sendTimeout:
        errorMessage = 'Send time out!';
        break;
      case DioExceptionType.badResponse:
        errorMessage =
            'Bad response! Error code: ${exception.response?.statusCode}';
        break;
      case DioExceptionType.badCertificate:
        errorMessage = 'Bad Certificate response!';
        break;
      case DioExceptionType.cancel:
        errorMessage = 'Request was cancelled!';
        break;
      case DioExceptionType.connectionError:
        return 'Connection error'; // Suppress error message

      case DioExceptionType.unknown:
        if (exception.error is SocketException) {
          return 'Connection error'; // Suppress network errors
        }
        errorMessage =
            'An unknown error occurred: ${exception.message ?? "No details"}';
        break;
      default:
        errorMessage = 'An unexpected error occurred';
    }
    GlobalFunction.showCustomSnackbar(
      message: errorMessage,
      isSuccess: false,
    );
    return errorMessage;
  }

  static void _handleUnauthorized() {
    // Only redirect to login if user had an auth token (expired session)
    // Guest users without tokens should NOT be redirected
    Box authBox = Hive.box(AppConstants.authBox);
    final hadToken = authBox.get(AppConstants.authToken) != null;

    if (hadToken) {
      // User was logged in but token expired - show message and redirect
      GlobalFunction.showCustomSnackbar(
        message: 'Session expired. Please login again.',
        isSuccess: false,
      );
      authBox.delete(AppConstants.authToken);
      GlobalFunction.navigatorKey.currentState
          ?.pushNamedAndRemoveUntil(Routes.login, (route) => false);
    } else {
      // Guest user - just log the 401, don't redirect or show error
      debugPrint('⚠️ 401 Unauthorized (guest user - no redirect)');
    }
  }
}
