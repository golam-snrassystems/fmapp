import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/utils/api_client.dart';

final blogServiceProvider = Provider<BlogService>((ref) {
  return BlogService(ref);
});

class BlogService {
  final Ref ref;

  BlogService(this.ref);

  Future<Response> getBlogs() async {
    try {
      debugPrint('📝 BlogService: Starting getBlogs...');
      final response = await ref.read(apiClientProvider).get(AppConstants.blogs);
      debugPrint('📝 BlogService: Response received - Status: ${response.statusCode}');
      debugPrint('📝 BlogService: Response data: ${response.data}');
      return response;
    } catch (e, stack) {
      debugPrint('❌ BlogService: Error fetching blogs: $e');
      debugPrint('❌ BlogService: Stack trace: $stack');
      rethrow;
    }
  }
}
