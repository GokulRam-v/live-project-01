import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class MediaService {
  MediaService(this.storage);
  final FirebaseStorage storage;

  Future<void> deleteUserImages(String uid) async {
    for (final path in ['profiles/$uid', 'applications/$uid']) {
      final listing = await storage.ref(path).listAll();
      for (final item in listing.items) {
        await item.delete();
      }
    }
  }

  Future<String?> pickAndUpload(String uid, {required bool profile}) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return null;
    final bytes = await FlutterImageCompress.compressWithList(
      await image.readAsBytes(),
      minWidth: 1600,
      minHeight: 1600,
      quality: 80,
      format: CompressFormat.jpeg,
      keepExif: false,
    );
    if (bytes.isEmpty) throw StateError('Image compression failed.');
    final path = profile
        ? 'profiles/$uid/avatar-${DateTime.now().microsecondsSinceEpoch}.jpg'
        : 'applications/$uid/${DateTime.now().microsecondsSinceEpoch}.jpg';
    final ref = storage.ref(path);
    await ref.putData(
      Uint8List.fromList(bytes),
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }
}
