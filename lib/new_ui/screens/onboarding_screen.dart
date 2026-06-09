import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:wtlc/app_imports.dart';
import 'package:wtlc/custom-widget-tabs.widget.dart';
import 'package:wtlc/command_call.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import '../theme/theme.dart';

/// Onboarding page data model
class OnboardingPageData {
  final String title;
  final String subtitle;
  final String? centerImagePath;
  final bool showLogo;
  final List<OrbitingIconData> orbitingIcons;

  const OnboardingPageData({
    required this.title,
    this.subtitle = '',
    this.centerImagePath,
    this.showLogo = false,
    this.orbitingIcons = const [],
  });
}

/// Data for orbiting icons
class OrbitingIconData {
  final String imagePath;
  final double orbitRadius; // 0.0 to 1.0 (percentage of available space)
  final double startAngle; // Starting angle in radians
  final double size;
  final bool clockwise;
  final double speed; // Multiplier for animation speed

  const OrbitingIconData({
    required this.imagePath,
    this.orbitRadius = 0.5,
    this.startAngle = 0,
    this.size = 50,
    this.clockwise = true,
    this.speed = 1.0,
  });
}

/// New themed onboarding screen with animations
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  int _currentPage = 0;
  double _pageOffset = 0.0; // Track scroll position for fade effect
  late PageController _pageController;
  late AnimationController _orbitController;
  late AnimationController _floatController;
  late AnimationController _fadeController;

  bool _isReady = false;
  CommandCall cmd = CommandCall();

  // Default onboarding pages - can be made dynamic via theme/config
  static List<OnboardingPageData> get _pages => [
        OnboardingPageData(
          title: 'Everything You Love,\nIn One App',
          showLogo: true,
          orbitingIcons: [
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/common/Favourite.svg',
                orbitRadius: 0.85,
                startAngle: 0,
                size: 45,
                speed: 0.8),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/game-status/Game-reward.svg',
                orbitRadius: 0.85,
                startAngle: math.pi * 0.4,
                size: 50,
                speed: 0.8),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/payment/MyWallet.svg',
                orbitRadius: 0.85,
                startAngle: math.pi * 0.8,
                size: 48,
                speed: 0.8),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/game-status/Tickets.svg',
                orbitRadius: 0.85,
                startAngle: math.pi * 1.2,
                size: 45,
                speed: 0.8),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/notification/Notification.svg',
                orbitRadius: 0.85,
                startAngle: math.pi * 1.6,
                size: 40,
                speed: 0.8),
            // Inner orbit
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/common/Calendar.svg',
                orbitRadius: 0.55,
                startAngle: math.pi * 0.2,
                size: 38,
                clockwise: false,
                speed: 1.2),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/common/Mail.svg',
                orbitRadius: 0.55,
                startAngle: math.pi * 0.9,
                size: 40,
                clockwise: false,
                speed: 1.2),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/common/Share.svg',
                orbitRadius: 0.55,
                startAngle: math.pi * 1.5,
                size: 35,
                clockwise: false,
                speed: 1.2),
          ],
        ),
        OnboardingPageData(
          title: 'Fresh Brews',
          subtitle: 'Enjoy a great range of drinks,\nready whenever you are',
          centerImagePath: 'assets/new_ui/icons/onboarding/food&drink.svg',
          orbitingIcons: [
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/food-menu.svg',
                orbitRadius: 0.75,
                startAngle: 0,
                size: 45,
                speed: 0.6),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/food-noodles.svg',
                orbitRadius: 0.75,
                startAngle: math.pi * 0.66,
                size: 50,
                speed: 0.6),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/food-cake.svg',
                orbitRadius: 0.75,
                startAngle: math.pi * 1.33,
                size: 45,
                speed: 0.6),
          ],
        ),
        OnboardingPageData(
          title: 'Birthday Celebration',
          subtitle:
              'From meals to birthday treats, find\nsomething tasty for every moment.',
          centerImagePath: 'assets/new_ui/icons/onboarding/birthday-cake.svg',
          orbitingIcons: [
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/birthday-card.svg',
                orbitRadius: 0.7,
                startAngle: math.pi * 0.25,
                size: 45,
                speed: 0.5),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/birthday-drinks.svg',
                orbitRadius: 0.7,
                startAngle: math.pi * 1.0,
                size: 48,
                speed: 0.5),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/birthday-reward.svg',
                orbitRadius: 0.7,
                startAngle: math.pi * 1.6,
                size: 42,
                speed: 0.5),
          ],
        ),
        OnboardingPageData(
          title: 'Your Rewards',
          subtitle: 'Earn, track, and redeem your\nrewards with ease.',
          centerImagePath: 'assets/new_ui/icons/onboarding/rewards-game.svg',
          orbitingIcons: [
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/rewards-game2.svg',
                orbitRadius: 0.65,
                startAngle: 0,
                size: 50,
                speed: 0.7),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/rewards-ticket1.svg',
                orbitRadius: 0.65,
                startAngle: math.pi * 0.66,
                size: 48,
                speed: 0.7),
            OrbitingIconData(
                imagePath: 'assets/new_ui/icons/onboarding/rewards-ticket2.svg',
                orbitRadius: 0.65,
                startAngle: math.pi * 1.33,
                size: 45,
                speed: 0.7),
          ],
        ),
      ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    // Listen to page scroll for fade effect
    _pageController.addListener(_onPageScroll);

    // Orbit animation - continuous rotation
    _orbitController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    // Float animation - subtle up/down movement
    _floatController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    // Fade animation for page transitions
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..forward();

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Remove splash screen after delay
    await Future.delayed(const Duration(seconds: 2));
    FlutterNativeSplash.remove();

    // Initialize app data
    await _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    bool isInternetConnected = await RXCommon.isInternetConnected();

    if (!isInternetConnected) {
      if (!mounted) return;
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      await PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
      return;
    }

    bool launch802 = await Common.getPreferenceBool('Launch802');

    if (!launch802) {
      await Common.setPreferenceBool('Launch802', true);
      bool isSuccess = await RXP2AppSpecific.invokeDeviceConfig();

      if (isSuccess) {
        await Common.setPreferenceBool('initialCalls', true);
        CommandCall a = CommandCall();
        await a.getDeviceAppFeature();
        await _fetchInitialItems();
      }
    } else {
      await _fetchInitialItems();
    }

    if (mounted) {
      setState(() => _isReady = true);
    }
  }

  Future<void> _fetchInitialItems() async {
    if (!mounted) return;

    bool isRegistered = await Common.userInfoTable.isRegistered();
    if (isRegistered) {
      context.read<ItemBloc>().add(ItemFetched(
            ITEM_MYOFFERS,
            await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString(),
          ));
    }

    // Fetch other initial items in background
    final itemTypes = [
      ITEM_MASTER,
      ITEM_QUICKVIEWS,
      ITEM_GIFTSHOP,
      ITEM_INTERESTS,
      ITEM_MOREMENU,
      ITEM_PROMOTION,
      ITEM_FACILITIES12,
    ];

    for (final itemType in itemTypes) {
      if (!mounted) return;
      final items = await Common.itemCompTable.getItemCompDataforItemType(
        Constant.systemID,
        Item.getItemText(itemType),
      );
      if (items.isEmpty) {
        context.read<ItemBloc>().add(ItemFetched(
              itemType,
              await cmd.getItemRequestData(),
            ));
      }
    }

    await Common.setPreferenceBool('updateRecordfinal', true);
    await Common.removePreference('initialCalls');
  }

  void _onPageScroll() {
    if (_pageController.hasClients && _pageController.page != null) {
      setState(() {
        _pageOffset = _pageController.page!;
      });
    }
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    _orbitController.dispose();
    _floatController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _navigateToApp({bool isGuest = false}) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => CustomWidgetExample(
          menuScreenContext: context,
          initIndex: 0,
          isGuest: isGuest,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Page content
            PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
                _fadeController.reset();
                _fadeController.forward();
              },
              itemBuilder: (context, index) {
                return _buildPage(_pages[index], index);
              },
            ),

            // Try as Guest button (top right)
            Positioned(
              top: 16,
              right: 20,
              child: _buildTryAsGuestButton(),
            ),

            // Bottom section (indicators + button)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPageData page, int index) {
    final screenSize = MediaQuery.of(context).size;
    final centerY = screenSize.height * 0.35;

    // Calculate distance from center
    final double distanceFromCenter = (_pageOffset - index).abs();

    // The "target" page (where we're scrolling to) is the one closest to pageOffset when rounded
    final int targetPage = _pageOffset.round();
    final bool isIncoming = (index == targetPage);

    double pageVisibility;
    if (isIncoming) {
      // Incoming/target page: always at 100% opacity
      pageVisibility = 1.0;
    } else {
      // Outgoing page: accelerated fade after 50%
      if (distanceFromCenter <= 0.5) {
        pageVisibility = 1.0 - distanceFromCenter;
      } else {
        // After 50%, fade out faster (reaches 0 at 75% distance)
        pageVisibility = 0.5 - (distanceFromCenter - 0.5) * 2;
      }
    }
    pageVisibility = pageVisibility.clamp(0.0, 1.0);

    return Stack(
      children: [
        // Gold rings background - fade based on page visibility
        Opacity(
          opacity: pageVisibility,
          child: _buildGoldRings(centerY),
        ),

        // Orbiting icons - fade based on page visibility
        ...page.orbitingIcons
            .map((icon) => _buildOrbitingIcon(icon, centerY, pageVisibility)),

        // Center content
        Positioned(
          left: 0,
          right: 0,
          top: centerY - 60,
          child: Opacity(
            opacity: pageVisibility,
            child: FadeTransition(
              opacity: _fadeController,
              child: _buildCenterContent(page),
            ),
          ),
        ),

        // Title and subtitle
        Positioned(
          left: 24,
          right: 24,
          top: centerY + 180,
          child: FadeTransition(
            opacity: _fadeController,
            child: Column(
              children: [
                Text(
                  page.title,
                  textAlign: TextAlign.center,
                  style: AppTypography.displayMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                if (page.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    page.subtitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGoldRings(double centerY) {
    return AnimatedBuilder(
      animation: _orbitController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _GoldRingsPainter(
            centerY: centerY,
            animationValue: _orbitController.value,
            ringColor: AppColors.primary.withValues(alpha: 0.3),
          ),
        );
      },
    );
  }

  Widget _buildOrbitingIcon(
      OrbitingIconData icon, double centerY, double pageVisibility) {
    return AnimatedBuilder(
      animation: Listenable.merge([_orbitController, _floatController]),
      builder: (context, child) {
        final screenWidth = MediaQuery.of(context).size.width;
        final maxRadius = screenWidth * 0.45;
        final radius = maxRadius * icon.orbitRadius;

        // Calculate position based on orbit
        final angle = icon.startAngle +
            (_orbitController.value *
                2 *
                math.pi *
                icon.speed *
                (icon.clockwise ? 1 : -1));
        final x = screenWidth / 2 + radius * math.cos(angle) - icon.size / 2;
        final y = centerY + radius * math.sin(angle) - icon.size / 2;

        // Add subtle floating effect
        final floatOffset = math.sin(_floatController.value * math.pi) * 5;

        return Positioned(
          left: x,
          top: y + floatOffset,
          child: Opacity(
            opacity: 0.9 * pageVisibility, // Fade based on page visibility
            child: _buildIcon(icon.imagePath, icon.size),
          ),
        );
      },
    );
  }

  Widget _buildIcon(String path, double size) {
    if (path.endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: size,
        height: size,
        // Apply primary color to make icons visible on dark background
        colorFilter: ColorFilter.mode(
          AppColors.primary,
          BlendMode.srcIn,
        ),
      );
    }
    return Image.asset(
      path,
      width: size,
      height: size,
      errorBuilder: (_, __, ___) => Icon(
        Icons.star_border,
        size: size,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildCenterContent(OnboardingPageData page) {
    if (page.showLogo) {
      return _buildClubLogo();
    }

    if (page.centerImagePath != null) {
      return Center(
        child: AnimatedBuilder(
          animation: _floatController,
          builder: (context, child) {
            final scale = 1.0 + (_floatController.value * 0.05);
            return Transform.scale(
              scale: scale,
              child: _buildIcon(page.centerImagePath!, 120),
            );
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildClubLogo() {
    // Use masthead logo path from theme (white logo for dark backgrounds)
    final logoPath =
        AppColors.mastheadLogoPath ?? 'assets/common/wtlc_white_logo.svg';

    return Center(
      child: AnimatedBuilder(
        animation: _floatController,
        builder: (context, child) {
          final scale = 1.0 + (_floatController.value * 0.03);
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 120,
              height: 120,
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
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(
                    20), // Add padding so logo fits within circle
                child: Center(
                  child: SvgPicture.asset(
                    logoPath,
                    fit: BoxFit
                        .contain, // Contain instead of cover to show full logo
                    placeholderBuilder: (_) => _buildDefaultLogo(),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDefaultLogo() {
    return Icon(
      Icons.star,
      size: 60,
      color: AppColors.textOnPrimary,
    );
  }

  Widget _buildTryAsGuestButton() {
    return GestureDetector(
      onTap: _isReady ? () => _navigateToApp(isGuest: true) : null,
      child: AnimatedOpacity(
        opacity: _isReady ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 300),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Text(
            'Try as Guest',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    final isLastPage = _currentPage == _pages.length - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Page indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (index) {
              final isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 32 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : AppColors.divider,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),

          const SizedBox(height: 32),

          // Get Started button (only on last page or always visible)
          if (isLastPage || _currentPage > 0)
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isReady ? () => _navigateToApp() : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.textPrimary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.textTertiary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Get Started',
                  style: AppTypography.titleMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Custom painter for gold rings
class _GoldRingsPainter extends CustomPainter {
  final double centerY;
  final double animationValue;
  final Color ringColor;

  _GoldRingsPainter({
    required this.centerY,
    required this.animationValue,
    required this.ringColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, centerY);
    final paint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Draw multiple rings with different radii
    final radii = [
      size.width * 0.35,
      size.width * 0.55,
      size.width * 0.75,
    ];

    for (var i = 0; i < radii.length; i++) {
      final radius = radii[i];
      // Slight rotation animation for each ring
      final rotation = animationValue * 2 * math.pi * (i.isEven ? 0.1 : -0.1);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(rotation);
      canvas.translate(-center.dx, -center.dy);

      // Draw partial arcs for visual interest
      final startAngle = math.pi * 0.1 * i;
      final sweepAngle = math.pi * 1.8;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _GoldRingsPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
