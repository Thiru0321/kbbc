import 'package:flutter/services.dart';
import 'package:kbbc/app_imports.dart';

import '../../app/constant/deviceappfeatures.dart';
import '../../command_call.dart';
import '../theme/theme.dart';
import '../widgets/header/app_header.dart';

/// Edit Profile Screen - Full page form for editing user profile
///
/// Based on TwinStars design with:
/// - Header with back button and title
/// - Member ID and Valid Till (read-only)
/// - Email and Mobile fields (editable)
/// - Communication preferences toggles
/// - Update button at bottom
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.memberId,
    required this.validTill,
    required this.email,
    required this.mobile,
    required this.emailOptIn,
    required this.smsOptIn,
  });

  final String memberId;
  final String validTill;
  final String email;
  final String mobile;
  final String emailOptIn;
  final String smsOptIn;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _emailController;
  late TextEditingController _mobileController;

  // Communication preferences
  bool _promotionalSms = false;
  bool _promotionalEmail = false;
  bool _gamingSms = false;
  bool _gamingEmail = false;

  // Initial values for comparison
  bool _initialPromotionalSms = false;
  bool _initialPromotionalEmail = false;

  @override
  void initState() {
    super.initState();

    // Guard: if UpdateProfile DAF is disabled, pop so edit is only allowed when DAF is enabled
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _checkProfileUpdateAllowed());

    // Initialize controllers
    String decodedEmail =
        Uri.decodeComponent(RXP2AppSpecific.checkInput(widget.email));
    _emailController = TextEditingController(text: decodedEmail);
    _mobileController = TextEditingController(
        text: widget.mobile.isEmpty ? '04' : widget.mobile);
    // Place cursor after "04" when field is focused
    _mobileController.selection = TextSelection.collapsed(
      offset: widget.mobile.isEmpty ? 2 : widget.mobile.length,
    );

    // Initialize toggle states
    _promotionalSms = widget.smsOptIn.toString().contains('IN');
    _promotionalEmail = widget.emailOptIn.toString().contains('IN');
    _initialPromotionalSms = _promotionalSms;
    _initialPromotionalEmail = _promotionalEmail;

    // Save initial states
    _saveInitialStates();
  }

  Future<void> _checkProfileUpdateAllowed() async {
    final allowed = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_UPDATEPROFILE);
    if (!mounted) return;
    if (!allowed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Edit profile is not available.')),
        );
        safePop(context);
      }
    }
  }

  Future<void> _saveInitialStates() async {
    await Common.setPreferenceBool('isSwitched1', _promotionalSms);
    await Common.setPreferenceBool('isSwitched2', _promotionalEmail);
    await Common.setPreferenceBool('switch1', _promotionalSms);
    await Common.setPreferenceBool('switch2', _promotionalEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate bottom padding to clear navbar
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final navBarClearance = 150.0; // Extra clearance for easy scrolling

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          // Absorb system back completely
          // Do nothing here
        }
      },
      child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              // Header
              // _buildHeader(context),
              AppHeader(
                isInnerPage: true,
                title: 'Edit Profile',
                onBackTap: () => _handleBack(context),
                skipSafeArea: true,
              ),

              // Dashed divider
              _buildDashedDivider(),

              // Form content with Update button inside scroll
              Expanded(
                child: GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  behavior: HitTestBehavior.opaque,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Read-only fields row
                        Row(
                          children: [
                            Expanded(
                              child: _buildReadOnlyField(
                                label: 'Member ID',
                                value: widget.memberId,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildReadOnlyField(
                                label: 'Valid Till',
                                value: widget.validTill,
                                showCalendarIcon: true,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Email field
                        _buildEditableField(
                          label: 'Email',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          isRequired: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => FocusScope.of(context).unfocus(),
                        ),

                        const SizedBox(height: 14),

                        // Mobile field
                        _buildEditableField(
                          label: 'Mobile Number',
                          controller: _mobileController,
                          keyboardType: TextInputType.phone,
                          isRequired: true,
                          maxLength: 10,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          onChanged: _handleMobileChange,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => FocusScope.of(context).unfocus(),
                          onTap: () {
                            // Keep cursor after "04" when field is focused
                            _mobileController.selection =
                                TextSelection.collapsed(
                              offset: _mobileController.text.length,
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // Communication preferences
                        _buildCommunicationPreferences(),

                        const SizedBox(height: 24),

                        // Update button inside scroll area
                        _buildUpdateButton(context),

                        // Extra padding to clear navbar and allow easy scrolling
                        SizedBox(height: navBarClearance + bottomPadding),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: Icon(
              Icons.chevron_left,
              size: 32,
              color: AppColors.textPrimary,
            ),
            onPressed: () => _handleBack(context),
          ),

          // Title
          Expanded(
            child: Center(
              child: Text(
                'Edit Profile',
                style: AppTypography.headlineMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),

          // Spacer for balance
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildDashedDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dashWidth = 8.0;
          final dashSpace = 4.0;
          final dashCount =
              (constraints.maxWidth / (dashWidth + dashSpace)).floor();

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(dashCount, (index) {
              return Container(
                width: dashWidth,
                height: 1,
                color: AppColors.divider,
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    bool showCalendarIcon = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimary, // Regular text color for labels
            fontSize: 13,
            fontWeight: FontWeight.w500, // Medium weight for visibility
          ),
        ),
        // const SizedBox(height: 6),
        Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            // decoration: BoxDecoration(
            // color: AppColors.surfaceVariant,
            // borderRadius: BorderRadius.circular(10),
            // border: Border.all(color: AppColors.divider),
            // ),
            child: Text(
              value.isEmpty ? '-' : value,
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              // style: AppTypography.bodyLarge.copyWith(
              //   color: AppColors.textPrimary,
              //   fontSize: 16,
              // ),
            )
            // child: Row(
            //   children: [
            //     Expanded(
            //       child: Text(
            //         value.isEmpty ? '-' : value,
            //         style: AppTypography.bodyLarge.copyWith(
            //           color: AppColors.textTertiary,
            //           fontSize: 15,
            //         ),
            //       ),
            //     ),
            //     if (showCalendarIcon)
            //       Icon(
            //         Icons.calendar_today_outlined,
            //         size: 18,
            //         color: AppColors.textTertiary,
            //       ),
            //   ],
            // ),
            ),
      ],
    );
  }

  Widget _buildEditableField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = false,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    void Function(String)? onChanged,
    TextInputAction? textInputAction,
    void Function(String)? onSubmitted,
    VoidCallback? onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary, // Regular text color for labels
              fontSize: 13,
              fontWeight: FontWeight.w500, // Medium weight for visibility
            ),
            children: [
              TextSpan(text: label),
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.error),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.divider),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            onTap: onTap,
            textInputAction: textInputAction ?? TextInputAction.next,
            onSubmitted: onSubmitted,
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textPrimary,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: InputBorder.none,
              hintStyle: AppTypography.bodyLarge.copyWith(
                color: AppColors.textTertiary,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleMobileChange(String value) {
    if (!value.startsWith('04')) {
      _mobileController.value = TextEditingValue(
        text: '04',
        selection: const TextSelection.collapsed(offset: 2),
      );
    }
  }

  Widget _buildCommunicationPreferences() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Communication preferences',
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 14),

        // Headers row
        Row(
          children: [
            const Expanded(child: SizedBox()),
            SizedBox(
              width: 80,
              child: Center(
                child: Text(
                  'SMS',
                  style: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 80,
              child: Center(
                child: Text(
                  'Email',
                  style: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Promotional row
        _buildPreferenceRow(
          label: 'Promotional',
          smsValue: _promotionalSms,
          emailValue: _promotionalEmail,
          smsEnabled: !_initialPromotionalSms, // Can only toggle OFF to ON
          emailEnabled: !_initialPromotionalEmail,
          onSmsChanged: (val) {
            if (!_initialPromotionalSms || val) {
              setState(() => _promotionalSms = val);
              Common.setPreferenceBool('isSwitched1', val);
            }
          },
          onEmailChanged: (val) {
            if (!_initialPromotionalEmail || val) {
              setState(() => _promotionalEmail = val);
              Common.setPreferenceBool('isSwitched2', val);
            }
          },
        ),

        const SizedBox(height: 12),

        // Gaming Material row
        // _buildPreferenceRow(
        //   label: 'Gaming Material',
        //   smsValue: _gamingSms,
        //   emailValue: _gamingEmail,
        //   onSmsChanged: (val) => setState(() => _gamingSms = val),
        //   onEmailChanged: (val) => setState(() => _gamingEmail = val),
        // ),
      ],
    );
  }

  Widget _buildPreferenceRow({
    required String label,
    required bool smsValue,
    required bool emailValue,
    bool smsEnabled = true,
    bool emailEnabled = true,
    required void Function(bool) onSmsChanged,
    required void Function(bool) onEmailChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Center(
            child: _buildToggle(
              value: smsValue,
              enabled: smsEnabled,
              onChanged: onSmsChanged,
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Center(
            child: _buildToggle(
              value: emailValue,
              enabled: emailEnabled,
              onChanged: onEmailChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToggle({
    required bool value,
    bool enabled = true,
    required void Function(bool) onChanged,
  }) {
    final activeColor = AppColors.primary; // Primary (gold) for ON
    final inactiveColor = AppColors.primaryLight; // Primary light for OFF

    const double toggleWidth = 70.0;
    const double toggleHeight = 34.0;
    const double circleSize = 28.0;
    const double circlePadding = 3.0;

    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: GestureDetector(
        onTap: enabled ? () => onChanged(!value) : null,
        child: Container(
          width: toggleWidth,
          height: toggleHeight,
          decoration: BoxDecoration(
            color: value ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(
                toggleHeight / 2), // Fully circular/pill shape
          ),
          child: Stack(
            children: [
              // Label
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: value ? 10 : 0,
                    right: value ? 0 : 10,
                  ),
                  child: Align(
                    alignment:
                        value ? Alignment.centerLeft : Alignment.centerRight,
                    child: Text(
                      value ? 'ON' : 'OFF',
                      style: AppTypography.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
              // Toggle circle - fully circular
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                left: value
                    ? toggleWidth - circleSize - circlePadding
                    : circlePadding,
                top: circlePadding,
                child: Container(
                  width: circleSize,
                  height: circleSize,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpdateButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppColors.buttonHeightMedium,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              AppColors.primaryDark, // Use primary dark for buttons
          foregroundColor: AppColors.textOnPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppColors.buttonRadius),
          ),
          elevation: 0,
        ),
        onPressed: () => _handleUpdate(context),
        child: Text(
          'Update',
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _handleBack(BuildContext context) async {
    // Reset preferences to initial values
    await Common.setPreferenceBool('isSwitched1', _initialPromotionalSms);
    await Common.setPreferenceBool('isSwitched2', _initialPromotionalEmail);

    if (!context.mounted) return;
    Navigator.of(context)
        .pop(); // Just pop without returning data, since we reset preferences on back
  }

  Future<void> _handleUpdate(BuildContext context) async {
    // Check internet
    if (!await RXCommon.isInternetConnected()) {
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      if (!context.mounted) return;
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        errorMessage,
      );
      return;
    }

    // Validate email
    bool isEmailValid(String email) {
      String emailPattern = r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$';
      RegExp regex = RegExp(emailPattern);
      return regex.hasMatch(email);
    }

    // Validate mobile
    bool isMobileValid(String mobile) {
      return mobile.length == 10 && mobile.startsWith("04");
    }

    String emailErrorMessage =
        await Common.messageTable.getMessagesByCode('229');
    String mobileErrorMessage =
        await Common.messageTable.getMessagesByCode('230');

    if (emailErrorMessage == 'Unknown Response') {
      emailErrorMessage =
          'Your email address is not a valid address. Please try again';
    }
    if (mobileErrorMessage == 'Unknown Response') {
      mobileErrorMessage =
          'Your phone number is not a valid number. Please try again';
    }

    if (!isMobileValid(_mobileController.text)) {
      if (!context.mounted) return;
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        mobileErrorMessage,
      );
      return;
    }

    if (!isEmailValid(_emailController.text)) {
      if (!context.mounted) return;
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        emailErrorMessage,
      );
      return;
    }

    // Build request data
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int emailopt = prefs.getBool('isSwitched2') == true ? 1 : 0;
    int smsopt = prefs.getBool('isSwitched1') == true ? 1 : 0;

    Map<String, dynamic> requestData = {
      'purpose': 'U',
      'appSystemID': Constant.systemID,
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'emailid': _emailController.text,
      'phonenumber': _mobileController.text,
      'emailOptIn': emailopt,
      'smsOptIn': smsopt,
    };

    // Show loading
    if (!context.mounted) return;
    openLoadingDialog(context);

    // Make API call
    CommandCall cmd = CommandCall();
    var response = await cmd.get723requestdata(requestData);

    // Dismiss loading dialog
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop(); // dismiss loader

    if (response["errorCode"] == '0') {
      if (!context.mounted) return;

      // Pop edit screen with result
      Navigator.of(context).pop({
        'email': _emailController.text,
        'mobile': _mobileController.text,
      });

      Future.delayed(const Duration(milliseconds: 500), () async {
        if (RXP2AppSpecific.profileViewContext != null) {
          PopUpWidgets.iosStylePopup(
            RXP2AppSpecific.profileViewContext!,
            await RXP2AppSpecific.getSystemName(),
            "Profile updated successfully",
          );
        }
      });
    } else {
      var errorMessage =
          await Common.messageTable.getMessagesByCode(response["errorCode"]);
      if (!context.mounted) return;
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        errorMessage.toString(),
      );
    }
  }
}
