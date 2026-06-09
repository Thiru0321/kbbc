import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../theme/theme.dart';

/// Data model for a banner item in the carousel.
class BannerItem {
  final String? imageUrl;
  final String? assetPath;
  final String? title;
  final String? subtitle;
  final VoidCallback? onTap;

  const BannerItem({
    this.imageUrl,
    this.assetPath,
    this.title,
    this.subtitle,
    this.onTap,
  }) : assert(imageUrl != null || assetPath != null, 
         'Either imageUrl or assetPath must be provided');
}

/// Hero banner carousel with auto-play and page indicators.
/// 
/// Features:
/// - Horizontal scrolling cards
/// - Auto-play with configurable interval
/// - Page indicator dots
/// - Caption below image
/// - Smooth animations
class HeroBannerCarousel extends StatefulWidget {
  const HeroBannerCarousel({
    super.key,
    required this.items,
    this.height = 220,
    this.autoPlay = true,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.viewportFraction = 0.85,
    this.borderRadius = 5, // Consistent 5px corner radius
    this.showIndicator = true,
    this.showCaption = true,
  });

  /// List of banner items to display
  final List<BannerItem> items;

  /// Height of the carousel
  final double height;

  /// Whether to auto-play
  final bool autoPlay;

  /// Auto-play interval
  final Duration autoPlayInterval;

  /// Fraction of viewport for each card (affects spacing)
  final double viewportFraction;

  /// Border radius for cards
  final double borderRadius;

  /// Whether to show page indicator dots
  final bool showIndicator;

  /// Whether to show caption below image
  final bool showCaption;

  @override
  State<HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<HeroBannerCarousel> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: widget.viewportFraction,
    );
    if (widget.autoPlay && widget.items.length > 1) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _autoPlayTimer = Timer.periodic(widget.autoPlayInterval, (_) {
      if (_pageController.hasClients) {
        final nextPage = (_currentPage + 1) % widget.items.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _stopAutoPlay() {
    _autoPlayTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Carousel
        SizedBox(
          height: widget.height,
          child: GestureDetector(
            onPanDown: (_) => _stopAutoPlay(),
            onPanCancel: () {
              if (widget.autoPlay && widget.items.length > 1) {
                _startAutoPlay();
              }
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.items.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return _BannerCard(
                  item: widget.items[index],
                  borderRadius: widget.borderRadius,
                  showCaption: widget.showCaption,
                );
              },
            ),
          ),
        ),

        // Page indicator
        if (widget.showIndicator && widget.items.length > 1) ...[
          const SizedBox(height: 12),
          _PageIndicator(
            itemCount: widget.items.length,
            currentIndex: _currentPage,
          ),
        ],
      ],
    );
  }
}

/// Individual banner card.
class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.item,
    required this.borderRadius,
    required this.showCaption,
  });

  final BannerItem item;
  final double borderRadius;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image container
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cardShadow.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(borderRadius),
                  child: _buildImage(),
                ),
              ),
            ),

            // Caption
            if (showCaption && (item.title != null || item.subtitle != null)) ...[
              const SizedBox(height: 10),
              if (item.title != null)
                Text(
                  item.title!,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (item.subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  item.subtitle!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (item.assetPath != null) {
      return Image.asset(
        item.assetPath!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    return CachedNetworkImage(
      imageUrl: item.imageUrl!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, __) => _buildLoadingPlaceholder(),
      errorWidget: (_, __, ___) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.surfaceVariant,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 48,
          color: AppColors.textSecondary.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      color: AppColors.surfaceVariant,
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Page indicator dots.
class _PageIndicator extends StatelessWidget {
  const _PageIndicator({
    required this.itemCount,
    required this.currentIndex,
  });

  final int itemCount;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: AppTheme.animationFast,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.textSecondary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }
}
