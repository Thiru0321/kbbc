import 'package:kbbc/command_call.dart';
import 'package:kbbc/registerpage/browserviewwidget.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../../app_imports.dart';
import '../../../../bubble/loginbyData.dart';
import '../../../../bubble/selet_bubble.dart';
import '../../../../custom-widget-tabs.widget.dart';
import '../../item/view/item_page.dart';
import '../../facilities/giftshop_page.dart';

// import 'package:rxp2_comms/commonheader.dart';

import 'webview.dart';

Future<void> handleQuickClickItem(
  BuildContext context,
  String title,
  String previewImagePath,
  String actionDescription,
  String itemType,
  String sysId,
  String transId,
  String extUrl,
  String gameTxID,
  String purpose,
  String authflag,
  String uniqueID,
  String transactionDetailID,
) async {
  if (kDebugMode) {
    debugPrint(actionDescription + extUrl);
  }
  if (actionDescription == "SENDAPPLINK") {
  } else if (actionDescription == "APPBROWSER") {
    if (extUrl.isNotEmpty && await canLaunchUrl(extUrl as Uri)) {
      await launchUrl(extUrl as Uri, mode: LaunchMode.inAppBrowserView);
    }
  } else if (actionDescription == "EXTERNALURLS") {
    if (await RXCommon.isInternetConnected() == false) {
      String systemname = await RXP2AppSpecific.getSystemName();
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      if (!context.mounted) return;
      PopUpWidgets.iosStylePopup(context, systemname, errorMessage);
    } else {
      String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
          gameTxID,
          itemType,
          purpose,
          authflag,
          uniqueID,
          transId,
          transactionDetailID);
      if (kDebugMode) {
        debugPrint(updateInfoString);
      }
      if (!context.mounted) return;

      PersistentNavBarNavigator.pushNewScreen(
        pageTransitionAnimation: PageTransitionAnimation.fade,
        context,
        screen: WebView(
            gameB64: '',
            gamePurpose: purpose,
            clickevent: extUrl,
            input: updateInfoString,
            title: title,
            itemType: itemType,
            transId: transId),
        withNavBar: false,
      );

      /*  PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: WebView(
            gameB64: '',
            gamePurpose: '',
            clickevent: extUrl,
            input: '',
            title: title,
            itemType: itemType,
            transId: transId),
        withNavBar: false,
      ); */
    }
  } else if (actionDescription == "PROFILE") {
    if (await Common.userInfoTable.isRegistered() == false) {
      if (!context.mounted) return;
      redirectToRegisterPage(context);
    }
  } else if (actionDescription == "PHOTOGALLERY") {
  } else if (actionDescription == "FEEDBACK") {
    String res = await Common.userInfoTable.getLoggedInStatus();
    String isLogIn = res;
    if (await Common.userInfoTable.isRegistered() == false) {
      if (!context.mounted) return;
      openLoadingDialog(context);
      await RXP2AppSpecific.downloadRegistrationHTML(context);
      if (!context.mounted) return;
      safePop(context, rootNavigator: true);

      if (!context.mounted) return;

      if (isLogIn == '0') {
        CustomWidgetExample.updateIndex(0);
        userLogin(context, close: () {
          CustomWidgetExample.updateIndex(0);
          safePop(context, rootNavigator: true);
        });
      } else {
        redirectToRegisterPage(context);
      }
    } else {
      if (!context.mounted) return;
      if (isLogIn == '0') {
        CustomWidgetExample.updateIndex(0);
        userLogin(context, close: () {
          CustomWidgetExample.updateIndex(0);
          safePop(context, rootNavigator: true);
        });
      } else {
        PopUpWidgets.showonlyLoadingDialog(context);
        CommandCall cmd = CommandCall();
        // Perform your asynchronous operation, e.g., making a network request
        final result = await cmd.getClickItem(itemType, transId);
        final responseData = result['responseData'];
        if (!context.mounted) return;
        safePop(context, rootNavigator: true);
        String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
            gameTxID,
            itemType,
            purpose,
            authflag,
            uniqueID,
            transId,
            transactionDetailID);
        if (!context.mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: BrowserViewWidget(
              title: title,
              /*   title: title,
                  clickevent: result.toString(), */
              htmlData: responseData.toString(),
              hideStatus: false,
              previewImagePath: previewImagePath,
              transId: transId,
              itemType: itemType,
              actionDescription: 'FEEDBACK',
              updateInfoString: updateInfoString),
          withNavBar: false, // OPTIONAL VALUE. True by default.
        );
      }
    }
  } else if (actionDescription == "ORDERNOW") {
  } else if (actionDescription == "BOOKING") {
  } else if (actionDescription == "CLUBCAB") {
  } else if (actionDescription == "MEMBERSHIPEXPIRY") {
  } else if (actionDescription == "CHANGEVENUE") {
  } else if (actionDescription == "GIFTSHOP") {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => GiftshopListPage(ITEM_GIFTSHOP, title)),
    );
  } else if (actionDescription == "CHANGEINTEREST") {
    if (await Common.userInfoTable.isRegistered()) {
      String res = await Common.userInfoTable.getLoggedInStatus();
      String isLogIn = res;
      if (isLogIn == '0') {
        CustomWidgetExample.updateIndex(0);
        if (!context.mounted) return;
        userLogin(context, close: () {
          CustomWidgetExample.updateIndex(0);
          safePop(context, rootNavigator: true);
        });
      } else {
        GlobalController.isBubblePage = true;
        if (!context.mounted) return;
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const BubblePage()));
      }
    } else {
      if (!context.mounted) return;
      GlobalController.isBubblePage = true;
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => const BubblePage()));
    }
  } else if (actionDescription == "FACILITIES1") {
    pushItemPage(context, ITEM_FACILITIES1, title);
  } else if (actionDescription == "FACILITIES2") {
    pushItemPage(context, ITEM_FACILITIES2, title);
  } else if (actionDescription == "FACILITIES3") {
    pushItemPage(context, ITEM_FACILITIES3, title);
  } else if (actionDescription == "FACILITIES4") {
    pushItemPage(context, ITEM_FACILITIES4, title);
  } else if (actionDescription == "FACILITIES5") {
    pushItemPage(context, ITEM_FACILITIES5, title);
  } else if (actionDescription == "FACILITIES6") {
    pushItemPage(context, ITEM_FACILITIES6, title);
  } else if (actionDescription == "FACILITIES7") {
    pushItemPage(context, ITEM_FACILITIES7, title);
  } else if (actionDescription == "FACILITIES8") {
    pushItemPage(context, ITEM_FACILITIES8, title);
  } else if (actionDescription == "FACILITIES9") {
    pushItemPage(context, ITEM_FACILITIES9, title);
  } else if (actionDescription == "FACILITIES10") {
    pushItemPage(context, ITEM_FACILITIES10, title);
  } else if (actionDescription == "FACILITIES11") {
    pushItemPage(context, ITEM_FACILITIES11, title);
  } else if (actionDescription == "FACILITIES12") {
    pushItemPage(context, ITEM_FACILITIES12, title);
  } else if (actionDescription == "FACILITIES13") {
    pushItemPage(context, ITEM_FACILITIES13, title);
  } else if (actionDescription == "FACILITIES14") {
    pushItemPage(context, ITEM_FACILITIES14, title);
  } else if (actionDescription == "FACILITIES15") {
    pushItemPage(context, ITEM_FACILITIES15, title);
  } else if (actionDescription == "FACILITIES16") {
    pushItemPage(context, ITEM_FACILITIES16, title);
  } else if (actionDescription == "FACILITIES17") {
    pushItemPage(context, ITEM_FACILITIES17, title);
  } else if (actionDescription == "FACILITIES18") {
    pushItemPage(context, ITEM_FACILITIES18, title);
  } else if (actionDescription == "FACILITIES19") {
    pushItemPage(context, ITEM_FACILITIES19, title);
  } else if (actionDescription == "FACILITIES20") {
    pushItemPage(context, ITEM_FACILITIES20, title);
  } else if (actionDescription == "FACILITIES21") {
    pushItemPage(context, ITEM_FACILITIES21, title);
  } else if (actionDescription == "ICONNECT") {
    pushItemPage(context, ITEM_EXTERNALURLS, title);
  } else if (actionDescription == "FNB") {
    pushItemPage(context, ITEM_FNB, title);
  } else if (actionDescription == "INFO") {
    pushItemPage(context, ITEM_INFO, title);
  } else if (actionDescription == "EVENTS" || actionDescription == "EVENT") {
    pushItemPage(context, ITEM_EVENT, title);
  } else if (actionDescription == "MYCLUB" || actionDescription == "ABOUTUS") {
    pushItemPage(context, ITEM_ABOUTUS, title);
  } else if (actionDescription == "PROMOTION" ||
      actionDescription == "PROMOTIONS") {
    pushItemPage(context, ITEM_PROMOTION, title);
  } else if (actionDescription == "STAMPIT") {
    //Not used
  } else if (Item.getItemInt(itemType) != ITEM_MASTER) {
    // PopUpWidgets.showonlyLoadingDialog(context);
    await RXP2AppSpecific.handleItemAction(
        context, Constant.systemID, itemType, transId, '', title);
    // bool isExists =
    //     await RXP2AppSpecific.checkItemContentAvailable(itemType, transId);

    // if (isExists) {
    //   List itemInfoData = await Common.itemInfoTable
    //       .getItemInfoDataforItemType(Constant.systemID, itemType, transId);

    //   if (itemInfoData.isNotEmpty) {
    //     String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
    //     String jsFileName = itemInfoData.map((e) => e.jsFileName).join();
    //     final htmlPageContent = await RXP2AppSpecific.getItemContent(
    //         itemType, transId, cssFileName, jsFileName);
    //     String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
    //         "", itemType, "", "", "", transId, "");

    //     PersistentNavBarNavigator.pushNewScreen(
    //       context,
    //       screen: BrowserViewWidget(
    //         title: title,
    //         htmlData: htmlPageContent.toString(),
    //         hideStatus: false,
    //         previewImagePath: previewImagePath,
    //         transId: transId,
    //         itemType: itemType,
    //         updateInfoString: updateInfoString,
    //       ),
    //       withNavBar: false, // OPTIONAL VALUE. True by default.
    //     );
    //   }
    // } else {
    //   String errorMessage = await Common.messageTable.getMessagesByCode('100');

    //   if (await RXCommon.isInternetConnected() == false) {
    //     PopUpWidgets.iosStylePopup(context, Constant.systemID, errorMessage);
    //   } else {
    //     PopUpWidgets.showonlyLoadingDialog(context);

    //     CommandCall cmd = CommandCall();
    //     final result = await cmd.getClickItem(itemType, transId);
    //     final responseData = result['responseData'];
    //     // if (!context.mounted) return;
    //     safePop(context, rootNavigator: true);

    //     PersistentNavBarNavigator.pushNewScreen(
    //       context,
    //       screen: BrowserViewWidget(
    //         transId: transId,
    //         title: title,
    //         /*   title: title,
    //               clickevent: result.toString(), */
    //         htmlData: responseData.toString(),
    //         hideStatus: false,
    //         previewImagePath: previewImagePath,
    //         home: true,
    //       ),
    //       withNavBar: false, // OPTIONAL VALUE. True by default.
    //     );
    //   }
    // }
    // }
  } else {
    PopUpWidgets.showonlyLoadingDialog(context);

    CommandCall cmd = CommandCall();
    final result = await cmd.getClickItem(itemType, transId);
    final responseData = result['responseData'];
    if (!context.mounted) return;
    safePop(context, rootNavigator: true);

    PersistentNavBarNavigator.pushNewScreen(
      context,
      screen: BrowserViewWidget(
        title: title,

        /*   title: title,
                  clickevent: result.toString(), */
        htmlData: responseData.toString(),
        hideStatus: false,
      ),
      withNavBar: false, // OPTIONAL VALUE. True by default.
    );
  }
}

void pushItemPage(BuildContext context, int itemType, String title) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ItemPage(
        menuScreenContext: context,
        hideStatus: true,
        onScreenHideButtonPressed: () {},
        itemType: itemType,
        title: title,
        withNavBar: false,
      ),
    ),
  );
}
