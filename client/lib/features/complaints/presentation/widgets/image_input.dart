import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Photo picker: an upload box when empty, a preview once [image] is set.
class ImageInput extends StatelessWidget {
  const ImageInput({
    super.key,
    required this.image,
    required this.onChanged,
    this.hint = 'Camera or gallery',
  });

  final File? image;
  final ValueChanged<File?> onChanged;
  final String hint;

  Future<void> _pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (picked != null) onChanged(File(picked.path));
  }

  Future<void> _chooseSource(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) await _pick(source);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(14);
    final file = image;

    if (file == null) {
      return Material(
        color: colors.surfaceContainer,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => _chooseSource(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  size: 36,
                  color: colors.primary,
                ),
                const SizedBox(height: 10),
                Text('Add a photo', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  hint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: radius,
          child: Container(
            width: double.infinity,
            height: 220,
            color: colors.surfaceContainer,
            child: Image.file(file, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () => _chooseSource(context),
              icon: const Icon(Icons.refresh),
              label: const Text('Change'),
            ),
            TextButton.icon(
              onPressed: () => onChanged(null),
              style: TextButton.styleFrom(foregroundColor: colors.error),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove'),
            ),
          ],
        ),
      ],
    );
  }
}