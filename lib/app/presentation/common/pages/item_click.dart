import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:wtlc/app/presentation/common/pages/pdfviewer.dart';
import 'package:wtlc/app/presentation/facilities/myrewards.dart';
import 'package:wtlc/app/presentation/registration/common_registration.dart';
import 'package:wtlc/app/utils/safe_pop.dart';
import 'package:wtlc/app_imports.dart';
import 'package:wtlc/common/common_function/global_controller.dart';
import 'package:wtlc/common/rxp2appspecific.dart';
import 'package:wtlc/popup/popup.dart';
import 'package:flutter/material.dart';
import 'package:wtlc/app/presentation/common/pages/webview.dart';
import 'package:wtlc/command_call.dart';
import 'package:wtlc/registerpage/browserviewwidget.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../bubble/loginbyData.dart';
import '../../../../custom-widget-tabs.widget.dart';
import '../../../../screens/loadingscreen.dart';
import '../../../constant/constant.dart';
import '../../item/view/item_page.dart';
import '../../facilities/giftshop_page.dart';
import '../../../../new_ui/pages/favourites_page.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:rxp2_common/rxcommon.dart';

String email = '';
Future<void> handleClickItem(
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
    [String? gameDataB64]) async {
  if (kDebugMode) {
    debugPrint(actionDescription + extUrl);
  }

  if (actionDescription.isNotEmpty) {
    if (actionDescription == "FACILITIES1") {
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
    } else if (actionDescription == "WHATSUP") {
      pushItemPage(context, ITEM_WHATSUP, title);
    } else if (actionDescription == "INFO") {
      pushItemPage(context, ITEM_INFO, title);
    } else if (actionDescription == "EVENTS" || actionDescription == "EVENT") {
      pushItemPage(context, ITEM_EVENT, title);
    } else if (actionDescription == "MYCLUB" ||
        actionDescription == "ABOUTUS") {
      pushItemPage(context, ITEM_ABOUTUS, title);
    } else if (actionDescription == "PROMOTION" ||
        actionDescription == "PROMOTIONS") {
      pushItemPage(context, ITEM_PROMOTION, title);
    } else if (actionDescription == "STAMPIT") {
      //Not used
    } else if (actionDescription == "GIFTSHOP") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GiftshopListPage(ITEM_GIFTSHOP, title),
        ), // OPTIONAL VALUE. True by default.
      );
    } else if (actionDescription == "MYOFFERS") {
      if (await Common.userInfoTable.isRegistered() == false) {
        if (!context.mounted) return;
        redirectToRegisterPage(context);
      } else {
        if (!context.mounted) return;

        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setInt('refreshItemtype', ITEM_MYOFFERS);
        if (!context.mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: MyRewardsListPage(ITEM_MYOFFERS, title,
              isFooterPage: false, withNavBar: true),
          withNavBar: true, // OPTIONAL VALUE. True by default.
        );
      }
    } else if (actionDescription == "CHANGEINTEREST") {
      // Navigate to FavouritesPage (favourites listing) from features page
      if (!context.mounted) return;
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: const FavouritesPage(),
        withNavBar: false, // Show bottom navigation bar for consistency
      );
    } else if (actionDescription == "SENDAPPLINK") {
      //No Action
    } else if (actionDescription == "CLUBCAB") {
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
        context,
        screen: WebView(
            clickevent: extUrl,
            input: updateInfoString,
            title: title,
            itemType: itemType,
            systemUiOverlayStyle: SystemUiOverlayStyle.light,
            transId: transId),
        withNavBar: false,
      );
      //No Action
    } else if (actionDescription == "APPBROWSER") {
      if (extUrl.isNotEmpty && await canLaunchUrl(Uri.parse(extUrl))) {
        await launchUrl(Uri.parse(extUrl), mode: LaunchMode.inAppBrowserView);
      }
    } else if (actionDescription == "EXTERNAL") {
      //No Action
    } else if (actionDescription == "PROFILE") {
      if (await Common.userInfoTable.isRegistered() == false) {
        if (!context.mounted) return;
        redirectToRegisterPage(context);
      } else {}
    } else if (actionDescription == "PHOTOGALLERY") {
      //No Action
    } /* else if (actionDescription == "FEEDBACK") {
      if (await Common.userInfoTable.isRegistered() == false) {
        if (!context.mounted) return;
        openLoadingDialog(context);
        await RXP2AppSpecific.downloadRegistrationHTML(context);
        safePop(context, rootNavigator: true);

        if (!context.mounted) return;
        CommandCall.redirectToRegisterPage(context, 'Register');
      } else {
        PopUpWidgets.showonlyLoadingDialog(context);
        CommandCall cmd = CommandCall();
        // Perform your asynchronous operation, e.g., making a network request
        final result = await cmd.getClickItem(itemType, transId);

        safePop(context, rootNavigator: true);

        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: BrowserViewWidget(
            title: title,
            /*   title: title,
                  clickevent: result.toString(), */
            htmlData: result.toString(),
            hideStatus: false,
            previewImagePath: previewImagePath,
            transId: transId,
            itemType: itemType,
            actionDescription: 'FEEDBACK',
          ),
          withNavBar: false, // OPTIONAL VALUE. True by default.
        );
      }
      //No Action
    } */
    else if (actionDescription == "FEEDBACK") {
      String res = await Common.userInfoTable.getLoggedInStatus();
      String isLogIn = res;
      if (await Common.userInfoTable.isRegistered() == false) {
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
          String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
              gameTxID,
              itemType,
              purpose,
              authflag,
              uniqueID,
              transId,
              transactionDetailID);
          if (!context.mounted) return;
          PopUpWidgets.showonlyLoadingDialog(context);
          CommandCall cmd = CommandCall();
          try {
            final result = await cmd.getClickItem(itemType, transId);
            final responseData = result['responseData'];
            if (!context.mounted) return;
            final rootNav = Navigator.of(context, rootNavigator: true);
            if (rootNav.canPop()) rootNav.pop();

            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: BrowserViewWidget(
                title: title,
                htmlData: responseData.toString(),
                hideStatus: false,
                previewImagePath: previewImagePath,
                transId: transId,
                itemType: itemType,
                actionDescription: 'FEEDBACK',
                updateInfoString: updateInfoString,
              ),
              withNavBar: false,
            );
          } catch (e) {
            if (context.mounted) {
              final rootNav = Navigator.of(context, rootNavigator: true);
              if (rootNav.canPop()) rootNav.pop();
            }
            debugPrint('Feedback load error: $e');
          }
        }
      }
    } else if (actionDescription == "ORDERNOW") {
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
        context,
        screen: WebView(
            clickevent: extUrl,
            input: updateInfoString,
            title: title,
            itemType: itemType,
            systemUiOverlayStyle: SystemUiOverlayStyle.light,
            transId: transId),
        withNavBar: false,
      );
      //No Action
    } else if (actionDescription == "BOOKING") {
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
        context,
        screen: WebView(
            clickevent: extUrl,
            input: updateInfoString,
            title: title,
            itemType: itemType,
            transId: transId),
        withNavBar: false,
      );
      //No Action
    } else if (actionDescription == "CLUBCAB") {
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
        context,
        screen: WebView(
            clickevent: extUrl,
            input: updateInfoString,
            title: title,
            itemType: itemType,
            systemUiOverlayStyle: SystemUiOverlayStyle.light,
            transId: transId),
        withNavBar: false,
      );
      //No Action
    } else if (actionDescription == "CHANGEVENUE") {
      //No Action
    } else {
      if (Platform.isAndroid && extUrl.endsWith('.pdf')) {
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: PDFViewerCachedFromUrl(
            url: extUrl,
            title: title,
          ),
          withNavBar: false,
        );
        // Navigator.push(
        //   context,
        //   MaterialPageRoute<dynamic>(
        //     builder: (_) => PDFViewerCachedFromUrl(
        //       url: extUrl,
        //       title: title,
        //     ),
        //   ),
        // );
      } else {
        //Redirect to External URL
        if (actionDescription.toString().toLowerCase() == 'games') {
          GlobalController.isGameLaunch = true;
        }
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
          context,
          screen: WebView(
              gameB64: gameDataB64,
              gamePurpose: purpose,
              clickevent: extUrl,
              input: updateInfoString,
              title: title,
              itemType: itemType,
              systemUiOverlayStyle: SystemUiOverlayStyle.dark,
              transId: transId),
          withNavBar: false,
        );
      }
    }
  } else {
    String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
        gameTxID,
        itemType,
        purpose,
        authflag,
        uniqueID,
        transId,
        transactionDetailID);

    // Check cache first before making any network call
    final bool isOnline = await RXCommon.isInternetConnected();
    final List itemInfoData = await Common.itemInfoTable
        .getItemInfoDataforItemType(Constant.systemID, itemType, transId);
    final bool hasCache =
        await RXP2AppSpecific.checkItemContentAvailable(itemType, transId);

    if (hasCache && itemInfoData.isNotEmpty) {
      //  Cache exists — load from cache regardless of network
      String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
      String jsFileName = itemInfoData.map((e) => e.jsFileName).join();

      final htmlPageContent = await RXP2AppSpecific.getItemContent(
          itemType, transId, cssFileName, jsFileName);

      if (htmlPageContent.isNotEmpty) {
        if (!context.mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: BrowserViewWidget(
            title: title,
            htmlData: htmlPageContent.toString(),
            hideStatus: false,
            previewImagePath: previewImagePath,
            transId: transId,
            itemType: itemType,
            updateInfoString: updateInfoString,
          ),
          withNavBar: false,
        );
        return; // Exit — no need to go to network
      }
    }

    //  No cache — check internet before network call
    if (!isOnline) {
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      if (!context.mounted) return;
      PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
      return;
    }

    //  Online and no cache — proceed with normal network fetch
    if (itemType.toUpperCase() != 'GIFTSHOP') {
      PopUpWidgets.showonlyLoadingDialog(context);
    }

    CommandCall cmd = CommandCall();
    final result = await cmd.getClickItem(itemType, transId);

    if (itemType.toUpperCase() != 'GIFTSHOP') {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
    }

    if (!context.mounted) return;
    if (result['errorCode'] == '0' && result['serverResult'] == true) {
      if (result['responseData'].toString().isNotEmpty) {
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: BrowserViewWidget(
            title: title,
            htmlData: result['responseData'],
            hideStatus: false,
            previewImagePath: previewImagePath,
            transId: transId,
            itemType: itemType,
            updateInfoString: updateInfoString,
          ),
          withNavBar: false,
        );
      } else {
        PopUpWidgets.iosStylePopup(context,
            await RXP2AppSpecific.getSystemName(), "No Data Available");
      }
    } else {
     final String errCode =
          result['errorCode']?.toString().trim() ?? '';

     if (errCode.isEmpty) {
        if (!context.mounted) return;
        PopUpWidgets.iosStylePopup(
            context,
            await RXP2AppSpecific.getSystemName(),
            "No Data Available");
      } else if (errCode == '100') {
        if (!context.mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: BrowserViewWidget(
            title: title,
            htmlData: result['responseData'],
            hideStatus: false,
            previewImagePath: previewImagePath,
            transId: transId,
            itemType: itemType,
            updateInfoString: updateInfoString,
          ),
          withNavBar: false,
        );
      } else {
        String errorMessage =
            await Common.messageTable
                .getMessagesByCode(errCode);
        if (!context.mounted) return;
        PopUpWidgets.iosStylePopup(
            context,
            await RXP2AppSpecific.getSystemName(),
            errorMessage);
      }
    }
  }
}

Future<void> showEmailOrderPopup(
  BuildContext context,
  String url,
  String title,
  String updateInfo, {
  required Function(String email) onUpdate,
  Function()? onClose,
}) async {
  TextEditingController emailController = TextEditingController();

  await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            decoration: BoxDecoration(
              color: const Color(0xFFE9ECEF), // Light grey like image
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                /// CLOSE BUTTON (Top Right)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onClose,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.textPrimary.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),

                /// CONTENT
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),

                    /// TITLE
                    const Text(
                      "Ticket(s)",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// SUB TITLE
                    const Text(
                      "You must have an email address\nto continue.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// TEXT FIELD
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: "Enter your email address",
                          icon: Icon(Icons.email_outlined),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// INFO TEXT
                    const Text(
                      "Enter your email to proceed.",
                      style: TextStyle(fontSize: 14),
                    ),

                    const SizedBox(height: 25),

                    /// UPDATE BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          // onUpdate(emailController.text);

                          // safePop(context);
                          String emailErrorMessage = await Common.messageTable
                              .getMessagesByCode('229');
                          bool isEmailValid(String email) {
                            String emailPattern =
                                r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$';
                            RegExp regex = RegExp(emailPattern);
                            return regex.hasMatch(email);
                          }

                          if (!isEmailValid(emailController.text)) {
                            if (!context.mounted) return;
                            // Show error popup for invalid email
                            PopUpWidgets.iosStylePopup(
                              context,
                              await RXP2AppSpecific.getSystemName(),
                              emailErrorMessage,
                            );
                          } else {
                            Map<String, dynamic> registerUpdateRequestData = {};

                            registerUpdateRequestData['purpose'] =
                                /* PATRON_UPDATEPROFILE */ 'U';
                            registerUpdateRequestData['appSystemID'] =
                                Constant.systemID;

                            registerUpdateRequestData['appSpecificVersion'] =
                                await RXP2AppSpecific.getAppSpecificVersion();
                            registerUpdateRequestData['appSpecificBuild'] =
                                await RXP2AppSpecific.getAppSpecificBuild();
                            registerUpdateRequestData['deviceType'] =
                                'RXMEMBER';
                            registerUpdateRequestData['skinType'] =
                                await RXP2AppSpecific.getSkinType();

                            registerUpdateRequestData['emailid'] = email;

                            // Perform your asynchronous operation, e.g., making a network request
                            CommandCall cmd = CommandCall();
                            if (!context.mounted) return;
                            openLoadingDialog(context);

                            // Perform your asynchronous operation, e.g., making a network request
                            var response = await cmd
                                .get723requestdata(registerUpdateRequestData);

                            if (!context.mounted) return;
                            Navigator.of(context, rootNavigator: true).pop();
                            // setState(() {
                            //   isShowEditProfilePopup = true;
                            // });
                            if (response["errorCode"] == '0') {
                              safePop(context);

                              // Future.delayed(
                              //     const Duration(milliseconds: 500),
                              //     () {
                              //   PopUpWidgets.iosStylePopup(
                              //    context,
                              //     Constant.systemID,
                              //     "Email updated successfully",
                              //     ok: () {
                              //       if (!context.mounted) return;
                              //       PersistentNavBarNavigator
                              //           .pushNewScreen(
                              //         context,
                              //         screen: WebView(
                              //             clickevent: url,
                              //             input: updateInfo,
                              //             title: title,
                              //             itemType: '',
                              //             transId: ''),
                              //         withNavBar: false,
                              //       );
                              //     },
                              //   );
                              // });

                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return CupertinoAlertDialog(
                                    title: const Text("Success"),
                                    content: const Text(
                                        "Email updated successfully"),
                                    actions: [
                                      TextButton(
                                        child: const Text("OK"),
                                        onPressed: () {
                                          Navigator.of(context)
                                              .pop(); // Close the success popup
                                          PersistentNavBarNavigator
                                              .pushNewScreen(
                                            context,
                                            screen: WebView(
                                              clickevent: url,
                                              input: updateInfo,
                                              title: title,
                                              itemType: '',
                                              transId: '',
                                            ),
                                            withNavBar: false,
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                },
                              );
                            } else {
                              var errorMessage = await Common.messageTable
                                  .getMessagesByCode(response["errorCode"]);

                              final msg = errorMessage.toString();
                              if (!context.mounted) return;

                              PopUpWidgets.iosStylePopup(context,
                                  await RXP2AppSpecific.getSystemName(), msg);
                            }

                            // Show success popup after a short delay

                            // safePop(context);

                            // Show success message

                            // Navigate to the next screen
                            // Navigator.push(
                            //   context,
                            //   MaterialPageRoute(
                            //       builder: (context) {
                            //     return CustomWidgetExample(
                            //       menuScreenContext:
                            //           context,
                            //       initIndex: 1,
                            //     );
                            //   }),
                            // );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D2B45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          "UPDATE",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      });
}

void handleEmailUpdate(String email) {
  // Handle email update logic here
  if (kDebugMode) {
    debugPrint("Email updated to: $email");
  }
}

void handleClose() {
  // Handle close button logic here
  if (kDebugMode) {
    debugPrint("Popup closed");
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
        withNavBar: false, // Pushed without nav bar, so no footer padding
      ),
    ),
  );
}
