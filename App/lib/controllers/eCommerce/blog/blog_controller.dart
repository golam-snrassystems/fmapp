import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/blog/blog.dart';
import 'package:fishmongers/services/eCommerce/blog_service/blog_service.dart';

final blogControllerProvider =
    StateNotifierProvider.autoDispose<BlogController, AsyncValue<List<Blog>>>((ref) {
  final controller = BlogController(ref);
  // Load blogs once when controller is created
  controller.getBlogs();
  return controller;
});

class BlogController extends StateNotifier<AsyncValue<List<Blog>>> {
  final Ref ref;

  BlogController(this.ref) : super(const AsyncLoading());

  Future<void> getBlogs() async {
    try {
      state = const AsyncLoading();
      
      final response = await ref.read(blogServiceProvider).getBlogs();
      
      // Check if response data exists
      if (response.data == null || response.data['data'] == null) {
        debugPrint('Blog response is null or missing data field');
        state = const AsyncData([]);
        return;
      }
      
      final blogsData = response.data['data']['blogs'];
      if (blogsData == null) {
        debugPrint('Blogs array is null');
        state = const AsyncData([]);
        return;
      }
      
      final List<Blog> blogs = (blogsData as List<dynamic>)
          .map((blogJson) => Blog.fromJson(blogJson as Map<String, dynamic>))
          .toList();
      
      debugPrint('✅ Loaded ${blogs.length} blogs');
      state = AsyncData(blogs);
    } catch (error, stackTrace) {
      debugPrint('❌ Error fetching blogs: $error');
      debugPrint('Stack trace: $stackTrace');
      // Return empty list instead of error to prevent app crash
      state = const AsyncData([]);
    }
  }

  Future<void> refresh() async {
    await getBlogs();
  }
}
