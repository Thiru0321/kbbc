import 'package:kbbc/app_imports.dart';
import 'dart:math';
import 'dart:ui';
import 'package:kbbc/app/constant/strings.dart';
import 'package:drift/drift.dart' as d;
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';
import 'package:kbbc/new_ui/theme/app_typography.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import '../app/presentation/common/widgets/textfield.dart';
import '../custom-widget-tabs.widget.dart';
import '../persistentBottomNavigationBar/persistent_tab_view.dart';

/// Parses a date string (ISO 8601 or dd/MM/yyyy). Returns null if empty or invalid.
DateTime? _parseDate(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  try {
    final trimmed = value.trim();
    if (trimmed.contains('/')) {
      return DateFormat('dd/MM/yyyy').parse(trimmed);
    }
    return DateTime.parse(trimmed);
  } catch (_) {
    return null;
  }
}

class CustomDialogBoxDob extends StatefulWidget {
  const CustomDialogBoxDob({
    super.key,
  });

  @override
  // ignore: library_private_types_in_public_api
  _CustomDialogBoxDobState createState() => _CustomDialogBoxDobState();
}

class _CustomDialogBoxDobState extends State<CustomDialogBoxDob> {
  final _dobController = TextEditingController();
  final LocalAuthentication auth = LocalAuthentication();

  String authenticationResult = '';
  String authorized = 'Not Authorized';
  bool isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    // initialize();
  }

  @override
  void dispose() {
    _dobController.dispose();
    super.dispose();
  }

  // initialize() async {
  //   bool canCheckBiometrics = await auth.canCheckBiometrics;
  //   if (!canCheckBiometrics) {
  //     setState(() => authenticationResult = '');
  //     return;
  //   }
  //   List<BiometricType> availableBiometrics =
  //       await auth.getAvailableBiometrics();
  //   if (availableBiometrics.contains(BiometricType.face) ||
  //       availableBiometrics.contains(BiometricType.fingerprint)) {
  //     // _authenticate();
  //   }
  // }

/*
  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      setState(() {
        _isAuthenticating = true;
        authorized = 'Authenticating';
      });
      if (_isAuthenticating) {
        authenticated = await auth.authenticate(
          localizedReason: 'Let OS determine authentication method',
          options: const AuthenticationOptions(
            useErrorDialogs: true,
            stickyAuth: false,
          ),
        );
      }

      if (authenticated) {
        var res = await Common.userInfoTable.getUserInfoData();
        String formattedDateDob = res.first.dob.toString();
        final parsedDateTime = _parseDate(formattedDateDob);
        String fDateDob = await Common.getPreferenceString('memberDOB');
        final pDateTime = _parseDate(fDateDob);
        if (parsedDateTime != null && pDateTime != null) {
          final formattedDate =
              DateFormat('dd/MM/yyyy').format(parsedDateTime);
          final fDate = DateFormat('dd/MM/yyyy').format(pDateTime);
          var dob = fDate;
          if (formattedDate == dob) {
            await Common.userInfoTable.insertOrUpdateUserInfoData(
                await Common.userInfoTable.getUserAccountID(),
                const UserInfoCompanion(isLoggedIn: d.Value("1")));

            if (!context.mounted) return;
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: CustomWidgetExample(
                menuScreenContext: context,
                initIndex: 1,
              ),
              withNavBar: false,
            );
            CustomWidgetExample.updateIndex(1);
          }
        }
      }
      setState(() {
        _isAuthenticating = false;
      });
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint(e.toString());
      }
      setState(() {
        _isAuthenticating = false;
        authorized = 'Error - ${e.message}';
      });
      return;
    }
    if (!mounted) {
      return;
    }

    setState(
        () => authorized = authenticated ? 'Authorized' : 'Not Authorized');
  }
*/
  Future authenticateWithBiometrics() async {
    bool authenticated = false;
    try {
      setState(() {
        isAuthenticating = true;
        authorized = 'Authenticating';
      });
      authenticated = await auth.authenticate(
        localizedReason:
            'Scan your fingerprint (or face or whatever) to authenticate',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      setState(() {
        isAuthenticating = false;
        authorized = 'Authenticating';
      });
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint(e.toString());
      }
      setState(() {
        isAuthenticating = false;
        authorized = 'Error - ${e.message}';
      });
      return;
    }
    if (!mounted) {
      return;
    }

    final String message = authenticated ? 'Authorized' : 'Not Authorized';
    // authenticated == true
    //     ? Navigator.push(
    //         context,
    //         MaterialPageRoute(builder: (context) => CircularMenuPage()),
    //       )
    //     : null;
    setState(() {
      authorized = message;
    });
  }

  void formatDOB(String text) {
    // Remove any non-digit characters from the input
    final digitsOnly = text.replaceAll(RegExp(r'\D'), '');

    // Ensure there are enough characters before validating
    if (digitsOnly.length >= 4) {
      final day = int.tryParse(digitsOnly.substring(0, 2));
      final month = int.tryParse(digitsOnly.substring(2, 4));

      if (day != null && month != null) {
        if (day >= 1 && day <= 31 && month >= 1 && month <= 12) {
          // Valid day and month, format and update the input
          final formatted = StringBuffer();
          formatted.write(digitsOnly.substring(0, 2));
          formatted.write('/');
          formatted.write(digitsOnly.substring(2, 4));
          if (digitsOnly.length > 4) {
            formatted.write('/');
            formatted.write(digitsOnly.substring(4, min(8, digitsOnly.length)));
          }

          _dobController.value = _dobController.value.copyWith(
            text: formatted.toString(),
            selection: TextSelection.collapsed(offset: formatted.length),
          );

          setState(() {
            dob = formatted.toString();
          });

          // Remove any previous error message

          return;
        }
      }
    }
  }

  String dob = '';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.background,
          image: DecorationImage(
              image: AssetImage(
                  AppColors.loadingBgPath ?? AppColors.defaultLoadingBgPath),
              fit: BoxFit.cover)),
      child:
          BaseScaffold(backgroundColor: Colors.transparent, body: Container()),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _dobController = TextEditingController();
  final LocalAuthentication auth = LocalAuthentication();

  String authenticationResult = '';
  String authorized = 'Not Authorized';
  bool isAuthenticating = false;
  final FocusNode _nodeText = FocusNode();

  KeyboardActionsConfig _buildConfig(BuildContext context) {
    return KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        // keyboardBarColor: Colors.grey[200],
        nextFocus: true,
        actions: [
          KeyboardActionsItem(
            displayArrows: false,
            focusNode: _nodeText,
          ),
        ]);
  }

  @override
  void initState() {
    super.initState();
    initialize();
  }

  @override
  void dispose() {
    _dobController.dispose();
    super.dispose();
  }

  Future<void> initialize() async {
    if (Platform.isIOS) {
      bool canCheckBiometrics = await auth.canCheckBiometrics;
      if (!canCheckBiometrics) {
        setState(() => authenticationResult = '');
        return;
      }
      List<BiometricType> availableBiometrics =
          await auth.getAvailableBiometrics();
      if (availableBiometrics.contains(BiometricType.face) ||
          availableBiometrics.contains(BiometricType.fingerprint)) {
        updateBiometricMessage();
      }
    } else if (Platform.isAndroid) {
      bool canCheckBiometrics = await auth.canCheckBiometrics;
      if (!canCheckBiometrics) {
        setState(() => authenticationResult = '');
        return;
      }
      List<BiometricType> availableBiometrics =
          await auth.getAvailableBiometrics();
      if (availableBiometrics.contains(BiometricType.face) ||
          availableBiometrics.contains(BiometricType.fingerprint) ||
          availableBiometrics.contains(BiometricType.strong)) {
        updateBiometricMessage();
      } else {}
    }
  }

  Future<void> updateBiometricMessage() async {
    bool authenticated = false;
    String strMsg = 'App requires access to use TouchID for login.';
    List<BiometricType> availableBiometrics =
        await auth.getAvailableBiometrics();
    if (availableBiometrics.contains(BiometricType.face)) {
      strMsg = 'App requires access to use FaceID for login.';
    }
    try {
      setState(() {
        isAuthenticating = true;
        authorized = 'Authenticating';
      });
      authenticated = await auth.authenticate(
        localizedReason: strMsg,
        options: const AuthenticationOptions(
          stickyAuth: true,
        ),
      );
      if (authenticated) {
        var res = await Common.userInfoTable.getUserInfoData();
        String formattedDateDob = res.first.dob.toString();
        final parsedDateTime = _parseDate(formattedDateDob);
        String fDateDob = await Common.getPreferenceString('memberDOB');
        final pDateTime = _parseDate(fDateDob);
        if (parsedDateTime != null && pDateTime != null) {
          final formattedDate = DateFormat('dd/MM/yyyy').format(parsedDateTime);
          final fDate = DateFormat('dd/MM/yyyy').format(pDateTime);
          var dob = fDate;
          if (formattedDate == dob) {
            await Common.userInfoTable.insertOrUpdateUserInfoData(
                await Common.userInfoTable.getUserAccountID(),
                const UserInfoCompanion(isLoggedIn: d.Value("1")));

            if (!mounted) return;
            // Sync GlobalController.isLogIn from DB before switching tab so tab 1
            // builds profile (logged-in) content instead of login placeholder.
            await AuthService.checkAuth();
            if (!mounted) return;
            CustomWidgetExample.updateIndex(1);
            if (!mounted) return;
            _loginClosedAfterSuccess = true;
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          }
        }
      }
      setState(() {
        isAuthenticating = false;
      });
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint(e.toString());
      }
      setState(() {
        isAuthenticating = false;
        authorized = 'Error - ${e.message}';
      });
      return;
    }
    if (!mounted) {
      return;
    }

    setState(
        () => authorized = authenticated ? 'Authorized' : 'Not Authorized');
  }

  // Future _authenticateWithBiometrics() async {
  //   bool authenticated = false;
  //   try {
  //     setState(() {
  //       _isAuthenticating = true;
  //       _authorized = 'Authenticating';
  //     });
  //     authenticated = await auth.authenticate(
  //       localizedReason:
  //           'Scan your fingerprint (or face or whatever) to authenticate',
  //       options: const AuthenticationOptions(
  //         stickyAuth: true,
  //         biometricOnly: true,
  //       ),
  //     );
  //     setState(() {
  //       _isAuthenticating = false;
  //       _authorized = 'Authenticating';
  //     });
  //   } on PlatformException catch (e) {
  //     if (kDebugMode) {
  //       debugPrint(e);
  //     }
  //     setState(() {
  //       _isAuthenticating = false;
  //       _authorized = 'Error - ${e.message}';
  //     });
  //     return;
  //   }
  //   if (!mounted) {
  //     return;
  //   }

  //   final String message = authenticated ? 'Authorized' : 'Not Authorized';
  //   // authenticated == true
  //   //     ? Navigator.push(
  //   //         context,
  //   //         MaterialPageRoute(builder: (context) => CircularMenuPage()),
  //   //       )
  //   //     : null;
  //   setState(() {
  //     _authorized = message;
  //   });
  // }

  void _formatDOB(String text) {
    // Remove any non-digit characters from the input
    final digitsOnly = text.replaceAll(RegExp(r'\D'), '');

    // Ensure there are enough characters before validating
    if (digitsOnly.length >= 4) {
      final day = int.tryParse(digitsOnly.substring(0, 2));
      final month = int.tryParse(digitsOnly.substring(2, 4));

      if (day != null && month != null) {
        //if (day >= 1 && day <= 31 && month >= 1 && month <= 12)
        {
          // Valid day and month, format and update the input
          final formatted = StringBuffer();
          formatted.write(digitsOnly.substring(0, 2));
          formatted.write('/');
          formatted.write(digitsOnly.substring(2, 4));
          if (digitsOnly.length > 4) {
            formatted.write('/');
            formatted.write(digitsOnly.substring(4, min(8, digitsOnly.length)));
          }

          _dobController.value = _dobController.value.copyWith(
            text: formatted.toString(),
            selection: TextSelection.collapsed(offset: formatted.length),
          );

          setState(() {
            dob = formatted.toString();
          });

          return;
        }
      }
    } else {
      _dobController.value = _dobController.value.copyWith(
        text: digitsOnly.toString(),
        selection: TextSelection.collapsed(offset: digitsOnly.length),
      );

      setState(() {
        dob = digitsOnly.toString();
      });
    }
  }

  String dob = '';
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // const SizedBox(height: 32),
          // Instruction text - left aligned
          Text(
            'Enter your Date of Birth',
            textAlign: TextAlign.left,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          // DOB Input Field
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: KeyboardActions(
                    disableScroll: true,
                    config: _buildConfig(context),
                    child: TextField(
                      focusNode: _nodeText,
                      controller: _dobController,
                      maxLength: 8,
                      onChanged: _formatDOB,
                      keyboardType: TextInputType.number,
                      cursorColor: AppColors.primary,
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        hintText: "DD/MM/YY",
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 0,
                        ),
                        hintStyle: AppTypography.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                        ),
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Login Button
          SizedBox(
            width: double.infinity,
            height: AppColors.buttonHeightMedium,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.textOnPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppColors.buttonRadius),
                ),
                elevation: 0,
              ),
              onPressed: () async {
                var res = await Common.userInfoTable.getUserInfoData();
                String formattedDateDob = res.first.dob.toString();
                final parsedDateTime = _parseDate(formattedDateDob);
                String formattedDate = parsedDateTime != null
                    ? DateFormat('dd/MM/yy').format(parsedDateTime)
                    : '';

                if (formattedDate.isNotEmpty && formattedDate == dob) {
                  await Common.userInfoTable.insertOrUpdateUserInfoData(
                      await Common.userInfoTable.getUserAccountID(),
                      const UserInfoCompanion(isLoggedIn: d.Value("1")));
                  GlobalController.isClickDisabled = false;
                  if (!context.mounted) return;
                  await AuthService.checkAuth();
                  if (!context.mounted) return;
                  CustomWidgetExample.updateIndex(1);
                  if (!context.mounted) return;
                  _loginClosedAfterSuccess = true;
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                } else {
                  var errorMessage =
                      await Common.messageTable.getMessagesByCode('25');

                  if (_nodeText.hasFocus) {
                    if (!context.mounted) return;
                    FocusScope.of(context).unfocus();
                    await Future.delayed(const Duration(milliseconds: 500));
                  }
                  if (!context.mounted) return;
                  PopUpWidgets.iosStylePopup(
                    context,
                    await RXP2AppSpecific.getSystemName(),
                    errorMessage,
                  );
                }
              },
              child: Text(
                Strings.login,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

BuildContext? userLoginPopupContext;

/// When true, login modal was closed after successful auth; do not reset tab to 0.
bool _loginClosedAfterSuccess = false;

Future<void> userLogin(BuildContext context, {Function()? close}) async {
  RXP2AppSpecific.browserViewContext = null;

  var islogin = await Common.userInfoTable.getLoggedInStatus();
  if (!context.mounted) return; // Check if context is still valid after async
  islogin != "1"
      ? await showModalBottomSheet<void>(
          isScrollControlled: true,
          context: context,
          backgroundColor: Colors.transparent,
          isDismissible: true,
          useRootNavigator: true,
          builder: (BuildContext context) {
            userLoginPopupContext = context;
            return const _LoginScreenFullPage();
          },
        )
      : null;
}

class _LoginScreenFullPage extends StatelessWidget {
  const _LoginScreenFullPage();

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) {
          if (_loginClosedAfterSuccess) {
            _loginClosedAfterSuccess = false;
            return;
          }
          CustomWidgetExample.updateIndex(0);
        },
        child: homeBaseScaffold(
          context,
          'LOGIN',
          '',
          LoginScreen(),
          0,
          showBackButton: false,
          showCloseButton: true,
          onCloseTap: () {
            if (context.mounted) {
              Navigator.pop(context);
              CustomWidgetExample.updateIndex(0);
            }
          },
        )

        //  Material(
        //   color: Colors.transparent,
        //   child: Container(
        //     height: screenHeight,
        //     decoration: BoxDecoration(
        //       color: AppColors.background,
        //     ),
        //     child: SafeArea(
        //       top: false,
        //       bottom: false,
        //       child: Column(
        //         children: [
        //           // Header with title
        //           Container(
        //             width: double.infinity,
        //             padding: const EdgeInsets.only(top: 60, bottom: 30),
        //             decoration: BoxDecoration(
        //               color: AppColors.primary, // Solid primary color
        //             ),
        //             child: Stack(
        //               alignment: Alignment.center,
        //               children: [
        //                 // Centered LOGIN title
        //                 Padding(
        //                   padding: const EdgeInsets.only(top: 10),
        //                   child: Text(s
        //                     'LOGIN',
        //                     style: AppTypography.headlineLarge.copyWith(
        //                       color: AppColors.textOnPrimary,
        //                       fontWeight: FontWeight.bold,
        //                     ),
        //                   ),
        //                 ),
        //                 // Close button on the right
        //                 Positioned(
        //                   right: 8,
        //                   top: 10,
        //                   child: IconButton(
        //                     onPressed: () {
        //                       if (context.mounted) {
        //                         Navigator.pop(context);
        //                         CustomWidgetExample.updateIndex(0);
        //                       }
        //                     },
        //                     icon: Icon(
        //                       Icons.close,
        //                       size: 28,
        //                       color: AppColors.textOnPrimary,
        //                     ),
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           ),

        //           // Content
        //           Expanded(
        //             child: SingleChildScrollView(
        //               padding: const EdgeInsets.symmetric(horizontal: 24),
        //               child: const LoginScreen(),
        //             ),
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
        );
  }
}
