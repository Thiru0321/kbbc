import 'package:kbbc/app_imports.dart';

void safePop(
  BuildContext? context, {
  bool rootNavigator = false,
}) {
  if (context == null || !context.mounted) return;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;

    final navigator = Navigator.of(context, rootNavigator: rootNavigator);

    if (navigator.canPop()) {
      navigator.pop();
    } else {
      if (kDebugMode) {
        debugPrint(
          "⚠️ Cannot pop. rootNavigator: $rootNavigator",
        );
      }
    }
  });
}
