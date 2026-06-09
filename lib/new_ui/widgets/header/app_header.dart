import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/constant/asset_images.dart';
import '../../theme/theme.dart';
import '../../theme/theme_service.dart';
import '../common/simple_header_background.dart';

/// Category item for the header navigation.
class HeaderCategory {
  final String label;
  final String? svgPath; // SVG asset path (local)
  final String? networkSvgUrl; // Network SVG URL
  final IconData? icon; // Fallback Material icon
  final VoidCallback? onTap;
  final bool isNew; // Show "New" badge
  final bool homePage;

  const HeaderCategory({
    required this.label,
    this.svgPath,
    this.networkSvgUrl,
    this.icon,
    this.onTap,
    this.isNew = false,
    this.homePage = false,
  }) : assert(svgPath != null || networkSvgUrl != null || icon != null,
            'Either svgPath, networkSvgUrl, or icon must be provided');
}

/// App header with rounded bottom corners, logo, and action icons.
///
/// Based on TwinStars design with:
/// - Custom rounded background shape (replaces PNG)
/// - Hamburger menu on left
/// - Logo + Logo text in center
/// - Location and notification icons on right
///
/// For inner pages (isInnerPage = true):
/// - Reduced height by 28px
/// - Shows back button and page title instead of logo/actions
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.onMenuTap,
    this.onLocationTap,
    this.onNotificationTap,
    this.notificationCount = 0,
    this.categories = const [],
    this.showCategories = true,
    this.isInnerPage = false,
    this.title,
    this.onBackTap,
    this.skipSafeArea = false,
    this.homePage = false,
  });

  /// Callback when menu button is tapped
  final VoidCallback? onMenuTap;

  /// Callback when location button is tapped
  final VoidCallback? onLocationTap;

  /// Callback when notification button is tapped
  final VoidCallback? onNotificationTap;

  /// Number of unread notifications (shows badge if > 0)
  final int notificationCount;

  /// Category items to display below header
  final List<HeaderCategory> categories;

  /// Whether to show category navigation
  final bool showCategories;

  /// Whether this is an inner page (not home)
  /// Inner pages have reduced height and show title + back button
  final bool isInnerPage;

  /// Title to display on inner pages
  final String? title;

  /// Callback when back button is tapped (for inner pages)
  final VoidCallback? onBackTap;

  /// Whether to skip SafeArea (removes top black band/status bar area)
  final bool skipSafeArea;

  // Fixed content height for consistency across devices
  // This is the height of the header content area (excluding safe area/status bar)
  static const double _contentHeight = 120.0;
  static const double _innerPageContentHeight =
      72.0; // Reduced for inner pages (no logo/icons)

  // Minimum safe area top padding to ensure consistent look on devices without notch
  static const double _minTopPadding = 44.0;
  final bool homePage;
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final deviceTopPadding = MediaQuery.of(context).padding.top;

    // Use the larger of device safe area or minimum padding for consistency
    final topPadding =
        deviceTopPadding > _minTopPadding ? deviceTopPadding : _minTopPadding;

    // Get header background from theme or use default
    final headerBgPath =
        ThemeService.isInitialized && ThemeService.current.headerBgPath != null
            ? ThemeService.current.headerBgPath
            : BrandingAssets.headerBackground;

    // Calculate total header height (safe area + content)
    final contentHeight =
        isInnerPage ? _innerPageContentHeight : _contentHeight;
    final totalHeight = topPadding + contentHeight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header with custom rounded shape background - fixed height container
        SizedBox(
          width: screenWidth,
          height: homePage
              ? totalHeight / 1.3
              : totalHeight, // Slightly reduced from totalHeight to prevent overflow on small devices
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Custom Rounded Background - replaces PNG header
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 0,
                child: SimpleHeaderBackground(
                  height: totalHeight,
                  borderRadius: 20,
                  color: AppColors.primary,
                ),
              ),

              // Content overlay - positioned below safe area
              Positioned(
                top: topPadding,
                left: 16,
                right: 16,
                bottom: 0,
                child: isInnerPage
                    ? _buildInnerPageContent()
                    : Transform.translate(
                        offset: const Offset(0, -5), // Move content up by 5px
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Logo row
                            _buildLogoRow(),
                            const SizedBox(height: 8),
                            // Menu and actions row
                            //
                          ],
                        ),
                      ),
              ),
              homePage
                  ? Positioned(
                      top: topPadding +
                          35, // Position actions row below logo row (100px from top)
                      left: 16,
                      right: 16,
                      bottom: 0,
                      child: Transform.translate(
                        offset: const Offset(0, -5), // Move content up by 5px
                        child: _buildActionsRow(),
                      ),
                    )
                  : const SizedBox(),
            ],
          ),
        ),

        // Category navigation (if enabled and not inner page)
        // if (showCategories && categories.isNotEmpty && !isInnerPage) ...[
        //   const SizedBox(height: 10),
        //   _CategoryNav(categories: categories),
        // ],
      ],
    );
  }

  /// Build content for inner pages (back button + title)
  Widget _buildInnerPageContent() {
    // Capitalize each word in the title (e.g., "my offers" -> "My Offers")
    String capitalizedTitle = '';
    if (title != null && title!.isNotEmpty) {
      final words = title!.split(' ');
      capitalizedTitle = words.map((word) {
        if (word.isEmpty) return word;
        return word[0].toUpperCase() + word.substring(1).toLowerCase();
      }).join(' ');
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            // Back button
            if (onBackTap != null)
              GestureDetector(
                onTap: onBackTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Icon(
                    Icons.arrow_back,
                    size: 28,
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
            // Title (centered when back button exists)
            Expanded(
              child: Center(
                child: Text(
                  capitalizedTitle,
                  style: AppTypography.headlineMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
            ),
            // Spacer to balance the back button
            if (onBackTap != null)
              const SizedBox(width: 44), // Same width as back button + padding
          ],
        ),
      ],
    );
  }

  Widget _buildLogoRow() {
    // Get masthead logo path from theme (uses mastheadLogoPath, not logoPath)
    final mastheadLogoPath = ThemeService.isInitialized
        ? ThemeService.current.mastheadLogoPath
        : null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Masthead logo image (no logo text)
        if (mastheadLogoPath != null)
          _buildLogoImage(mastheadLogoPath)
        else
          _buildDefaultLogo(),
      ],
    );
  }

  Widget _buildLogoImage(String path) {
    if (path.endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        height: 64, // Doubled from 32
        width: 64,
      );
    }
    return Image.asset(
      path,
      height: 64, // Doubled from 32
      width: 64,
      fit: BoxFit.contain,
    );
  }

  Widget _buildLogoTextImage(String path) {
    if (path.endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        height: 18, // Reduced from 24
        fit: BoxFit.contain,
      );
    }
    return Image.asset(
      path,
      height: 18, // Reduced from 24
      fit: BoxFit.contain,
    );
  }

  Widget _buildDefaultLogo() {
    // Gold star logo placeholder
    return Container(
      width: 64, // Doubled from 32
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
        border: Border.all(
          color: AppColors.primaryDark,
          width: 2,
        ),
      ),
      child: const Icon(
        Icons.star,
        color: Colors.white,
        size: 28,
      ),
    );
  }

  Widget _buildActionsRow() {
    return Transform.translate(
      offset: const Offset(0, -10), // Move icons up by 10px
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Menu button (left) — 28×28 to match location & notification
          GestureDetector(
            onTap: onMenuTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: SizedBox(
                width: 30,
                height: 30,
                child: SvgPicture.asset(
                  BrandingAssets.headerMenu,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    AppColors.textOnDark,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),

          // Spacer
          const Spacer(),

          // Location button — same 28×28 box + fit as notification (mockup alignment)
          GestureDetector(
            onTap: onLocationTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: SizedBox(
                width: 30,
                height: 30,
                child: SvgPicture.asset(
                  BrandingAssets.headerLocation,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(
                    AppColors.textOnDark,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Notification button — same 28×28 box + fit (mockup alignment)
          GestureDetector(
            onTap: onNotificationTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: SvgPicture.asset(
                      BrandingAssets.headerNotification,
                      width: 28,
                      height: 28,
                      fit: BoxFit.contain,
                      colorFilter: ColorFilter.mode(
                        AppColors.textOnDark,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  // Badge — smaller so header stays balanced like mockup
                  if (notificationCount > 0)
                    Positioned(
                      right: -1,
                      top: -1,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          notificationCount > 9
                              ? '9+'
                              : notificationCount.toString(),
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal category navigation with scrollable horizontal list.
class CategoryNav extends StatelessWidget {
  const CategoryNav({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  final List<HeaderCategory> categories;
  final Function(HeaderCategory) onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 105,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: categories.map((category) {
          return Expanded(
            child: GestureDetector(
              onTap: () => onCategoryTap(category),
              child: CategoryItem(category: category),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Individual category item with icon and label.
class CategoryItem extends StatelessWidget {
  const CategoryItem({
    super.key,
    required this.category,
  });

  final HeaderCategory category;

  @override
  Widget build(BuildContext context) {
    // Check if this is an "Add" button (has Icons.add)
    final isAddButton = category.icon == Icons.add;

    return GestureDetector(
      onTap: category.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Icon container with optional "New" badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Rotate the box by 10 degrees
              Transform.rotate(
                angle: 10 * 3.14159 / 180, // Convert 10 degrees to radians
                child: Container(
                  width: 53,
                  height: 53,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: isAddButton
                        ? null // No solid border for add button
                        : Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                  ),
                  child: isAddButton
                      ? CustomPaint(
                          painter: DottedBorderPainter(
                            color: AppColors.primary.withValues(alpha: 0.5),
                            strokeWidth: 1.5,
                            gap: 4,
                            radius: 10,
                          ),
                        )
                      : null,
                ),
              ),
              // Content (icon) stays upright - no rotation
              SizedBox(
                width: 53,
                height: 53,
                child: Center(
                  child: _buildIcon(),
                ),
              ),
              // "New" badge
              if (category.isNew)
                Positioned(
                  top: -6,
                  left: -4,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'New',
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 32,
            child: Align(
              alignment: Alignment.topCenter,
              child: Text(
                category.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    // Try local SVG first
    if (category.svgPath != null) {
      return SvgPicture.asset(
        category.svgPath!,
        width: 32,
        height: 32,
        colorFilter: ColorFilter.mode(
          AppColors.primary,
          BlendMode.srcIn,
        ),
      );
    }
    // Try network SVG
    if (category.networkSvgUrl != null && category.networkSvgUrl!.isNotEmpty) {
      return SvgPicture.network(
        category.networkSvgUrl!,
        width: 32,
        height: 32,
        colorFilter: ColorFilter.mode(
          AppColors.primary,
          BlendMode.srcIn,
        ),
        placeholderBuilder: (context) => Icon(
          Icons.star_outline,
          color: AppColors.primary,
          size: 32,
        ),
      );
    }
    // For add button, use thinner icon
    final isAddButton = category.icon == Icons.add;
    return Icon(
      category.icon,
      color: AppColors.primary,
      size: 32,
      weight: isAddButton ? 300 : 400, // Thinner weight for add icon
    );
  }
}

/// Pre-configured category items commonly used in club apps.
class CommonCategories {
  CommonCategories._();

  static HeaderCategory sports({VoidCallback? onTap, bool isNew = false}) =>
      HeaderCategory(
        label: 'Sports',
        svgPath: AppAssets.iconSports,
        onTap: onTap,
        isNew: isNew,
      );

  static HeaderCategory dining({VoidCallback? onTap, bool isNew = false}) =>
      HeaderCategory(
        label: 'Dining',
        svgPath: AppAssets.iconDining,
        onTap: onTap,
        isNew: isNew,
      );

  static HeaderCategory bars({VoidCallback? onTap, bool isNew = false}) =>
      HeaderCategory(
        label: 'Bars',
        svgPath: AppAssets.iconBar,
        onTap: onTap,
        isNew: isNew,
      );

  static HeaderCategory events({VoidCallback? onTap, bool isNew = false}) =>
      HeaderCategory(
        label: 'Events',
        svgPath: AppAssets.iconEvents,
        onTap: onTap,
        isNew: isNew,
      );

  static HeaderCategory poker({VoidCallback? onTap, bool isNew = false}) =>
      HeaderCategory(
        label: 'Poker',
        svgPath: AppAssets.iconPoker,
        onTap: onTap,
        isNew: isNew,
      );

  static HeaderCategory add({VoidCallback? onTap}) => HeaderCategory(
        label: 'Add',
        icon: Icons.add,
        onTap: onTap,
      );

  /// Default categories for TwinStars style
  static List<HeaderCategory> twinStarsDefault({
    VoidCallback? onSports,
    VoidCallback? onDining,
    VoidCallback? onBars,
    VoidCallback? onEvents,
    VoidCallback? onPoker,
    VoidCallback? onAdd,
  }) =>
      [
        sports(onTap: onSports, isNew: true),
        dining(onTap: onDining),
        bars(onTap: onBars),
        add(onTap: onAdd),
        add(onTap: onAdd),
      ];
}

/// Custom painter for dotted border
class DottedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double radius;

  DottedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.gap,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(radius),
      ));

    // Create dotted effect
    final dashPath = _createDashedPath(path, gap, gap);
    canvas.drawPath(dashPath, paint);
  }

  Path _createDashedPath(Path source, double dashLength, double dashGap) {
    final path = Path();
    final metrics = source.computeMetrics();

    for (final metric in metrics) {
      double distance = 0.0;
      bool draw = true;

      while (distance < metric.length) {
        final length = draw ? dashLength : dashGap;
        final end = distance + length;

        if (end > metric.length) {
          if (draw) {
            path.addPath(
              metric.extractPath(distance, metric.length),
              Offset.zero,
            );
          }
          break;
        }

        if (draw) {
          path.addPath(
            metric.extractPath(distance, end),
            Offset.zero,
          );
        }

        distance = end;
        draw = !draw;
      }
    }

    return path;
  }

  @override
  bool shouldRepaint(DottedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.gap != gap ||
        oldDelegate.radius != radius;
  }
}
