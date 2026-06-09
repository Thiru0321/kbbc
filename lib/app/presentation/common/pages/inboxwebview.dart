import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:wtlc/common/webview_error_helper.dart';
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/app/presentation/common/pages/mapwebview.dart';
import 'package:wtlc/app/presentation/common/pages/quickviewclick.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';

import '../../../../app_imports.dart';
import '../../../../custom-widget-tabs.widget.dart';
import '../widgets/textfield.dart';

class InboxWebView extends StatefulWidget {
  final String title;
  final String clickevent;
  final String? input;
  final String? gameB64; // Make it optional by adding a "?".
  final String? gamePurpose;

  const InboxWebView(
      {super.key,
      required this.title,
      required this.clickevent,
      required this.input,
      this.gameB64,
      this.gamePurpose = ''});

  @override
  // ignore: library_private_types_in_public_api
  _InboxWebViewState createState() => _InboxWebViewState();
}

class _InboxWebViewState extends State<InboxWebView> {
  InAppWebViewController? webViewController;
  bool isLoaded = false;
  bool isLoading = true;
  bool share = false;
  bool clickHandler = false;
  String weburl = '';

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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.primary, // Use primary color for status bar
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Container(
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
            homeBaseScaffold(
                context,
                widget.title,
                '',
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      children: <Widget>[
                        Expanded(
                          child: InAppWebView(
                            initialUrlRequest:
                                //   useShouldOverrideUrlLoading: true,
                                URLRequest(url: WebUri(widget.clickevent)),
                            initialSettings: InAppWebViewSettings(
                              useHybridComposition: true,
                              disableDefaultErrorPage: false,
                              useOnLoadResource: true,
                              mediaPlaybackRequiresUserGesture: false,
                              useShouldOverrideUrlLoading: true,
                              transparentBackground: true,
                              javaScriptEnabled: true,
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
                            onLoadStart: (controller, url) {
                              setState(() {
                                isLoading = true;
                              });
                            },
                            onLoadStop: (controller, url) async {
                              setState(() {
                                isLoading = false;
                              });
                              await controller.evaluateJavascript(
                                source: "Notification_Inbox('${widget.input}')",
                              );

                              if (!isLoaded) {
                                applyOpacityToContent();
                                setState(() {
                                  isLoaded = true;
                                });
                              }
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
                                  '=== InboxWebView WebContent Process Terminated ===');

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
                            onWebViewCreated: (controller) {
                              webViewController = controller;
                            },
                            shouldOverrideUrlLoading:
                                (controller, navigationAction) async {
                              final uri = navigationAction.request.url!;
                              if (kDebugMode) {
                                debugPrint("$uri");
                              }
                              if (uri.toString().startsWith('intent://')) {
                                SharedPreferences prefs =
                                    await SharedPreferences.getInstance();
                                String urlData =
                                    prefs.getString('urlData') ?? '';

                                // PersistentNavBarNavigator.pushNewScreen(
                                //   context,
                                //   screen: WebViewUrl(
                                //     clickevent: uri.toString(),
                                //     input: "",
                                //     title: widget.title,
                                //     itemType: '',
                                //     transId: '',
                                //   ),
                                //   withNavBar: false, // OPTIONAL VALUE. True by default.
                                // );
                                if (await canLaunchUrl(Uri.parse(urlData))) {
                                  await launchUrl(Uri.parse(urlData));
                                } else {
                                  if (kDebugMode) {
                                    debugPrint('Could not launch the URL');
                                  }
                                }
                                prefs.remove('urlData');
                                return NavigationActionPolicy.CANCEL;
                              }
                              if (uri.toString().contains("cja.rxcx.au")) {
                                setState(() {
                                  isLoading = false;
                                });

                                await launchUrl(uri,
                                    mode: LaunchMode.externalApplication);
                                return NavigationActionPolicy.CANCEL;
                              }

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
                              if ((uri.toString().contains("https") ||
                                      uri.toString().contains('http')) &&
                                  Platform.isAndroid) {
                                SharedPreferences prefs =
                                    await SharedPreferences.getInstance();
                                prefs.setString('urlData', uri.toString());

                                setState(() {
                                  isLoading = false;
                                });
                                String urlData =
                                    prefs.getString('urlData') ?? '';

                                // PersistentNavBarNavigator.pushNewScreen(
                                //   context,
                                //   screen: WebViewUrl(
                                //     clickevent: uri.toString(),
                                //     input: "",
                                //     title: widget.title,
                                //     itemType: '',
                                //     transId: '',
                                //   ),
                                //   withNavBar: false, // OPTIONAL VALUE. True by default.
                                // );
                                if (await canLaunchUrl(urlData as Uri)) {
                                  await launchUrl(uri)
                                      .then((value) => prefs.remove('urlData'));
                                }
                                return NavigationActionPolicy.CANCEL;
                              }
                              if (uri.host.toLowerCase() == "maps.google.com" &&
                                  Platform.isIOS) {
                                await Common.setPreferenceString(
                                    'mapstring', uri.toString());
                                setState(() {
                                  isLoading =
                                      false; // Set loading to false after the function completes
                                });

                                weburl = await Common.getPreferenceString(
                                    'mapstring');
                                if (!context.mounted) {
                                  return NavigationActionPolicy.CANCEL;
                                }
                                PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: MyWebView(
                                      locationUrl: weburl, title: widget.title),

                                  withNavBar:
                                      false, // OPTIONAL VALUE. True by default.
                                );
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
                                    await canLaunchUrl(str1 as Uri)) {
                                  await launchUrl(str1 as Uri);
                                }

                                return NavigationActionPolicy.CANCEL;
                              }
                              if (uri.toString().contains("itunes.apple.com") ||
                                  uri.toString().contains("apps.apple.com") ||
                                  uri.toString().contains("play.google.com") ||
                                  uri.toString().contains("play.app.goo.gl") ||
                                  uri.toString().contains("maps.app.goo.gl")) {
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
                                  withNavBar:
                                      false, // OPTIONAL VALUE. True by default.
                                );
                              } else if (uri.toString().contains(
                                  'buttontap://actionbutton/CompRedirect')) {
                                final uriData = Uri.parse(uri.toString());
                                final itemType =
                                    uriData.queryParameters['ITEMTYPE'];
                                final transId = uriData.queryParameters['TXID'];

                                // Navigate to WebViewUrl and pass the extracted parameters
                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (context) => WebViewUrl(
                                //       clickevent: uriData.toString(),
                                //       input: 'some input',
                                //       title: 'Web View',
                                //       itemType: itemType ?? '',
                                //       transId: transId ?? '',
                                //     ),
                                //   ),
                                // );
                                await handleQuickClickItem(
                                  context,
                                  '',
                                  "",
                                  "",
                                  itemType.toString(),
                                  Constant.systemID,
                                  transId.toString(),
                                  uriData.toString(),
                                  '',
                                  '',
                                  '',
                                  '',
                                  '',
                                );

                                return NavigationActionPolicy.CANCEL;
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
                      ],
                    ),
                    if (isLoading) const NativeLoading()
                  ],
                ),
                0,
                showBackButton: true)
            //  BaseScaffold(
            //   backgroundColor:
            //       AppColors.background, // Light blue background for content
            //   extendBodyBehindAppBar: false,
            //   appBar: AppBar(
            //     centerTitle: true,
            //     automaticallyImplyLeading: false,
            //     backgroundColor:
            //         AppColors.primary, // Use primary color for header
            //     elevation: 0,
            //     surfaceTintColor: Colors.transparent,
            //     title: Text(
            //       widget.title,
            //       textScaler: const TextScaler.linear(1.0),
            //       style: CustomTextStyle.getAppBarTitleStyle(
            //           AppColors.textPrimary),
            //     ),
            //     leading: IconButton(
            //       icon: const Icon(
            //         Icons.close_rounded,
            //         color: Colors.white,
            //         size: 28,
            //       ),
            //       onPressed: () {
            //         safePop(context);
            //       },
            //     ),
            //     shadowColor: Colors.transparent,
            //   ),
          ],
        ), // Closes Stack
      ), // Closes Container
    ); // Closes AnnotatedRegion
  }

  void applyOpacityToContent() async {
    await webViewController?.evaluateJavascript(source: """
      var style = document.createElement('style');
      style.innerHTML = 'body { background-color: transparent; }';
      document.head.appendChild(style);
    """);
  }
}
