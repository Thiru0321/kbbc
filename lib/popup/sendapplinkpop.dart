import 'package:wtlc/app_imports.dart';
import 'package:flutter/services.dart';
import 'package:wtlc/command_call.dart';
import '../new_ui/theme/app_colors.dart';
import '../new_ui/theme/app_typography.dart';

class SendAppLink extends StatefulWidget {
  final VoidCallback? onFullyDone;
  const SendAppLink({super.key, this.onFullyDone});

  /// Show the Send App Link popup as a full-screen modal
  // static Future<void> show(BuildContext context, {VoidCallback? onFullyDone}) {
  //   return showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     isDismissible: false, // <-- prevents tapping outside to dismiss
  //     enableDrag: false,
  //     builder: (context) => SendAppLink(onFullyDone: onFullyDone),
  //   );
  // }

  // Updated show method to use a full-screen PageRoute with slide-up transition to block back button and back gesture, since showModalBottomSheet doesn't fully block back navigation on Android
  static Future<void> show(BuildContext context, {VoidCallback? onFullyDone}) {
    return GlobalController.withQrProfileHiddenDuring(() async {
      await Navigator.of(context, rootNavigator: true).push(
        PageRouteBuilder(
          opaque: false,
          barrierDismissible: false,
          barrierColor: Colors.transparent,
          pageBuilder: (context, animation, secondaryAnimation) =>
              SendAppLink(onFullyDone: onFullyDone),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  State<SendAppLink> createState() => _SendAppLinkState();
}

class _SendAppLinkState extends State<SendAppLink> {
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
    // Pre-fill mobile with "04" prefix
    _mobileController.text = '04';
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
        'purpose': 'RXMEMBERADL',
        'advertisementID': '',
        'itemType': '',
        'SLType': '',
      };

      final result = await cmd.get401requestdata(requestData);

      if (!mounted) return;
      setState(() => _isLoading = false);

      String errorCode = result['errorCode'];

      if (errorCode == '0' && result['serverResult'] == true) {
        Navigator.of(context).pop();
        await PopUpWidgets.sendAppLinkSuccess(
          context,
          'Send App Link',
          _mobileController.text,
        );
        widget.onFullyDone?.call(); // restore nav only after success closes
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

    return PopScope(
      canPop: false, // <-- prevents back gesture and back button
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return; // already popped, nothing to do
        // Intentionally block - do nothing here
        // If you want back button = Cancel behavior, call:
        // Navigator.of(context).pop();
        // widget.onFullyDone?.call();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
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
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    left: 24,
                    right: 24,
                    // ✅ This is the key fix - pushes content up when keyboard opens
                    bottom: MediaQuery.of(context).viewInsets.bottom +
                        MediaQuery.of(context).padding.bottom +
                        120,
                  ),
                  child: Column(
                    children: [
                      // Top spacing to move content down (matches QR popup)
                      const SizedBox(height: 50),

                      // Scrollable content
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 20),
                                            
                          // Title
                          Text(
                            'SEND APP LINK',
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
                            'Share the app with a friend',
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
                              FocusScope.of(context)
                                  .requestFocus(_mobileFocus);
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                                            
                          const SizedBox(height: 20),
                                            
                          // Mobile Number Field
                          TextFormField(
                            controller: _mobileController,
                            focusNode: _mobileFocus,
                            keyboardType: TextInputType.phone,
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
                            onFieldSubmitted: (_) => _handleSubmit(),
                            onChanged: (value) {
                              // Ensure "04" prefix is maintained
                              if (!value.startsWith('04')) {
                                _mobileController.text = '04';
                                _mobileController.selection =
                                    TextSelection.fromPosition(
                                  TextPosition(
                                      offset:
                                          _mobileController.text.length),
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
                                disabledBackgroundColor: AppColors.primary
                                    .withValues(alpha: 0.3),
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
                                      'SEND',
                                      style:
                                          AppTypography.labelLarge.copyWith(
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
                              onPressed: () {
                                Navigator.of(context).pop();
                                widget.onFullyDone?.call();
                              },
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
                                            
                          // // Bottom padding for home indicator
                          // SizedBox(
                          //     height:
                          //         MediaQuery.of(context).padding.bottom +
                          //             120),
                        ],
                      ), // Closes Expanded
                    ], // Closes children of outer Column
                  ),
                ), // Closes outer Column (SafeArea child)
              ), // Closes SafeArea
            ), // Closes Container
          )),
    ); // Closes Material
  }
}
