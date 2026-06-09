import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'new_ui.dart';

/// Standalone entry point for testing new UI components.
/// Run with: flutter run -t lib/new_ui/main_new_ui.dart
void main() {
  runApp(const NewUIPreviewApp());
}

class NewUIPreviewApp extends StatelessWidget {
  const NewUIPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'New UI Preview',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const NewUIDemoScreen(),
        );
      },
    );
  }
}
