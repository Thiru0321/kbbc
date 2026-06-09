import "package:flutter/material.dart";
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/utils/safe_pop.dart';
import 'package:kbbc/popup/popup.dart';
import 'package:kbbc/profilescreen/model.dart';
import 'package:pinput/pinput.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

import '../app/constant/asset_images.dart';
import '../app/constant/colors.dart';
import '../app/constant/constant.dart';
import '../common/rxp2appspecific.dart';
import '../new_ui/theme/app_colors.dart';
import '../new_ui/theme/app_typography.dart';
import '../command_call.dart';
import '../common/progress_indicator_button/progress_button.dart';
import '../common/widget/svg_image.dart';
import '../custom-widget-tabs.widget.dart';

bool open = false;

class Nexttier extends StatefulWidget {
  const Nexttier({super.key, required this.textvalue});

  final String textvalue;

  @override
  State<Nexttier> createState() => _NexttierState();
}

class _NexttierState extends State<Nexttier> {
  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();
    return Padding(
      // ignore: prefer_const_constructors
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TapToExpandNextier(
        title: widget.textvalue,
        title1: SizedBox(
          height: 44.w,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: svgPicture(
                    assetPath: ProfileImage.tierDistance,
                    color: ThemeColors.black,
                    height: 19.w,
                    width: 19.w,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: 5.w),
                  child: Text(
                    widget.textvalue,
                    textScaler: const TextScaler.linear(1.0),
                    style: TextStyle(
                      fontFamily: Constant.fontFamily,
                      fontSize: item.fontsizes,
                      color: ThemeColors.textColor,
                      fontVariations: const [FontVariation('wght', 700)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // onTapPadding: 10,
        closedHeight: 44.w,
        scrollable: true,
        borderRadius: 10.w,
        openedHeight: 160.w,
      ),
    );
  }
}

class TapToExpandNextier extends StatefulWidget {
  /// A parameter that is used to show the title of the widget.
  final Widget title1;

  /// A parameter that is used to show the trailing widget.
  final Widget? trailing;

  /// A parameter that is used to set the color of the widget.
  final Color? color;

  /// Used to set the color of the shadow.
  final List<BoxShadow>? boxShadow;

  /// Used to make the widget scrollable.
  final bool? scrollable;

  /// Used to set the height of the widget when it is closed.
  final double? closedHeight;

  /// Used to set the height of the widget when it is opened.
  final double? openedHeight;

  /// Used to set the duration of the animation.
  final Duration? duration;

  /// Used to set the padding of the widget when it is closed.
  final double? onTapPadding;

  /// Used to set the border radius of the widget.
  final double? borderRadius;

  /// Used to set the physics of the scrollable widget.
  final ScrollPhysics? scrollPhysics;

  /// The dynamic title text from server
  final String title;

  /// A constructor.
  const TapToExpandNextier({
    super.key,
    required this.title1,
    required this.title,
    this.color,
    this.scrollable,
    this.closedHeight,
    this.openedHeight,
    this.boxShadow,
    this.duration,
    this.onTapPadding,
    this.borderRadius,
    this.scrollPhysics,
    this.trailing,
  });

  @override
  State<TapToExpandNextier> createState() => _TapToExpandNextierState();

  static void resetPin(BuildContext context) async {
    final oldPinController = TextEditingController();
    final newPinController = TextEditingController();
    final confirmPinController = TextEditingController();
    final oldPinFocus = FocusNode();
    final newPinFocus = FocusNode();
    final confirmPinFocus = FocusNode();
    bool isLoading = false;
    bool isSuccess = false;
    String? errorMessage;

    InputDecoration buildInputDecoration({
      required String label,
      required IconData icon,
    }) {
      return InputDecoration(
        labelText: label,
        labelStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: Colors.white,
        counterText: '',
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

    await showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            bool isFormValid = oldPinController.text.length == 4 &&
                newPinController.text.length == 4 &&
                confirmPinController.text.length == 4 &&
                newPinController.text == confirmPinController.text;

            Future<void> handleSubmit() async {
              if (!isFormValid || isLoading) return;

              // Validate new PIN matches confirm
              if (newPinController.text != confirmPinController.text) {
                setState(() {
                  errorMessage = 'New PIN and Confirm PIN do not match';
                });
                return;
              }

              setState(() {
                isLoading = true;
                errorMessage = null;
              });

              try {
                Map<String, dynamic> data = {
                  'currPIN': oldPinController.text,
                  'newPIN': newPinController.text,
                };

                var response = await CommandCall.get205requestdata(data);

                if (!context.mounted) return;

                if (response["serverResult"] == true) {
                  setState(() {
                    isSuccess = true;
                    isLoading = false;
                  });
                } else {
                  setState(() {
                    errorMessage =
                        'The PIN you entered is incorrect. Please try again.';
                    isLoading = false;
                  });
                }
              } catch (e) {
                if (!context.mounted) return;
                setState(() {
                  errorMessage = 'An error occurred. Please try again.';
                  isLoading = false;
                });
              }
            }

            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Close button
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => safePop(context),
                        child: Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 24.w,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    // Main content
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Material(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(20.w),
                            child: isSuccess
                                ? _buildSuccessContent(context)
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Title
                                      Text(
                                        'CHANGE PIN',
                                        textAlign: TextAlign.center,
                                        style: AppTypography.headlineSmall
                                            .copyWith(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      SizedBox(height: 8.h),

                                      // Subtitle
                                      Text(
                                        'Enter your current PIN and set a new one',
                                        textAlign: TextAlign.center,
                                        style:
                                            AppTypography.bodyMedium.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),

                                      SizedBox(height: 24.h),

                                      // Current PIN Field
                                      TextField(
                                        controller: oldPinController,
                                        focusNode: oldPinFocus,
                                        keyboardType: TextInputType.number,
                                        maxLength: 4,
                                        obscureText: true,
                                        style: AppTypography.bodyLarge.copyWith(
                                          color: AppColors.textPrimary,
                                          letterSpacing: 8,
                                        ),
                                        textAlign: TextAlign.center,
                                        decoration: buildInputDecoration(
                                          label: 'Current PIN',
                                          icon: Icons.lock_outline,
                                        ),
                                        onChanged: (val) {
                                          setState(() {
                                            errorMessage = null;
                                          });
                                          if (val.length == 4) {
                                            FocusScope.of(context)
                                                .requestFocus(newPinFocus);
                                          }
                                        },
                                      ),

                                      SizedBox(height: 16.h),

                                      // New PIN Field
                                      TextField(
                                        controller: newPinController,
                                        focusNode: newPinFocus,
                                        keyboardType: TextInputType.number,
                                        maxLength: 4,
                                        obscureText: true,
                                        style: AppTypography.bodyLarge.copyWith(
                                          color: AppColors.textPrimary,
                                          letterSpacing: 8,
                                        ),
                                        textAlign: TextAlign.center,
                                        decoration: buildInputDecoration(
                                          label: 'New PIN',
                                          icon: Icons.lock_reset,
                                        ),
                                        onChanged: (val) {
                                          setState(() {
                                            errorMessage = null;
                                          });
                                          if (val.length == 4) {
                                            FocusScope.of(context)
                                                .requestFocus(confirmPinFocus);
                                          }
                                        },
                                      ),

                                      SizedBox(height: 16.h),

                                      // Confirm PIN Field
                                      TextField(
                                        controller: confirmPinController,
                                        focusNode: confirmPinFocus,
                                        keyboardType: TextInputType.number,
                                        maxLength: 4,
                                        obscureText: true,
                                        style: AppTypography.bodyLarge.copyWith(
                                          color: AppColors.textPrimary,
                                          letterSpacing: 8,
                                        ),
                                        textAlign: TextAlign.center,
                                        decoration: buildInputDecoration(
                                          label: 'Confirm New PIN',
                                          icon: Icons.lock_outline,
                                        ),
                                        onChanged: (val) {
                                          setState(() {
                                            errorMessage = null;
                                          });
                                          if (val.length == 4) {
                                            FocusScope.of(context).unfocus();
                                          }
                                        },
                                      ),

                                      SizedBox(height: 8.h),

                                      // Helper text
                                      Text(
                                        'PIN must be 4 digits',
                                        textAlign: TextAlign.center,
                                        style:
                                            AppTypography.labelSmall.copyWith(
                                          color: AppColors.textTertiary,
                                        ),
                                      ),

                                      // Error message
                                      if (errorMessage != null) ...[
                                        SizedBox(height: 12.h),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 8.h),
                                          decoration: BoxDecoration(
                                            color: Colors.red
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            errorMessage!,
                                            textAlign: TextAlign.center,
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                      ],

                                      SizedBox(height: 24.h),

                                      // Submit Button
                                      SizedBox(
                                        height: 50.h,
                                        child: ElevatedButton(
                                          onPressed: isFormValid && !isLoading
                                              ? handleSubmit
                                              : null,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            disabledBackgroundColor: AppColors
                                                .primary
                                                .withValues(alpha: 0.3),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            elevation: 0,
                                          ),
                                          child: isLoading
                                              ? SizedBox(
                                                  height: 20.h,
                                                  width: 20.h,
                                                  child:
                                                      const CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                                Color>(
                                                            Colors.white),
                                                  ),
                                                )
                                              : Text(
                                                  'CHANGE PIN',
                                                  style: AppTypography
                                                      .labelLarge
                                                      .copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    // Cleanup
    oldPinController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    oldPinFocus.dispose();
    newPinFocus.dispose();
    confirmPinFocus.dispose();
  }

  static Widget _buildSuccessContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Success Icon
        Container(
          width: 64.w,
          height: 64.w,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_circle_rounded,
            color: AppColors.primary,
            size: 40.w,
          ),
        ),

        SizedBox(height: 20.h),

        // Success Title
        Text(
          'PIN CHANGED',
          textAlign: TextAlign.center,
          style: AppTypography.headlineSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        SizedBox(height: 12.h),

        // Success Message
        Text(
          'Your PIN has been successfully changed.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        SizedBox(height: 24.h),

        // Done Button
        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: ElevatedButton(
            onPressed: () => safePop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'DONE',
              style: AppTypography.labelLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TapToExpandNextierState extends State<TapToExpandNextier>
    with SingleTickerProviderStateMixin {
  ProfileItems item = const ProfileItems();
  final TextEditingController pinController = TextEditingController();
  final TextEditingController oldPinController = TextEditingController();
  final TextEditingController newPinController = TextEditingController();
  final TextEditingController confirmPinController = TextEditingController();

  final FocusNode _pinFocusNode = FocusNode();
  bool isPinError = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  String message = '';
  String maxPoints = '';
  String pointsRequired = '';
  String email = '';
  bool enableButton = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // final Animation<double> shakeTween =
    //     Tween<double>(begin: -10.0, end: 10.0).animate(
    //   CurvedAnimation(
    //     parent: _shakeController,
    //     curve: Curves.easeInOut,
    //   ),
    // );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: -10.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: -10.0, end: 10.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 10.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: -10.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: -10.0, end: 10.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 2.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 10.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1.0,
      ),
    ]).animate(_shakeController);

    _shakeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _shakeController.reset();
      }
    });
  }

  @override
  void dispose() {
    pinController.dispose();
    _pinFocusNode.dispose();
    _shakeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () async {
        String errorMessage =
            await Common.messageTable.getMessagesByCode('100');

        if (await RXCommon.isInternetConnected() == false) {
          if (!context.mounted) return; //RX_TESTING
          PopUpWidgets.iosStylePopup(
              context, await RXP2AppSpecific.getSystemName(), errorMessage);
        } else {
          if (isExpandNextier) {
            // Show the new themed PIN verification popup
            if (!context.mounted) return;

            Map<String, dynamic>? lastResponse;

            final pinVerified = await showThemedPinVerificationPopup(
              context,
              title: 'Enter Your PIN',
              subtitle:
                  'Please enter your 4-digit PIN to view your tier information',
              onVerify: (pin) async {
                Map<String, dynamic> data = {'pin': pin};
                lastResponse = await CommandCall.get206requestdata(data);
                return lastResponse?["errorCode"] == '0';
              },
            );

            // Only expand and process data if PIN was verified
            if (pinVerified == true && lastResponse != null) {
              if (lastResponse!["responseData"] != null &&
                  lastResponse!["responseData"] != '') {
                var jsonResponse =
                    Common.decodeBase64String(lastResponse!["responseData"]);
                Map<String, dynamic> responseData = json.decode(jsonResponse);
                String tierQualifierB64 =
                    responseData['PatronAdditionData']['TierQualifierB64'];
                var tierQualifier = Common.decodeBase64String(tierQualifierB64);

                List<String> data = tierQualifier.split('|');
                setState(() {
                  message = data[0];
                  maxPoints = data[2];
                  pointsRequired = data[3];
                  isExpandNextier = false;
                });

                if (kDebugMode) {
                  debugPrint('Message: $message');
                  debugPrint('Max Points: $maxPoints');
                  debugPrint('Points Required: $pointsRequired');
                }
              }
            }
          } else {
            // Already expanded, just collapse
            setState(() {
              isExpandNextier = true;
            });
          }
        }
        // setState(() {
        //   isExpandNextier = true;
        // });
      },
      child: AnimatedSize(
        duration: widget.duration ?? const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              !isExpandNextier
                  ? BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 8.0,
                      offset: const Offset(0, 2),
                    )
                  : const BoxShadow(
                      color: Color.fromARGB(0, 0, 0, 0),
                      blurRadius: 0.0,
                    ),
            ],
            // Both states: white background with golden border
            color: ThemeColors.white,
            border: Border.all(
              color: AppColors.primary,
              width: isExpandNextier ? 1.5 : 2,
            ),
            borderRadius: BorderRadius.all(
              Radius.circular(widget.borderRadius ?? 12.w),
            ),
          ),
          child: isExpandNextier
              // COLLAPSED STATE - Simple row with icon, title, chevron
              ? Container(
                  height: widget.closedHeight ?? 56,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      svgPicture(
                        assetPath: ProfileImage.tierDistance,
                        color: AppColors.primary,
                        height: 22.w,
                        width: 22.w,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          widget.title.isNotEmpty
                              ? widget.title
                              : "How Far to Next Tier?",
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize: 14.sp,
                            color: const Color(0xFF1A1A2E),
                            fontVariations: const [FontVariation('wght', 600)],
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primary,
                        size: 24.w,
                      ),
                    ],
                  ),
                )
              // EXPANDED STATE
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header row with icon, title, and up chevron - TAP TO COLLAPSE
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          isExpandNextier = true;
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 10.w),
                        child: Row(
                          children: [
                            svgPicture(
                              assetPath: ProfileImage.tierDistance,
                              color: AppColors.primary,
                              height: 22.w,
                              width: 22.w,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                widget.title.isNotEmpty
                                    ? widget.title
                                    : "How Far to Next Tier?",
                                style: TextStyle(
                                  fontFamily: Constant.fontFamily,
                                  fontSize: 14.sp,
                                  color: const Color(0xFF1A1A2E),
                                  fontVariations: const [
                                    FontVariation('wght', 600)
                                  ],
                                ),
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_up,
                              color: AppColors.primary,
                              size: 24.w,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 4.h),

                    /// Used to show the content of the widget.
                    AnimatedCrossFade(
                      firstChild: const Text(
                        '',
                        textScaler: TextScaler.linear(1.0),
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 0,
                        ),
                      ),

                      /// Showing the content of the widget.
                      secondChild: Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: SizedBox(
                          height: 100.w,
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: SizedBox(
                                  width: 180.w,
                                  child: Text(
                                    message.isNotEmpty
                                        ? message
                                        : "As of 08 Feb 2023 You are currently in the GOLD tier & you have earned 1127 qualification points in the period. You need 2972 qualification points to maintain GOLD",
                                    textScaler: const TextScaler.linear(1.0),
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: 11.sp,
                                      color: const Color(0xFF1A1A2E),
                                      fontVariations: const [
                                        FontVariation('wght', 500)
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: SfRadialGauge(
                                        axes: <RadialAxis>[
                                          RadialAxis(
                                            minimum: 0,
                                            maximum:
                                                double.tryParse(maxPoints) ??
                                                    5000,
                                            startAngle: 270,
                                            endAngle: 270,
                                            showLabels: false,
                                            showTicks: false,
                                            radiusFactor: 0.8,
                                            axisLineStyle: AxisLineStyle(
                                                cornerStyle:
                                                    CornerStyle.bothFlat,
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.3),
                                                thickness: 6),
                                            annotations: <GaugeAnnotation>[
                                              GaugeAnnotation(
                                                angle: 100,
                                                axisValue: 5,
                                                positionFactor: 0.2,
                                                widget: Padding(
                                                    padding:
                                                        const EdgeInsets.all(5),
                                                    child: Text(
                                                        textScaler:
                                                            const TextScaler.linear(
                                                                1.0),
                                                        pointsRequired
                                                                .isNotEmpty
                                                            ? pointsRequired
                                                            : '1000',
                                                        style: TextStyle(
                                                            fontFamily: Constant
                                                                .fontFamily,
                                                            fontSize: 12.sp,
                                                            fontVariations: const [
                                                              FontVariation(
                                                                  'wght', 800)
                                                            ],
                                                            color: const Color(
                                                                0xFF1A1A2E)))),
                                              ),
                                            ],
                                            pointers: <GaugePointer>[
                                              RangePointer(
                                                value: double.tryParse(
                                                        pointsRequired) ??
                                                    1000,
                                                cornerStyle:
                                                    CornerStyle.bothCurve,
                                                width: 6,
                                                sizeUnit:
                                                    GaugeSizeUnit.logicalPixel,
                                                color: AppColors.primary,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      "Of ${maxPoints.isNotEmpty ? maxPoints : '5000'} PTS",
                                      textScaler: const TextScaler.linear(1.0),
                                      style: TextStyle(
                                        fontFamily: Constant.fontFamily,
                                        fontSize: 10.sp,
                                        color: AppColors.primary,
                                        fontVariations: const [
                                          FontVariation('wght', 700)
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      crossFadeState: isExpandNextier
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                      duration:
                          widget.duration ?? const Duration(milliseconds: 1200),
                      reverseDuration: Duration.zero,
                      sizeCurve: Curves.fastLinearToSlowEaseIn,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
