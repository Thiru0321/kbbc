import 'package:flutter/material.dart';
import 'package:kbbc/app/presentation/common/widgets/base_scaffold.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// Demo screen to preview new UI components.
/// This screen is for development/testing purposes.
class NewUIDemoScreen extends StatefulWidget {
  const NewUIDemoScreen({super.key});

  @override
  State<NewUIDemoScreen> createState() => _NewUIDemoScreenState();
}

class _NewUIDemoScreenState extends State<NewUIDemoScreen> {
  int _currentIndex = 0;

  final List<String> _screenTitles = [
    'Home',
    "What's On",
    'Scanner',
    'MyWallet',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // App Header
            AppHeader(
              categories: CommonCategories.twinStarsDefault(
                onSports: () => _showSnackBar('Sports tapped'),
                onDining: () => _showSnackBar('Dining tapped'),
                onBars: () => _showSnackBar('Bars tapped'),
              ),
              onMenuTap: () => _showSnackBar('Menu tapped'),
            ),
            // Body content
            Expanded(child: _buildBody()),
          ],
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          onScannerTap: () {
            _showScannerDialog();
          },
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          // Hero Banner Carousel
          HeroBannerCarousel(
            items: _sampleBanners,
            height: 180,
            showCaption: true,
          ),

          const SizedBox(height: 20),

          // Member Services Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: MemberServicesCard(
              memberInfo: const MemberInfo(
                memberNumber: '12345678',
                memberName: 'John Smith',
                points: 2450,
                tierName: 'Gold',
                tierColor: '#D4A853',
              ),
              onTap: () => _showSnackBar('Member card tapped'),
              onQrTap: () => _showSnackBar('QR code tapped'),
            ),
          ),

          const SizedBox(height: 20),

          // Promo Banner Cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "What's On",
              style: AppTypography.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 260,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                SizedBox(
                  width: 280,
                  child: PromoBannerCard(
                    imageUrl: 'https://picsum.photos/400/300?random=10',
                    title: 'Christmas Celebration',
                    onTap: () => _showSnackBar('Christmas tapped'),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 280,
                  child: PromoBannerCard(
                    imageUrl: 'https://picsum.photos/400/300?random=11',
                    title: 'Win a Bali Trip',
                    subtitle: 'Visit Venue and Shop to Win',
                    onTap: () => _showSnackBar('Bali trip tapped'),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 280,
                  child: PromoBannerCard(
                    imageUrl: 'https://picsum.photos/400/300?random=12',
                    title: 'New Year Celebration',
                    subtitle: 'Unlimited drinks & food',
                    onTap: () => _showSnackBar('New Year tapped'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Theme Preview',
              style: AppTypography.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),

          // Theme colors section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildColorPalette(),
          ),

          const SizedBox(height: 24),

          // Buttons preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Buttons',
              style: AppTypography.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildButtonsPreview(),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // Sample banner data
  List<BannerItem> get _sampleBanners => [
        const BannerItem(
          imageUrl: 'https://picsum.photos/800/400?random=1',
          title: 'Weekend Special',
          subtitle: 'Get 2x points on all dining',
        ),
        const BannerItem(
          imageUrl: 'https://picsum.photos/800/400?random=2',
          title: 'Live Music Friday',
          subtitle: 'Join us for live entertainment',
        ),
        const BannerItem(
          imageUrl: 'https://picsum.photos/800/400?random=3',
          title: 'Members Draw',
          subtitle: 'Win up to \$10,000 this month',
        ),
      ];

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.home;
      case 1:
        return Icons.card_giftcard;
      case 2:
        return Icons.qr_code_scanner;
      case 3:
        return Icons.account_balance_wallet;
      case 4:
        return Icons.person;
      default:
        return Icons.home;
    }
  }

  Widget _buildColorPalette() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _colorSwatch('Primary', AppColors.primary),
        _colorSwatch('Background', AppColors.background),
        _colorSwatch('Surface', AppColors.surface),
        _colorSwatch('NavBar', AppColors.navBar),
        _colorSwatch('Text', AppColors.textPrimary),
        _colorSwatch('Accent', AppColors.accent),
      ],
    );
  }

  Widget _colorSwatch(String name, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.divider),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: AppTypography.labelSmall,
        ),
      ],
    );
  }

  Widget _buildTypographyPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Display Medium', style: AppTypography.displayMedium),
          const SizedBox(height: 8),
          Text('Headline Medium', style: AppTypography.headlineMedium),
          const SizedBox(height: 8),
          Text('Title Large', style: AppTypography.titleLarge),
          const SizedBox(height: 8),
          Text('Body Medium', style: AppTypography.bodyMedium),
          const SizedBox(height: 8),
          Text('Label Small', style: AppTypography.labelSmall),
        ],
      ),
    );
  }

  Widget _buildButtonsPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton(
            onPressed: () {},
            child: const Text('Elevated Button'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {},
            child: const Text('Outlined Button'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {},
            child: const Text('Text Button'),
          ),
        ],
      ),
    );
  }

  void _showScannerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('QR Scanner'),
        content: const Text('QR Scanner would open here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
