import 'package:wtlc/app_imports.dart';
import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:wtlc/new_ui/theme/theme_service.dart';

import '../popup/prograssive_dots.dart';

class LoadingScreen extends StatefulWidget {
  final String message;

  const LoadingScreen({super.key, this.message = 'Loading...'});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  String? _backgroundImagePath;
  String? _logoPath;
  String? _logoTextPath;

  @override
  void initState() {
    super.initState();
    _loadThemeAssets();
  }

  void _loadThemeAssets() {
    if (ThemeService.isInitialized) {
      final theme = ThemeService.current;
      // Only use background image if explicitly set (not null)
      _backgroundImagePath = theme.loadingBgPath;
      _logoPath = theme.logoPath ?? theme.splashLogoPath;
      _logoTextPath = theme.logoTextPath;
    } else {
      // No theme - use null to trigger fallback to theme colors
      _backgroundImagePath = null;
      _logoPath = null;
      _logoTextPath = null;
    }
  }

  Color get _backgroundColor {
    // Use theme background color (cream/beige) for a cleaner look
    if (ThemeService.isInitialized) {
      return ThemeService.current.background;
    }
    return const Color(0xFFF5F0E8); // Default cream background
  }

  Color get _contentColor {
    // Use theme primary color for logo/text
    if (ThemeService.isInitialized) {
      return ThemeService.current.primary;
    }
    return const Color(0xFFD4A853); // Default gold
  }

  @override
  Widget build(BuildContext context) {
    final hasFullScreenBg =
        _backgroundImagePath != null && _backgroundImagePath!.isNotEmpty;

    return PopScope(
      canPop: false,
      child: BaseScaffold(
        appBar: null,
        backgroundColor: _backgroundColor,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Background image (full screen if available)
            if (hasFullScreenBg)
              _backgroundImagePath!.toLowerCase().endsWith('.svg')
                  ? SvgPicture.asset(
                      _backgroundImagePath!,
                      fit: BoxFit.cover,
                      placeholderBuilder: (_) =>
                          Container(color: _backgroundColor),
                    )
                  : Image.asset(
                      _backgroundImagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: _backgroundColor),
                    ),

            // Content: If full screen bg, just show loading at bottom
            // Otherwise show logo + loading centered
            if (hasFullScreenBg)
              // Loading indicator at bottom for full-screen splash
              Positioned(
                bottom: 100.h,
                left: 0,
                right: 0,
                child: Center(
                  child: PrograssiveDots(
                    color: _contentColor, // Gold/primary color for visibility
                    size: 50,
                  ),
                ),
              )
            else
              // Centered logo + loading for fallback
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 20),
                    PrograssiveDots(
                      color: _contentColor,
                      size: 50,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    final systemName = ThemeService.isInitialized
        ? ThemeService.current.systemName
        : 'Club App';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo icon - BIGGER SIZE
        if (_logoPath != null && _logoPath!.isNotEmpty)
          _buildLogoImage(_logoPath!, size: 180.w)
        else
          _buildFallbackIcon(systemName),

        SizedBox(height: 24.w),

        // Logo text - BIGGER SIZE
        if (_logoTextPath != null && _logoTextPath!.isNotEmpty)
          _buildLogoImage(_logoTextPath!, height: 60.w)
        else
          Text(
            systemName,
            style: TextStyle(
              fontFamily: ThemeService.isInitialized
                  ? ThemeService.current.fontFamily
                  : 'NunitoSans',
              fontSize: 36.sp,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              color: _contentColor,
            ),
          ),
      ],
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
        errorBuilder: (_, __, ___) => SizedBox(
          width: size,
          height: height ?? size,
        ),
      );
    }
  }

  Widget _buildFallbackIcon(String systemName) {
    return Container(
      width: 180.w,
      height: 180.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ThemeService.isInitialized
                ? ThemeService.current.primaryGradientStart
                : const Color(0xFFF4BB58),
            ThemeService.isInitialized
                ? ThemeService.current.primaryGradientEnd
                : const Color(0xFFD4A853),
          ],
        ),
      ),
      child: Center(
        child: Text(
          systemName.isNotEmpty ? systemName[0].toUpperCase() : 'C',
          style: TextStyle(
            fontSize: 80.sp,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class TransparentLoading extends StatefulWidget {
  final String message;

  const TransparentLoading({super.key, this.message = 'Loading...'});

  @override
  State<TransparentLoading> createState() => _TransparentLoadingState();
}

class _TransparentLoadingState extends State<TransparentLoading> {
  // @override
  // void initState() {
  //   super.initState();
  //   // Start a timer to close the screen after 5 seconds
  //   // Timer(const Duration(seconds: 8), () {
  //   //   // Use Navigator to pop the loading screen
  //   //   safePop(context);
  //   // });
  // }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        child: BaseScaffold(
          backgroundColor: Colors.transparent,
          body: Center(
              child: Stack(
            alignment: Alignment.center,
            children: [
              const Opacity(
                opacity: 0.2,
                child: ModalBarrier(dismissible: false, color: Colors.black),
              ),
              Platform.isAndroid
                  ? const CircularProgressIndicator(
                      backgroundColor: Color.fromARGB(42, 255, 255, 255),
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : const CupertinoActivityIndicator(
                      radius: 14,
                      color: Colors.white,
                    ),
            ],
          )),
        ));
  }
}

void loadingLogoDialog(BuildContext context) {
  bool someConditionIsMet = false;
  Timer timer = Timer(const Duration(seconds: 10), () {
    someConditionIsMet = true;
    if (someConditionIsMet) {
      safePop(context, rootNavigator: true);
    }
  });

  // Get theme-based colors and assets
  final backgroundColor = ThemeService.isInitialized
      ? ThemeService.current.background
      : const Color(0xFFF5F0E8);
  final accentColor = ThemeService.isInitialized
      ? ThemeService.current.primary
      : const Color(0xFFD4A853);
  final logoPath =
      ThemeService.isInitialized ? ThemeService.current.logoPath : null;
  final logoTextPath =
      ThemeService.isInitialized ? ThemeService.current.logoTextPath : null;
  final systemName =
      ThemeService.isInitialized ? ThemeService.current.systemName : 'Loading';

  showDialog(
    barrierColor: backgroundColor,
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return PopScope(
        canPop: false,
        child: Container(
          color: backgroundColor,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo icon - BIGGER SIZE
                if (logoPath != null && logoPath.isNotEmpty)
                  _buildDialogLogoImage(logoPath, size: 150.w)
                else
                  _buildDialogFallbackIcon(systemName, accentColor),

                SizedBox(height: 20.w),

                // Logo text - BIGGER SIZE
                if (logoTextPath != null && logoTextPath.isNotEmpty)
                  _buildDialogLogoImage(logoTextPath, height: 50.w)
                else
                  Text(
                    systemName,
                    style: TextStyle(
                      fontFamily: ThemeService.isInitialized
                          ? ThemeService.current.fontFamily
                          : 'NunitoSans',
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: accentColor,
                    ),
                  ),

                SizedBox(height: 30.w),

                // Loading indicator
                PrograssiveDots(
                  color: accentColor,
                  size: 50,
                ),
              ],
            ),
          ),
        ),
      );
    },
  ).then((value) {
    timer.cancel();
  });
}

Widget _buildDialogLogoImage(String path, {double? size, double? height}) {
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
      errorBuilder: (_, __, ___) => SizedBox(
        width: size,
        height: height ?? size,
      ),
    );
  }
}

Widget _buildDialogFallbackIcon(String systemName, Color accentColor) {
  return Container(
    width: 150.w,
    height: 150.w,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          ThemeService.isInitialized
              ? ThemeService.current.primaryGradientStart
              : const Color(0xFFF4BB58),
          accentColor,
        ],
      ),
    ),
    child: Center(
      child: Text(
        systemName.isNotEmpty ? systemName[0].toUpperCase() : 'C',
        style: TextStyle(
          fontSize: 70.sp,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
          color: Colors.white,
        ),
      ),
    ),
  );
}

Future<void> openLoadingDialog(BuildContext context) async {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      // Function to periodically check internet connectivity
      // void checkInternetConnection() async {
      //   while (true) {
      //     // Continuously check the internet connection
      //     // Check if internet is not connected
      //     if (await RXCommon.isInternetConnected() == false) {
      //       Navigator.pop(context); // Dismiss the loading dialog
      //       String errorMessage =
      //           await Common.messageTable.getMessagesByCode('100');
      //       PopUpWidgets.iosStylePopup(
      //           context, Constant.systemID, errorMessage);
      //       break; // Break the loop if internet is disconnected
      //     }
      //     // Wait for a short duration before checking again (e.g., every 2 seconds)
      //     await Future.delayed(const Duration(seconds: 2));
      //   }
      // }

      // // // Start checking internet connection
      // checkInternetConnection();

      return PopScope(
        canPop: false,
        child: Platform.isAndroid
            ? const Center(
                child: CircularProgressIndicator(
                  backgroundColor: Color.fromARGB(42, 255, 255, 255),
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Center(
                child: CupertinoActivityIndicator(
                  radius: 14,
                  color: Colors.white,
                ),
              ),
      );
    },
  );
}

class NativeLoading extends StatelessWidget {
  final bool isRegisterPage;

  const NativeLoading({super.key, this.isRegisterPage = false});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Center(
          child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: isRegisterPage ? 0.3 : 0.1,
            child: const ModalBarrier(dismissible: false, color: Colors.black),
          ),
          Platform.isAndroid
              ? const CircularProgressIndicator(
                  backgroundColor: Color.fromARGB(42, 255, 255, 255),
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
              : CupertinoActivityIndicator(
                  radius: 14,
                  color: ThemeColors.primaryColor,
                ),
        ],
      )),
    );
  }
}
