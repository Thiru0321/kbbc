import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/theme.dart';

/// Type of profile menu item
enum ProfileMenuItemType {
  /// Expandable item with content that shows/hides
  expandable,

  /// Navigable item that opens another screen
  navigable,
}

/// Action descriptors from the server quickData
class ProfileMenuAction {
  static const String gsl = 'GSL';
  static const String sendAppLink = 'SENDAPPLINK';
  static const String pinChange = 'PINCHANGE';
  static const String externalUrls = 'EXTERNALURLS';
  static const String contentRedirect = 'CONTENTREDIRECT';
  static const String external = 'EXTERNAL';
  static const String appBrowser = 'APPBROWSER';
  static const String rxInbox = 'RXINBOX';
  static const String join = 'JOIN';
  static const String tierInfo = 'TIERINFO';
  static const String marketingPref = 'MARKETINGPREF';
  static const String languagePref = 'LANGUAGEPREF';
  static const String membershipExpiry = 'MEMBERSHIPEXPIRY';
  static const String rxChat = 'RXCHAT';

  /// Normalize action descriptor (uppercase, no spaces)
  static String normalize(String action) {
    return action.toUpperCase().replaceAll(' ', '');
  }
}

/// Data model for a profile menu item
class ProfileMenuItemData {
  final String title;
  final String? iconAsset; // Local SVG path
  final IconData? iconData; // Fallback Flutter icon
  final String? iconUrl; // Network image URL (from PIU)
  final ProfileMenuItemType type;
  final String? actionDescriptor; // AD field from server
  final String? url; // U field from server
  final VoidCallback? onTap;
  final Widget? expandedContent;

  const ProfileMenuItemData({
    required this.title,
    this.iconAsset,
    this.iconData,
    this.iconUrl,
    this.type = ProfileMenuItemType.navigable,
    this.actionDescriptor,
    this.url,
    this.onTap,
    this.expandedContent,
  });

  /// Create from server quickData item
  factory ProfileMenuItemData.fromQuickData(
    Map<String, dynamic> data, {
    ProfileMenuItemType type = ProfileMenuItemType.navigable,
    VoidCallback? onTap,
    Widget? expandedContent,
  }) {
    String? imageUrl = data['PIU']?.toString();
    // Handle URL format with ^ separator
    if (imageUrl != null && imageUrl.contains('^')) {
      imageUrl = imageUrl.split('^').first;
    }

    return ProfileMenuItemData(
      title: data['T']?.toString() ?? '',
      iconUrl: imageUrl,
      actionDescriptor: data['AD']?.toString(),
      url: data['U']?.toString(),
      type: type,
      onTap: onTap,
      expandedContent: expandedContent,
    );
  }

  /// Get normalized action descriptor
  String get normalizedAction => actionDescriptor != null
      ? ProfileMenuAction.normalize(actionDescriptor!)
      : '';
}

/// A profile menu item widget matching the new UI design.
///
/// Features:
/// - Background color from theme (surfaceVariant)
/// - Text color from theme (textPrimary)
/// - Font family from theme
/// - Icon support: SVG, IconData, or Network Image
/// - Expandable or navigable variants
/// - Smooth expand/collapse animation
class ProfileMenuItem extends StatefulWidget {
  const ProfileMenuItem({
    super.key,
    required this.data,
    this.initiallyExpanded = false,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
  });

  /// Menu item data
  final ProfileMenuItemData data;

  /// Whether expandable items start expanded
  final bool initiallyExpanded;

  /// Override background color (defaults to theme surfaceVariant)
  final Color? backgroundColor;

  /// Override text color (defaults to theme textPrimary)
  final Color? textColor;

  /// Override icon color (defaults to theme textPrimary)
  final Color? iconColor;

  @override
  State<ProfileMenuItem> createState() => _ProfileMenuItemState();
}

class _ProfileMenuItemState extends State<ProfileMenuItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  late Animation<double> _rotationAnimation;
  bool _isExpanded = false;

  // Get colors from theme or overrides
  Color get _backgroundColor =>
      widget.backgroundColor ?? AppColors.surfaceVariant;
  Color get _textColor => widget.textColor ?? AppColors.textPrimary;
  Color get _iconColor => widget.iconColor ?? AppColors.textSecondary;
  Color get _chevronColor => AppColors.textSecondary;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;

    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );

    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5, // 180 degrees
    ).animate(_expandAnimation);

    if (_isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  void _handleTap() {
    if (widget.data.type == ProfileMenuItemType.expandable) {
      _toggleExpand();
    }
    widget.data.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main row (always visible)
          _buildMainRow(),

          // Expanded content (for expandable items)
          if (widget.data.type == ProfileMenuItemType.expandable &&
              widget.data.expandedContent != null)
            _buildExpandedContent(),
        ],
      ),
    );
  }

  Widget _buildMainRow() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              // Icon
              _buildIcon(),

              const SizedBox(width: 16),

              // Title
              Expanded(
                child: Text(
                  widget.data.title,
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _textColor,
                  ),
                ),
              ),

              // Chevron
              _buildChevron(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    const double iconSize = 28;

    // Priority 1: Network image URL (from server PIU)
    if (widget.data.iconUrl != null && widget.data.iconUrl!.isNotEmpty) {
      if (widget.data.iconUrl!.toLowerCase().endsWith('.svg')) {
        return SvgPicture.network(
          widget.data.iconUrl!,
          width: iconSize,
          height: iconSize,
          colorFilter: ColorFilter.mode(
            _iconColor,
            BlendMode.srcIn,
          ),
          placeholderBuilder: (context) => SvgPicture.asset(
            AppAssets.wtlcLogo,
            height: iconSize,
          ),
        );
      }

      return SizedBox(
        width: iconSize,
        height: iconSize,
        child: CachedNetworkImage(
            imageUrl: widget.data.iconUrl!,
            width: iconSize,
            height: iconSize,
            fit: BoxFit.contain,
            color: _iconColor,
            colorBlendMode: BlendMode.srcIn,
            placeholder: (_, __) => SvgPicture.asset(
                  AppAssets.wtlcLogo, height: iconSize,
                  // Icons.circle_outlined,
                  // size: iconSize,
                  // color: _iconColor.withValues(alpha: 0.3),
                ),
            errorWidget: (_, __, ___) => SvgPicture.asset(
                  AppAssets.wtlcLogo,
                  height: iconSize,
                  // color: _iconColor,
                )
            // Icon(
            //   Icons.circle_outlined,
            //   size: iconSize,
            //   color: _iconColor,
            // ),
            ),
      );
    }

    // Priority 2: Local SVG asset
    if (widget.data.iconAsset != null) {
      return SvgPicture.asset(
        widget.data.iconAsset!,
        width: iconSize,
        height: iconSize,
        colorFilter: ColorFilter.mode(
          _iconColor,
          BlendMode.srcIn,
        ),
      );
    }

    // Priority 3: Flutter IconData
    if (widget.data.iconData != null) {
      return Icon(
        widget.data.iconData,
        size: iconSize,
        color: _iconColor,
      );
    }

    // Fallback
    return SvgPicture.asset(
      AppAssets.wtlcLogo,
      height: iconSize,
    );
  }

  Widget _buildChevron() {
    if (widget.data.type == ProfileMenuItemType.expandable) {
      return RotationTransition(
        turns: _rotationAnimation,
        child: Icon(
          Icons.keyboard_arrow_down,
          size: 28,
          color: _chevronColor,
        ),
      );
    }

    // Navigable - right chevron
    return Icon(
      Icons.chevron_right,
      size: 28,
      color: _chevronColor,
    );
  }

  Widget _buildExpandedContent() {
    return SizeTransition(
      sizeFactor: _expandAnimation,
      axisAlignment: -1.0,
      child: Column(
        children: [
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.divider,
            indent: 16,
            endIndent: 16,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: widget.data.expandedContent!,
          ),
        ],
      ),
    );
  }
}

/// A list of profile menu items built from quickData
class ProfileMenuList extends StatelessWidget {
  const ProfileMenuList({
    super.key,
    required this.items,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
  });

  final List<ProfileMenuItemData> items;

  /// Override background color for all items
  final Color? backgroundColor;

  /// Override text color for all items
  final Color? textColor;

  /// Override icon color for all items
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map((item) => ProfileMenuItem(
                data: item,
                backgroundColor: backgroundColor,
                textColor: textColor,
                iconColor: iconColor,
              ))
          .toList(),
    );
  }

  /// Create ProfileMenuList from server quickData
  ///
  /// [quickData] - List of menu items from server
  /// [onItemTap] - Callback when an item is tapped, receives the item data
  /// [expandableActions] - List of action descriptors that should be expandable
  /// [expandedContentBuilder] - Builder for expanded content based on action
  factory ProfileMenuList.fromQuickData({
    required List<dynamic> quickData,
    required void Function(ProfileMenuItemData item) onItemTap,
    List<String> expandableActions = const [],
    Widget Function(ProfileMenuItemData item)? expandedContentBuilder,
    Color? backgroundColor,
    Color? textColor,
    Color? iconColor,
  }) {
    final items = quickData.map((data) {
      final itemData = ProfileMenuItemData.fromQuickData(
        data as Map<String, dynamic>,
      );

      final isExpandable = expandableActions.any(
        (action) =>
            ProfileMenuAction.normalize(action) == itemData.normalizedAction,
      );

      return ProfileMenuItemData(
        title: itemData.title,
        iconUrl: itemData.iconUrl,
        iconAsset: itemData.iconAsset,
        iconData: itemData.iconData,
        actionDescriptor: itemData.actionDescriptor,
        url: itemData.url,
        type: isExpandable
            ? ProfileMenuItemType.expandable
            : ProfileMenuItemType.navigable,
        onTap: () => onItemTap(itemData),
        expandedContent: isExpandable && expandedContentBuilder != null
            ? expandedContentBuilder(itemData)
            : null,
      );
    }).toList();

    return ProfileMenuList(
      items: items,
      backgroundColor: backgroundColor,
      textColor: textColor,
      iconColor: iconColor,
    );
  }
}

/// Icon mapping for common action descriptors
/// Maps server action descriptors to local SVG assets
class ProfileMenuIcons {
  static String? getIconForAction(String? actionDescriptor) {
    if (actionDescriptor == null) return null;

    final normalized = ProfileMenuAction.normalize(actionDescriptor);

    switch (normalized) {
      case 'PINCHANGE':
        return AppAssets.iconPinChange;
      case 'RXINBOX':
        return AppAssets.iconNotification;
      case 'SENDAPPLINK':
        return AppAssets.iconAppShare;
      case 'GSL':
        return AppAssets.iconPointCoin;
      case 'EXTERNALURLS':
      case 'EXTERNAL':
      case 'APPBROWSER':
        return AppAssets.iconWebPortal;
      default:
        return null;
    }
  }
}
