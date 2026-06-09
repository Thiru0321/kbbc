import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wtlc/app/presentation/common/pages/quickviewclick.dart';
import 'package:wtlc/app/presentation/common/pages/webview.dart';
import 'package:wtlc/app/presentation/facilities/giftshop_page.dart';
import 'package:wtlc/app/presentation/item/view/item_page.dart';
import 'package:wtlc/app/presentation/registration/common_registration.dart';
import 'package:wtlc/custom-widget-tabs.widget.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:wtlc/registerpage/browserviewwidget.dart';
import 'package:location/location.dart' as loc;
import 'package:path_provider/path_provider.dart';
import 'package:push/push.dart';
import 'package:rxp2_apple_passkit/apple_passkit.dart';
import 'package:rxp2_common/data/datasources/deviceappfeature_datasource.dart';
import 'package:rxp2_common/data/datasources/message_datasource.dart';
import '../app/constant/deviceappfeatures.dart';
import '../app/constant/strings.dart';
import '../app/presentation/common/pages/item_click.dart';
import '../app_imports.dart';
import '../bubble/loginbyData.dart';
import '../bubble/selet_bubble.dart';
import '../command_call.dart';
import '../push/rxp2app.dart';
import '../registerpage/commonregister.dart';
import '../registerpage/memberregister.dart';

var islocation = false;

class RXP2AppSpecific {
  static int pushMessageID = 0;
  static final CommandCall cmdcall = CommandCall();
  static final applePasskitPlugin = ApplePassKit();
  static late BuildContext rewardsViewContext;
  static BuildContext? moreMenuViewContext;
  static BuildContext? notificationViewContext;
  static late BuildContext homeViewContext;
  static late BuildContext whatsOnViewContext;
  static BuildContext? browserViewContext;
  static BuildContext? browserViewInnerContext;
  static String profileupdate = '';
  static String updateStopthisContext = '';
  static late BuildContext profileViewContext;
  static late BuildContext popupViewContext;
  static String browserViewItemtype = '';
  static bool browserGuest = false;

  static String getQueryStringValue(String inputString, String key) {
    final keyValuePairs = inputString.split('&');
    for (final pair in keyValuePairs) {
      final parts = pair.split('=');
      if (parts[0] == key) {
        return parts[1];
      }
    }
    return '';
  }

  static String handleMobileNoFormat(String mobileNumber) {
    try {
      if (mobileNumber.startsWith('04')) {
        return mobileNumber;
      } else if (mobileNumber.startsWith('+614')) {
        return mobileNumber.replaceAll('+614', '04');
      } else if (mobileNumber.startsWith('614')) {
        return mobileNumber.replaceAll('614', '04');
      }
    } catch (ex) {
      if (kDebugMode) {
        debugPrint("Error formatting phone number: $ex");
      }
    }
    return mobileNumber;
  }

  /// Dismiss full screens pushed with
  /// [PersistentNavBarNavigator.pushNewScreen] and `withNavBar: false`.
  ///
  /// Those routes use the **root** navigator; [Navigator.of](context) without
  /// `rootNavigator: true` only sees the tab nested navigator, so
  /// [NavigatorState.canPop] stays false and deeplink tab changes (e.g. What's
  /// On after About Us WebView) appear to do nothing.
  ///
  /// Uses the root [Navigator] from Flutter; behaviour is the same on iOS and
  /// Android whenever overlays were pushed with `rootNavigator: true`.
  static void popRootNavigatorToMainShell(BuildContext context) {
    if (!context.mounted) return;
    final NavigatorState rootNav =
        Navigator.of(context, rootNavigator: true);
    if (rootNav.canPop()) {
      rootNav.popUntil((route) => route.isFirst);
    }
  }

  static Future<void> handleDynamicLink(
      dynamicLink, String? userEmail, BuildContext context) async {
    if (dynamicLink == null) return;
    Uri? deepLink;
    try {
      // 🔹 Handle normal RBase string link
      if (dynamicLink is String) {
        deepLink = Uri.parse(dynamicLink);
      }
      // 🔹 Handle Uri directly (optional safety)
      else if (dynamicLink is Uri) {
        deepLink = dynamicLink;
      } else {
        if (kDebugMode) {
          debugPrint(
              "Unsupported dynamic link type: ${dynamicLink.runtimeType}");
        }
        return;
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Invalid dynamic link: $e");
      return;
    }

    // 🔹 Existing logic to process the link
    if (kDebugMode) debugPrint("Received deep link: $deepLink");

    final String? appdata = deepLink.queryParameters['appdata'];

    if (appdata != null) {
      final String decodedAppdata = utf8.decode(base64.decode(appdata));
      if (decodedAppdata.contains("CONTENTREDIRECT")) {
        await commonAppData(decodedAppdata, context);
      } else if (decodedAppdata.contains("EXTERNALURLS")) {
        await handleExternalUrls(decodedAppdata, context);
      } else if (decodedAppdata.contains("LISTITEMREDIRECT")) {
        await handleListItemRedirect(decodedAppdata, context);
      } else if (decodedAppdata.contains("SCREENREDIRECT")) {
        await handleScreenRedirect(decodedAppdata, context);
      }
    }
    if (!context.mounted) return; //RX_TESTING
    handleLink(deepLink, userEmail, context);
  }

  static Future<void> commonAppData(
      String decodedAppdata, BuildContext context) async {
    List<String> parts = decodedAppdata.split('^');

    if (parts.length > 1) {
      String query = parts[1];

      // Split the query parameters by the '&' character
      List<String> queryParams = query.split('&');

      // Create a Map to store the key-value pairs of the query parameters
      Map<String, String> queryParamsMap = {};

      for (String param in queryParams) {
        // Split each query parameter by the '=' character to get the key-value pair
        List<String> keyValue = param.split('=');

        if (keyValue.length == 2) {
          String key = keyValue[0];
          String value = keyValue[1];

          // Store the key-value pair in the map
          queryParamsMap[key] = value;
        }
      }

      // Access the values of ITEMTYPE, TXID, and ITEMTITLE from the map

      String linkItemType = queryParamsMap['ITEMTYPE'] ?? '';
      String linkTXID = queryParamsMap['TXID'] ?? '';
      String linkItemTitle = queryParamsMap['ITEMTITLE'] ?? '';
      String titleRegExp = queryParamsMap['CONTENTTITLE'] ?? '';
      String decodedTitle =
          Uri.decodeComponent(titleRegExp.replaceAll('+', ' '));
      String replacedTitle = decodedTitle.replaceAll("+", " ");
      // String sfasd = ItemData
      // String linkItemSystemId = queryParamsMap['SystemID'] ?? '';
      bool handleMoreAction = true;

      // Dismiss root full screens (e.g. About Us BrowserView) before handling
      // the next deeplink so LISTITEMREDIRECT / tab changes are visible.
      if (!context.mounted) return; //RX_TESTING
      popRootNavigatorToMainShell(context);

      if (linkItemType != "GIFTSHOP" && linkItemType != "MYOFFERS") {
        await handleItemAction(
          context,
          Constant.systemID,
          linkItemType,
          linkTXID,
          replacedTitle,
          linkItemTitle,
        );
      } else if (linkItemType == "GIFTSHOP") {
        if (await RXCommon.isInternetConnected() == false) {
          handleMoreAction = false;
          String errorMessage =
              await Common.messageTable.getMessagesByCode('100');
          if (!context.mounted) return;
          PopUpWidgets.iosStylePopup(context, Constant.systemID, errorMessage);
        }

        if (handleMoreAction) {
          final RXCommon sync = RXCommon();
          final Map<String, dynamic> syncRequest = {
            'appSpecificVersion':
                await RXP2AppSpecific.getAppSpecificVersion(),
            'appSpecificBuild':
                await RXP2AppSpecific.getAppSpecificBuild(),
            'appSystemID': Constant.systemID,
            'deviceType': 'RXMEMBER',
            'skinType': await RXP2AppSpecific.getSkinType(),
          };
          try {
            await sync.get502CmdForItemComp(
                ITEM_GIFTSHOP, syncRequest);
          } catch (_) {}

          if (!context.mounted) return;
          await handleClickItem(
              context,
              replacedTitle,
              '',
              '',
              linkItemType,
              Constant.systemID,
              linkTXID,
              '',
              '',
              '',
              '',
              '',
              '',
              linkTXID);
        }
      } else {
        final RXCommon command502 = RXCommon();

        Map<String, dynamic> itemRequestData = {
          'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
          'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
          'appSystemID': Constant.systemID,
          'deviceType': 'RXMEMBER',
          'skinType': await RXP2AppSpecific.getSkinType(),
        };

        Map<String, dynamic> result = await command502.get502CmdForItemComp(
            Item.getItemInt(linkItemType), itemRequestData);
        if (result['serverResult'] == true) {
          if (!context.mounted) return; //RX_TESTING
          await handleItemAction(
            context,
            Constant.systemID,
            linkItemType,
            linkTXID,
            replacedTitle,
            linkItemTitle,
          );
        }
      }
    }
  }

  static Future<void> handleItemAction(
      BuildContext context,
      String systemID,
      String linkItemType,
      String linkTXID,
      String replacedTitle,
      String linkItemTitle) async {
    List itemData = await Common.itemCompTable
        .getItemCompDataforTransactionID(systemID, linkItemType, linkTXID);

    String extURL = '';

    if (itemData.isNotEmpty) {
      var item = itemData[0];

      if (item.itemActionDescription == 'EXTERNALURLS') {
        extURL = item.extURL;
        if (kDebugMode) {
          debugPrint(extURL);
        }
        if (!context.mounted) return; //RX_TESTING
        await handleQuickClickItem(
          context,
          item.title.toString(),
          item.quickViewImagePath.toString(),
          item.itemActionDescription.toString(),
          item.itemType,
          item.venueSystemID.toString(),
          item.transactionID.toString(),
          item.extURL.toString(),
          '',
          '',
          '',
          '',
          '',
        );
      } else {
        var item = itemData[0];
        List itemInfoData = await Common.itemInfoTable
            .getItemInfoDataforItemType(systemID, linkItemType, linkTXID);
        extURL = item.extURL;
        bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
            linkItemType, linkTXID);

        if (isExists) {
          if (itemInfoData.isNotEmpty) {
            String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
            String jsFileName = itemInfoData.map((e) => e.jsFileName).join();

            final htmlPageContent = await RXP2AppSpecific.getItemContent(
                linkItemType, linkTXID, cssFileName, jsFileName);

            String updateInfoString =
                await RXP2AppSpecific.frameUpdateInfoJSCode(
                    "", linkItemType, "", "", "", linkTXID, "");

            if (!context.mounted) return; //RX_TESTING
            popRootNavigatorToMainShell(context);
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: BrowserViewWidget(
                title: replacedTitle.isEmpty
                    ? item.title.toString()
                    : replacedTitle,
                htmlData: htmlPageContent.toString(),
                hideStatus: false,
                previewImagePath: '',
                transId: linkTXID,
                itemType: linkItemType,
                updateInfoString: updateInfoString,
              ),
              withNavBar: false,
            );
          } else if (linkItemType.trim().toUpperCase() == 'PROMOTION') {
            if (!context.mounted) return; //RX_TESTING
            popRootNavigatorToMainShell(context);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              CustomWidgetExample.updateIndex(3);
            });
          }
        } else {
          var item = itemData[0];
          String errorMessage =
              await Common.messageTable.getMessagesByCode('100');

          if (await RXCommon.isInternetConnected() == false) {
            if (!context.mounted) return; //RX_TESTING
            PopUpWidgets.iosStylePopup(
                context, await RXP2AppSpecific.getSystemName(), errorMessage);
          } else {
            CommandCall cmd = CommandCall();
            final result = await cmd.getClickItem(linkItemType, linkTXID);

            if (!context.mounted) return;
            if (result.isNotEmpty && result != {}) {
              // PersistentNavBarNavigator.pushNewScreen(
              //   context,
              //   screen: BrowserViewWidget(
              //     title: replacedTitle.isNotEmpty
              //         ? replacedTitle
              //         : (item.title.toString().isNotEmpty
              //             ? item.title.toString()
              //             : linkItemTitle),
              //     htmlData: responseData.toString(),
              //     hideStatus: false,
              //     transId: linkTXID,
              //     itemType: linkItemType,
              //   ),
              //   withNavBar: false,
              // );
              await handleClickItem(
                  context,
                  linkItemTitle,
                  '',
                  item.itemActionDescription.toString(),
                  linkItemType,
                  Constant.systemID,
                  linkTXID,
                  extURL,
                  "",
                  "",
                  "",
                  "",
                  "");
            }
          }
        }
      }
    } else {
      final RXCommon command502 = RXCommon();

      Map<String, dynamic> itemRequestData = {
        'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
        'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
        'appSystemID': Constant.systemID,
        'deviceType': 'RXMEMBER',
        'skinType': await RXP2AppSpecific.getSkinType(),
      };

      Map<String, dynamic> result = await command502.get502CmdForItemComp(
          Item.getItemInt(linkItemType), itemRequestData);
      if (result['serverResult'] == true) {
        bool itemFound = false;
        for (var item in result['responseData']) {
          if (item.transactionID == linkTXID) {
            if (!context.mounted) return; //RX_TESTING
            await handleItemAction(
              context,
              Constant.systemID,
              linkItemType,
              linkTXID,
              replacedTitle,
              linkItemTitle,
            );
            itemFound = true;
            break;
          }
        }

        if (!itemFound) {
          if (!context.mounted) return; //RX_TESTING
          PopUpWidgets.iosStylePopup(
            context,
            await RXP2AppSpecific.getSystemName(),
            "No Data Available",
            ok: () {
              if (!context.mounted) return; //RX_TESTING
              safePop(context);
              CustomWidgetExample.updateIndex(0); // Close the popup
              CustomWidgetExample.onBubbleUpdateComplete?.call();
            },
          );
        }
      }
    }
  }

  static void handleLink(
      Uri link, String? userEmail, BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (userEmail != null) {
      // Check if the link is a valid sign-in link
      final isSignInLink =
          FirebaseAuth.instance.isSignInWithEmailLink(link.toString());
      if (!isSignInLink) {
        if (kDebugMode) {
          debugPrint("Not a valid Firebase sign-in link: ${link.toString()}");
        }
        return;
      }
      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailLink(
        email: userEmail,
        emailLink: link.toString(),
      );

      Map<String, dynamic> registerRequestData = {};

      registerRequestData['purpose'] = PATRON_SIGNIN_PURPOSE;
      registerRequestData['appSystemID'] = Constant.systemID;
      registerRequestData['isLoggedIn'] = '1';
      registerRequestData['appSpecificVersion'] =
          await RXP2AppSpecific.getAppSpecificVersion();
      registerRequestData['appSpecificBuild'] =
          await RXP2AppSpecific.getAppSpecificBuild();
      registerRequestData['deviceType'] = 'RXMEMBER';
      registerRequestData['skinType'] = await RXP2AppSpecific.getSkinType();
      String? email = userCredential.user!.email;
      if (kDebugMode) {
        debugPrint(email);
      }
      prefs.setString('email', email!);
      registerRequestData['emailid'] = email;
      registerRequestData['firebaseUUID'] = userCredential.user!.uid;
      CommandCall cmd = CommandCall();
      final result = await cmd.get871requestdata(registerRequestData);

      if (!context.mounted) return; //RX_TESTING
      await RXP2AppSpecific.registerredirect(result, context);
    } else {
      if (kDebugMode) {
        debugPrint("link is null");
      }
    }
  }

  static Future<void> handleExternalUrls(
      String decodedAppdata, BuildContext context) async {
    final RegExp titleRegExp = RegExp(r'CONTENTTITLE=([^&]+)');
    final RegExp urlRegExp = RegExp(r'URL=([^&]+)');
    final String title = titleRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
    final String url = urlRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";

    if (title.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!context.mounted) return; //RX_TESTING
      popRootNavigatorToMainShell(context);
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: WebView(
          clickevent: url,
          input: "",
          title: title,
          itemType: '',
          transId: '',
        ),
        withNavBar: false,
      );
    }
  }

  static Future<void> handleListItemRedirect(
      String decodedAppdata, BuildContext context) async {
    if (!context.mounted) return; //RX_TESTING
    popRootNavigatorToMainShell(context);
    final RegExp itemTypeRegExp = RegExp(r'ITEMTYPE=([^&]+)');
    final RegExp itemTitleRegExp = RegExp(r'ITEMTITLE=(.*?)(?:&\w+=|$)');

    final String listItemType =
        itemTypeRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
    final String itemTitle =
        itemTitleRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";

    if (listItemType == "GIFTSHOP" || listItemType == "MYOFFERS") {
      await handleGiftShopOrMyOffersRedirect(listItemType, itemTitle, context);
    } else {
      await handleOtherListItemRedirect(listItemType, itemTitle, context);
    }
  }

  static Future<void> handleGiftShopOrMyOffersRedirect(
      String listItemType, String itemTitle, BuildContext context) async {
    if (listItemType == "GIFTSHOP") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GiftshopListPage(
              ITEM_GIFTSHOP, itemTitle.isEmpty ? listItemType : itemTitle),
        ),
      );
    } else if (listItemType == "MYOFFERS") {
      if (!await Common.userInfoTable.isRegistered()) {
        if (!context.mounted) return; //RX_TESTING
        redirectToRegisterPage(context);
      } else {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setInt('refreshItemtype', ITEM_MYOFFERS);
        if (!context.mounted) return; //RX_TESTING
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          CustomWidgetExample.updateIndex(2);
        });
        // PersistentNavBarNavigator.pushNewScreen(
        //   context,
        //   screen: CustomWidgetExample(menuScreenContext: context, initIndex: 2),
        //   withNavBar: false,
        //   pageTransitionAnimation: PageTransitionAnimation.cupertino,
        // );
      }
    }
  }

  static Future<void> handleOtherListItemRedirect(
      String listItemType, String itemTitle, BuildContext context) async {
    if (!context.mounted) return; //RX_TESTING
    final String normalizedType = listItemType.trim().toUpperCase();
    if (normalizedType == 'PROMOTION'
        //  ||
        //     listItemType.trim() == 'MOREMENU'
        ) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        CustomWidgetExample.updateIndex(3);
      });
      // PersistentNavBarNavigator.pushNewScreen(
      //   context,
      //   screen: CustomWidgetExample(
      //       menuScreenContext: context, initIndex: listIndex),
      //   withNavBar: false,
      // );
    } else if (listItemType.trim() == "CHANGEINTEREST") {
      if (await Common.userInfoTable.isRegistered()) {
        if (!context.mounted) return; //RX_TESTING
        String res = await Common.userInfoTable.getLoggedInStatus();
        String isLogIn = res;
        GlobalController.isBubblePage = true;
        if (isLogIn == '0') {
          CustomWidgetExample.updateIndex(0);
          if (!context.mounted) return; //RX_TESTING
          userLogin(context, close: () {
            if (!context.mounted) return; //RX_TESTING
            CustomWidgetExample.updateIndex(0);
            safePop(context, rootNavigator: true);
          });
        } else {
          if (!context.mounted) return; //RX_TESTING
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: const BubblePage(profile: true, showCloseButton: false),
            withNavBar: false, // OPTIONAL VALUE. True by default.
          );
        }
      } else {
        if (!context.mounted) return; //RX_TESTING
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: const BubblePage(profile: true, showCloseButton: false),
          withNavBar: false, // OPTIONAL VALUE. True by default.
        );
      }
    } else {
      final itemType = Item.getItemInt(listItemType);
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ItemPage(
            menuScreenContext: context,
            hideStatus: true,
            onScreenHideButtonPressed: () {},
            itemType: itemType,
            title: itemTitle,
            withNavBar: false,
          ),
        ),
      );
    }
  }

  static Future<void> handleScreenRedirect(
      String decodedAppdata, BuildContext context) async {
    if (!context.mounted) return; //RX_TESTING
    popRootNavigatorToMainShell(context);
    final RegExp actionDescriptionRegExp = RegExp(r'ACTIONDESCRIPTION=([^&]+)');
    // final RegExp systemIDRegExp = RegExp(r'SystemID=([^&]+)');
    // final RegExp contentTitleRegExp = RegExp(r'CONTENTTITLE=([^&]+)');
    final RegExp isAuthCodeRegExp = RegExp(r'isAuthCode=([^&]+)');
    final RegExp uniqueIdRegExp = RegExp(r'UNIQUEID=([^&]+)');
    final RegExp isMRegExp = RegExp(r'isM=([^&]+)');

    final String actionDescription =
        actionDescriptionRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
    // final String systemID =
    //     systemIDRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
    // final String contentTitle =
    //     contentTitleRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
    final String isM = isMRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
    final String isAuthCode =
        isAuthCodeRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
    final String uniqueId =
        uniqueIdRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";

    if (actionDescription == 'PROFILE') {
      await handleProfileRedirect(context, isM, isAuthCode, uniqueId);
    }
  }

  static Future<void> handleProfileRedirect(BuildContext context, String isM,
      String isAuthCode, String uniqueId) async {
    final bool isPatronSignInEnabled =
        await RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_RXPATRONSIGNIN);
    // final bool isAuthcodeEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
    //     DeviceAppFeatures.DAF_AUTHCODE);
    final String authcodeData =
        await RXP2AppSpecific.getDafMessage(DeviceAppFeatures.DAF_AUTHCODE);
    // final bool isInternetConnected = await RXCommon.isInternetConnected();
    final Map<String, dynamic> result = await RXP2AppSpecific.accessingPage();
    final String? patronAuthHTMLData = result['patronAuthHTMLData'];
    final String? patronGuestHTMLData = result['guestPageContentData'];
    String login = await Common.userInfoTable.getLoggedInStatus();
    bool isregister = await Common.userInfoTable.isRegistered();

    if (isregister && login == '1') {
      if (!context.mounted) return; //RX_TESTING
      // PersistentNavBarNavigator.pushNewScreen(
      //   context,
      //   screen: CustomWidgetExample(
      //     menuScreenContext: context,
      //     initIndex: 1,
      //   ),
      //   withNavBar: false,
      //   pageTransitionAnimation: PageTransitionAnimation.cupertino,
      // );
      popRootNavigatorToMainShell(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        CustomWidgetExample.updateIndex(1);
        CustomWidgetExample.onBubbleUpdateComplete?.call();
      });
    } else if (login == '0') {
      if (!context.mounted) return; //RX_TESTING
      userLogin(context, close: () {
        CustomWidgetExample.updateIndex(0);
        CustomWidgetExample.onBubbleUpdateComplete?.call();
        safePop(context, rootNavigator: true);
      });
    } else {
      if (!context.mounted) return; //RX_TESTING
      if (isM == '1' && isAuthCode == '1' && uniqueId.isNotEmpty) {
        await handleMemberAuthRedirect(context, authcodeData);
      } else if (isM == '1' && uniqueId.isNotEmpty) {
        await handleMemberRedirect(
            context, patronAuthHTMLData, patronGuestHTMLData);
      } else if (isM == '1') {
        await handleMemberProfileRedirect(context, patronAuthHTMLData,
            patronGuestHTMLData, isPatronSignInEnabled);
      } else {
        await handleGuestProfileRedirect(context, patronAuthHTMLData,
            patronGuestHTMLData, isPatronSignInEnabled);
      }
    }
  }

  static Future<void> handleMemberAuthRedirect(
      BuildContext context, String authcodeData) async {
    final String dirPath = await RXP2AppSpecific.getdirPath();
    final List<String> msgFields = authcodeData.split('^');
    final String acHtmlFilePath = msgFields[1];
    final String mainCss = msgFields[2];
    final String mainjs = msgFields[3];

    final File pageMemberFile =
        File('$dirPath/${Strings.memberdirectory}/$acHtmlFilePath');
    final File pageCssFile = File('$dirPath/${Strings.cssdirectory}/$mainCss');
    final File pageJsFile = File('$dirPath/${Strings.jsdirectory}/$mainjs');

    final String pageMemberContent = await pageMemberFile.readAsString();
    final String cssContent = await pageCssFile.readAsString();
    final String jsContent = await pageJsFile.readAsString();
    final String memberPageContent = cssContent + jsContent + pageMemberContent;

    if (!context.mounted) return; //RX_TESTING
    PersistentNavBarNavigator.pushNewScreen(
      context,
      screen: BrowserViewWidget(
        htmlData: memberPageContent,
        title: Strings.memberReg,
        hideStatus: false,
        home: true,
        itemType: 'MEMBER',
      ),
      withNavBar: false,
    );
  }

  static Future<void> handleMemberRedirect(BuildContext context,
      String? patronAuthHTMLData, String? patronGuestHTMLData) async {
    final String dirPath = await RXP2AppSpecific.getdirPath();
    final File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
    final File pageJsFile =
        File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');
    final File pageMemberFile =
        File('$dirPath/${Strings.memberdirectory}/ValidateMember.html');
    final File pageGuestFile =
        File('$dirPath/${Strings.memberdirectory}/MemberConnect.html');

    final String cssContent = await pageCssFile.readAsString();
    final String jsContent = await pageJsFile.readAsString();
    // ignore: unused_local_variable
    final String pageMemberContent = await pageMemberFile.readAsString();
    final String guestPageContent =
        cssContent + jsContent + await pageGuestFile.readAsString();

    if (!context.mounted) return; //RX_TESTING
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => memregister(
          w: patronAuthHTMLData!,
          memberpath: guestPageContent,
          home: true,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(0.0, 0.0), end: const Offset(0.0, 0.0))
                .animate(animation),
            child: child,
          );
        },
      ),
    );
  }

  static Future<void> handleMemberProfileRedirect(
      BuildContext context,
      String? patronAuthHTMLData,
      String? patronGuestHTMLData,
      bool isPatronSignInEnabled) async {
    if (await Common.userInfoTable.isRegistered()) {
      if (!context.mounted) return; //RX_TESTING
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: CustomWidgetExample(menuScreenContext: context, initIndex: 1),
        withNavBar: false,
      );
    } else {
      if (!context.mounted) return; //RX_TESTING
      await handleRegistrationRedirect(context, patronAuthHTMLData,
          patronGuestHTMLData, isPatronSignInEnabled);
    }
  }

  static Future<void> handleGuestProfileRedirect(
      BuildContext context,
      String? patronAuthHTMLData,
      String? patronGuestHTMLData,
      bool isPatronSignInEnabled) async {
    if (await Common.userInfoTable.isRegistered()) {
      if (!context.mounted) return; //RX_TESTING
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: memregister(
          w: patronGuestHTMLData!,
          memberpath: patronAuthHTMLData!,
          home: true,
        ),
        withNavBar: false,
      );
    } else {
      if (!context.mounted) return; //RX_TESTING
      await handleRegistrationRedirect(context, patronAuthHTMLData,
          patronGuestHTMLData, isPatronSignInEnabled);
    }
  }

  static Future<void> handleRegistrationRedirect(
      BuildContext context,
      String? patronAuthHTMLData,
      String? patronGuestHTMLData,
      bool isPatronSignInEnabled) async {
    // final bool isExists =
    //     patronAuthHTMLData != null && patronGuestHTMLData != null;
    final bool isInternetConnected = await RXCommon.isInternetConnected();

    if (!isInternetConnected && patronAuthHTMLData == null) {
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        await Common.messageTable.getMessagesByCode('212'),
        ok: () {
          if (!context.mounted) return; //RX_TESTING
          safePop(context, rootNavigator: true);
          CustomWidgetExample.updateIndex(0);
        },
      );
    } else {
      if (!context.mounted) return; //RX_TESTING
      openLoadingDialog(context);
      try {
        await downloadRegistrationHTML(context);
        if (!context.mounted) return; //RX_TESTING
        // Close loading dialog using root navigator (showDialog uses root overlay)
        final rootNav = Navigator.of(context, rootNavigator: true);
        if (rootNav.canPop()) {
          rootNav.pop();
        }
        final Map<String, dynamic> result =
            await RXP2AppSpecific.accessingPage();
        final String? updatedPatronAuthHTMLData = result['patronAuthHTMLData'];
        final String? updatedPatronGuestHTMLData =
            result['guestPageContentData'];

        if (!context.mounted) return; //RX_TESTING
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: isPatronSignInEnabled
              ? BrowserViewWidget(
                  htmlData: updatedPatronAuthHTMLData!,
                  title: Strings.memberReg,
                  hideStatus: false,
                  home: true,
                  itemType: 'MEMBER',
                )
              : Commonregister(
                  memberpath: updatedPatronAuthHTMLData!,
                  guest: updatedPatronGuestHTMLData!,
                  w: updatedPatronAuthHTMLData,
                  home: true,
                  profileRewards: true,
                ),
          withNavBar: false,
        );
      } catch (e) {
        // Close loading dialog on error so it does not stay on screen
        if (context.mounted) {
          final rootNav = Navigator.of(context, rootNavigator: true);
          if (rootNav.canPop()) {
            rootNav.pop();
          }
        }
        debugPrint('handleRegistrationRedirect error: $e');
      }
    }
  }

  static Future<void> downloadRegistrationHTML(BuildContext context) async {
    bool isInternetConnected = await RXCommon.isInternetConnected();

    if (isInternetConnected) {
      bool isPatronSignEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXPATRONSIGNIN);
      bool isRegistrationEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_REGISTRATION);

      String dirPath = await RXP2AppSpecific.getdirPath();
      File pageHtmlFile =
          File('$dirPath/${Strings.memberdirectory}/PatronAuth.html');
      File memberHtmlFile =
          File('$dirPath/${Strings.memberdirectory}/ValidateMember.html');

      File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
      File pageJsFile =
          File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');
      File pageGuestFile =
          File('$dirPath/${Strings.memberdirectory}/MemberConnect.html');

      bool downloadRegHTML = true;
      // Read the content of CSS, JavaScript, and HTML files
      String cssContent = '';
      if (pageCssFile.existsSync()) {
        cssContent = await pageCssFile.readAsString();
      }

      String jsContent = '';
      if (pageJsFile.existsSync()) {
        jsContent = await pageJsFile.readAsString();
      }

      String guestContent = '';
      if (pageGuestFile.existsSync()) {
        guestContent = await pageGuestFile.readAsString();
      }

      String memberContent = '';
      if (pageHtmlFile.existsSync()) {
        memberContent = await pageHtmlFile.readAsString();
      }

      if (isPatronSignEnabled && pageHtmlFile.existsSync()) {
        downloadRegHTML = false;
      } else if (isRegistrationEnabled &&
          memberHtmlFile.existsSync() &&
          pageCssFile.existsSync() &&
          pageJsFile.existsSync() &&
          pageGuestFile.existsSync()) {
        if (cssContent.isNotEmpty &&
            jsContent.isNotEmpty &&
            guestContent.isNotEmpty &&
            memberContent.isNotEmpty) {
          downloadRegHTML = false;
        }
      }

      if (downloadRegHTML) {
        await RXCommon.registerurl(
            DeviceAppFeatures.DAF_REGISTRATION, Constant.systemID);
      }

      //Close Loading Screen
      // safePop(context, rootNavigator: true);
    }
  }

  static Future<String> getdirPath() async {
    String path = (await getApplicationSupportDirectory()).path;
    String dPath = "$path/AppData";
    return dPath;
  }

  static Future<bool> isAppFeatureEnabled(String deviceAppFeatureName) async {
    final DeviceAppFeatureImpl getDeviceAppFeature = DeviceAppFeatureImpl();
    bool res = await getDeviceAppFeature.isFeatureEnable(deviceAppFeatureName);
    return res;
  }

  /// Guards so only one 803 (register device token) runs at a time.
  static Completer<void>? _deviceTokenRegistrationCompleter;

  static Future<void> processToken(BuildContext context) async {
    try {
      String? value = await Push.instance.token;

      if (value != null && value.isNotEmpty) {
        // If another processToken is already running 803, wait for it to finish
        // then re-check DB (token may already be saved) to avoid calling 803 twice.
        if (_deviceTokenRegistrationCompleter != null) {
          await _deviceTokenRegistrationCompleter!.future;
          if (!context.mounted) return;
          var resAfter = await Common.deviceConfigTable.getDeviceConfigData();
          String deviceTokenDBValueAfter =
              resAfter.map((e) => e.deviceToken).join();
          if (deviceTokenDBValueAfter.isNotEmpty &&
              Common.decodeBase64String(deviceTokenDBValueAfter) == value) {
            fetchAndProcessItem(context);
          }
          return;
        }

        var res = await Common.deviceConfigTable.getDeviceConfigData();
        String deviceTokenDBValue = res.map((e) => e.deviceToken).join();

        if (kDebugMode) {
          debugPrint("DB---------$deviceTokenDBValue");

          debugPrint("New--------$value");
          debugPrint("Base64--------${Common.encodeBase64String(value)}");
        }

        bool invoke803Command = deviceTokenDBValue.isEmpty ||
            Common.decodeBase64String(deviceTokenDBValue) != value;

        if (invoke803Command) {
          _deviceTokenRegistrationCompleter = Completer<void>();
          try {
            await registerDeviceToken(value);
          } finally {
            _deviceTokenRegistrationCompleter!.complete();
            _deviceTokenRegistrationCompleter = null;
          }
        } else {
          if (!context.mounted) return; //RX_TESTING
          fetchAndProcessItem(context);
        }
      }
    } catch (e) {
      _deviceTokenRegistrationCompleter?.complete();
      _deviceTokenRegistrationCompleter = null;
      // Handle any exceptions or errors here
      if (kDebugMode) {
        debugPrint("Error retrieving device token: $e");
      }
    }
  }

  static Future<void> registerDeviceToken(String value) async {
    CommandCall cmd = CommandCall();

    await cmd.registerDeviceToken(value);
  }

  static Future<void> fetchAndProcessItem(BuildContext context) async {
    CommandCall cmd = CommandCall();

    context
        .read<ItemBloc>()
        .add(ItemFetched(ITEM_PROMOTION, await cmd.getItemRequestData()));
  }

  static Future setSharedPreferencesIntForKey(String key, int value) async {
    // SharedPreferences prefs = await SharedPreferences.getInstance();

    // bool val = await prefs.setInt(key, value);
  }

  static Future<String> getDafMessage(String deviceAppFeatureName) async {
    final DeviceAppFeatureImpl getDeviceAppFeature = DeviceAppFeatureImpl();
    var res = await getDeviceAppFeature.getDafMessage(deviceAppFeatureName);
    return res;
  }

  static Future<Map<String, dynamic>> accessingPage() async {
    Map<String, dynamic> result = {
      'isExists': false,
      'patronAuthHTMLData': '',
      'guestPageContentData': '',
    };

    try {
      // Get the directory path using the RXP2AppSpecific class
      String dirPath = await RXP2AppSpecific.getdirPath();

      // Check if a specific app feature is enabled using RXP2AppSpecific class
      bool isPatronSign = await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXPATRONSIGNIN);

      // Determine the HTML file path based on the app feature
      File pageHtmlFile;
      if (isPatronSign) {
        pageHtmlFile =
            File('$dirPath/${Strings.memberdirectory}/PatronAuth.html');
      } else {
        pageHtmlFile =
            File('$dirPath/${Strings.memberdirectory}/ValidateMember.html');
      }

      // Set file paths for CSS and JavaScript files
      File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
      File pageJsFile =
          File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');
      File pageGuestFile =
          File('$dirPath/${Strings.memberdirectory}/MemberConnect.html');

      // Read the content of CSS, JavaScript, and HTML files
      String cssContent = await pageCssFile.readAsString();
      String jsContent = await pageJsFile.readAsString();
      String guestContent = await pageGuestFile.readAsString();
      String memberContent = await pageHtmlFile.readAsString();

      // Combine CSS, JavaScript, and HTML content for patronAuthHTMLData
      String patronAuthData = cssContent + jsContent + memberContent;

      // Combine CSS, JavaScript, and HTML content for patronGuestHTMLData
      final guestPageContent = cssContent + jsContent + guestContent;

      // Check if either patronAuthHTMLData or patronGuestHTMLData is not empty
      if (pageHtmlFile.existsSync() &&
          pageCssFile.existsSync() &&
          pageJsFile.existsSync() &&
          pageGuestFile.existsSync()) {
        if (cssContent.isNotEmpty &&
            jsContent.isNotEmpty &&
            guestContent.isNotEmpty &&
            memberContent.isNotEmpty) {
          result['isExists'] = true;
        }
      }

      // Set the patronAuthHTMLData in the result map
      result['patronAuthHTMLData'] = patronAuthData;
      result['guestPageContentData'] = guestPageContent;
    } catch (ex) {
      // Handle exceptions, log the error
      if (kDebugMode) {
        debugPrint("Exception in checking file $ex");
      }
    }

    // Return the result map
    return result;
  }

  static Future<String> getAppSpecificVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String version = packageInfo.version;
    return version;
  }

  static Future<String> getAppSpecificBuild() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String buildnumber = packageInfo.buildNumber;
    return buildnumber;
  }

  static Future<String> getSkinType() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String skin = prefs.getString('skinType') ?? '';
    if (kDebugMode) {
      debugPrint('skinType$skin');
    }
    return skin;
  }

  static Future<String> frameUpdateInfoJSCode(
      String gameTxID,
      String itemType,
      String purpose,
      String authFlag,
      String uniqueID,
      String transId,
      String transactionDetailID) async {
    String inputData = "";
    try {
      String isMember = await Common.userInfoTable.isMemberRegistered();
      String memberID = "";
      String accountID = "";
      String transactionID = "";
      String transactionDID = "";
      String gameTransactionID = "";
      String operatorName = "";
      String itemTypeText = itemType;
      String deviceType = 'RXMEMBER';
      String cardID = await Common.getDeviceID();
      String uniqueID = "";
      String deviceDetails = "";
      int isGameplayResultNotificationByHost = 0;

      String merchantID = await Common.deviceConfigTable.getMerchantID();
      String deviceID = await Common.getDeviceID();
      String isRegistered = "0";

      if (await Common.userInfoTable.isRegistered() &&
          await Common.userInfoTable.getLoggedInStatus() == '1') {
        isRegistered = "1";
        var res = await Common.userInfoTable.getUserInfoData();
        if (res.isNotEmpty) {
          memberID = res.first.memberID.toString();
          accountID = await Common.userInfoTable.getUserAccountID();
        }
      }

      // if (purpose.isNotEmpty && purpose.toUpperCase() == 'LOADHTMLGAMEURL') {
      transactionID = transId;
      transactionDID = transactionDetailID;
      gameTransactionID = gameTxID;
      //  }

      //AccountID|SerialNo|isRegistered|isMember|MemberID|ItemTypeText|PurPose|AuthFlag|UniqueID|DeviceType|CardID|TransactionID|TransactionDetailID|OperatorName|GameTransactionID|MerchantID
      inputData =
          "$accountID|$deviceID|$isRegistered|$isMember|$memberID|$itemTypeText|$purpose|$authFlag|$uniqueID|$deviceType|$cardID|$transactionID|$transactionDID|$operatorName|$gameTransactionID|$merchantID|$uniqueID|$deviceDetails|$isGameplayResultNotificationByHost";
    } catch (e) {
      if (kDebugMode) {
        debugPrint("frameUpdateInfoJSCode Error: $e");
      }
    }
    return inputData;
  }

  static Future<void> handleSignIn(String signinData, String purpose,
      String errorMsg, BuildContext context) async {
    String isShownError =
        getPatronAdditionDataValuewithKey('IsShowError', purpose);
    String isM = getPatronAdditionDataValuewithKey('IsM', purpose);
    String isJoin = getPatronAdditionDataValuewithKey('IsJoin', purpose);

    if (purpose == PATRON_SIGNIN_PURPOSE) {
      isShownError =
          getPatronAdditionDataValuewithKey('IsShowError', signinData);
      isM = getPatronAdditionDataValuewithKey('IsM', signinData);
      isJoin = getPatronAdditionDataValuewithKey('IsJoin', signinData);
    }

    if (isShownError.isNotEmpty && isShownError == "1") {
      Map<String, dynamic> data = {};
      data['isMember'] = isM;
      data['isJoin'] = isJoin;
      data['responseMessage'] = errorMsg;
      //Shown Signin Error
      PopUpWidgets.invalidPopUp(context,
          buttonName: 'REGISTER', content: errorMsg);
    } else {
      if (isM.isNotEmpty) {
        String dirPath = await RXP2AppSpecific.getdirPath();

        File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
        File pageJsFile =
            File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');

        File pageMemberFile =
            File('$dirPath/${Strings.memberdirectory}/ValidateMember.html');

        File pageGuestFile =
            File('$dirPath/${Strings.memberdirectory}/MemberConnect.html');
        File pagePatronAuthFile =
            File('$dirPath/${Strings.memberdirectory}/PatronAuth.html');

        String cssContent = await pageCssFile.readAsString();
        String jsContent = await pageJsFile.readAsString();

        final memberPageContent =
            cssContent + jsContent + await pageMemberFile.readAsString();

        final guestPageContent =
            cssContent + jsContent + await pageGuestFile.readAsString();
        final patronAuthPageContent =
            cssContent + jsContent + await pagePatronAuthFile.readAsString();

        if (isM == '1') {
          if (!context.mounted) return; //RX_TESTING
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: Commonregister(
                memberpath: memberPageContent,
                guest: guestPageContent,
                w: patronAuthPageContent),
          );
        } else {
          if (!context.mounted) return; //RX_TESTING
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: memregister(
              w: patronAuthPageContent,
              memberpath: guestPageContent,
            ),
          );
        }
      } else {
        if (kDebugMode) {
          debugPrint(signinData);
        }
        var errorMessage =
            await Common.messageTable.getMessagesByCode(signinData);
        // display errorpopup
        PopUpWidgets.iosStylePopup(
          navigatorKey.currentContext!,
          await RXP2AppSpecific.getSystemName(),
          errorMessage,
          ok: () {
            popRootNavigatorToMainShell(context);
            CustomWidgetExample.updateIndex(0);
          },
        );
      }
    }
  }

  static Future<String> getSystemName() async {
    try {
      CommandCall cmd = CommandCall();
      String result = await cmd.deviceConfig.getSystemName();

      if (result.isEmpty) {
        result = Constant.systemName;
      } else {
        Constant.cachedSystemName = result;
      }

      return result;
    } catch (e) {
      return Constant.systemName;
    }
  }

  static Future<String> getFooterText(int footerIndex) async {
    String myOffersItemText = Item.getItemText(ITEM_MYOFFERS);
    String promotionsItemText = Item.getItemText(ITEM_PROMOTION);
    String moreItemText = Item.getItemText(ITEM_MOREMENU);

    String title = '';

    if (footerIndex == 0) {
      title = Strings.footerTextIndex0;
    } else if (footerIndex == 1) {
      // Footer nav (CustomNavBar): slot after Home is What's On (promotions).
      title = await Common.itemCompTable.getItemTypeTitlefromMaster(
          Constant.systemID, promotionsItemText, Strings.footerDefaultWhatsOn);
    } else if (footerIndex == 2) {
      // My Offers / rewards — fallback "My Rewards", not "My Wallet".
      title = await Common.itemCompTable.getItemTypeTitlefromMaster(
          Constant.systemID, myOffersItemText, Strings.footerDefaultMyRewards);
    } else if (footerIndex == 3) {
      // Trailing slot is Profile — do not reuse mutable Strings.footerTextIndex3.
      title = Strings.footerDefaultProfile;
    } else if (footerIndex == 4) {
      title = await Common.itemCompTable.getItemTypeTitlefromMaster(
          Constant.systemID, moreItemText, Strings.footerTextIndex4);
    }

    return title;
  }

  static Future<bool> checkItemContentAvailable(
      String itemType, String txID) async {
    bool isExists = false;
    try {
      String dirPath = await RXP2AppSpecific.getdirPath();
      File pageHtmlFile = File(
          '$dirPath/${Constant.systemID.toUpperCase()}_${itemType.toUpperCase()}/$txID.html');
      if (kDebugMode) {
        debugPrint(pageHtmlFile.toString());
      }

      if (pageHtmlFile.existsSync()) {
        isExists = true;
      }
    } catch (ex) {
      if (kDebugMode) {
        debugPrint("Exception in checking file $ex");
      }
    }

    return isExists;
  }

  static Future<bool> invokeDeviceConfig() async {
    bool isSuccess = false;
    isSuccess = await cmdcall.getDeviceConfig();

    if (kDebugMode) {
      debugPrint('getDeviceConfig $isSuccess');
    }
    return isSuccess;
  }

  static Future<String> getItemContent(String itemType, String txID,
      String cssFileName, String jsFileName) async {
    String pageContent = '';
    try {
      String dirPath = await RXP2AppSpecific.getdirPath();

      File pageCSSFile =
          File('$dirPath/${Constant.systemID.toUpperCase()}_CSS/$cssFileName');
      if (kDebugMode) {
        debugPrint(pageCSSFile.toString());
      }
      String cssContent = '';
      if (pageCSSFile.existsSync()) {
        cssContent = await pageCSSFile.readAsString();
      }
      if (cssContent.isNotEmpty) {
        pageContent = cssContent;
      }

      File pageJSFile =
          File('$dirPath/${Constant.systemID.toUpperCase()}_JS/$jsFileName');
      String jsContent = '';
      if (pageJSFile.existsSync()) {
        if (kDebugMode) {
          debugPrint(pageJSFile.toString());
        }
        jsContent = await pageJSFile.readAsString();
      }

      if (jsContent.isNotEmpty) {
        pageContent = "$pageContent \n $jsContent";
      }

      File pageHtmlFile = File(
          '$dirPath/${Constant.systemID.toUpperCase()}_${itemType.toUpperCase()}/$txID.html');
      String htmlContent = '';
      if (pageHtmlFile.existsSync()) {
        htmlContent = await pageHtmlFile.readAsString();
      }

      if (htmlContent.isNotEmpty) {
        pageContent = "$pageContent \n $htmlContent";
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(e.toString());
      }
    }
    return pageContent;
  }

  /// Check notification permission status when app resumes
  /// This detects if user enabled notifications in device settings
  static Future<void> checkNotificationPermissionOnResume(context) async {
    try {
      final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
      NotificationSettings settings =
          await firebaseMessaging.getNotificationSettings();

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        // Permission is now authorized - check if we have a token
        if (kDebugMode) {
          debugPrint(
              "✅ Push notification permission is authorized - checking for token");
        }

        // Small delay to ensure Firebase has generated the token
        await Future.delayed(const Duration(milliseconds: 500));

        if (context.mounted) {
          await RXP2AppSpecific.processToken(context);
        }
      } else if (kDebugMode) {
        debugPrint(
            "ℹ️ Push notification permission status: ${settings.authorizationStatus}");
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("❌ Error checking notification permission on resume: $e");
      }
    }
  }

  static Future<void> registerredirect(result, BuildContext context) async {
    if (result['errorCode'] == '0' && result['serverResult'] == true) {
      if (await Common.userInfoTable.isRegistered()) {
        if (!context.mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: CustomWidgetExample(
            menuScreenContext: context,
            initIndex: 4,
          ),
        );
      }
    } else if (result['responseData'] == '' &&
        result['serverResult'] == false) {
      RXP2AppSpecific.handleSignIn(result['errorCode'], result['responseData'],
          result['serverResult'].toString(), context);
    } else if (result['responseData'].isNotEmpty &&
        result['serverResult'] == false) {
      RXP2AppSpecific.handleSignIn(result['errorCode'], result['responseData'],
          result['serverResult'].toString(), context);
    }
  }

  static Future<String> isAppFeatureValue(String deviceAppFeatureName) async {
    final DeviceAppFeatureImpl getDeviceAppFeature = DeviceAppFeatureImpl();
    String res = await getDeviceAppFeature.isFeatureValue(deviceAppFeatureName);
    return res;
  }

  static String getQueryStringValue1(String inputString, String key) {
    try {
      List<String> keyValuePairs = inputString.split('&');

      String value = '';
      for (String pair in keyValuePairs) {
        List<String> keyValue = pair.split('=');

        if (keyValue[0].toLowerCase() == key.toLowerCase()) {
          String encodedString = pair;
          // Find the index of '='
          int equalSignIndex = encodedString.indexOf('=');
          // Get the substring after '=', or use a default value if null
          String compSummary = equalSignIndex != -1
              ? encodedString.substring(equalSignIndex + 1)
              : "Default";
          value = compSummary;
          break;
        }
      }
      return value;
    } catch (ex) {
      return '';
    }
  }

  static Future<void> performBrowserPop(
    BuildContext context,
    int itemtype,
  ) async {
    bool isRegistered = await Common.userInfoTable.isRegistered();
    final browserView = browserViewItemtype.toUpperCase();
    if (itemtype != ITEM_NONE) {
      String itemText = Item.getItemText(itemtype);

      if (itemText.isNotEmpty) {
        if (itemText.toUpperCase() == browserView &&
            browserView != Item.getItemText(ITEM_MEMBER).toUpperCase()) {
          try {
            if (RXP2AppSpecific.browserViewInnerContext != null) {
              var modalRoute =
                  ModalRoute.of(RXP2AppSpecific.browserViewInnerContext!);
              if (modalRoute != null && modalRoute.canPop) {
                Navigator.pop(RXP2AppSpecific.browserViewInnerContext!);
                RXP2AppSpecific.profileupdate = 'profilepage';
              } else if (RXP2AppSpecific.browserViewContext != null) {
                Navigator.pop(RXP2AppSpecific.browserViewContext!);
                RXP2AppSpecific.profileupdate = 'profilepage';
              }
            } else if (RXP2AppSpecific.browserViewContext != null) {
              Navigator.pop(RXP2AppSpecific.browserViewContext!);
              RXP2AppSpecific.profileupdate = 'profilepage';
            }
          } catch (e) {
            if (kDebugMode) {
              debugPrint("Error in Back to More : $e");
            }
          }
        } else if (!isRegistered &&
            itemText.toUpperCase() ==
                Item.getItemText(ITEM_DAF).toUpperCase() &&
            browserViewItemtype.toUpperCase() ==
                Item.getItemText(ITEM_MEMBER).toUpperCase()) {
          // Show popup only when user is on registration HTML (MEMBER view).
          String errorCode = await Common.messageTable.getMessagesByCode('239');
          // browserViewItemtype = '';
          // Use root navigator context so "App data updated successfully" popup
          // displays on top of registration (which is pushed with rootNavigator).
          BuildContext popupContext = context;
          try {
            final rootNavigator = Navigator.of(context, rootNavigator: true);
            if (rootNavigator.mounted) {
              popupContext = rootNavigator.context;
            }
          } catch (e) {
            if (browserViewContext != null && browserViewContext!.mounted) {
              popupContext = browserViewContext!;
            }
          }
          if (!popupContext.mounted) {
            return; //RX_TESTING
          }
          await PopUpWidgets.iosStylePopup(
            popupContext,
            await RXP2AppSpecific.getSystemName(),
            errorCode,
            ok: () {
              browserViewItemtype = '';
              if (Navigator.of(popupContext).canPop()) {
                Navigator.of(popupContext).popUntil((route) => route.isFirst);
              }
              CustomWidgetExample.updateIndex(0);
              CustomWidgetExample.onBubbleUpdateComplete?.call();
            },
          );
        }
      }
    }
  }

  static dynamic checkInput(input) {
    if (input == null || input.isEmpty || input == 'null') {
      return '';
    } else {
      return input;
    }
  }

  Future<bool> removePass(String passTypeIDBase64) async {
    final applePasskitPlugin = ApplePassKit();
    var res = await applePasskitPlugin.removePass(passTypeIDBase64);
    return res;
  }

  static Future<String> getPointBalanceData(String input) async {
//     // String input = '23,53,030.00';
    int result = 0;
    try {
      if (input.isNotEmpty && !containsLetters(input)) {
        result = int.parse(input.replaceAll(',', '').split('.')[0]);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(e.toString());
      }
    }

    if (result > 0) {
      return "$result";
    } else {
      return '0';
    }
  }

  static bool containsLetters(String input) {
    return input.contains(RegExp(r'[a-zA-Z]'));
  }

  static Future<Map<String, dynamic>> isMessageData() async {
    final MessageDataSourceImpl getMessageData = MessageDataSourceImpl();
    Map<String, dynamic> res =
        await getMessageData.getMessage(Constant.systemID);
    return res;
  }

  static Future<bool> isTierLevelOptionEnabled() async {
    bool res = false;
    if (await RXP2AppSpecific.isPatronTierFeatureEnabled()) {
      String message = await RXCommon.getDeviceAppFeature
          .getDeviceAppFutureMessage(DeviceAppFeatures.DAF_PATRONTIER);

      if (message.isNotEmpty && message == '2') {
        res = false;
      } else {
        res = true;
      }
    }

    return res;
  }

  static Future<bool> isPatronTierFeatureEnabled() async {
    final DeviceAppFeatureImpl getDeviceAppFeature = DeviceAppFeatureImpl();
    bool res = await getDeviceAppFeature
        .isFeatureEnable(DeviceAppFeatures.DAF_PATRONTIER);
    return res;
  }

  static bool hide(input) {
    if (input == null || input.isEmpty || input == 'null') {
      return false;
    } else {
      return true;
    }
  }

  static Future<bool> isTierDistanceOptionEnabled() async {
    bool res = false;
    if (await RXP2AppSpecific.isPatronTierFeatureEnabled()) {
      String message = await RXCommon.getDeviceAppFeature
          .getDeviceAppFutureMessage(DeviceAppFeatures.DAF_PATRONTIER);

      if (message.isNotEmpty && message == '1') {
        res = false;
      } else {
        res = true;
      }
    }

    return res;
  }

  static Future<String> updateSkinType(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String skinType = "S2";

    if (Platform.isAndroid) {
      try {
        if (!context.mounted) return skinType; //RX_TESTING
        var screenSize = MediaQuery.of(context).size;
        var xWidth = screenSize.width;
        var xHeight = screenSize.height;

        if ((xWidth >= 480 && xWidth < 720) ||
            (xHeight >= 800 && xHeight < 1280)) {
          skinType = "S2";
        }
        if ((xWidth >= 720 && xWidth < 1080) ||
            (xHeight >= 1280 && xHeight < 1920)) {
          skinType = "S3";
        }
        if (xWidth == 1080 || xHeight == 1920) {
          skinType = "S4";
        }
        if (xWidth == 1440 || xHeight == 2560) {
          skinType = "S6";
        }
        if (xWidth < 480 || xHeight < 800) {
          skinType = "S2";
        }
        if (xWidth > 1080 || xHeight > 1920) {
          skinType = "S6";
        }
      } catch (e) {
        skinType = "S2";
      }
    } else {
      skinType = "IPHONE";
    }
    await prefs.setString('skinType', skinType);
    return skinType;
  }

  Future<String> createPatronDetailsJsonString() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    //    {"MemberID":"999111","FirstName":"Test","LastName":"Test","DOB":"1991-09-11","Gender":"1","PostalCode":"2000","MobilePhone":"0450865073","isNMC":"1"}

    bool isMember = true;

    String firstName = prefs.getString('firstName') ??
        await Common.getPreferenceString(RXSmartLink.SUD_RXSMARTLINK_FIRSTNAME);
    String lastName = prefs.getString('lastName') ??
        await Common.getPreferenceString(RXSmartLink.SUD_RXSMARTLINK_LASTNAME);
    String memberID =
        await Common.getPreferenceString(RXSmartLink.SUD_RXSMARTLINK_MEMBERID);
    String mobileno = prefs.getString('mobileno') ??
        await Common.getPreferenceString(RXSmartLink.SUD_RXSMARTLINK_MOBNO);
    String gender =
        await Common.getPreferenceString(RXSmartLink.SUD_RXSMARTLINK_GENDER);
    String email = prefs.getString('email') ??
        await Common.getPreferenceString(RXSmartLink.SUD_RXSMARTLINK_EMAIL);

    String dob = await Common.getPreferenceString(
        RXSmartLink.SUD_RXSMARTLINK_MEMBER_DOB);
    String postalCode = await Common.getPreferenceString(
        RXSmartLink.SUD_RXSMARTLINK_MEMBER_POSTALCODE);

    if (isMember == false) {
      dob = await Common.getPreferenceString(
          RXSmartLink.SUD_RXSMARTLINK_GUEST_DOB);
      postalCode = await Common.getPreferenceString(
          RXSmartLink.SUD_RXSMARTLINK_GUEST_POSTALCODE);
    }
    String isNMC = "1";

    String isMemberID = "1";

    String isJoin =
        await isAppFeatureEnabled(DeviceAppFeatures.DAF_NEWMEMBERCREATION)
            ? "1"
            : "0";

    Map<String, dynamic> memberDataDict = {};

    if (firstName.isNotEmpty) {
      memberDataDict['FirstName'] = firstName;
    }

    if (lastName.isNotEmpty) {
      memberDataDict['LastName'] = lastName;
    }

    if (memberID.isNotEmpty) {
      memberDataDict['MemberID'] = memberID;
    }

    if (dob.isNotEmpty) {
      memberDataDict['DOB'] = dob;
    }

    if (gender.isNotEmpty) {
      memberDataDict['Gender'] = gender;
    }

    if (postalCode.isNotEmpty) {
      memberDataDict['PostalCode'] = postalCode;
    }

    if (mobileno.isNotEmpty) {
      memberDataDict['MobilePhone'] = mobileno;
    }

    if (email.isNotEmpty) {
      // final SharedPreferences prefs = await SharedPreferences.getInstance();

      memberDataDict['Email'] = email;
    }

    if (isNMC.isNotEmpty) {
      memberDataDict['isNMC'] = isNMC;
    }

    if (isJoin.isNotEmpty) {
      memberDataDict['isJoin'] = isJoin;
    }

    if (await isAppFeatureEnabled(DeviceAppFeatures.DAF_RXPATRONSIGNIN)) {
      if (isMemberID.isNotEmpty) {
        memberDataDict['isMemberID'] = isMemberID;
      }

      memberDataDict['isSignIN'] = '1';
    }

    String jsonString = jsonEncode(memberDataDict);

    return jsonString;
  }
}

//

String getPatronAdditionDataValuewithKey(String key, String b64Data) {
  String outputData = '';

  try {
    if (b64Data.isNotEmpty) {
      String additionalData = Common.decodeBase64String(b64Data);

      if (additionalData.isNotEmpty) {
        Map<String, dynamic> jsonData = jsonDecode(additionalData);

        if (jsonData.isNotEmpty) {
          Map<String, dynamic> patronAdditionalData =
              jsonData['PatronAdditionData'];

          if (patronAdditionalData.isNotEmpty) {
            outputData = patronAdditionalData[key];
          }
        }
      }
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint(e.toString());
    }
  }

  return outputData;
}

final loc.Location location = loc.Location();

Future<void> getLocation(BuildContext context) async {
  // final BeaconScanner beaconScanner = BeaconScanner.instance;
  LocationPermission permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error(Exception('Location permissions are denied.'));
    }
  } else if (permission == LocationPermission.deniedForever) {
    return;
  }

  if (permission == LocationPermission.always ||
      permission == LocationPermission.whileInUse) {
    // Position position = await Geolocator.getCurrentPosition();
    if (!context.mounted) return; //RX_TESTING
    // await requestBluetoothPermission(context);
    // await beaconScanner.initialize(context, true);
  }
}

Future<void> handleNotificationPermissions(
    BuildContext context,
    SharedPreferences preference,
    int showCustomNotiPopup,
    int notificationStatusCount) async {
  bool customNotiPopup = false;
  bool isNotiEnable = false;

  if (Platform.isAndroid) {
    final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
    NotificationSettings statusNotification =
        await firebaseMessaging.getNotificationSettings();

    if (statusNotification.authorizationStatus ==
            AuthorizationStatus.notDetermined ||
        (showCustomNotiPopup < 2 &&
            statusNotification.authorizationStatus !=
                AuthorizationStatus.authorized)) {
      customNotiPopup = true;
    } else if (statusNotification.authorizationStatus ==
        AuthorizationStatus.authorized) {
      if (!context.mounted) return; //RX_TESTING
      await RXP2AppSpecific.processToken(context);
    }

    if (customNotiPopup && notificationStatusCount < 2) {
      if (!context.mounted) return; //RX_TESTING
      await PopUpWidgets.notificationPermission(context,
          title: 'Permission Required', allow: () async {
        isNotiEnable = true;
        safePop(context, rootNavigator: true);
      }, notNow: () async {
        await preference.setInt(
            'notificationStatusCount', notificationStatusCount + 1);
        if (!context.mounted) return; //RX_TESTING
        safePop(context, rootNavigator: true);
      });

      await Future.delayed(const Duration(milliseconds: 100));
      if (isNotiEnable) {
        if (!context.mounted) return; //RX_TESTING
        await requestPushNotificationPermission(context);
      }
    }
  } else if (Platform.isIOS) {
    if (showCustomNotiPopup < 2) {
      await requestPushNotificationPermission(context);
    }
  }
}

Future<void> requestPushNotificationPermission(BuildContext context) async {
  final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  SharedPreferences preference = await SharedPreferences.getInstance();
  int CustomNotiPopupCount = preference.getInt('showCustomNotiPopup') ?? 0;

  // Request permission and settings for push notifications
  NotificationSettings settings = await firebaseMessaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  // Check permission status and handle accordingly
  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    Common.setPreferenceBool('notificationPermission', true);
    await initializeFlutterLocalNotifications();
    await RXP2AppSpecific.processToken(context);
    await Future.delayed(Duration.zero);
    Common.setPreferenceBool('notificationPermission',
        true); // Replace this with your initialization function
    if (kDebugMode) {
      print('Push notification permission granted');
    }
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    // Provisional permission granted, proceed with push notifications
    Common.setPreferenceBool('notificationPermission', true);
    if (kDebugMode) {
      print('Provisional push notification permission granted');
    }
  } else {
    await preference.setInt('showCustomNotiPopup', CustomNotiPopupCount += 1);
    Common.setPreferenceBool('notificationPermission', true);
    // Permission denied or not accepted, handle appropriately
    if (kDebugMode) {
      print('Push notification permission denied or not accepted');
    }
  }
}

Future<void> permissions(BuildContext context) async {
  SharedPreferences preference = await SharedPreferences.getInstance();
  int notificationStatusCount =
      preference.getInt('notificationStatusCount') ?? 0;
  int showCustomNotiPopup = preference.getInt('showCustomNotiPopup') ?? 0;
  await Common.getPreferenceInt('locationSettingsCount');

  if (!context.mounted) return; //RX_TESTING
  // 1. Handle notification permissions
  await handleNotificationPermissions(
      context, preference, showCustomNotiPopup, notificationStatusCount);
  // await Future.delayed(const Duration(milliseconds: 500));

  // 2. Handle location permissions
  // LocationPermission statusLocation = await Geolocator.checkPermission();

  // if (statusLocation == LocationPermission.denied && locationStatusCount < 2) {
  //   SharedPreferences preference = await SharedPreferences.getInstance();
  //   await preference.setBool('forBeacon', true);
  //   if (Platform.isAndroid) {
  //     await PopUpWidgets.locationPermission(context, allow: () {
  //       isLocaEnable = true;
  //       safePop(context, rootNavigator: true);
  //     }, notNow: () {
  //       RXP2AppSpecific.setSharedPreferencesIntForKey(
  //           'locationSatusCount', locationStatusCount += 1);
  //       safePop(context, rootNavigator: true);
  //     });

  //     // await Future.delayed(const Duration(milliseconds: 100));
  //     if (isLocaEnable) await getLocation(context);
  //   } else {
  //     await getLocation(context);
  //     // await beacon.flutterBeacon.requestAuthorization;
  //   }
  // } else if (statusLocation == LocationPermission.deniedForever &&
  //     locationSettingsCount < 2) {
  //   if (!await location.serviceEnabled()) {
  //     await location.requestService();
  //     await Common.setPreferenceInt(
  //         'locationSettingsCount', locationSettingsCount + 1);
  //   }
  // } else if (statusLocation == LocationPermission.whileInUse) {
  //   FlutterBluePlus.adapterState.listen((BluetoothAdapterState state) async {
  //     initializeBeacon(context);
  //   });
  // }
}

Future<void> initializeBeacon(BuildContext context, {bool? beacon}) async {
  // final BeaconScanner beaconScanner = BeaconScanner.instance;
  bool beaconDAF =
      await RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_BEACON);
  if (beaconDAF) {
    var nodeData = await CommandCall.getNodeData(Constant.systemID);
    if (nodeData['serverResult'] == true) {
      // await beaconScanner.initialize(context, beacon ?? true);

      if (kDebugMode) {
        debugPrint("Beacon initialized and started scanning.");
      }
    }
  }
}
 