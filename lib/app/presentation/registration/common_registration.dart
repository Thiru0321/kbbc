import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/app/constant/strings.dart';
import 'package:wtlc/app_imports.dart';
import 'package:wtlc/custom-widget-tabs.widget.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';

import '../../../common/common_function/commonFunction.dart';
import '../../../registerpage/browserviewwidget.dart';
import '../../../registerpage/commonregister.dart';

import '../../../registerpage/memberregister.dart';

Future<void> redirectToRegisterPage(BuildContext context,
    {bool forceReregister = false, bool isGuest = false}) async {
  try {
    bool isPatronSignInEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXPATRONSIGNIN);

    CustomWidgetExample.isDialogOpen = false;
    GlobalController.uiMsgStackStreamListener = false;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    debugPrint("Attadance = ${prefs.getString('lastExecutionDate')}");
    await prefs.setString('lastExecutionDate', '');
    bool isInternetConnected = await RXCommon.isInternetConnected();
    Map<String, dynamic> result = await RXP2AppSpecific.accessingPage();
    // log(result.toString());
    bool isExists = result['isExists'];
    patronAuthHTMLData = result['patronAuthHTMLData'];
    patronGuestHTMLData = result['guestPageContentData'];

    if (isExists) {
      if (forceReregister) {
        CustomWidgetExample.updateIndex(0);
      }
      if (!context.mounted) return;
      await dismissKeyboardForModalOverlay(context);
      if (!context.mounted) return;
      PersistentNavBarNavigator.pushNewScreen(
        pageTransitionAnimation: PageTransitionAnimation.fade,
        context,
        screen: isPatronSignInEnabled
            ? BrowserViewWidget(
                htmlData: isGuest ? patronGuestHTMLData : patronAuthHTMLData!,
                title: isGuest ? Strings.guestReg : Strings.memberReg,
                hideStatus: true,
                home: true,
                itemType: 'MEMBER',
              )
            : isGuest
                ? memregister(
                    memberpath: patronGuestHTMLData!,
                    w: patronAuthHTMLData!,
                    home: true,
                  )
                : Commonregister(
                    memberpath: patronAuthHTMLData!,
                    guest: patronGuestHTMLData!,
                    w: patronAuthHTMLData!,
                    home: true,
                    profileRewards: true),
        withNavBar: false, // OPTIONAL VALUE. True by default.
      );
    } else if (!isInternetConnected && patronAuthHTMLData == '') {
      var error212 = await Common.messageTable.getMessagesByCode('212');
      if (!context.mounted) return;
      await showNoInternetPopup(context, error212);
    } else {
      if (!context.mounted) return;
      await dismissKeyboardForModalOverlay(context);
      if (!context.mounted) return;
      openLoadingDialog(context);
      try {
        await RXP2AppSpecific.downloadRegistrationHTML(context);
        if (!context.mounted) return;
        // Close loading dialog using root navigator (showDialog uses root overlay)
        final rootNav = Navigator.of(context, rootNavigator: true);
        if (rootNav.canPop()) {
          rootNav.pop();
        }
        Map<String, dynamic> result = await RXP2AppSpecific.accessingPage();

        patronAuthHTMLData = result['patronAuthHTMLData'];
        patronGuestHTMLData = result['guestPageContentData'];
        if (!context.mounted) return;
        await dismissKeyboardForModalOverlay(context);
        if (!context.mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          pageTransitionAnimation: PageTransitionAnimation.fade,
          context,
          screen: isPatronSignInEnabled
              ? BrowserViewWidget(
                  htmlData: isGuest ? patronGuestHTMLData : patronAuthHTMLData!,
                  title: isGuest ? Strings.guestReg : Strings.memberReg,
                  hideStatus: true,
                  home: true,
                  itemType: 'MEMBER',
                )
              : isGuest
                  ? memregister(
                      memberpath: patronGuestHTMLData!,
                      w: patronAuthHTMLData!,
                      home: true,
                    )
                  : Commonregister(
                      memberpath: patronAuthHTMLData!,
                      guest: patronGuestHTMLData!,
                      w: patronAuthHTMLData!,
                      home: true,
                      profileRewards: true),
          withNavBar: false, // OPTIONAL VALUE. True by default.
        );
      } catch (e) {
        // Close loading dialog on error so it does not stay on screen
        if (context.mounted) {
          final rootNav = Navigator.of(context, rootNavigator: true);
          if (rootNav.canPop()) {
            rootNav.pop();
          }
        }
        debugPrint(e.toString());
      }
    }
  } catch (e) {
    debugPrint(e.toString());
  }
}
