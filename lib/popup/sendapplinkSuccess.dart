import 'package:wtlc/app_imports.dart';
import 'package:flutter/services.dart';
import '../new_ui/theme/app_colors.dart';
import '../new_ui/theme/app_typography.dart';

class SendAppLinkSuccessMessage extends StatefulWidget {
  final String mobile;
  final String title;

  const SendAppLinkSuccessMessage({
    super.key,
    required this.mobile,
    required this.title,
  });

  /// Show the success message as a full-screen modal
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String mobile,
  }) {
    return GlobalController.withQrProfileHiddenDuring(() async {
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => SendAppLinkSuccessMessage(
          title: title,
          mobile: mobile,
        ),
      );
    });
  }

  @override
  State<SendAppLinkSuccessMessage> createState() =>
      _SendAppLinkSuccessMessageState();
}

class _SendAppLinkSuccessMessageState extends State<SendAppLinkSuccessMessage> {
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

                // Content
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Success Icon
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle_outline,
                              size: 60,
                              color: AppColors.primary,
                            ),
                          ),

                          const SizedBox(height: 32),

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

                          const SizedBox(height: 24),

                          // Success message
                          Text(
                            "App Link sent successfully",
                            textAlign: TextAlign.center,
                            style: AppTypography.titleLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontVariations: [
                                const FontVariation('wght', 600)
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // "to the mobile phone number" text
                          Text(
                            'to the mobile phone number',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.textSecondary,
                              fontVariations: [
                                const FontVariation('wght', 400)
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Mobile number in a card
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  widget.mobile,
                                  style: AppTypography.headlineSmall.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontVariations: [
                                      const FontVariation('wght', 700)
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Close Button (outlined)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: SizedBox(
                              height: 54,
                              width: double.infinity,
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
                                  'CLOSE',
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
                          ),

                          // Bottom padding for home indicator
                          SizedBox(
                              height:
                                  MediaQuery.of(context).padding.bottom + 40),
                        ],
                      ), // Closes inner Column
                    ), // Closes Padding
                  ), // Closes Center
                ), // Closes Expanded
              ], // Closes children of outer Column
            ), // Closes outer Column (SafeArea child)
          ), // Closes SafeArea
        ), // Closes Container
      ),
    ); // Closes Material
  }
}
