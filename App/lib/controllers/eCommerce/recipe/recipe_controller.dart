import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_controller.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/models/eCommerce/product/recipe.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';
import 'package:fishmongers/models/eCommerce/product/parent_product_response.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard.dart' as dash;
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/utils/global_function.dart';

class RecipePageState {
  final List<Category> categories;
  final Map<int, List<Recipe>> categoryRecipes;
  final Map<int, bool> loadingCategories;
  final bool isLoading;

  RecipePageState({
    this.categories = const [],
    this.categoryRecipes = const {},
    this.loadingCategories = const {},
    this.isLoading = false,
  });

  RecipePageState copyWith({
    List<Category>? categories,
    Map<int, List<Recipe>>? categoryRecipes,
    Map<int, bool>? loadingCategories,
    bool? isLoading,
  }) {
    return RecipePageState(
      categories: categories ?? this.categories,
      categoryRecipes: categoryRecipes ?? this.categoryRecipes,
      loadingCategories: loadingCategories ?? this.loadingCategories,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class RecipePageController extends StateNotifier<RecipePageState> {
  final Ref ref;

  RecipePageController(this.ref) : super(RecipePageState()) {
    init();
  }

  Future<void> init() async {
    state = state.copyWith(isLoading: true);

    // Listen to dashboard categories reactively
    ref.listen<AsyncValue<List<Category>>>(categoryControllerProvider,
        (previous, next) {
      if (next.hasValue) {
        _updateCategories(next.value!);
      }
    }, fireImmediately: true);

    // Also listen to dashboard changes (for recipe settings)
    ref.listen<AsyncValue<dash.Dashboard>>(dashboardControllerProvider,
        (previous, next) {
      if (next.hasValue) {
        final categories = ref.read(categoryControllerProvider).value;
        if (categories != null) {
          _updateCategories(categories);
        }
      }
    });
  }

  void _updateCategories(List<Category> allCategories) {
    final dashboardAsync = ref.read(dashboardControllerProvider);
    if (dashboardAsync.hasValue) {
      final recipeSettings = dashboardAsync.value!.recipeSettings;
      if (recipeSettings != null && recipeSettings.isEnabled) {
        final filteredCategories = allCategories.where((cat) {
          return recipeSettings.categoryIds.contains(cat.id);
        }).toList();

        state = state.copyWith(
          categories: filteredCategories,
          isLoading: false,
        );
      } else {
        // Only clear categories if the dashboard actually has some data (like banners or categories)
        // AND recipeSettings is explicitly disabled or null.
        // This prevents clearing during a temporary empty state during background refresh.
        final hasAnyData = dashboardAsync.value!.banners != null ||
            dashboardAsync.value!.categories != null;

        if (hasAnyData || state.categories.isEmpty) {
          state = state.copyWith(
            categories: [],
            isLoading: false,
          );
        }
      }
    } else {
      state = state.copyWith(
        categories: allCategories,
        isLoading: false,
      );
    }
  }

  Future<void> fetchRecipesForCategory(int categoryId) async {
    if (state.categoryRecipes.containsKey(categoryId) ||
        state.loadingCategories[categoryId] == true) return;

    final updatedLoading = Map<int, bool>.from(state.loadingCategories);
    updatedLoading[categoryId] = true;
    state = state.copyWith(loadingCategories: updatedLoading);

    try {
      final productService = ref.read(productServiceProvider);
      final location = ref.read(selectedLocationAddress);
      final lat = double.tryParse(location?.latitude ?? '');
      final lng = double.tryParse(location?.longitude ?? '');

      // 1. Get variants for this category (now filtered by location)
      final response = await productService.getCategoryWiseProducts(
        productFilterModel: ref.read(productFilterProvider).copyWith(
              categoryId: categoryId,
              userLat: lat,
              userLng: lng,
            ),
      );

      final List<dynamic> variantsData =
          response.data['data']['variants'] ?? [];
      final Set<int> productIds = variantsData
          .map<int>((v) => (v['product_id'] ?? v['id'] as num).toInt())
          .toSet();

      List<Recipe> randomRecipes = [];

      // 2. For each unique parent product, fetch details (which includes recipes) in parallel
      // We limit to first 12 products to keep parallel requests manageable
      final limitedProductIds = productIds.take(12).toList();

      final detailFutures = limitedProductIds.map((productId) async {
        try {
          final detailResponse =
              await productService.getProductVariantsByParent(
            productId: productId,
            latitude: lat,
            longitude: lng,
          );
          return ParentProductResponse.fromMap(detailResponse.data['data']);
        } catch (e) {
          debugPrint('⚠️ Failed to fetch details for product $productId: $e');
          return null;
        }
      });

      final List<ParentProductResponse?> parentResponses =
          await Future.wait(detailFutures);

      for (final parentData in parentResponses) {
        if (parentData == null || parentData.recipes.isEmpty) continue;

        // Enrich recipes with parent product name
        final enrichedRecipes = parentData.recipes.map((r) {
          return Recipe(
            id: r.id,
            title: r.title,
            productName: parentData.product.name,
            description: r.description,
            thumbnail: r.thumbnail,
            ingredients: r.ingredients,
            isHighlighted: r.isHighlighted,
            createdAt: r.createdAt,
          );
        }).toList();

        final highlightedRecipes =
            enrichedRecipes.where((r) => r.isHighlighted).toList();

        if (highlightedRecipes.isNotEmpty) {
          randomRecipes.addAll(highlightedRecipes);
        } else {
          final random = Random();
          randomRecipes
              .add(enrichedRecipes[random.nextInt(enrichedRecipes.length)]);
        }
      }

      // 3. Proactive Image Pre-caching
      _precacheRecipeImages(randomRecipes);

      final updatedRecipes = Map<int, List<Recipe>>.from(state.categoryRecipes);
      updatedRecipes[categoryId] = randomRecipes;

      final finalLoading = Map<int, bool>.from(state.loadingCategories);
      finalLoading[categoryId] = false;

      state = state.copyWith(
        categoryRecipes: updatedRecipes,
        loadingCategories: finalLoading,
      );
    } catch (e) {
      final finalLoading = Map<int, bool>.from(state.loadingCategories);
      finalLoading[categoryId] = false;
      state = state.copyWith(loadingCategories: finalLoading);
    }
  }

  /// Proactively pre-cache recipe thumbnails to avoid blank screens/flickering
  void _precacheRecipeImages(List<Recipe> recipes) {
    if (recipes.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = GlobalFunction.navigatorKey.currentContext;
      if (context == null) return;

      for (final recipe in recipes) {
        if (recipe.thumbnail.isNotEmpty) {
          precacheImage(
            CachedNetworkImageProvider(
              recipe.thumbnail,
              // Request reasonable size for cards to speed up cache load
              maxWidth: 512,
              maxHeight: 512,
            ),
            context,
          );
        }
      }
    });
  }
}

final recipePageControllerProvider =
    StateNotifierProvider<RecipePageController, RecipePageState>((ref) {
  return RecipePageController(ref);
});

final productFilterProvider = Provider((ref) => ProductFilterModel());
