import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'storage_service.g.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadPlaceImage(XFile file) async {
    final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
    final name = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final ref = _storage.ref().child('places/$name');
    await ref.putFile(File(file.path));
    return ref.getDownloadURL();
  }
}

@Riverpod(keepAlive: true)
StorageService storageService(StorageServiceRef ref) => StorageService();
