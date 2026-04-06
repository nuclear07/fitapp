import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_config.dart';

/// Supabase Storage service for uploading and managing images/files.
class StorageService {
  final bool useMockData;
  sb.SupabaseClient? _supabase;

  // We explicitly use the 'profiles' bucket created in the SQL setup.
  static const String _bucket = 'profiles';

  /// Mock uploaded files: path -> url.
  final Map<String, String> _mockUploads = {};

  StorageService({this.useMockData = true}) {
    if (!useMockData) {
      _supabase = sb.Supabase.instance.client;
    }
  }

  // ---------------------------------------------------------------------------
  // Upload
  // ---------------------------------------------------------------------------

  /// Uploads a [File] to the given [path]. Returns the download URL.
  Future<String> uploadFile({
    required String path,
    required File file,
    String? contentType,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      final mockUrl = 'https://via.placeholder.com/400?text=${Uri.encodeComponent(path.split('/').last)}';
      _mockUploads[path] = mockUrl;
      return mockUrl;
    }

    final fileOptions = sb.FileOptions(contentType: contentType);
    await _supabase!.storage.from(_bucket).upload(path, file, fileOptions: fileOptions, retryAttempts: 3);
    return _supabase!.storage.from(_bucket).getPublicUrl(path);
  }

  /// Uploads raw bytes to the given [path]. Returns the download URL.
  Future<String> uploadBytes({
    required String path,
    required Uint8List bytes,
    String? contentType,
  }) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 400));
      final mockUrl = 'https://via.placeholder.com/400?text=${Uri.encodeComponent(path.split('/').last)}';
      _mockUploads[path] = mockUrl;
      return mockUrl;
    }

    final fileOptions = sb.FileOptions(contentType: contentType);
    await _supabase!.storage.from(_bucket).uploadBinary(path, bytes, fileOptions: fileOptions);
    return _supabase!.storage.from(_bucket).getPublicUrl(path);
  }

  /// Uploads a user profile image. Returns the download URL.
  Future<String> uploadProfileImage({
    required String userId,
    required File file,
  }) async {
    final path = 'users/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return uploadFile(path: path, file: file, contentType: 'image/jpeg');
  }

  /// Uploads a progress photo. Returns the download URL.
  Future<String> uploadProgressPhoto({
    required String userId,
    required File file,
  }) async {
    final path = 'users/$userId/progress/photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return uploadFile(path: path, file: file, contentType: 'image/jpeg');
  }

  /// Uploads a workout thumbnail image. Returns the download URL.
  Future<String> uploadWorkoutImage({
    required String workoutId,
    required File file,
  }) async {
    final path = 'workouts/$workoutId/thumb_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return uploadFile(path: path, file: file, contentType: 'image/jpeg');
  }

  // ---------------------------------------------------------------------------
  // Download / URL
  // ---------------------------------------------------------------------------

  /// Gets the download URL for a file at [path].
  Future<String> getDownloadUrl(String path) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 100));
      return _mockUploads[path] ??
          'https://via.placeholder.com/400?text=Not+Found';
    }

    return _supabase!.storage.from(_bucket).getPublicUrl(path);
  }

  // ---------------------------------------------------------------------------
  // Delete
  // ---------------------------------------------------------------------------

  /// Deletes a file at the given storage [path].
  Future<void> deleteFile(String path) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 100));
      _mockUploads.remove(path);
      return;
    }

    await _supabase!.storage.from(_bucket).remove([path]);
  }

  /// Deletes all files under a path prefix (e.g. user folder on account deletion).
  Future<void> deleteFolder(String path) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 200));
      _mockUploads.removeWhere((key, _) => key.startsWith(path));
      return;
    }

    try {
      final list = await _supabase!.storage.from(_bucket).list(path: path);
      if (list.isNotEmpty) {
        final pathsToDelete = list.map((file) => '$path/${file.name}').toList();
        await _supabase!.storage.from(_bucket).remove(pathsToDelete);
      }
    } catch (_) {
      // Ignored folder delete errors.
    }
  }

  // ---------------------------------------------------------------------------
  // Metadata
  // ---------------------------------------------------------------------------

  /// Retrieves metadata for a stored file.
  Future<Map<String, dynamic>> getFileMetadata(String path) async {
    if (useMockData) {
      return {
        'path': path,
        'size': 102400,
        'contentType': 'image/jpeg',
        'createdAt': DateTime.now().toIso8601String(),
      };
    }

    // In Supabase, getting specific file metadata usually requires querying storage.objects table securely or fetching it down via API.
    // For simplicity, returning basic info.
    return {
      'path': path,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(useMockData: SupabaseConfig.useMockData);
});
