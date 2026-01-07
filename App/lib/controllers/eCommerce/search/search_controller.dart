import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/services/eCommerce/search/search_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State class for search suggestions
class SearchSuggestionsState {
  final List<ProductVariant> latestSearched;
  final List<ProductVariant> randomVariants;
  final bool isLoading;
  final String? errorMessage;

  SearchSuggestionsState({
    this.latestSearched = const [],
    this.randomVariants = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  SearchSuggestionsState copyWith({
    List<ProductVariant>? latestSearched,
    List<ProductVariant>? randomVariants,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SearchSuggestionsState(
      latestSearched: latestSearched ?? this.latestSearched,
      randomVariants: randomVariants ?? this.randomVariants,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

/// Controller for managing search suggestions state
class SearchController extends StateNotifier<SearchSuggestionsState> {
  final SearchService _searchService;

  SearchController(this._searchService) : super(SearchSuggestionsState());

  /// Get search suggestions
  Future<void> getSearchSuggestions() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final result = await _searchService.getSearchSuggestions();

      state = state.copyWith(
        latestSearched: result['latest_searched'] as List<ProductVariant>,
        randomVariants: result['random_variants'] as List<ProductVariant>,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Track variant view (fire and forget, doesn't update state)
  Future<void> trackVariantView(int variantId) async {
    try {
      await _searchService.trackVariantView(variantId);
    } catch (e) {
      // Silent fail for tracking
      print('⚠️ Failed to track variant view: $e');
    }
  }

  /// Clear search history and refresh suggestions
  Future<void> clearSearchHistory() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await _searchService.clearSearchHistory();
      
      // Refresh suggestions after clearing
      await getSearchSuggestions();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Refresh search suggestions
  Future<void> refresh() async {
    await getSearchSuggestions();
  }
}

/// Provider for SearchController
final searchControllerProvider =
    StateNotifierProvider<SearchController, SearchSuggestionsState>((ref) {
  return SearchController(ref.read(searchServiceProvider));
});
