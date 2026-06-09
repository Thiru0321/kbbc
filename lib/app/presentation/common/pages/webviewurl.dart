import 'package:drift/drift.dart' as d;
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:wtlc/app/constant/custom_text_style.dart';
import 'package:wtlc/common/webview_error_helper.dart';
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/custom-widget-tabs.widget.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';

import '../../../../app_imports.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../constant/asset_images.dart';
import '../../registration/common_registration.dart';

class WebViewUrl extends StatefulWidget {
  final String title;
  final String clickevent;
  final String? input;
  final String itemType;
  final String transId;
  final String? gameB64; // Make it optional by adding a "?".
  final String? gamePurpose; // Make it optional by adding a "?".

  const WebViewUrl(
      {super.key,
      required this.title,
      required this.clickevent,
      required this.input,
      required this.itemType,
      required this.transId,
      this.gameB64,
      this.gamePurpose = ''});

  @override
  // ignore: library_private_types_in_public_api
  _WebViewUrlState createState() => _WebViewUrlState();
}

class _WebViewUrlState extends State<WebViewUrl> {
  InAppWebViewController? webViewController;
  bool isLoaded = false;
  bool isLoading = true;
  bool share = false;

  // bool uiMsgStackStreamListener = false;
  // ignore: unused_field
  late PersistentTabController _controller;

  // ignore: unused_field
  late bool _hideNavBar;

  @override
  void initState() {
    super.initState();
    getShareLink();
    _controller = PersistentTabController();
    _hideNavBar = false;
  }

  void getShareLink() async {
    bool data = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_SHARELINKS);
    setState(() {
      share = data;
    });
  }

  @override
  void dispose() {
    // Reset isBubblePage when webview is disposed to prevent incorrect navigation
    GlobalController.isBubblePage = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    RXP2AppSpecific.browserViewInnerContext = context;
    RXP2AppSpecific.updateStopthisContext = 'updateStopthisContext';
    bool showAppbar = (widget.itemType == 'MYOFFERS');
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.primary, // Use primary color for status bar
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            // Reset flag before popping to ensure correct navigation back
            GlobalController.isBubblePage = false;
            safePop(context);
            ;
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              color: AppColors.background, // Use background color for content
              child: Stack(
                children: [
                  // Watermark logo at 10% opacity
                  Center(
                    child: Opacity(
                      opacity: 0.1,
                      child: Image.asset(
                        AppColors.logoPath ?? AppColors.defaultLogoPath,
                        width: 150,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  BaseScaffold(
                      backgroundColor: Colors.transparent,
                      extendBodyBehindAppBar:
                          false, // Don't extend, we'll handle manually
                      appBar: !showAppbar
                          ? PreferredSize(
                              preferredSize: const Size.fromHeight(56),
                              child: Container(
                                color: AppColors
                                    .primary, // Use primary color for header
                                child: SafeArea(
                                  bottom: false,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                        onPressed: () {
                                          safePop(context);
                                          ;
                                        },
                                      ),
                                      Expanded(
                                        child: Text(
                                          widget.title,
                                          textAlign: TextAlign.center,
                                          textScaler:
                                              const TextScaler.linear(1.0),
                                          style: CustomTextStyle
                                              .getAppBarTitleStyle(
                                                  Colors.white),
                                        ),
                                      ),
                                      Visibility(
                                        visible: share
                                            ? (widget.transId.isEmpty
                                                ? false
                                                : true)
                                            : false,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.share_rounded,
                                            color: Colors.white,
                                          ),
                                          onPressed: () async {
                                            if (await Common.userInfoTable
                                                .isRegistered()) {
                                              if (!context.mounted) return;
                                              PopUpWidgets.shareLink(
                                                  context,
                                                  widget.itemType,
                                                  widget.transId,
                                                  widget.title);
                                            } else {
                                              if (!context.mounted) return;
                                              redirectToRegisterPage(context);
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : null,
                      // : null,
                      body:
                          Stack(alignment: Alignment.center, children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: MediaQuery.of(context).padding.bottom),
                          child: InAppWebView(
                            initialUrlRequest:
                                URLRequest(url: WebUri(widget.clickevent)),
                            initialSettings: InAppWebViewSettings(
                              useHybridComposition: true,
                              disableDefaultErrorPage: false,
                              useOnLoadResource: true,
                              mediaPlaybackRequiresUserGesture: false,
                              useShouldOverrideUrlLoading: true,
                              transparentBackground: true,
                            ),
                            onJsAlert: (controller, jsAlertRequest) async {
                              // Handle JavaScript alerts - show popup (like iOS reference)
                              if (!mounted) {
                                return JsAlertResponse(handledByClient: true);
                              }

                              String systemname =
                                  await RXP2AppSpecific.getSystemName();

                              if (!mounted) {
                                return JsAlertResponse(handledByClient: true);
                              }

                              await PopUpWidgets.iosStylePopup(
                                context,
                                systemname,
                                jsAlertRequest.message ?? '',
                                ok: () {
                                  // Dismiss the alert
                                },
                              );

                              return JsAlertResponse(handledByClient: true);
                            },
                            onReceivedError:
                                (controller, request, error) async {
                              setState(() {
                                isLoading = false;
                              });

                              if (!mounted || webViewController == null) {
                                return;
                              }

                              bool isConnected =
                                  await RXCommon.isInternetConnected();
                              String errorMessage;

                              if (!isConnected) {
                                errorMessage = await Common.messageTable
                                    .getMessagesByCode('100');
                              } else {
                                errorMessage =
                                    'Unable to load the page. Please try again later.';
                              }

                              // Load error message as HTML instead of showing popup (like iOS reference)
                              String errorHtmlContent =
                                  WebViewErrorHelper.generateErrorHtml(
                                      errorMessage);

                              try {
                                await webViewController!.loadData(
                                  data: errorHtmlContent,
                                  mimeType: 'text/html',
                                  encoding: 'utf-8',
                                );
                              } catch (e) {
                                debugPrint('Error loading error HTML: $e');
                              }
                            },
                            onWebContentProcessDidTerminate:
                                (controller) async {
                              // Handle web content process termination (crash)
                              debugPrint(
                                  '=== WebViewUrl WebContent Process Terminated ===');

                              if (!mounted || webViewController == null) {
                                return;
                              }

                              String errorCode1204 = await Common.messageTable
                                  .getMessagesByCode('1204');

                              String errorHtmlContent =
                                  WebViewErrorHelper.generateErrorHtml(
                                errorCode1204,
                                url: widget.clickevent.isNotEmpty
                                    ? widget.clickevent
                                    : null,
                              );

                              try {
                                await webViewController!.loadData(
                                  data: errorHtmlContent,
                                  mimeType: 'text/html',
                                  encoding: 'utf-8',
                                );
                              } catch (e) {
                                debugPrint(
                                    'Error loading termination error HTML: $e');
                              }
                            },
                            onReceivedHttpError:
                                (controller, request, errorResponse) async {
                              setState(() {
                                isLoading = false;
                              });
                            },
                            onLoadStop: (controller, url) async {
                              /*     if (Platform.isAndroid) {
                          if (widget.input!.isNotEmpty) {
                            if (!isLoaded) {

                              await controller.evaluateJavascript(
                                source: "Update_Info('${widget.input}')",
                              );
                             // if(widget.gameB64==null){
                              setState(() {
                                isLoading = false;
                              });
                            //  }
                              setState(() {
                                isLoaded = true;
                              });
                            } else {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          }
                        } else { */
                              if (showAppbar) {
                                if (!isLoaded) {
                                  await controller.evaluateJavascript(
                                    source: "Update_Info('${widget.input}')",
                                  );
                                  setState(() {
                                    isLoaded = true;
                                  });
                                } else {
                                  setState(() {
                                    isLoading = false;
                                  });
                                }
                              } else {
                                setState(() {
                                  isLoading = false;
                                });
                                // }
                              }
                            },
                            onWebViewCreated: (controller) {
                              webViewController = controller;
                            },
                            shouldOverrideUrlLoading:
                                (controller, navigationAction) async {
                              final uri = navigationAction.request.url!;

                              // if (uri.toString().startsWith('intent://')) {
                              //   String fallbackUrl = uri.toString();
                              //   String newUrl = widget.clickevent;

                              //   if (await canLaunch(fallbackUrl)) {
                              //     await launch(fallbackUrl).then((value) =>
                              //         Navigator.of(context, rootNavigator: true).pop());
                              //   } else {
                              //     if (await canLaunch(newUrl)) {
                              //       await launch(newUrl).then((value) =>
                              //           Navigator.of(context, rootNavigator: true)
                              //               .pop());
                              //     } else {
                              //       debugPrint('Could not launch the URL');
                              //       // Handle the case where neither the new URL nor the fallback URL can be launched
                              //     }
                              //   }

                              //   return NavigationActionPolicy.CANCEL;
                              // }
                              if (uri.scheme.toLowerCase() == "mailto") {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                                return NavigationActionPolicy.CANCEL;
                              }
                              if (uri.scheme.toLowerCase() == "fb") {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                                return NavigationActionPolicy.CANCEL;
                              }
                              if (uri.scheme.toLowerCase() == "tel") {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                                return NavigationActionPolicy.CANCEL;
                              }

                              if (uri.toString().contains("itms-apps")) {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                return NavigationActionPolicy.ALLOW;
                              }

                              if (uri.toString().contains("external:")) {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                String str1 = uri.toString();
                                str1 = str1.substring(
                                    str1.indexOf("external:") +
                                        "external:".length);

                                if (str1.isNotEmpty &&
                                    await canLaunchUrl(Uri.parse(str1))) {
                                  await launchUrl(Uri.parse(str1));
                                }

                                return NavigationActionPolicy.CANCEL;
                              }

                              if (uri.toString().contains("itunes.apple.com") ||
                                  uri.toString().contains("apps.apple.com") ||
                                  uri.toString().contains("play.google.com") ||
                                  uri.toString().contains("play.app.goo.gl")) {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri);
                                }
                                return NavigationActionPolicy.CANCEL;
                              }

                              if (uri.toString().contains(
                                  "buttontap://actionButton/CALLME")) {
                                // [NGBrowserViewController callMeButton:l_absoluteUrl];
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://displayhome')) {
                                Future.delayed(
                                  const Duration(milliseconds: 100),
                                );
                                await PersistentNavBarNavigator.pushNewScreen(
                                    context,
                                    screen: CustomWidgetExample(
                                      menuScreenContext: context,
                                      // dirPath: widget.dirPath,
                                      initIndex: 0,
                                    ),
                                    withNavBar: false);
                              } else if (uri
                                  .toString()
                                  .contains("buttontap://actionButton/SMS")) {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains("buttontap://actionButton/EMAIL")) {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://nmchtml?')) {
                                if (kDebugMode) {
                                  debugPrint(
                                      "================>JoinSuccess222222222");
                                }
                              } else if (uri.toString().contains(
                                      'buttontap://actionbutton/GOOGLEPAY') ||
                                  uri.toString().contains(
                                      'buttontap://actionbutton/ApplePay')) {
                                if (kDebugMode) {
                                  debugPrint(
                                      "================>ApplePay22222222");
                                }
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://membershipexpiry?')) {
                                if (kDebugMode) {
                                  debugPrint(
                                      "================>membershipexpiry22222222222");
                                }
                                String? expDate =
                                    uri.queryParameters['membershipexpiry'];
                                await Common.userInfoTable
                                    .insertOrUpdateUserInfoData(
                                        await Common.userInfoTable
                                            .getUserAccountID(),
                                        UserInfoCompanion(
                                            expiryDate:
                                                d.Value(expDate.toString())));
                              } else if (uri.toString().contains(
                                  "buttontap://actionButton/LOCATIONMAP")) {
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });
                                return NavigationActionPolicy.CANCEL;
                              }
                              return NavigationActionPolicy.ALLOW;
                            },
                          ),
                        ),
                        if ((widget.itemType == 'MYOFFERS'))
                          Padding(
                            padding: EdgeInsets.only(top: 35.w, right: 15.w),
                            child: IconButton(
                              highlightColor: Colors.transparent,
                              splashColor: Colors.transparent,
                              icon: svgPicture(
                                assetPath: DefaulImage.gameClose,
                                color: Colors.white,
                                height: 30.w,
                                fit: BoxFit.contain,
                              ),
                              onPressed: () async {
                                safePop(context, rootNavigator: true);
                              },
                            ),
                          ),
                        if (!showAppbar && isLoading) const NativeLoading(),
                      ])),
                ],
              ),
            ),
            if (showAppbar && isLoading)
              Platform.isAndroid
                  ? const CircularProgressIndicator(
                      backgroundColor: Color.fromARGB(42, 255, 255, 255),
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : const CupertinoActivityIndicator(
                      radius: 14,
                      color: Colors.white,
                    ),
          ],
        ), // Closes Stack
      ), // Closes PopScope
    ); // Closes AnnotatedRegion
  }

  void applyOpacityToContent() async {
    await webViewController?.evaluateJavascript(source: """
      var style = document.createElement('style');
      style.innerHTML = 'body { background-color: black; }';
      document.head.appendChild(style);
    """);
  }
}

// void showWebViewPopup(BuildContext context, String title, String clickevent, String input, String itemType, String transId, {String? gameB64, String gamePurpose = ''}) {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return Dialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10.0),
//         ),
//         child: WebView(
//           title: title,
//           clickevent: clickevent,
//           input: input,
//           itemType: itemType,
//           transId: transId,
//           gameB64: gameB64,
//           gamePurpose: gamePurpose,
//         ),
//       );
//     },
//   );
// }
