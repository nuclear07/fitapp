import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/supabase/auth_service.dart';
import '../services/supabase/database_service.dart';
import '../services/supabase/supabase_config.dart';
import '../services/local/hive_service.dart';
import '../services/local/preferences_service.dart';
import '../services/mock/mock_data_service.dart';

/// Repository bridging [AuthService] with user profile management.
///
/// Handles sign-in, sign-up, password reset, and session persistence.
/// In demo mode, uses mock data with no actual Firebase calls.
class AuthRepository {
  final AuthService _authService;
  final DatabaseService _databaseService;
  final HiveService _hiveService;
  final PreferencesService _prefsService;
  final bool useMockData;

  AuthRepository({
    required AuthService authService,
    required DatabaseService databaseService,
    required HiveService hiveService,
    required PreferencesService prefsService,
    this.useMockData = true,
  })  : _authService = authService,
        _databaseService = databaseService,
        _hiveService = hiveService,
        _prefsService = prefsService;

  // ---------------------------------------------------------------------------
  // Auth state
  // ---------------------------------------------------------------------------

  /// Stream of auth state changes. Emits null on sign-out.
  Stream<AuthResult?> get authStateChanges => _authService.authStateChanges;

  /// Current user, or null if not signed in.
  AuthResult? get currentUser => _authService.currentUser;

  /// Whether a user is currently signed in.
  bool get isSignedIn => _authService.currentUser != null;

  // ---------------------------------------------------------------------------
  // Sign Up
  // ---------------------------------------------------------------------------

  /// Creates a new account and initialises the user profile in Firestore.
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final authResult = await _authService.signUpWithEmail(
      email: email,
      password: password,
      displayName: name,
    );

    // Create the Firestore user document.
    final user = UserModel(
      id: authResult.uid,
      name: name,
      email: email,
      createdAt: DateTime.now(),
    );

    await _databaseService.setDocument(
      collection: 'users',
      docId: authResult.uid,
      data: user.toMap(),
    );

    // Cache locally.
    await _hiveService.cacheUserProfile(authResult.uid, user.toMap());
    await _prefsService.setUserId(authResult.uid);

    return user;
  }

  // ---------------------------------------------------------------------------
  // Sign In
  // ---------------------------------------------------------------------------

  /// Signs in with email & password and loads the user profile.
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final authResult = await _authService.signInWithEmail(
      email: email,
      password: password,
    );

    // Persist remember-me preference.
    await _prefsService.setRememberMe(rememberMe);
    if (rememberMe) {
      await _prefsService.setSavedEmail(email);
    } else {
      await _prefsService.setSavedEmail(null);
    }

    return _loadOrCreateProfile(authResult);
  }

  /// Signs in with Google and loads/creates the user profile. (Returns null if handling OAuth redirect).
  Future<UserModel?> signInWithGoogle() async {
    final authResult = await _authService.signInWithGoogle();
    if (authResult == null) return null;
    return _loadOrCreateProfile(authResult);
  }

  /// Loads the profile from Firestore (or mock) and caches it.
  /// Creates a new profile document if one doesn't exist yet.
  Future<UserModel> _loadOrCreateProfile(AuthResult authResult) async {
    // Try Firestore.
    final doc = await _databaseService.getDocument(
      collection: 'users',
      docId: authResult.uid,
    );

    UserModel user;
    if (doc != null) {
      user = UserModel.fromMap(doc, authResult.uid);
    } else if (useMockData) {
      user = MockDataService.demoUser;
    } else {
      user = UserModel(
        id: authResult.uid,
        name: authResult.displayName ?? authResult.email.split('@').first,
        email: authResult.email,
        profileImage: authResult.photoUrl,
        createdAt: DateTime.now(),
      );
      await _databaseService.setDocument(
        collection: 'users',
        docId: authResult.uid,
        data: user.toMap(),
      );
    }

    // Cache.
    await _hiveService.cacheUserProfile(authResult.uid, user.toMap());
    await _prefsService.setUserId(authResult.uid);

    return user;
  }

  /// Loads user profile by ID (for app startup / session restoration).
  Future<UserModel?> loadUserProfile(String userId) async {
    // In mock mode, return the demo user
    if (useMockData) {
      return MockDataService.demoUser;
    }
    
    // Try to load from cache first
    final cached = await _hiveService.getCachedUserProfile(userId);
    if (cached != null) {
      return UserModel.fromMap(cached, userId);
    }
    
    // Try to load from database
    final doc = await _databaseService.getDocument(
      collection: 'users',
      docId: userId,
    );
    if (doc != null) {
      final user = UserModel.fromMap(doc, userId);
      await _hiveService.cacheUserProfile(userId, user.toMap());
      return user;
    }
    
    return null;
  }

  // ---------------------------------------------------------------------------
  // Password / Verification
  // ---------------------------------------------------------------------------

  /// Sends a password-reset email.
  Future<void> forgotPassword(String email) =>
      _authService.sendPasswordResetEmail(email);

  /// Sends email verification.
  Future<void> sendEmailVerification() =>
      _authService.sendEmailVerification();

  /// Checks whether the user's email is verified.
  Future<bool> isEmailVerified() => _authService.checkEmailVerified();

  // ---------------------------------------------------------------------------
  // Profile Updates (auth-level)
  // ---------------------------------------------------------------------------

  /// Updates the auth display name / photo.
  Future<void> updateAuthProfile({String? displayName, String? photoUrl}) =>
      _authService.updateProfile(
        displayName: displayName,
        photoUrl: photoUrl,
      );

  /// Changes the user password.
  Future<void> changePassword(String newPassword) =>
      _authService.updatePassword(newPassword);

  // ---------------------------------------------------------------------------
  // Sign Out / Account Deletion
  // ---------------------------------------------------------------------------

  /// Signs the user out and clears local caches.
  Future<void> signOut() async {
    await _authService.signOut();
    await _hiveService.clearUserCache();
    await _prefsService.clearSession();
  }

  /// Deletes the user account, Firestore document, and local caches.
  Future<void> deleteAccount() async {
    final uid = currentUser?.uid;

    if (uid != null) {
      await _databaseService.deleteDocument(collection: 'users', docId: uid);
    }

    await _authService.deleteAccount();
    await _hiveService.clearAll();
    await _prefsService.clearAll();
  }

  // ---------------------------------------------------------------------------
  // Convenience
  // ---------------------------------------------------------------------------

  /// Saved email for pre-filling the login form (remember me).
  String? get savedEmail => _prefsService.savedEmail;

  /// Whether "remember me" was previously toggled on.
  bool get rememberMe => _prefsService.rememberMe;

  /// Whether onboarding has been completed.
  bool get isOnboardingCompleted => _prefsService.isOnboardingCompleted;

  /// Marks onboarding as completed.
  Future<void> completeOnboarding() =>
      _prefsService.setOnboardingCompleted(true);
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    authService: ref.watch(authServiceProvider),
    databaseService: ref.watch(databaseServiceProvider),
    hiveService: ref.watch(hiveServiceProvider),
    prefsService: ref.watch(preferencesServiceProvider),
    useMockData: SupabaseConfig.useMockData,
  );
});
