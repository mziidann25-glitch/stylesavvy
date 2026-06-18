import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../../data/models/app_user_model.dart';
import '../../../data/models/fashion_item_model.dart';

class HomeState {
  final bool isLoading;
  final String? errorMessage;
  final AppUser? user;
  final List<FashionItem> allItems;
  final List<FashionItem> recentItems;
  final Map<String, int> categoryStats;

  const HomeState({
    this.isLoading = false,
    this.errorMessage,
    this.user,
    this.allItems = const [],
    this.recentItems = const [],
    this.categoryStats = const {},
  });

  int get totalItems => allItems.length;

  HomeState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppUser? user,
    List<FashionItem>? allItems,
    List<FashionItem>? recentItems,
    Map<String, int>? categoryStats,
    bool clearError = false,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      user: user ?? this.user,
      allItems: allItems ?? this.allItems,
      recentItems: recentItems ?? this.recentItems,
      categoryStats: categoryStats ?? this.categoryStats,
    );
  }
}

class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    _init();
    return const HomeState(isLoading: true);
  }

  void _init() {
    final authState = ref.watch(authStateProvider);
    authState.whenData((firebaseUser) {
      if (firebaseUser != null) {
        _loadData(firebaseUser.uid);
      }
    });
  }

  Future<void> _loadData(String uid) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user =
          await ref.read(authRepositoryProvider).getCurrentUserData();
      final items =
          await ref.read(fashionRepositoryProvider).getFashionItems(uid);

      final recentItems = items.take(5).toList();
      final categoryStats = <String, int>{};
      for (final item in items) {
        categoryStats[item.category] =
            (categoryStats[item.category] ?? 0) + 1;
      }

      state = state.copyWith(
        isLoading: false,
        user: user,
        allItems: items,
        recentItems: recentItems,
        categoryStats: categoryStats,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load data.',
      );
    }
  }

  Future<void> refresh() async {
    final authState = ref.read(authStateProvider);
    authState.whenData((firebaseUser) {
      if (firebaseUser != null) {
        _loadData(firebaseUser.uid);
      }
    });
  }
}

final homeViewModelProvider =
    NotifierProvider<HomeViewModel, HomeState>(() => HomeViewModel());