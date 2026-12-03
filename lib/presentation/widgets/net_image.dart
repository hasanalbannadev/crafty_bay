import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Network image with caching. Shows an icon when the url is empty or broken
class NetImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final IconData fallback;

  const NetImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.fallback = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: Icon(fallback, color: AppColors.textLight, size: 28),
    );
    if (url.isEmpty) return placeholder;

    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, __) => const Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
        ),
      ),
      errorWidget: (_, __, ___) => placeholder,
    );
  }
}
