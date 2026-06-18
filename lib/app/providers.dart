import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services/firebase_auth_service.dart';
import '../data/services/firestore_service.dart';
import '../data/services/storage_service.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/fashion_repository.dart';

// ── Firebase instances ─────────────────────────────────

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firebaseStorageProvider = Provider<FirebaseStorage>((ref) {
  return FirebaseStorage.instance;
});

// ── Auth state stream ──────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

// ── Services ───────────────────────────────────────────

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService(ref.watch(firebaseAuthProvider));
});

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(ref.watch(firestoreProvider));
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(firebaseStorageProvider));
});

// ── Repositories ───────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(firebaseAuthServiceProvider),
    ref.watch(firestoreServiceProvider),
  );
});

final fashionRepositoryProvider = Provider<FashionRepository>((ref) {
  return FashionRepository(
    ref.watch(firestoreServiceProvider),
    ref.watch(storageServiceProvider),
  );
});

// ── Current user stream ────────────────────────────────

final currentUserStreamProvider = StreamProvider((ref) {
  return ref.watch(authRepositoryProvider).currentUserStream();
});