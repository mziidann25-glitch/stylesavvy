import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/providers.dart';
import '../../../data/models/app_user_model.dart';

class ProfileState {
  final bool isLoading;
  final String? errorMessage;
  final AppUser? user;
  final int itemCount;
  final bool isSigningOut;

  const ProfileState({
    this.isLoading = false,
    this.errorMessage,
    this.user,
    this.itemCount = 0,
    this.isSigningOut = false,
  });

  ProfileState copyWith({
    bool? isLoading,
    String? errorMessage,
    AppUser? user,
    int? itemCount,
    bool? isSigningOut,
    bool clearError = false,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      user: user ?? this.user,
      itemCount: itemCount ?? this.itemCount,
      isSigningOut: isSigningOut ?? this.isSigningOut,
    );
  }
}

class ProfileViewModel extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    _init();
    return const ProfileState(isLoading: true);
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
      state = state.copyWith(
        isLoading: false,
        user: user,
        itemCount: items.length,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load profile.',
      );
    }
  }

  Future<bool> signOut() async {
    state = state.copyWith(isSigningOut: true);
    try {
      await ref.read(authRepositoryProvider).signOut();
      return true;
    } catch (e) {
      state = state.copyWith(
        isSigningOut: false,
        errorMessage: e.toString(),
      );
      return false;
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

final profileViewModelProvider =
    NotifierProvider<ProfileViewModel, ProfileState>(
        () => ProfileViewModel());