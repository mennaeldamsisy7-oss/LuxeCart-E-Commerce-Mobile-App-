import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Swipeable product image frame backed by the API's `images` list.
class ProductImageGallery extends StatefulWidget {
  const ProductImageGallery({
    super.key,
    required this.images,
    required this.selectedIndex,
    required this.onPageChanged,
    required this.heroTag,
  });

  final List<String> images;
  final int selectedIndex;
  final ValueChanged<int> onPageChanged;
  final String heroTag;

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _clampedIndex);
  }

  int get _clampedIndex {
    if (widget.images.isEmpty) return 0;
    return widget.selectedIndex.clamp(0, widget.images.length - 1);
  }

  @override
  void didUpdateWidget(covariant ProductImageGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.images.isEmpty) return;

    final target = _clampedIndex;
    final imagesChanged = oldWidget.images.length != widget.images.length ||
        oldWidget.heroTag != widget.heroTag;

    if (imagesChanged && _pageController.hasClients) {
      _pageController.jumpToPage(target);
    } else if (oldWidget.selectedIndex != widget.selectedIndex &&
        _pageController.hasClients) {
      final currentPage = _pageController.page?.round();
      if (currentPage != target) {
        _pageController.animateToPage(
          target,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: AppColors.imageBackdrop,
        child: AspectRatio(
          aspectRatio: 1.08,
          child: widget.images.isEmpty
              ? const _ImageFallback()
              : Hero(
                  tag: widget.heroTag,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.images.length,
                    onPageChanged: widget.onPageChanged,
                    itemBuilder: (context, index) {
                      final url = widget.images[index];
                      return Padding(
                        padding: const EdgeInsets.all(14),
                        child: Image.network(
                          url,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            final expected =
                                loadingProgress.expectedTotalBytes;
                            final progress = expected != null && expected > 0
                                ? loadingProgress.cumulativeBytesLoaded /
                                    expected
                                : null;
                            return Center(
                              child: SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 2.5,
                                  color: AppColors.primary,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => const _ImageFallback(),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.image_outlined,
        size: 56,
        color: AppColors.textMuted,
      ),
    );
  }
}
