import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/auth/presentation/login_screen.dart';
import 'package:wanderly/features/auth/presentation/onboarding_screen.dart';
import 'package:wanderly/features/auth/presentation/providers/auth_provider.dart';
import 'package:wanderly/features/auth/presentation/signup_screen.dart';
import 'package:wanderly/features/auth/presentation/verify_email_screen.dart';
import 'package:wanderly/features/home/presentation/main_shell.dart';
import 'package:wanderly/features/profile/presentation/screens/edit_profile_screen.dart';

part 'app_router.g.dart';

// Bridges Riverpod auth state to GoRouter's Listenable refresh mechanism.
@Riverpod(keepAlive: true)
class RouterNotifier extends _$RouterNotifier implements Listenable {
  final _listeners = <VoidCallback>{};
  bool? _isAuthenticated; // null = still loading
  bool _isEmailVerified = false;

  @override
  void build() {
    _isAuthenticated = ref.read(authStateProvider).when(
          data: (user) {
            _isEmailVerified = user?.emailVerified ?? false;
            return user != null;
          },
          loading: () => null,
          error: (_, __) => false,
        );

    ref.listen<AsyncValue<User?>>(authStateProvider, (_, next) {
      _isAuthenticated = next.when(
        data: (user) {
          _isEmailVerified = user?.emailVerified ?? false;
          return user != null;
        },
        loading: () => null,
        error: (_, __) => false,
      );
      for (final l in _listeners) {
        l();
      }
    });
  }

  String? redirect(BuildContext context, GoRouterState state) {
    if (_isAuthenticated == null) return null; // Still loading — don't redirect

    final loc = state.matchedLocation;
    final isAuthRoute = loc == '/onboarding' || loc == '/login' || loc == '/signup';
    final isVerifyRoute = loc == '/verify-email';

    // Not authenticated
    if (!_isAuthenticated!) {
      if (!isAuthRoute) return '/onboarding';
      return null;
    }

    // Authenticated but not verified
    if (!_isEmailVerified) {
      if (!isVerifyRoute) return '/verify-email';
      return null;
    }

    // Authenticated and verified
    if (isAuthRoute || isVerifyRoute) return '/home';
    return null;
  }

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);
}

@Riverpod(keepAlive: true)
GoRouter appRouter(AppRouterRef ref) {
  final notifier = ref.watch(routerNotifierProvider.notifier);

  return GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (_, __) => const SignupScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (_, __) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const MainShell(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (_, __) => const EditProfileScreen(),
      ),
    ],
  );
}
