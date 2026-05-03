import 'dart:io';

import 'package:flutter/material.dart';

/// Square tappable region for picking / previewing an image.
class ImageUploadCard extends StatelessWidget {
  final File? image;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  final String placeholderTitle;
  final String placeholderSubtitle;

  const ImageUploadCard({
    super.key,
    required this.image,
    required this.onTap,
    this.onRemove,
    this.placeholderTitle = 'Tap to add a photo',
    this.placeholderSubtitle = 'Clear, well-lit pictures work best',
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final side = (maxW * 0.92).clamp(220.0, 400.0);
        return Center(
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: scheme.outline.withOpacity(0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: SizedBox(
                  width: side,
                  height: side,
                  child: image == null
                      ? _placeholder(context, scheme)
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              image!,
                              fit: BoxFit.cover,
                            ),
                            if (onRemove != null)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Material(
                                  color: scheme.error,
                                  shape: const CircleBorder(),
                                  elevation: 2,
                                  shadowColor: Colors.black26,
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: onRemove,
                                    child: const Padding(
                                      padding: EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.close_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _placeholder(BuildContext context, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 52,
            color: scheme.primary.withOpacity(0.75),
          ),
          const SizedBox(height: 14),
          Text(
            placeholderTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            placeholderSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant.withOpacity(0.95),
                  height: 1.35,
                ),
          ),
        ],
      ),
    );
  }
}
