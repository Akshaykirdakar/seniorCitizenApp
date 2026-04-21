import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class MemberPhotoService {
  MemberPhotoService({
    FirebaseStorage? storage,
    ImagePicker? imagePicker,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _imagePicker = imagePicker ?? ImagePicker();

  final FirebaseStorage _storage;
  final ImagePicker _imagePicker;

  Future<XFile?> pickImageFromGallery() {
    return _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
    );
  }

  Future<String> uploadMemberPhoto({
    required String memberKey,
    required XFile imageFile,
  }) async {
    final extension = imageFile.name.contains(".")
        ? imageFile.name.split(".").last
        : "jpg";
    final safeKey = memberKey.replaceAll(RegExp(r"[^a-zA-Z0-9_-]"), "_");
    final ref = _storage.ref().child(
      "member_photos/$safeKey-${DateTime.now().millisecondsSinceEpoch}.$extension",
    );

    await ref.putFile(File(imageFile.path));
    return ref.getDownloadURL();
  }
}

