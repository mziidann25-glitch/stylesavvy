import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user_model.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../../core/utils/error_handler.dart';

class AuthRepository {
  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;

  AuthRepository(this._authService, this._firestoreService);

  User? get currentUser => _authService.currentUser;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _authService.signUp(
        email: email,
        password: password,
      );

      final user = AppUser(
        uid: credential.user!.uid,
        name: name,
        email: email,
        photoUrl: '',
        createdAt: DateTime.now(),
      );

      await _firestoreService.createUser(user);
      return user;
    } on FirebaseAuthException catch (e) {
      throw ErrorHandler.handleAuthError(e);
    } catch (e) {
      throw 'An error occurred. Please try again.';
    }
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _authService.signIn(
        email: email,
        password: password,
      );

      final user = await _firestoreService.getUser(credential.user!.uid);
      if (user == null) {
        throw 'Account data not found. Please contact support.';
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw ErrorHandler.handleAuthError(e);
    } on String {
      rethrow;
    } catch (e) {
      throw 'An error occurred. Please try again.';
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (e) {
      throw 'Failed to sign out. Please try again.';
    }
  }

  Future<AppUser?> getCurrentUserData() async {
    final user = _authService.currentUser;
    if (user == null) return null;
    return await _firestoreService.getUser(user.uid);
  }

  Stream<AppUser?> currentUserStream() {
    final user = _authService.currentUser;
    if (user == null) return Stream.value(null);
    return _firestoreService.userStream(user.uid);
  }
}
