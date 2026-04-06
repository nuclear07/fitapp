import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_config.dart';

/// Represents the current authentication state.
class AuthResult {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool isEmailVerified;

  const AuthResult({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isEmailVerified = false,
  });

  static AuthResult fromSupabaseUser(sb.User user) {
    return AuthResult(
      uid: user.id,
      email: user.email ?? '',
      displayName: user.userMetadata?['display_name'] as String? ??
          user.userMetadata?['full_name'] as String? ??
          user.userMetadata?['name'] as String?,
      photoUrl: user.userMetadata?['avatar_url'] as String? ??
          user.userMetadata?['picture'] as String?,
      isEmailVerified: user.emailConfirmedAt != null,
    );
  }

  /// Mock demo user.
  static AuthResult demoUser() => const AuthResult(
        uid: 'demo_user_001',
        email: 'demo@fitpro.app',
        displayName: 'Demo User',
        photoUrl: null,
        isEmailVerified: true,
      );
}

/// Supabase Auth service with mock/demo mode fallback.
class AuthService {
  final bool useMockData;
  sb.GoTrueClient? _supabaseAuth;
  GoogleSignIn? _googleSignIn;

  /// In-memory mock state.
  AuthResult? _mockCurrentUser;
  final _mockAuthController = StreamController<AuthResult?>.broadcast();

  // Web Client ID for Google Sign-In (used on web & for server auth on mobile)
  static const String _googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '388212368973-grg2r6jd2u3shcic20ol7huindfq86r0.apps.googleusercontent.com',
  );

  // Server/Web Client ID for Android native flow (needed to get idToken)
  static const String _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '388212368973-grg2r6jd2u3shcic20ol7huindfq86r0.apps.googleusercontent.com',
  );

  AuthService({this.useMockData = true}) {
    if (!useMockData && SupabaseConfig.isConfigured) {
      _supabaseAuth = sb.Supabase.instance.client.auth;
      _googleSignIn = GoogleSignIn(
        clientId: kIsWeb ? _googleClientId : null,
        serverClientId: _googleServerClientId,
        scopes: ['email', 'profile'],
      );
    }
  }

  /// Whether the live Supabase backend is available.
  bool get _isLive => !useMockData && _supabaseAuth != null;

  // ---------------------------------------------------------------------------
  // Auth state stream
  // ---------------------------------------------------------------------------

  /// Stream of authentication state changes.
  Stream<AuthResult?> get authStateChanges {
    if (!_isLive) {
      return _mockAuthController.stream;
    }
    return _supabaseAuth!.onAuthStateChange.map((event) {
      return event.session?.user != null
          ? AuthResult.fromSupabaseUser(event.session!.user)
          : null;
    });
  }

  /// Current authenticated user, or null.
  AuthResult? get currentUser {
    if (!_isLive) return _mockCurrentUser;
    final user = _supabaseAuth!.currentUser;
    return user != null ? AuthResult.fromSupabaseUser(user) : null;
  }

  // ---------------------------------------------------------------------------
  // Email & Password
  // ---------------------------------------------------------------------------

  /// Sign up with email and password. Returns [AuthResult].
  Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 600));

      if (email.isEmpty || password.isEmpty) {
        throw AuthException('Email and password are required.');
      }
      if (password.length < 6) {
        throw AuthException('Password must be at least 6 characters.');
      }

      final user = AuthResult(
        uid: 'mock_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        displayName: displayName ?? email.split('@').first,
        isEmailVerified: false,
      );
      _mockCurrentUser = user;
      _mockAuthController.add(user);
      return user;
    }

    try {
      final response = await _supabaseAuth!.signUp(
        email: email,
        password: password,
        data: displayName != null ? {'display_name': displayName} : null,
      );
      if (response.user == null) {
        throw AuthException('Sign up failed. Please try again.');
      }
      return AuthResult.fromSupabaseUser(response.user!);
    } on sb.AuthException catch (e) {
      throw AuthException(_friendlyMessage(e.message));
    } catch (e) {
      throw AuthException('Sign up failed. Please check your connection.');
    }
  }

  /// Sign in with email and password. Returns [AuthResult].
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 600));

      if (email.isEmpty || password.isEmpty) {
        throw AuthException('Email and password are required.');
      }

      // Accept any valid-looking credentials in demo mode.
      final user = AuthResult(
        uid: 'demo_user_001',
        email: email,
        displayName: email.split('@').first,
        isEmailVerified: true,
      );
      _mockCurrentUser = user;
      _mockAuthController.add(user);
      return user;
    }

    try {
      final response = await _supabaseAuth!.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw AuthException('Sign in failed. Please check your credentials.');
      }
      return AuthResult.fromSupabaseUser(response.user!);
    } on sb.AuthException catch (e) {
      throw AuthException(_friendlyMessage(e.message));
    } catch (e) {
      throw AuthException('Sign in failed. Please check your connection.');
    }
  }

  // ---------------------------------------------------------------------------
  // Google Sign-In
  // ---------------------------------------------------------------------------

  /// Sign in with Google. Returns [AuthResult] or null if handled externally (like OAuth redirects on web).
  Future<AuthResult?> signInWithGoogle() async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 800));
      final user = const AuthResult(
        uid: 'google_demo_001',
        email: 'google.demo@fitpro.app',
        displayName: 'Google Demo User',
        isEmailVerified: true,
      );
      _mockCurrentUser = user;
      _mockAuthController.add(user);
      return user;
    }

    try {
      // On Web (or Desktop), Google SDK often suffers from redirect_uri misconfigurations. 
      // Handing the OAuth flow back to Supabase's hosted gateway bypasses local port redirect issues.
      bool isNativeMobile = false;
      if (!kIsWeb) {
        try {
          isNativeMobile = Platform.isAndroid || Platform.isIOS;
        } catch (_) {}
      }

      if (kIsWeb || !isNativeMobile) {
        // Use Supabase's built-in OAuth gateway
        final success = await _supabaseAuth!.signInWithOAuth(
          sb.OAuthProvider.google,
          redirectTo: _buildRedirectUrl(),
        );
        if (!success) {
          throw AuthException('Could not start Google sign-in. Please try again.');
        }
        // Since it's a browser redirect, the app will reload on successful auth loop, so we return null.
        return null;
      }

      // ── Native Mobile App Flow (Android/iOS) ──
      // Ensure any previous session is cleared to avoid stale state
      await _googleSignIn!.signOut();
      
      // Begin interactive local sign-in process
      final googleUser = await _googleSignIn!.signIn();
      if (googleUser == null) {
        throw AuthException('Google sign-in was cancelled.');
      }

      // Obtain auth details from request
      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        debugPrint('Google Sign-In: accessToken=${accessToken != null}, idToken=${idToken != null}');
        throw AuthException(
          'Could not authenticate with Google. '
          'Please ensure Google Sign-In is properly configured in your Google Cloud Console.'
        );
      }

      final response = await _supabaseAuth!.signInWithIdToken(
        provider: sb.OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
      
      return AuthResult.fromSupabaseUser(response.user!);
    } on sb.AuthException catch (e) {
      throw AuthException(_friendlyMessage(e.message));
    } on AuthException {
      rethrow;
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      throw AuthException('Google sign-in failed. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------
  // Password Reset
  // ---------------------------------------------------------------------------

  /// Sends a password reset email.
  Future<void> sendPasswordResetEmail(String email) async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (email.isEmpty || !email.contains('@')) {
        throw AuthException('Please enter a valid email address.');
      }
      // In mock mode, pretend it succeeded
      return;
    }

    try {
      await _supabaseAuth!.resetPasswordForEmail(
        email,
        redirectTo: _buildRedirectUrl(),
      );
    } on sb.AuthException catch (e) {
      throw AuthException(_friendlyMessage(e.message));
    } catch (e) {
      // Supabase may throw non-AuthException errors (e.g. network issues, 
      // empty response with 404 from misconfigured project).
      debugPrint('Password reset error: $e');
      throw AuthException(
        'Could not send reset email. Please check your internet connection and try again.'
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Email Verification
  // ---------------------------------------------------------------------------

  /// Sends an email verification link to the current user.
  Future<void> sendEmailVerification() async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (_mockCurrentUser != null) {
        _mockCurrentUser = AuthResult(
          uid: _mockCurrentUser!.uid,
          email: _mockCurrentUser!.email,
          displayName: _mockCurrentUser!.displayName,
          photoUrl: _mockCurrentUser!.photoUrl,
          isEmailVerified: true,
        );
        _mockAuthController.add(_mockCurrentUser);
      }
      return;
    }

    final user = _supabaseAuth!.currentUser;
    if (user != null && user.emailConfirmedAt == null) {
      await _supabaseAuth!.resend(type: sb.OtpType.signup, email: user.email!);
    }
  }

  /// Reloads the current user to get the latest email verification status.
  Future<bool> checkEmailVerified() async {
    if (!_isLive) {
      return _mockCurrentUser?.isEmailVerified ?? false;
    }

    return _supabaseAuth!.currentUser?.emailConfirmedAt != null;
  }

  // ---------------------------------------------------------------------------
  // Sign Out
  // ---------------------------------------------------------------------------

  /// Signs the user out of all providers.
  Future<void> signOut() async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 200));
      _mockCurrentUser = null;
      _mockAuthController.add(null);
      return;
    }

    await Future.wait([
      _supabaseAuth!.signOut(),
      if (_googleSignIn != null)
        _googleSignIn!.signOut().catchError((_) => null),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Update Profile
  // ---------------------------------------------------------------------------

  /// Updates the display name and/or photo URL.
  Future<void> updateProfile({String? displayName, String? photoUrl}) async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (_mockCurrentUser != null) {
        _mockCurrentUser = AuthResult(
          uid: _mockCurrentUser!.uid,
          email: _mockCurrentUser!.email,
          displayName: displayName ?? _mockCurrentUser!.displayName,
          photoUrl: photoUrl ?? _mockCurrentUser!.photoUrl,
          isEmailVerified: _mockCurrentUser!.isEmailVerified,
        );
        _mockAuthController.add(_mockCurrentUser);
      }
      return;
    }

    final user = _supabaseAuth!.currentUser;
    if (user != null) {
      final updates = <String, dynamic>{};
      if (displayName != null) updates['display_name'] = displayName;
      if (photoUrl != null) updates['avatar_url'] = photoUrl;
      
      if (updates.isNotEmpty) {
        await _supabaseAuth!.updateUser(sb.UserAttributes(data: updates));
      }
    }
  }

  /// Updates the user password. Requires recent authentication.
  Future<void> updatePassword(String newPassword) async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (newPassword.length < 6) {
        throw AuthException('Password must be at least 6 characters.');
      }
      return;
    }

    try {
      await _supabaseAuth!.updateUser(sb.UserAttributes(password: newPassword));
    } on sb.AuthException catch (e) {
      throw AuthException(_friendlyMessage(e.message));
    }
  }

  /// Deletes the current user account.
  Future<void> deleteAccount() async {
    if (!_isLive) {
      await Future.delayed(const Duration(milliseconds: 400));
      _mockCurrentUser = null;
      _mockAuthController.add(null);
      return;
    }

    // Client-side deletion is typically not supported in Supabase securely without an edge function.
    // For now we just sign them out.
    await signOut();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Builds a redirect URL for OAuth / password-reset callbacks.
  /// On Android/iOS, uses a deep-link scheme; on web, uses the current origin.
  String? _buildRedirectUrl() {
    if (kIsWeb) return null; // Let Supabase use the current page URL
    // Use the app's custom deep-link scheme for mobile
    return 'io.supabase.fitpro://login-callback/';
  }

  /// Converts raw Supabase error messages into user-friendly text.
  static String _friendlyMessage(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'Invalid email or password. Please try again.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please verify your email before signing in.';
    }
    if (lower.contains('user already registered') ||
        lower.contains('already been registered')) {
      return 'An account with this email already exists.';
    }
    if (lower.contains('rate limit') || lower.contains('too many requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (lower.contains('network') || lower.contains('socket')) {
      return 'Network error. Please check your connection.';
    }
    if (lower.contains('empty response') || lower.contains('404')) {
      return 'Service temporarily unavailable. Please try again later.';
    }
    // Return the original if we don't have a friendlier mapping
    return raw;
  }

  /// Dispose internal resources.
  void dispose() {
    _mockAuthController.close();
  }
}

/// Custom auth exception.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message; // Clean message without "AuthException:" prefix
}

// ---------------------------------------------------------------------------
// Riverpod Providers
// ---------------------------------------------------------------------------

final authServiceProvider = Provider<AuthService>((ref) {
  final service = AuthService(useMockData: SupabaseConfig.useMockData);
  ref.onDispose(() => service.dispose());
  return service;
});

final authStateProvider = StreamProvider<AuthResult?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
