import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../../data/models/fashion_item_model.dart';

class WardrobeState {
  final bool isLoading;
  final bool isMutating;
  final String? errorMessage;
  final List<FashionItem> allItems;
  final List<FashionItem> filteredItems;
  final String searchQuery;
  final String selectedCategory;

  const WardrobeState({
    this.isLoading = false,
    this.isMutating = false,
    this.errorMessage,
    this.allItems = const [],
    this.filteredItems = const [],
    this.searchQuery = '',
    this.selectedCategory = 'All',
  });

  WardrobeState copyWith({
    bool? isLoading,
    bool? isMutating,
    String? errorMessage,
    List<FashionItem>? allItems,
    List<FashionItem>? filteredItems,
    String? searchQuery,
    String? selectedCategory,
    bool clearError = false,
  }) {
    return WardrobeState(
      isLoading: isLoading ?? this.isLoading,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

class WardrobeViewModel extends Notifier<WardrobeState> {
  @override
  WardrobeState build() {
    _init();
    return const WardrobeState(isLoading: true);
  }

  void _init() {
    final authState = ref.watch(authStateProvider);
    authState.whenData((firebaseUser) {
      if (firebaseUser != null) {
        _loadItems(firebaseUser.uid);
      }
    });
  }

  Future<void> _loadItems(String uid) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final items =
          await ref.read(fashionRepositoryProvider).getFashionItems(uid);
      final filtered = _applyFilters(
        items: items,
        query: state.searchQuery,
        category: state.selectedCategory,
      );
      state = state.copyWith(
        isLoading: false,
        allItems: items,
        filteredItems: filtered,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load wardrobe.',
      );
    }
  }

  Future<void> refresh() async {
    final authState = ref.read(authStateProvider);
    authState.whenData((firebaseUser) {
      if (firebaseUser != null) {
        _loadItems(firebaseUser.uid);
      }
    });
  }

  void search(String query) {
    final filtered = _applyFilters(
      items: state.allItems,
      query: query,
      category: state.selectedCategory,
    );
    state = state.copyWith(searchQuery: query, filteredItems: filtered);
  }

  void filterByCategory(String category) {
    final filtered = _applyFilters(
      items: state.allItems,
      query: state.searchQuery,
      category: category,
    );
    state = state.copyWith(
        selectedCategory: category, filteredItems: filtered);
  }

  List<FashionItem> _applyFilters({
    required List<FashionItem> items,
    required String query,
    required String category,
  }) {
    var result = items;
    if (category != 'All') {
      result = result.where((item) => item.category == category).toList();
    }
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result
          .where((item) =>
              item.name.toLowerCase().contains(q) ||
              item.brand.toLowerCase().contains(q))
          .toList();
    }
    return result;
  }

  Future<bool> deleteItem(String itemId, {String? imageUrl}) async {
    state = state.copyWith(isMutating: true);
    try {
      await ref.read(fashionRepositoryProvider).deleteFashionItem(
            itemId,
            imageUrl: imageUrl,
          );
      final updatedAll =
          state.allItems.where((item) => item.id != itemId).toList();
      final updatedFiltered =
          state.filteredItems.where((item) => item.id != itemId).toList();
      state = state.copyWith(
        isMutating: false,
        allItems: updatedAll,
        filteredItems: updatedFiltered,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isMutating: false,
        errorMessage: 'Failed to delete item.',
      );
      return false;
    }
  }
}

final wardrobeViewModelProvider =
    NotifierProvider<WardrobeViewModel, WardrobeState>(
        () => WardrobeViewModel());