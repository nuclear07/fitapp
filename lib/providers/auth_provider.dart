import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitpro/models/user_model.dart';
import 'package:fitpro/repositories/auth_repository.dart';

// ---------------------------------------------------------------------------
// Auth State
// ---------------------------------------------------------------------------

/// Immutable state object representing the current authentication status.
class AuthState {
  final bool isAuthenticated;
  final bool isLoading;
  final UserModel? user;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.isLoading = false,
    this.user,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isLoading,
    UserModel? user,
    String? error,
    bool clearError = false,
    bool clearUser = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      user: clearUser ? null : (user ?? this.user),
      error: clearError ? null : (error ?? this.error),
    );
  }

  /// Initial unauthenticated state.
  static const initial = AuthState();
}

// ---------------------------------------------------------------------------
// Auth Notifier
// ---------------------------------------------------------------------------

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepo;

  AuthNotifier(this._authRepo) : super(AuthState.initial);

  // -------------------------------------------------------------------------
  // Login
  // -------------------------------------------------------------------------

  /// Sign in with email/password. Stores the returned [UserModel].
  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _authRepo.signInWithEmail(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Register
  // -------------------------------------------------------------------------

  /// Create a new account.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _authRepo.signUp(
        name: name,
        email: email,
        password: password,
      );
      state = state.copyWith(
        isAuthenticated: true,
        isLoading: false,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Google Sign-In
  // -------------------------------------------------------------------------

  /// Sign in with Google OAuth.
  Future<void> googleSignIn() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _authRepo.signInWithGoogle();
      state = state.copyWith(
        isAuthenticated: user != null,
        isLoading: false,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Forgot Password
  // -------------------------------------------------------------------------

  /// Sends a password-reset email.
  Future<void> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authRepo.forgotPassword(email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Logout
  // -------------------------------------------------------------------------

  /// Signs out and resets the auth state.
  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authRepo.signOut();
      state = const AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Check Auth Status
  // -------------------------------------------------------------------------

  /// Checks if the user is already signed in (e.g. on app launch).
  Future<void> checkAuthStatus() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final currentUser = _authRepo.currentUser;
      if (currentUser != null) {
        // Load the full user profile via the repository (which uses mock data in demo mode)
        final user = await _authRepo.loadUserProfile(currentUser.uid);
        if (user != null) {
          state = state.copyWith(
            isAuthenticated: true,
            isLoading: false,
            user: user,
          );
        } else {
          // Fallback to basic profile
          state = state.copyWith(
            isAuthenticated: true,
            isLoading: false,
            user: UserModel(
              id: currentUser.uid,
              name: currentUser.displayName ?? '',
              email: currentUser.email,
              profileImage: currentUser.photoUrl,
              createdAt: DateTime.now(),
            ),
          );
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  /// Updates the user in state (e.g. after profile edits).
  void setUser(UserModel user) {
    state = state.copyWith(user: user, isAuthenticated: true);
  }

  /// Clears any displayed error.
  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return AuthNotifier(authRepo);
});
