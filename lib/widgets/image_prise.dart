import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePrise extends StatefulWidget {
  final String? imagePath;

  final ValueChanged<String> onImageTaken;

  const ImagePrise({
    super.key,
    required this.imagePath,
    required this.onImageTaken,
  });

  @override
  State<ImagePrise> createState() =>
      _ImagePriseState();
}

class _ImagePriseState extends State<ImagePrise> {
  /// Objet permettant d'accéder à la caméra.
  final ImagePicker _picker = ImagePicker();

  /// Prendre une photo.
  Future<void> _prendrePhoto() async {
    final XFile? photo =
    await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    /// Si l'utilisateur annule la prise de photo,
    /// photo sera null.
    if (photo == null) {
      return;
    }

    /// On transmet le chemin au parent.
    widget.onImageTaken(photo.path);
  }

  @override
  Widget build(BuildContext context) {
    /// Si aucune photo n'a encore été prise.
    if (widget.imagePath == null) {
      return Center(
        child: TextButton.icon(
          onPressed: _prendrePhoto,

          icon: const Icon(
            Icons.camera_alt,
          ),

          label: const Text(
            'Prendre une photo',
          ),
        ),
      );
    }

    /// Si une photo existe,
    /// on l'affiche.
    return Column(
      children: [
        ClipRRect(
          borderRadius:
          BorderRadius.circular(8),

          child: Image.file(
            File(widget.imagePath!),

            width: double.infinity,
            height: 180,

            fit: BoxFit.cover,
          ),
        ),

        const SizedBox(height: 8),

        TextButton.icon(
          onPressed: _prendrePhoto,

          icon: const Icon(
            Icons.camera_alt,
          ),

          label: const Text(
            'Reprendre une photo',
          ),
        ),
      ],
    );
  }
}