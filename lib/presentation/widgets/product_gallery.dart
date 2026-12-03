import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'net_image.dart';

/// Image slider with dot indicators at the top of product details
class ProductGallery extends StatefulWidget {
  final List<String> photos;

  const ProductGallery({super.key, required this.photos});

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos.isEmpty ? [''] : widget.photos;

    return Container(
      height: 240,
      color: AppColors.primaryLight,
      child: Stack(children: [
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => Padding(
            padding: const EdgeInsets.all(24),
            child: NetImage(url: photos[i], fit: BoxFit.contain),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              photos.length,
              (i) => Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == _index ? AppColors.primary : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
