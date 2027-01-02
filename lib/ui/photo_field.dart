import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'design.dart';

/// Takes or chooses a meal photo and shows a preview. [path] is '' when empty.
class PhotoField extends StatelessWidget {
  const PhotoField({super.key, required this.path, required this.onChanged});
  final String path;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      // Resizing keeps uploads under the server's 5 MB limit.
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (image != null && context.mounted) onChanged(image.path);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the camera or gallery.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    child: Column(
      children: [
        ActionRow(
          icon: Icons.camera_alt_outlined,
          title: 'Take a photo',
          onTap: () => _pick(context, ImageSource.camera),
        ),
        ActionRow(
          icon: Icons.photo_library_outlined,
          title: 'Choose from gallery',
          onTap: () => _pick(context, ImageSource.gallery),
        ),
        if (path.isNotEmpty) ...[
          Image.file(File(path), height: 160, fit: BoxFit.cover),
          TextButton(
            onPressed: () => onChanged(''),
            child: const Text('Remove photo'),
          ),
        ],
      ],
    ),
  );
}
