import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MemberPhotoPicker extends StatelessWidget {
  final XFile? selectedImage;
  final String existingPhotoUrl;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  const MemberPhotoPicker({
    super.key,
    required this.selectedImage,
    required this.existingPhotoUrl,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final hasLocalImage = selectedImage != null;
    final hasNetworkImage = existingPhotoUrl.trim().isNotEmpty;

    ImageProvider? imageProvider;
    if (hasLocalImage) {
      imageProvider = FileImage(File(selectedImage!.path));
    } else if (hasNetworkImage) {
      imageProvider = NetworkImage(existingPhotoUrl.trim());
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 42,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? const Icon(Icons.person, size: 42)
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onPickImage,
                    icon: const Icon(Icons.photo_library),
                    label: const Text("Select Photo"),
                  ),
                ),
                const SizedBox(width: 12),
                if (hasLocalImage || hasNetworkImage)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onRemoveImage,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text("Remove"),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

