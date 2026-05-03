import 'package:flutter/material.dart';

/// Modal sheet to pick camera vs gallery with consistent spacing and labels.
Future<void> showImageSourceBottomSheet(
  BuildContext context, {
  required VoidCallback onCamera,
  required VoidCallback onGallery,
  String title = 'Add a photo',
  String subtitle = 'Use your camera or choose an existing picture.',
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final scheme = theme.colorScheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.photo_camera_rounded, color: scheme.primary),
                title: const Text('Take a photo'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  onCamera();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library_rounded, color: scheme.primary),
                title: const Text('Choose from gallery'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  onGallery();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
