import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rxp2_common/rxcommon.dart';

import '../../../app/constant/constant.dart';
import '../../../common/rxp2appspecific.dart';
import '../../theme/theme.dart';

/// Data model for member profile information.
class MemberProfileInfo {
  final String name;
  final String? email;
  final String? phone;
  final String? photoUrl;
  final String? memberId;
  final String? tierLevel;
  final String? validUntil;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final String? emailOptIn;
  final String? smsOptIn;

  const MemberProfileInfo({
    required this.name,
    this.email,
    this.phone,
    this.photoUrl,
    this.memberId,
    this.tierLevel,
    this.validUntil,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.emailOptIn,
    this.smsOptIn,
  });

  /// Create empty profile
  const MemberProfileInfo.empty() : this(name: '');

  /// Check if this is a guest (not full member)
  bool get isGuest => tierLevel?.toUpperCase() == 'GUEST';

  /// Create from database records
  static Future<MemberProfileInfo> fromDatabase() async {
    try {
      final res = await Common.userInfoTable.getUserInfoData();
      if (res.isEmpty) return const MemberProfileInfo.empty();

      final user = res.first;
      final storagePath = await Common.deviceConfigTable.getStoragePath();

      // Build photo URL
      String? photoUrl;
      if (user.memberPhotoPath != null && user.memberPhotoPath!.isNotEmpty) {
        photoUrl = '$storagePath${Constant.systemID}/${user.memberPhotoPath}';
      }

      // Format phone number
      String? formattedPhone;
      if (user.mobilePhone != null && user.mobilePhone!.isNotEmpty) {
        formattedPhone =
            RXP2AppSpecific.handleMobileNoFormat(user.mobilePhone!);
      }

      // Decode email
      String? decodedEmail;
      if (user.email != null && user.email!.isNotEmpty) {
        final mail = RXP2AppSpecific.checkInput(user.email!);
        decodedEmail = Uri.decodeComponent(mail);
      }

      // Check tier level option
      final isTierEnabled = await RXP2AppSpecific.isTierLevelOptionEnabled();

      // Determine verification status (using opt-in status as proxy)
      final emailVerified = user.emailOptInOutStatus == '1';
      final phoneVerified = user.sMSOptInOutStatus == '1';

      return MemberProfileInfo(
        name: '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim(),
        email: decodedEmail,
        phone: formattedPhone,
        photoUrl: photoUrl,
        memberId: user.memberID,
        tierLevel: isTierEnabled ? user.tierLevel : null,
        isEmailVerified: emailVerified,
        isPhoneVerified: phoneVerified,
        emailOptIn: user.emailOptInOutStatus,
        smsOptIn: user.sMSOptInOutStatus,
      );
    } catch (e) {
      debugPrint('MemberProfileInfo.fromDatabase error: $e');
      return const MemberProfileInfo.empty();
    }
  }
}

/// Membership info card with new design - DYNAMIC version.
///
/// Features:
/// - Dark gray header with club logo (positioned right)
/// - Profile photo on LEFT overlapping header/body
/// - Member name, email, phone with verification status
/// - Edit profile button
/// - Auto-refreshes data periodically
class MembershipInfoCard extends StatefulWidget {
  const MembershipInfoCard({
    super.key,
    this.onEditTap,
    this.logoAsset,
    this.refreshNotifier,
    this.overrideEmail,
    this.overridePhone,
    this.defaultProfileAsset = 'assets/profile/default_profile.png',
    this.refreshInterval = const Duration(seconds: 10),
  });

  /// Callback when edit button is tapped
  final VoidCallback? onEditTap;

  /// Logo asset path (PNG or SVG) - if null, uses theme logoTextPath
  final String? logoAsset;

  /// Default profile image asset path
  final String defaultProfileAsset;

  /// How often to refresh data
  final Duration refreshInterval;

  final ValueNotifier<int>? refreshNotifier;
  final String? overrideEmail;
  final String? overridePhone;

  @override
  State<MembershipInfoCard> createState() => _MembershipInfoCardState();
}

class _MembershipInfoCardState extends State<MembershipInfoCard> {
  late StreamController<MemberProfileInfo> _dataStreamController;
  Timer? _dataTimer;

  // Layout constants - compact design
  static const double _headerHeight = 70.0;
  static const double _photoSize = 70.0;
  static const double _photoBorderWidth = 3.0;
  static const double _photoLeftOffset = 16.0;
  static const double _photoTopOffset = 35.0;
  static const double _cardBorderRadius = 16.0;
  static const double _headerBorderRadius = 12.0;
  static const double _cardPadding = 8.0; // Reduced padding
  static const double _buttonHeight = 44.0;
  static const double _buttonBorderRadius = 10.0;

  // Colors matching the design - using theme colors
  Color get _headerColor =>
      AppColors.primaryDark; // Primary dark color for header/button
  Color get _cardBackgroundColor => AppColors.cardBackground; // From theme

  @override
  void initState() {
    super.initState();
    _dataStreamController = StreamController<MemberProfileInfo>.broadcast();

    // Initial load
    _loadData();

    // Periodic refresh
    _dataTimer = Timer.periodic(widget.refreshInterval, (_) => _loadData());
    widget.refreshNotifier?.addListener(_loadData);
  }

  Future<void> _loadData() async {
    // Skip DB reload if parent is providing override values
    if (widget.overrideEmail != null || widget.overridePhone != null) return;

    try {
      final data = await MemberProfileInfo.fromDatabase();
      if (!_dataStreamController.isClosed) {
        _dataStreamController.add(data);
      }
    } catch (e) {
      debugPrint('MembershipInfoCard._loadData error: $e');
    }
  }

  @override
  void dispose() {
    _dataTimer?.cancel();
    widget.refreshNotifier?.removeListener(_loadData);
    if (!_dataStreamController.isClosed) {
      _dataStreamController.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MemberProfileInfo>(
      stream: _dataStreamController.stream,
      builder: (context, snapshot) {
        final memberInfo = snapshot.data ?? const MemberProfileInfo.empty();

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: EdgeInsets.all(_cardPadding), // Inner padding like HTML
          decoration: BoxDecoration(
            color: _cardBackgroundColor,
            borderRadius: BorderRadius.circular(_cardBorderRadius),
            // No gold border - clean white card
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadow.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with logo + profile photo overlay (on LEFT)
              _buildHeaderWithPhoto(context, memberInfo),

              // Body content
              _buildBody(context, memberInfo),

              // Edit profile button - only when onEditTap is set (DAF UpdateProfile enabled)
              if (widget.onEditTap != null) _buildEditButton(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderWithPhoto(
      BuildContext context, MemberProfileInfo memberInfo) {
    // Calculate body padding to account for photo overlap
    final photoOverlap = _photoSize - (_headerHeight - _photoTopOffset);

    return SizedBox(
      height: _headerHeight + photoOverlap / 2 + 8, // Extra space for badge
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Dark gray header background with logo - FULLY rounded rectangle
          Container(
            height: _headerHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _headerColor,
              borderRadius:
                  BorderRadius.circular(_headerBorderRadius), // Fully rounded
            ),
            child: _buildLogo(),
          ),

          // Profile photo (positioned on LEFT to overlap)
          Positioned(
            top: _photoTopOffset,
            left: _photoLeftOffset - _cardPadding, // Adjust for card padding
            child: _buildProfilePhoto(memberInfo),
          ),

          // Membership number badge/pill (positioned on RIGHT, below header)
          if (memberInfo.memberId != null && memberInfo.memberId!.isNotEmpty)
            Positioned(
              top: _headerHeight - 16, // Overlap with header bottom
              right: 8,
              child: _buildMembershipBadge(memberInfo.memberId!),
            ),
        ],
      ),
    );
  }

  Widget _buildMembershipBadge(String memberId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.highlight, // Light cream/beige background
        borderRadius: BorderRadius.circular(20), // Pill shape
        border: Border.all(
          color: AppColors.primaryDark.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        '#$memberId',
        style: AppTypography.titleMedium.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildLogo() {
    // Get member card logo from theme (uses memberCardLogoPath for white logo on dark header)
    final memberCardLogoPath = widget.logoAsset ??
        (ThemeService.isInitialized
            ? ThemeService.current.memberCardLogoPath
            : null) ??
        'assets/common/wtlc_white_logo.svg'; // Fallback to white logo

    // Always show the logo (removed conditional, no logo text)
    return Center(
      child: _buildLogoImage(memberCardLogoPath, size: 52), // Doubled from 26
    );
  }

  Widget _buildLogoImage(String path, {double? size, double? height}) {
    final isSvg = path.toLowerCase().endsWith('.svg');

    if (isSvg) {
      return SvgPicture.asset(
        path,
        width: size,
        height: height ?? size,
        fit: BoxFit.contain,
      );
    } else {
      return Image.asset(
        path,
        width: size,
        height: height ?? size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
  }

  Widget _buildProfilePhoto(MemberProfileInfo memberInfo) {
    return Container(
      width: _photoSize,
      height: _photoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // No gold border - clean photo circle
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: memberInfo.photoUrl != null && memberInfo.photoUrl!.isNotEmpty
            ? CachedNetworkImage(
                key: ValueKey(memberInfo.photoUrl),
                imageUrl: memberInfo.photoUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _buildDefaultPhoto(),
                errorWidget: (_, __, ___) => _buildDefaultPhoto(),
              )
            : _buildDefaultPhoto(),
      ),
    );
  }

  Widget _buildDefaultPhoto() {
    return Container(
      color: const Color(0xFFBDBDBD), // Gray background for default
      child: Icon(
        Icons.person,
        size: 32,
        color: const Color(0xFF757575),
      ),
    );
  }

  Widget _buildBody(BuildContext context, MemberProfileInfo memberInfo) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Member name
          Text(
            memberInfo.name.isNotEmpty ? memberInfo.name : 'Member',
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 12),

          // Email row - ALWAYS show
          _buildInfoRow(
            icon: AppAssets.iconMail,
            value: widget.overrideEmail ?? memberInfo.email ?? '',
            placeholder: 'email@example.com',
            isVerified: memberInfo.isEmailVerified,
          ),

          const SizedBox(height: 8),

          // Phone row - ALWAYS show
          _buildInfoRow(
            icon: AppAssets.iconMobile,
            value: widget.overridePhone ?? memberInfo.phone ?? '',
            placeholder: '+00 00000000',
            isVerified: memberInfo.isPhoneVerified,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required String icon,
    required String value,
    required String placeholder,
    required bool isVerified,
  }) {
    final displayValue = value.isNotEmpty ? value : placeholder;
    final hasValue = value.isNotEmpty;

    return Row(
      children: [
        // Icon
        SvgPicture.asset(
          icon,
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(
            AppColors.textPrimary,
            BlendMode.srcIn,
          ),
        ),

        const SizedBox(width: 10),

        // Value
        Expanded(
          child: Text(
            displayValue,
            style: AppTypography.bodyMedium.copyWith(
              color: hasValue ? AppColors.textPrimary : AppColors.textTertiary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        const SizedBox(width: 6),

        // Verification checkmark - only show if has value and verified
        if (hasValue && isVerified)
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              size: 14,
              color: Colors.white,
            ),
          ),
      ],
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return GestureDetector(
      onTap: widget.onEditTap,
      child: Container(
        height: _buttonHeight,
        decoration: BoxDecoration(
          color: _headerColor, // Primary dark color for button (same as header)
          borderRadius: BorderRadius.circular(_buttonBorderRadius),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Edit Profile Details',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textOnPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right,
              color: AppColors.textOnPrimary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// Static version of MembershipInfoCard for when you already have the data.
class MembershipInfoCardStatic extends StatelessWidget {
  const MembershipInfoCardStatic({
    super.key,
    required this.memberInfo,
    this.onEditTap,
    this.logoAsset,
    this.defaultProfileAsset = 'assets/profile/default_profile.png',
  });

  final MemberProfileInfo memberInfo;
  final VoidCallback? onEditTap;
  final String? logoAsset;
  final String defaultProfileAsset;

  // Layout constants - compact design (matching dynamic version)
  static const double _headerHeight = 70.0;
  static const double _photoSize = 70.0;
  static const double _photoBorderWidth = 3.0;
  static const double _photoLeftOffset = 16.0;
  static const double _photoTopOffset = 35.0;
  static const double _cardBorderRadius = 16.0;
  static const double _headerBorderRadius = 12.0;
  static const double _cardPadding = 8.0; // Reduced padding
  static const double _buttonHeight = 44.0;
  static const double _buttonBorderRadius = 10.0;

  Color get _headerColor =>
      AppColors.primaryDark; // Primary dark color for header/button
  Color get _cardBackgroundColor => AppColors.cardBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(_cardPadding),
      decoration: BoxDecoration(
        color: _cardBackgroundColor,
        borderRadius: BorderRadius.circular(_cardBorderRadius),
        // No gold border - clean white card
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeaderWithPhoto(context),
          _buildBody(context),
          // Edit button only when onEditTap is set (DAF UpdateProfile enabled)
          if (onEditTap != null) _buildEditButton(context),
        ],
      ),
    );
  }

  Widget _buildHeaderWithPhoto(BuildContext context) {
    final photoOverlap = _photoSize - (_headerHeight - _photoTopOffset);

    return SizedBox(
      height: _headerHeight + photoOverlap / 2 + 8, // Extra space for badge
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: _headerHeight,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _headerColor,
              borderRadius: BorderRadius.circular(_headerBorderRadius),
            ),
            child: _buildLogo(),
          ),
          Positioned(
            top: _photoTopOffset,
            left: _photoLeftOffset - _cardPadding,
            child: _buildProfilePhoto(),
          ),
          // Membership number badge/pill (positioned on RIGHT, below header)
          if (memberInfo.memberId != null && memberInfo.memberId!.isNotEmpty)
            Positioned(
              top: _headerHeight - 16, // Overlap with header bottom
              right: 8,
              child: _buildMembershipBadge(memberInfo.memberId!),
            ),
        ],
      ),
    );
  }

  Widget _buildMembershipBadge(String memberId) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.highlight, // Light cream/beige background
        borderRadius: BorderRadius.circular(20), // Pill shape
        border: Border.all(
          color: AppColors.primaryDark.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        '#$memberId',
        style: AppTypography.titleMedium.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildLogo() {
    // Get member card logo from theme (uses memberCardLogoPath, not logoPath)
    final memberCardLogoPath = logoAsset ??
        (ThemeService.isInitialized
            ? ThemeService.current.memberCardLogoPath
            : null) ??
        'assets/common/wtlc_logo.svg'; // Fallback to regular logo
    final systemName = ThemeService.isInitialized
        ? ThemeService.current.systemName
        : 'Club App';

    // Always show the logo (removed null check)
    return Center(
      child: _buildLogoImage(memberCardLogoPath, size: 52), // Doubled from 26
    );
  }

  Widget _buildLogoImage(String path, {double? size, double? height}) {
    final isSvg = path.toLowerCase().endsWith('.svg');

    if (isSvg) {
      return SvgPicture.asset(
        path,
        width: size,
        height: height ?? size,
        fit: BoxFit.contain,
      );
    } else {
      return Image.asset(
        path,
        width: size,
        height: height ?? size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
  }

  Widget _buildProfilePhoto() {
    return Container(
      width: _photoSize,
      height: _photoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // No gold border - clean photo circle
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: memberInfo.photoUrl != null && memberInfo.photoUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: memberInfo.photoUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _buildDefaultPhoto(),
                errorWidget: (_, __, ___) => _buildDefaultPhoto(),
              )
            : _buildDefaultPhoto(),
      ),
    );
  }

  Widget _buildDefaultPhoto() {
    return Container(
      color: const Color(0xFFBDBDBD),
      child: Icon(Icons.person, size: 32, color: const Color(0xFF757575)),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            memberInfo.name.isNotEmpty ? memberInfo.name : 'Member',
            style: AppTypography.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            icon: AppAssets.iconMail,
            value: memberInfo.email ?? '',
            placeholder: 'email@example.com',
            isVerified: memberInfo.isEmailVerified,
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            icon: AppAssets.iconMobile,
            value: memberInfo.phone ?? '',
            placeholder: '+00 00000000',
            isVerified: memberInfo.isPhoneVerified,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required String icon,
    required String value,
    required String placeholder,
    required bool isVerified,
  }) {
    final displayValue = value.isNotEmpty ? value : placeholder;
    final hasValue = value.isNotEmpty;

    return Row(
      children: [
        SvgPicture.asset(icon,
            width: 20,
            height: 20,
            colorFilter:
                ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(displayValue,
              style: AppTypography.bodyMedium.copyWith(
                  color: hasValue
                      ? AppColors.textPrimary
                      : AppColors.textTertiary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 6),
        if (hasValue && isVerified)
          Container(
            width: 20,
            height: 20,
            decoration:
                BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
            child: const Icon(Icons.check, size: 14, color: Colors.white),
          ),
      ],
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return GestureDetector(
      onTap: onEditTap,
      child: Container(
        height: _buttonHeight,
        decoration: BoxDecoration(
          color: _headerColor, // Primary dark color for button (same as header)
          borderRadius: BorderRadius.circular(_buttonBorderRadius),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Edit Profile Details',
                style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.w600)),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right, color: AppColors.textOnPrimary, size: 20),
          ],
        ),
      ),
    );
  }
}
