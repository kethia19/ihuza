import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../models/enums.dart';
import 'repository_providers.dart';

/// Raw Firebase auth state (signed-in [User] or null). Single source of truth
/// for "is someone logged in?".
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

/// The signed-in user's full profile document, streamed live from Firestore.
/// Returns null when logged out OR when the profile doc has not been created
/// yet. Emits new data instantly if the profile changes anywhere.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authUser = ref.watch(authStateProvider).asData?.value;
  if (authUser == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchUser(authUser.uid);
});

/// Handles auth *actions* (sign in / up / out). The [AsyncValue] state lets
/// screens show spinners and error messages without their own bookkeeping.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Returns true on success so the caller can navigate.
  Future<bool> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(authServiceProvider)
          .signIn(email: email, password: password);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  /// Creates the auth account AND the matching `users/{uid}` profile document
  /// in one flow, so a signed-up user always has a profile to read.
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    state = const AsyncLoading();
    try {
      final auth = ref.read(authServiceProvider);
      final cred = await auth.signUp(email: email, password: password);
      final uid = cred.user!.uid;

      final profile = AppUser(
        uid: uid,
        email: email.trim(),
        fullName: fullName.trim(),
        role: role,
        onboarded: false,
        createdAt: DateTime.now(),
      );
      await ref.read(userRepositoryProvider).createUser(profile);

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<void> signOut() async {
    await ref.read(authServiceProvider).signOut();
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
