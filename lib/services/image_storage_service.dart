import 'dart:io';

import 'package:food_delivery_app/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Image storage for Foodies. Firestore continues to store the public URL.
class ImageStorageService {
  ImageStorageService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static final Uri _projectUri = Uri.parse(SupabaseConfig.url);

  static Future<String> upload({
    required File file,
    required String objectPath,
  }) async {
    final extension = _fileExtension(file.path);
    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      'heif' => 'image/heif',
      _ => 'image/jpeg',
    };

    final bucket = _client.storage.from(SupabaseConfig.imageBucket);
    await bucket.uploadBinary(
      objectPath,
      await file.readAsBytes(),
      fileOptions: FileOptions(
        contentType: contentType,
        cacheControl: '3600',
      ),
    );

    return bucket.getPublicUrl(objectPath);
  }

  static Future<String> uploadCategoryImage(File file) {
    return upload(
      file: file,
      objectPath:
          'category_images/category_${DateTime.now().microsecondsSinceEpoch}.${_fileExtension(file.path)}',
    );
  }

  static Future<String> uploadDealImage(File file) {
    return upload(
      file: file,
      objectPath:
          'deal_images/deal_${DateTime.now().microsecondsSinceEpoch}.${_fileExtension(file.path)}',
    );
  }

  static Future<String> uploadDealImageForDeal(File file, String dealId) {
    return upload(
      file: file,
      objectPath:
          'deal_images/${dealId}_${DateTime.now().microsecondsSinceEpoch}.${_fileExtension(file.path)}',
    );
  }

  static Future<String> uploadProfileImage(File file, String userId) {
    return upload(
      file: file,
      objectPath:
          'profile_images/${userId}_${DateTime.now().microsecondsSinceEpoch}.${_fileExtension(file.path)}',
    );
  }

  /// Deletes an image only when its URL belongs to this Supabase bucket.
  /// Legacy Firebase URLs are intentionally left alone.
  static Future<void> deleteByUrl(String imageUrl) async {
    final uri = Uri.tryParse(imageUrl);
    if (uri == null || uri.host != _projectUri.host) return;

    final segments = uri.pathSegments;
    const marker = ['storage', 'v1', 'object', 'public'];
    if (segments.length <= marker.length ||
        !_startsWithSegments(segments, marker) ||
        segments[marker.length] != SupabaseConfig.imageBucket) {
      return;
    }

    final objectPath = segments.skip(marker.length + 1).join('/');
    if (objectPath.isNotEmpty) {
      await _client.storage
          .from(SupabaseConfig.imageBucket)
          .remove([objectPath]);
    }
  }

  static bool _startsWithSegments(List<String> value, List<String> prefix) {
    for (var i = 0; i < prefix.length; i++) {
      if (value[i] != prefix[i]) return false;
    }
    return true;
  }

  static String _fileExtension(String path) {
    final basename = path.split(Platform.pathSeparator).last;
    final dot = basename.lastIndexOf('.');
    if (dot < 0 || dot == basename.length - 1) return 'jpg';

    final extension = basename.substring(dot + 1).toLowerCase();
    return const {'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'}
            .contains(extension)
        ? extension
        : 'jpg';
  }
}
