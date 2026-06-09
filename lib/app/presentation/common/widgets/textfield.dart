import 'package:wtlc/app_imports.dart';
import 'package:flutter/services.dart';
import '../../../../common/widget/custom_text.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../../new_ui/theme/theme_service.dart';
import '../../../../new_ui/theme/app_typography.dart';
import '../../../../new_ui/widgets/header/app_header.dart';
import '../../../constant/asset_images.dart';
import '../../../constant/custom_text_style.dart';
import '../../../constant/strings.dart';
import '../appbar/appbarnone.dart';
import '../appbar/item_appbar_largeheader.dart';
import '../appbar/item_appbar_smallheader.dart';
import 'package:wtlc/app/utils/wallet_utils.dart';
// import 'package:rxp2_comms/commonheader.dart';

bool _isShowPopup = false;
bool _isStopPass = true;
TextField textField(BuildContext context, String hint, TextInputType inputType,
    TextInputAction action, TextEditingController controller) {
  return TextField(
    controller: controller,
    keyboardType: inputType,
    textInputAction: action,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    cursorHeight: 20,
    cursorColor: Theme.of(context).secondaryHeaderColor,
    autofocus: false,
    style: CustomTextStyle.getTextFieldStyle(Colors.black),
    decoration: InputDecoration(
      hintText: hint,
      fillColor: Theme.of(context).colorScheme.surface,
      filled: true,
      hintStyle: const TextStyle(
          fontFamily: Constant.fontFamily,
          color: Color.fromARGB(255, 138, 136, 136)),
      prefixIcon: Padding(
        padding: const EdgeInsets.all(12),
        child: svgPicture(
          assetPath: AppAssets.wtlcFormUser,
          color: Theme.of(context).primaryColor,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      border: textBorder(),
      enabledBorder: textBorder(),
      focusedBorder: textBorder(),
    ),
  );
}

List<String> monthList = [
  "Month",
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec"
];

Future _showMonthList(
    BuildContext context, TextEditingController monthController) {
  return showDialog(
    barrierColor: ThemeColors.popupBackgroundColor,
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
          content: SizedBox(
              height: MediaQuery.of(context).size.height - 200,
              width: 100,
              child: ListView.builder(
                  shrinkWrap: false,
                  itemCount: monthList.length,
                  itemBuilder: (BuildContext context, int index) {
                    return ListTile(
                      title: Text(
                          textScaler: const TextScaler.linear(1.0),
                          monthList[index],
                          style: CustomTextStyle.getDescStyle(Colors.black)),
                      onTap: () {
                        monthController.text = monthList[index];
                        safePop(context);

                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                    );
                  })));
    },
  );
}

Widget textFieldDOB(
    BuildContext context,
    TextEditingController dateController,
    TextEditingController monthController,
    TextEditingController yearController) {
  return Container(
    decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(30)),
    child: IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: textField(context, Strings.date, TextInputType.number,
                TextInputAction.done, dateController),
          ),
          verticleDivider(context),
          Expanded(
            child: TextField(
              onTap: () {
                if (kDebugMode) {
                  debugPrint('month field is tapped');
                }
                FocusManager.instance.primaryFocus?.unfocus();
                _showMonthList(context, monthController);
              },
              controller: monthController,
              readOnly: true,
              textAlignVertical: TextAlignVertical.center,
              textAlign: TextAlign.center,
              showCursor: false,
              keyboardAppearance: null,
              style: CustomTextStyle.getTextFieldStyle(Colors.black),
              decoration: InputDecoration(
                hintText: Strings.month,
                fillColor: Colors.transparent,
                filled: true,
                hintStyle: const TextStyle(
                    fontFamily: Constant.fontFamily,
                    color: Color.fromARGB(255, 138, 136, 136)),
                suffixIcon: const Icon(Icons.keyboard_arrow_down),
                prefixIconColor: Theme.of(context).dividerColor,
                contentPadding: const EdgeInsets.all(-2),
                border: textBorder(),
                enabledBorder: textBorder(),
                focusedBorder: textBorder(),
              ),
            ),
          ),
          verticleDivider(context),
          Expanded(
            child: textField(context, Strings.year, TextInputType.number,
                TextInputAction.next, yearController),
          ),
        ],
      ),
    ),
  );
}

OutlineInputBorder textBorder() {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(30),
    borderSide: const BorderSide(color: Colors.white, width: 2),
  );
}

VerticalDivider verticleDivider(BuildContext context) {
  return VerticalDivider(
    color: Theme.of(context).secondaryHeaderColor,
    thickness: 0.5,
    indent: 5,
    endIndent: 5,
  );
}

Widget emptyResponse(BuildContext context, title) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          AppImages.placholderImagepath,
          height: 50,
          width: 50,
        ),
        const SizedBox(
          height: Constant.padding20,
        ),
        Text(
          title,
          textScaler: const TextScaler.linear(1.0),
          textAlign: TextAlign.center,
          style: CustomTextStyle.getTitleStyle(Colors.white),
        ),
      ],
    ),
  );
}

Padding textNote(BuildContext context, title) {
  return Padding(
    padding: const EdgeInsets.only(
        left: Constant.padding25, right: Constant.padding25),
    child: Text(
      title,
      textScaler: const TextScaler.linear(1.0),
      textAlign: TextAlign.center,
      style: CustomTextStyle.getAppBarTitleStyle(Colors.white),
    ),
  );
}

Widget emptyAlert(BuildContext context, title) {
  return AlertDialog(
    title: const Text(
      "",
      textScaler: TextScaler.linear(1.0),
    ),
    content: Text(
      'No $title',
      textScaler: const TextScaler.linear(1.0),
      style: CustomTextStyle.getDescStyle(Colors.black),
    ),
    actions: <Widget>[
      TextButton(
        onPressed: () {
          safePop(context);
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          child: Text(
            "ok",
            textScaler: const TextScaler.linear(1.0),
            style: CustomTextStyle.getDescStyle(Colors.black),
          ),
        ),
      ),
    ],
  );
}

Align underlineText(BuildContext context, String title, Alignment alignment) {
  return Align(
    alignment: alignment,
    child: Text(
      title,
      textScaler: const TextScaler.linear(1.0),
      style: TextStyle(
        fontFamily: Constant.fontFamily,
        shadows: [
          Shadow(
              color: Theme.of(context).colorScheme.surface,
              offset: const Offset(0, -1))
        ],
        color: Colors.transparent,
        decoration: TextDecoration.underline,
        decorationColor: Theme.of(context).colorScheme.surface,
        decorationStyle: TextDecorationStyle.solid,
        decorationThickness: 2,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

Align richText(BuildContext context, String title, String title1) {
  return Align(
      alignment: Alignment.center,
      child: RichText(
        text: TextSpan(
          children: <TextSpan>[
            TextSpan(
              text: title,
              style: TextStyle(
                fontFamily: Constant.fontFamily,
                shadows: [
                  Shadow(
                      color: Theme.of(context).colorScheme.surface,
                      offset: const Offset(0, -1))
                ],
                color: Colors.transparent,
                decoration: TextDecoration.underline,
                decorationColor: Theme.of(context).colorScheme.surface,
                decorationStyle: TextDecorationStyle.solid,
                decorationThickness: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
                text: title1,
                style: const TextStyle(
                  fontFamily: Constant.fontFamily,
                  fontWeight: FontWeight.bold,
                )),
          ],
        ),
        textScaler: const TextScaler.linear(1.0),
      ));
}

ElevatedButton button(BuildContext context, String text, Widget memberReg,
    List<TextEditingController> controller) {
  return ElevatedButton(
    onPressed: () {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => memberReg));
    },
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.all(const Color(0xFFB7852F)),
      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Constant.borderWidth16),
        ),
      ),
    ),
    child: Text(
      text,
      textScaler: const TextScaler.linear(1.0),
      style: CustomTextStyle.getTitleStyle(Colors.white),
    ),
  );
}

/// Section title for home page widgets (My Rewards, Gift Shop, etc.)
/// Uses 20px font with theme text primary color
CustomText homeWidgettitle(BuildContext context, String title) {
  return CustomText(
    text: title,
    textAlign: TextAlign.left,
    style: AppTypography.sectionTitle,
  );
}

Widget homeBaseScaffold(
  BuildContext context,
  String title,
  String imageName,
  Widget bodyBlock,
  int type, {
  bool showBackButton = true,
  void Function()? onBackTap,
  bool showCloseButton = false,
  void Function()? onCloseTap,
}) {
  // Use theme background color for consistent styling across all pages
  final bgColor = ThemeService.isInitialized
      ? ThemeService.current.background
      : const Color(0xFFF7F2E8); // Fallback cream

  // AppHeader uses a minimum top padding internally; we mirror it here for
  // consistent close button positioning on inner pages.
  final topPadding = MediaQuery.of(context).padding.top > 44.0
      ? MediaQuery.of(context).padding.top
      : 44.0;

  return BaseScaffold(
    backgroundColor: bgColor,
    body: Column(
      children: [
        // Inner page header (extends under status bar)
        Stack(
          children: [
            AppHeader(
              isInnerPage: true,
              title: title,
              onBackTap: showBackButton
                  ? () => onBackTap == null
                      ? Navigator.of(context).pop()
                      : onBackTap()
                  : null,
              skipSafeArea: true, // Allow header to extend under status bar
            ),
            if (showCloseButton)
              Positioned(
                right: 8,
                top: topPadding + 6,
                child: IconButton(
                  onPressed: () {
                    if (onCloseTap != null) {
                      onCloseTap();
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  icon: const Icon(
                    Icons.close,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        // Page content with 16px top padding
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: bodyBlock,
          ),
        ),
      ],
    ),
  );
}

AppBar homeBaseScaffoldAppBar(
    BuildContext context, String title, String imageName, int type) {
  if (type == 2) {
    return appbarLarge(context, title, imageName);
  } else if (type == 1) {
    return appbarSmall(context, title);
  } else {
    return appbarnone(context, title);
  }
}

Padding appleWallet(BuildContext context) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 5.w),
    child: SizedBox(
      height: 42.w,
      width: double.infinity,
      child: ElevatedButton(
        style: ButtonStyle(
          overlayColor:
              const WidgetStatePropertyAll(Color.fromARGB(26, 255, 255, 255)),
          backgroundColor:
              WidgetStateProperty.all(const Color.fromARGB(255, 0, 0, 0)),
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(
                color: Color.fromARGB(255, 255, 255, 255),
              ),
            ),
          ),
        ),
        onPressed: () => WalletUtils.addPassToWallet(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            svgPicture(
              assetPath: BrandingAssets.appleWallet,
              height: 24.w,
            ),

            // Image.network(
            //   'https://www.macworld.com/wp-content/uploads/2023/01/wallet-icon-macos-preference.png?resize=1200%2C800&quality=50&strip=all',
            //   height: 24.w,
            // ),
            // SizedBox(
            //   width: 8.w,
            // ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Text(
                'Add to Apple Wallet',
                textScaler: const TextScaler.linear(1.0),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Padding googleWallet(BuildContext context) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 5.w),
    child: SizedBox(
      height: 42.w,
      width: double.infinity,
      child: ElevatedButton(
        style: ButtonStyle(
            overlayColor:
                const WidgetStatePropertyAll(Color.fromARGB(26, 255, 255, 255)),
            backgroundColor:
                WidgetStateProperty.all(const Color.fromARGB(255, 0, 0, 0)),
            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                    side: const BorderSide(
                        color: Color.fromARGB(255, 255, 255, 255))))),
        onPressed: () => WalletUtils.addPassToWallet(context),
        child: Image.asset(
          BrandingAssets.googleWalletButton,
          // height: 30.w,
          // width: 48.w,
          fit: BoxFit.cover,
        ),

        //  SvgPicture.asset(
        //   'assets/wallet/add_to_google_wallet.svg',
        //   height: 30.w,
        //   width: 48.w,
        // ),
        //   Row(
        //     mainAxisAlignment: MainAxisAlignment.center,
        //     children: [
        //       SvgPicture.asset(
        //         'assets/wallet/googleWallet.svg',
        //         height: 30.w,
        //         width: 48.w,
        //       ),
        //       // Image.network(
        //       //   'https://kstatic.googleusercontent.com/files/4aa2f7ef663ecf9f671bb0017c9a6320c75c4039ae0a318dc149cc07e521c8e5da01f6b8f48b7e79c71bac8809e8bf5f75251244665b0bc9c62b434a3f8d9044',
        //       //   height: 30,
        //       // ),
        //       const SizedBox(
        //         width: 14.0,
        //       ),
        //       const Text(textScaler: const TextScaler.linear(1.0),
        //         'Add To Google Wallet',
        //         style: TextStyle(
        //             fontFamily: Constant.fontFamily,
        //             color: Colors.white,
        //             fontSize: 18),
        //       )
        //     ],
        //   ),
      ),
    ),
  );
}

//           String accountID = await Common.userInfoTable.getUserAccountID();
//           String passURL = await RXCommon.getDeviceAppFeature
//               .getDeviceAppFutureMessage(DeviceAppFeatures.DAF_RXPASSWALLET);

//           Map<String, dynamic> inputData = {
//             'passURL': Common.replaceNullsWithEmpty(passURL),
//             'accountID': accountID,
//             'systemID': Constant.systemID,
//             'venueSID': Constant.systemID,
//           };

//           RXPass pass = RXPass();
//           String googlePassURL = await pass.addPassestoGoogleWallet(inputData);

//           if (googlePassURL.isNotEmpty) {
//             await launchUrl(Uri.parse(googlePassURL));
//           }

//           if (!context.mounted) return;
//           safePop(context, rootNavigator: true);
//         }
//       },
//       child: Container(
//         height: 48.w,
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             SvgPicture.asset(
//               'assets/wallet/add_to_google_wallet.svg',
//               height: 46.w,
//               width: 30.w,
//             ),
//             // Add any additional icons or elements here
//           ],
//         ),
//       ),
//     ),
//   );
// }

// Now, in the widget's image property of your first example:
/* return  (imageUrl != null) // Only use the network image if the url is not null
  ? Image.network(
      imageUrl ,
      loadingBuilder: (context, child, loadingProgress) =>
          (loadingProgress == null) ? child : CircularProgressIndicator(),
      errorBuilder: (context, error, stackTrace) => noImage,
    )
  : noImage  as ImageProvider ; */

/*  String birthDateValidator(String value) {
final DateTime now = DateTime.now();
final DateFormat formatter = DateFormat('yyyy');
final String formatted = formatter.format(now);
String str1 = value;
List<String> str2 = str1.split('/');
String month = str2.isNotEmpty ? str2[0] : '';
String day = str2.length > 1 ? str2[1] : '';
String year = str2.length > 2 ? str2[2] : '';
if (value.isEmpty) {
  return 'BirthDate is Empty';
} else if (int.parse(month) > 13) {
  return 'Month is invalid';
} else if (int.parse(day) > 32) {
  return 'Day is invalid';
} else if ((int.parse(year) > int.parse(formatted))) {
  return 'Year is invalid';
} else if((int.parse(year) < 1920)){
  return 'Year is invalid';
}
return null;
} */
Future<void> loadingDialog(BuildContext context) async {
  _isShowPopup = true;
  await showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      void checkInternetConnection() async {
        while (true) {
          if (await RXCommon.isInternetConnected() == false) {
            if (!context.mounted) return; //RX_TESTING
            safePop(context, rootNavigator: true);
            String errorMessage =
                await Common.messageTable.getMessagesByCode('100');
            if (!context.mounted) return; //RX_TESTING
            PopUpWidgets.iosStylePopup(
                context, await RXP2AppSpecific.getSystemName(), errorMessage);
            _isStopPass = false;
            break;
          }
          await Future.delayed(const Duration(seconds: 2));
        }
      }

      // // Start checking internet connection
      checkInternetConnection();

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
  _isShowPopup = false;
}
