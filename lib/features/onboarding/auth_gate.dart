import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_providers.dart';
import '../home/home_shell.dart';
import 'startup_onboarding_screen.dart';
import 'student_onboarding_screen.dart';
import 'welcome_screen.dart';

/// The single source of navigation truth. It reacts to two live streams —
/// Firebase auth state and the user's Firestore profile — and renders the
/// right screen. No screen calls `Navigator` to log in/out; they just change
/// Firebase state and this widget re-routes. That keeps auth flow in one place.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const _Splash(),
      error: (e, _) => _ErrorScreen(message: '$e'),
      data: (firebaseUser) {
        // 1) Nobody signed in → the marketing/welcome entry point.
        if (firebaseUser == null) return const WelcomeScreen();

        // 2) Signed in → load their profile document.
        final userAsync = ref.watch(currentUserProvider);
        return userAsync.when(
          loading: () => const _Splash(),
          error: (e, _) => _ErrorScreen(message: '$e'),
          data: (appUser) {
            // Profile doc missing. Normally a brief moment right after signup;
            // if it persists (e.g. the profile write failed), offer a way out
            // instead of an endless spinner.
            if (appUser == null) {
              return _Splash(
                onSignOut: () =>
                    ref.read(authControllerProvider.notifier).signOut(),
              );
            }

            // 3) Signed in but hasn't finished onboarding → role-based setup.
            if (!appUser.onboarded) {
              return appUser.isStudent
                  ? StudentOnboardingScreen(user: appUser)
                  : StartupOnboardingScreen(user: appUser);
            }

            // 4) Fully set up → the main app.
            return HomeShell(user: appUser);
          },
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({this.onSignOut});

  /// When provided, a "Sign out" escape is shown under the spinner so a stuck
  /// profile-load never becomes a dead end.
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.heroGradient),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.hub_rounded, color: Colors.white, size: 38),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: AppColors.primary),
            if (onSignOut != null) ...[
              const SizedBox(height: 24),
              TextButton(onPressed: onSignOut, child: const Text('Sign out')),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 44, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text('Couldn’t start the app.\n$message',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
