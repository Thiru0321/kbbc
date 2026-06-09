import 'package:kbbc/app_imports.dart';
import 'package:flutter/services.dart';
import 'package:kbbc/command_call.dart';
import '../new_ui/theme/app_colors.dart';
import '../new_ui/theme/app_typography.dart';

class SharedLink extends StatefulWidget {
  final String itemType;
  final String transId;
  final String title;

  const SharedLink({
    super.key,
    required this.itemType,
    required this.transId,
    required this.title,
  });

  /// Show the Share Link popup as a full-screen modal
  static Future<void> show(
    BuildContext context, {
    required String itemType,
    required String transId,
    required String title,
  }) {
    return GlobalController.withQrProfileHiddenDuring(() async {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => SharedLink(
          itemType: itemType,
          transId: transId,
          title: title,
        ),
      );
    });
  }

  @override
  State<SharedLink> createState() => _SharedLinkState();
}

class _SharedLinkState extends State<SharedLink> {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _mobileFocus = FocusNode();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill mobile with "04" prefix and place cursor after "04"
    _mobileController.text = '04';
    _mobileController.selection = TextSelection.collapsed(
      offset: _mobileController.text.length,
    );
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _mobileFocus.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _firstNameController.text.trim().isNotEmpty &&
        _mobileController.text.length == 10;
  }

  Future<void> _handleSubmit() async {
    if (!_isFormValid || _isLoading) return;

    // Validate first name
    if (_firstNameController.text.trim().length < 2) {
      final systemName = await RXP2AppSpecific.getSystemName();
      if (!mounted) return;
      PopUpWidgets.iosStylePopup(
        context,
        systemName,
        'First name must be at least 2 characters',
      );
      return;
    }

    // Check internet connection
    if (await RXCommon.isInternetConnected() == false) {
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      if (!mounted) return;
      PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
      return;
    }

    setState(() => _isLoading = true);

    try {
      CommandCall cmd = CommandCall();
      Map<String, dynamic> requestData = {
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'mobilePhone': _mobileController.text,
        'purpose': 'SHARELINKS',
        'advertisementID': widget.transId,
        'itemType': widget.itemType,
        'SLType': '',
      };

      final result = await cmd.get401requestdata(requestData);

      if (!mounted) return;
      setState(() => _isLoading = false);

      String errorCode = result['errorCode'];

      if (errorCode == '0' && result['serverResult'] == true) {
        Navigator.of(context).pop();
        PopUpWidgets.shareLinkSuccess(
          context,
          _firstNameController.text.trim(),
          widget.title,
          _lastNameController.text.trim(),
        );
      } else {
        var errorMessage =
            await Common.messageTable.getMessagesByCode(result["errorCode"]);
        final systemName = await RXP2AppSpecific.getSystemName();
        if (!mounted) return;
        PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final systemName = await RXP2AppSpecific.getSystemName();
      if (!mounted) return;
      PopUpWidgets.iosStylePopup(context, systemName, 'An error occurred');
    }
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    bool isRequired = false,
  }) {
    return InputDecoration(
      labelText: isRequired ? '$label *' : label,
      labelStyle: AppTypography.bodyMedium.copyWith(
        color: AppColors.textSecondary,
      ),
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.3), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Material(
        color: Colors.transparent,
        child: Container(
          height: screenHeight, // Full screen height
          decoration: BoxDecoration(
            color: AppColors.background, // Light background color
          ),
          child: SafeArea(
            top:
                false, // Don't apply safe area at top - extend background to very top
            bottom:
                false, // Don't apply safe area at bottom - extend over navigation bar
            child: Column(
              children: [
                // Top spacing to move content down (matches QR popup)
                const SizedBox(height: 50),

                // Scrollable content
                Expanded(
                  child: GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    behavior: HitTestBehavior.opaque,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 20),

                          // Title
                          Text(
                            widget.title.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: AppTypography.headlineLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontVariations: [
                                const FontVariation('wght', 700)
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Subtitle
                          Text(
                            'Share this with a friend',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.textSecondary,
                              fontVariations: [
                                const FontVariation('wght', 400)
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // First Name Field
                          TextFormField(
                            controller: _firstNameController,
                            focusNode: _firstNameFocus,
                            textCapitalization: TextCapitalization.words,
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontVariations: [
                                const FontVariation('wght', 400)
                              ],
                            ),
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(16),
                              FilteringTextInputFormatter.allow(
                                  RegExp(r"[A-Za-z\s'-]")),
                            ],
                            decoration: _buildInputDecoration(
                              label: 'First Name',
                              icon: Icons.person_outline,
                              isRequired: true,
                            ),
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) {
                              FocusScope.of(context)
                                  .requestFocus(_lastNameFocus);
                            },
                            onChanged: (_) => setState(() {}),
                          ),

                          const SizedBox(height: 20),

                          // Last Name Field
                          TextFormField(
                            controller: _lastNameController,
                            focusNode: _lastNameFocus,
                            textCapitalization: TextCapitalization.words,
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontVariations: [
                                const FontVariation('wght', 400)
                              ],
                            ),
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(16),
                              FilteringTextInputFormatter.allow(
                                  RegExp(r"[A-Za-z\s'-]")),
                            ],
                            decoration: _buildInputDecoration(
                              label: 'Last Name',
                              icon: Icons.person_outline,
                            ),
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) {
                              FocusScope.of(context).requestFocus(_mobileFocus);
                            },
                            onChanged: (_) => setState(() {}),
                          ),

                          const SizedBox(height: 20),

                          // Mobile Number Field
                          TextFormField(
                            controller: _mobileController,
                            focusNode: _mobileFocus,
                            keyboardType: TextInputType.phone,
                            onTap: () {
                              // Keep cursor after "04" when field is focused
                              _mobileController.selection =
                                  TextSelection.collapsed(
                                offset: _mobileController.text.length,
                              );
                            },
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontVariations: [
                                const FontVariation('wght', 400)
                              ],
                            ),
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(10),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _buildInputDecoration(
                              label: 'Mobile Number',
                              icon: Icons.phone_outlined,
                              isRequired: true,
                            ),
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) {
                              FocusScope.of(context)
                                  .unfocus(); // closes the keyboard
                              _handleSubmit();
                            },
                            onChanged: (value) {
                              // Ensure "04" prefix is maintained
                              if (!value.startsWith('04')) {
                                _mobileController.text = '04';
                                _mobileController.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(
                                      offset: _mobileController.text.length),
                                );
                              }
                              setState(() {});
                            },
                          ),

                          const SizedBox(height: 8),

                          // Helper text for mobile
                          Text(
                            'Australian mobile number starting with 04',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.textTertiary,
                              fontVariations: [
                                const FontVariation('wght', 400)
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Submit Button
                          SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isFormValid && !_isLoading
                                  ? _handleSubmit
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                disabledBackgroundColor:
                                    AppColors.primary.withValues(alpha: 0.3),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'SHARE',
                                      style: AppTypography.labelLarge.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontVariations: [
                                          const FontVariation('wght', 700)
                                        ],
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Close/Cancel Button (outlined)
                          SizedBox(
                            height: 54,
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: BorderSide(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.3),
                                    width: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'CANCEL',
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontVariations: [
                                    const FontVariation('wght', 700)
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Bottom padding for home indicator
                          SizedBox(
                              height:
                                  MediaQuery.of(context).padding.bottom + 40),
                        ],
                      ), // Closes inner Column
                    ),
                  ), // Closes SingleChildScrollView
                ), // Closes Expanded
              ], // Closes children of outer Column
            ), // Closes outer Column (SafeArea child)
          ), // Closes SafeArea
        ),
      ), // Closes Container
    ); // Closes Material
  }
}
