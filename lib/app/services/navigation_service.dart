import 'package:flutter/material.dart';

/// Centralized navigation service for the app.
/// Provides a clean API for navigation without requiring BuildContext.
class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Get the current navigator state
  NavigatorState? get navigator => navigatorKey.currentState;

  /// Get the current context
  BuildContext? get context => navigatorKey.currentContext;

  /// Navigate to a named route
  Future<T?>? navigateTo<T>(String routeName, {Object? arguments}) {
    return navigator?.pushNamed<T>(routeName, arguments: arguments);
  }

  /// Navigate to a named route and remove all previous routes
  Future<T?>? navigateToAndClearStack<T>(String routeName, {Object? arguments}) {
    return navigator?.pushNamedAndRemoveUntil<T>(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  /// Navigate to a named route and replace current route
  Future<T?>? navigateToAndReplace<T>(String routeName, {Object? arguments}) {
    return navigator?.pushReplacementNamed<T, dynamic>(
      routeName,
      arguments: arguments,
    );
  }

  /// Navigate to a widget directly
  Future<T?>? navigateToWidget<T>(Widget widget, {String? routeName}) {
    return navigator?.push<T>(
      MaterialPageRoute(
        builder: (_) => widget,
        settings: routeName != null ? RouteSettings(name: routeName) : null,
      ),
    );
  }

  /// Navigate to a widget and remove all previous routes
  Future<T?>? navigateToWidgetAndClearStack<T>(Widget widget) {
    return navigator?.pushAndRemoveUntil<T>(
      MaterialPageRoute(builder: (_) => widget),
      (route) => false,
    );
  }

  /// Go back to previous screen
  void goBack<T>([T? result]) {
    if (navigator?.canPop() ?? false) {
      navigator?.pop<T>(result);
    }
  }

  /// Go back to a specific route
  void goBackTo(String routeName) {
    navigator?.popUntil(ModalRoute.withName(routeName));
  }

  /// Check if can go back
  bool canGoBack() {
    return navigator?.canPop() ?? false;
  }

  /// Show a dialog
  Future<T?> showAppDialog<T>({
    required Widget dialog,
    bool barrierDismissible = true,
  }) async {
    final ctx = context;
    if (ctx == null) return null;
    
    return showDialog<T>(
      context: ctx,
      barrierDismissible: barrierDismissible,
      builder: (_) => dialog,
    );
  }

  /// Show a bottom sheet
  Future<T?> showAppBottomSheet<T>({
    required Widget Function(BuildContext) builder,
    bool isScrollControlled = false,
    bool isDismissible = true,
  }) async {
    final ctx = context;
    if (ctx == null) return null;
    
    return showModalBottomSheet<T>(
      context: ctx,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      builder: builder,
    );
  }

  /// Show a snackbar
  void showSnackBar(String message, {Duration? duration, SnackBarAction? action}) {
    final ctx = context;
    if (ctx == null) return;
    
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration ?? const Duration(seconds: 3),
        action: action,
      ),
    );
  }
}

/// Route names for the app
class AppRoutes {
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String webview = '/webview';
  static const String itemDetail = '/item-detail';
  static const String giftshop = '/giftshop';
  static const String rewards = '/rewards';
  static const String notifications = '/notifications';
  static const String wallet = '/wallet';
}
