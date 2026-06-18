import 'package:firebase_auth/firebase_auth.dart';

class ErrorHandler {
  ErrorHandler._();

  static String handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in instead.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'session-cookie-expired':
        return 'Your session has expired. Please sign in again.';
      default:
        return 'An error occurred. Please try again.';
    }
  }

  static String handleFirestoreError(Exception e) {
    if (e.toString().contains('network')) {
      return 'No internet connection. Please check your network.';
    } else if (e.toString().contains('permission')) {
      return 'You do not have permission to perform this action.';
    } else if (e.toString().contains('not-found')) {
      return 'Data not found.';
    }
    return 'An error occurred. Please try again.';
  }

  static String handleGenericError(dynamic e) {
    if (e is FirebaseAuthException) {
      return handleAuthError(e);
    }
    return 'An error occurred. Please try again.';
  }
}
