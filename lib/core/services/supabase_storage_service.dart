import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_storage_service.g.dart';

class SupabaseStorageService {
  SupabaseStorageService();

  static const _bucket = 'place-images';

  Future<String> uploadPlaceImage(XFile file) async {
    final storage = Supabase.instance.client.storage;
    final ext = _ext(file.name);
    final path = '${DateTime.now().millisecondsSinceEpoch}.$ext';

    await storage.from(_bucket).upload(
          path,
          File(file.path),
          fileOptions: FileOptions(contentType: _mimeType(ext), upsert: false),
        );

    return storage.from(_bucket).getPublicUrl(path);
  }

  static String _ext(String filename) {
    final parts = filename.toLowerCase().split('.');
    return parts.length > 1 ? parts.last : 'jpg';
  }

  static String _mimeType(String ext) {
    const map = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'heic': 'image/heic',
      'heif': 'image/heif',
    };
    return map[ext] ?? 'image/jpeg';
  }
}

@Riverpod(keepAlive: true)
SupabaseStorageService supabaseStorageService(SupabaseStorageServiceRef ref) =>
    SupabaseStorageService();
