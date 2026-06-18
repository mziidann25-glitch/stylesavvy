import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers.dart';
import '../features/splash/views/splash_view.dart';
import '../features/auth/views/sign_in_view.dart';
import '../features/auth/views/sign_up_view.dart';
import '../features/navigation/views/main_navigation_view.dart';
import '../features/wardrobe/views/fashion_detail_view.dart';
import '../features/wardrobe/views/fashion_form_view.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.when(
        data: (user) => user != null,
        loading: () => false,
        error: (e, s) => false,
      );
      final isSplash = state.matchedLocation == '/splash';
      final isAuthRoute = state.matchedLocation == '/sign-in' ||
          state.matchedLocation == '/sign-up';

      if (isSplash) return null;
      if (!isLoggedIn && !isAuthRoute) return '/sign-in';
      if (isLoggedIn && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInView(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpView(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MainNavigationView(
          child: SizedBox.shrink(),
        ),
      ),
      GoRoute(
        path: '/wardrobe',
        builder: (context, state) => const MainNavigationView(
          child: SizedBox.shrink(),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const MainNavigationView(
          child: SizedBox.shrink(),
        ),
      ),
      GoRoute(
        path: '/fashion-detail/:id',
        builder: (context, state) => FashionDetailView(
          itemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/fashion-add',
        builder: (context, state) => const FashionFormView(),
      ),
      GoRoute(
        path: '/fashion-edit/:id',
        builder: (context, state) => FashionFormView(
          itemId: state.pathParameters['id'],
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
});