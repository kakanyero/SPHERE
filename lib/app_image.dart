import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Shows an image from either a network URL (e.g. Supabase Storage) or a
/// bundled asset, depending on the path. Includes a loading spinner for
/// network images and a placeholder icon if loading fails.
class AppImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double iconSize;

  const AppImage({
    super.key,
    required this.path,
    this.fit = BoxFit.contain,
    this.iconSize = 48,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.image_outlined,
      size: iconSize,
      color: AppColors.dotInactive,
    );

    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    }

    return Image.asset(
      path,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}