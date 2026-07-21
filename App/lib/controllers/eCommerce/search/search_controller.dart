import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/services/eCommerce/search/search_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State class for search suggestions
class SearchSuggestionsState {
  final List<ProductVariant> latestSearched;
  final List<ProductVariant> randomVariants;
  final List<ProductVariant> searchResults;
  final bool isLoading;
  final bool isSearching;
  final bool isLoadingMore; // Loading more random products
  final bool hasMoreRandom; // Flag if more random products available
  final int currentSearchPage;
  final bool hasMoreSearchResults;
  final bool isLoadingMoreSearch;
  final String? errorMessage;

  SearchSuggestionsState({
    this.latestSearched = const [],
    this.randomVariants = const [],
    this.searchResults = const [],
    this.isLoading = false,
    this.isSearching = false,
    this.isLoadingMore = false,
    this.hasMoreRandom = true,
    this.currentSearchPage = 1,
    this.hasMoreSearchResults = true,
    this.isLoadingMoreSearch = false,
    this.errorMessage,
  });

  SearchSuggestionsState copyWith({
    List<ProductVariant>? latestSearched,
    List<ProductVariant>? randomVariants,
    List<ProductVariant>? searchResults,
    bool? isLoading,
    bool? isSearching,
    bool? isLoadingMore,
    bool? hasMoreRandom,
    int? currentSearchPage,
    bool? hasMoreSearchResults,
    bool? isLoadingMoreSearch,
    String? errorMessage,
  }) {
    return SearchSuggestionsState(
      latestSearched: latestSearched ?? this.latestSearched,
      randomVariants: randomVariants ?? this.randomVariants,
      searchResults: searchResults ?? this.searchResults,
      isLoading: isLoading ?? this.isLoading,
      isSearching: isSearching ?? this.isSearching,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMoreRandom: hasMoreRandom ?? this.hasMoreRandom,
      currentSearchPage: currentSearchPage ?? this.currentSearchPage,
      hasMoreSearchResults: hasMoreSearchResults ?? this.hasMoreSearchResults,
      isLoadingMoreSearch: isLoadingMoreSearch ?? this.isLoadingMoreSearch,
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
        hasMoreRandom: true, // Reset pagination when fetching new suggestions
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

  /// Real-time search across all deliverable variants
  Future<void> searchVariants(String query) async {
    if (query.trim().length < 1) {
      // Clear search results if query is empty
      state = state.copyWith(searchResults: [], isSearching: false);
      return;
    }

    state = state.copyWith(isSearching: true, errorMessage: null);

    try {
      final result = await _searchService.searchVariants(query: query);

      state = state.copyWith(
        searchResults: result['variants'] as List<ProductVariant>,
        isSearching: false,
        currentSearchPage: 1,
        hasMoreSearchResults:
            (result['current_page'] ?? 1) < (result['last_page'] ?? 1),
      );
    } catch (e) {
      state = state.copyWith(
        isSearching: false,
        errorMessage: e.toString(),
        searchResults: [],
      );
    }
  }

  /// Clear search results
  void clearSearchResults() {
    state = state.copyWith(searchResults: []);
  }

  /// Load more search results for active query
  Future<void> loadMoreSearchResults(String query) async {
    if (state.isLoadingMoreSearch || !state.hasMoreSearchResults) return;

    state = state.copyWith(isLoadingMoreSearch: true, errorMessage: null);

    try {
      final nextPage = state.currentSearchPage + 1;
      final result = await _searchService.searchVariants(
        query: query,
        page: nextPage,
      );

      final newVariants = result['variants'] as List<ProductVariant>;

      state = state.copyWith(
        searchResults: [...state.searchResults, ...newVariants],
        isLoadingMoreSearch: false,
        currentSearchPage: nextPage,
        hasMoreSearchResults:
            (result['current_page'] ?? nextPage) < (result['last_page'] ?? 1),
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMoreSearch: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// Load more random products for discover section
  Future<void> loadMoreRandomProducts() async {
    // Don't load if already loading or no more products available
    if (state.isLoadingMore || !state.hasMoreRandom) return;

    state = state.copyWith(isLoadingMore: true, errorMessage: null);

    try {
      // Get IDs of already-loaded products to exclude them
      final excludedIds = state.randomVariants.map((v) => v.id).toList();

      final result = await _searchService.loadMoreRandomProducts(excludedIds);

      final newVariants = result['random_variants'] as List<ProductVariant>;

      state = state.copyWith(
        randomVariants: [...state.randomVariants, ...newVariants],
        isLoadingMore: false,
        hasMoreRandom: newVariants.length >= 20, // Has more if we got full page
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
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
