import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wtlc/app/constant/strings.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:rxp2_common/rxcommon.dart';
import '../../../../bubble/loginbyData.dart';

import '../../../../common/common_function/global_controller.dart';
import '../../../../new_ui/theme/app_colors.dart';
import '../../../../new_ui/theme/app_typography.dart';
import '../../../utils/tap_debouncer.dart';
import '../../registration/common_registration.dart';

// ignore: must_be_immutable
class RegisterPage extends StatefulWidget {
  String? title;
  RegisterPage({
    super.key,
    @required this.title,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // ignore: unused_field
  final bool _isCreatingLink = false;
  // ignore: unused_field
  late PersistentTabController _controller;
  // ignore: unused_field
  late bool _hideNavBar;
  late File pageHtmlFile;
  late File pagecssFile;
  late File pagejsFile;
  // ignore: unused_field
  final bool _isSigningIn = false;
  bool isLoading = false;
  String? patronAuthHTMLData = '';
  String? patronGuestHTMLData = '';
  String? errorMessage212 = '';
  final TapDebouncer _tapDebouncer = TapDebouncer();
  @override
  void initState() {
    super.initState();
    setState(() {
      errorMessage();
    });

    // accessingpage();
    /*  setState(() {
       initDynamicLinks(); 
     }); */

    _controller = PersistentTabController();
    _hideNavBar = false;
  }

  @override
  void dispose() {
    // Reset click disabled flag when widget is disposed
    GlobalController.isClickDisabled = false;
    super.dispose();
  }

  Future<void> errorMessage() async {
    String error212 =
        await Common.messageTable.getDefaultErrorCodeMessage('212');
    setState(() {
      errorMessage212 = error212;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isRegister = widget.title == Strings.titleRegisterhere;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Section header - only show for Register (not Login)
          if (isRegister) ...[
            Text(
              Strings.titleMyRewards,
              style: AppTypography.sectionTitle,
            ),
            SizedBox(height: 16.h),
          ],
          // Register/Login button - centered
          Center(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppColors.buttonRadius),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    spreadRadius: 1,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ElevatedButton(
                // onPressed: () async {
                //   if (!GlobalController.isClickDisabled) {
                //     GlobalController.isClickDisabled = true;
                //     if (isRegister) {
                //       await redirectToRegisterPage(context);
                //     } else {
                //       setState(() {
                //         isLoading = true;
                //       });
                //       await userLogin(context);
                //     }
                //     GlobalController.isClickDisabled = false;
                //   }
                // },
                onPressed: () => _tapDebouncer.run(() async {
                  if (isRegister) {
                    await redirectToRegisterPage(context);
                  } else {
                    setState(() {
                      isLoading = true;
                    });
                    await userLogin(context);
                  }
                }),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                      AppColors.primary), // Gold/Primary color
                  foregroundColor:
                      WidgetStateProperty.all(AppColors.textOnPrimary),
                  elevation: WidgetStateProperty.all(0),
                  padding:
                      WidgetStateProperty.all(AppColors.buttonPaddingMedium),
                  minimumSize: WidgetStateProperty.all(
                      Size(0, AppColors.buttonHeightMedium)),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppColors.buttonRadius),
                    ),
                  ),
                ),
                child: Text(
                  widget.title!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textOnPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
