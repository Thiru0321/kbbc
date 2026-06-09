import 'package:drift/drift.dart' as d;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:wtlc/app/constant/custom_text_style.dart';
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/app/presentation/common/pages/mapwebview.dart';
import 'package:wtlc/bubble/selet_bubble.dart';
import 'package:wtlc/command_call.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';
import 'package:pay/pay.dart';
import '../../../../app_imports.dart';
import '../../../../bubble/loginbyData.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../../common/webview_error_helper.dart';
import '../../../../custom-widget-tabs.widget.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../constant/asset_images.dart';
import 'quickviewclick.dart';

class WebView extends StatefulWidget {
  final String title;
  final String clickevent;
  final String? input;
  final String itemType;
  final String transId;
  final String? gameB64; // Make it optional by adding a "?".
  final String? gamePurpose; // Make it optional by adding a "?".
  final SystemUiOverlayStyle? systemUiOverlayStyle;
  const WebView(
      {super.key,
      required this.title,
      required this.clickevent,
      required this.input,
      required this.itemType,
      required this.transId,
      this.gameB64,
      this.systemUiOverlayStyle,
      this.gamePurpose = ''});

  @override
  // ignore: library_private_types_in_public_api
  _WebViewState createState() => _WebViewState();
}

class _WebViewState extends State<WebView> {
  List paymentItems = [];
  final List<PaymentItem> _paymentItems = [
    const PaymentItem(
      label: "",
      amount: "",
      status: PaymentItemStatus.final_price,
    )
  ];
  String compTotalAmount = '';
  String compType = '';

  InAppWebViewController? webViewController;
  bool _isPaymentProcessed = false;
  bool isLoaded = false;
  bool isLoading = true;
  bool share = false;
  bool clickHandler = false;
  bool preventClickAction = false;
  String weburl = '';
  late final Pay _payClient;
  late CommandCall cmd;

  @override
  void initState() {
    super.initState();
    getShareLink();
    getPaymentDetails();
  }

  @override
  void dispose() {
    // Reset when webview is disposed to prevent incorrect navigation / black screen
    GlobalController.isBubblePage = false;
    GlobalController.isGameLaunch = false;
    webViewController?.dispose();
    super.dispose();
  }

  /// Pops the game WebView using the root navigator so the route below shows
  /// correctly. Clears game flags. Only pops if the navigator has a route to pop
  /// to avoid '_history.isNotEmpty' assertion when stack is already clear.
  void _popGameComplete() {
    if (!mounted) return;
    GlobalController.isBubblePage = false;
    GlobalController.isGameLaunch = false;
    Future.microtask(() {
      if (!mounted) return;
      final navigator = Navigator.of(context, rootNavigator: true);
      if (navigator.canPop()) {
        navigator.pop();
      }
    });
  }

  /// Pops current route only if the navigator can pop. Prevents
  /// '_history.isNotEmpty' assertion when stack is already clear.
  void _safePopRoute({bool rootNavigator = false}) {
    if (!mounted) return;
    final nav = Navigator.of(context, rootNavigator: rootNavigator);
    if (nav.canPop()) nav.pop();
  }

  Future<void> getPaymentDetails() async {
    var res = await Common.deviceConfigTable.getDeviceConfigData();
    String paymentGatewayName = res.map((e) => e.paymentGateway).join();
    String paymentGatewayID = res.map((e) => e.gPGatewayMerchantID).join();
    String paymentGatewayEnvironment = res.map((e) => e.isGPSandBox).join();
    String applePayMerchantID = res.map((e) => e.applePayMerchantID).join();

    if (paymentGatewayName.isEmpty) {
      paymentGatewayName = Constant.paymentGateway.toString();
    }
    if (paymentGatewayID.isEmpty) {
      paymentGatewayID = Constant.gPGatewayMerchantID.toString();
    }

    if (paymentGatewayEnvironment == "1") {
      paymentGatewayEnvironment = "TEST";
    } else {
      paymentGatewayEnvironment = "PRODUCTION";
    }

    if (applePayMerchantID.isEmpty) {
      applePayMerchantID = Constant.applePayMerchantID.toString();
    }
    Map<String, dynamic> paymentConfigrationApplePay = {
      "provider": "apple_pay",
      "data": {
        "merchantIdentifier": applePayMerchantID,
        "displayName": "Sam's Fish",
        "merchantCapabilities": ["3DS", "debit", "credit"],
        "supportedNetworks": ["amex", "visa", "masterCard"],
        "countryCode": "AU",
        "currencyCode": "AUD",
        "requiredBillingContactFields": [
          "emailAddress",
          "name",
          "phoneNumber",
          "postalAddress"
        ],
        "requiredShippingContactFields": [],
        "shippingMethods": [],
        "paymentSummaryItems": paymentItems
      }
    };
    String paymentConfigrationApplePayJson =
        jsonEncode(paymentConfigrationApplePay);

    Map<String, dynamic> paymentConfigrationGooglePay = {
      "provider": "google_pay",
      "data": {
        "environment": paymentGatewayEnvironment,
        "apiVersion": 2,
        "apiVersionMinor": 0,
        "allowedPaymentMethods": [
          {
            "type": "CARD",
            "tokenizationSpecification": {
              "type": "PAYMENT_GATEWAY",
              "parameters": {
                "gateway": paymentGatewayName,
                "gatewayMerchantId": paymentGatewayID
              }
            },
            "parameters": {
              "allowedCardNetworks": ["VISA", "MASTERCARD", "AMEX"],
              "allowedAuthMethods": ["PAN_ONLY", "CRYPTOGRAM_3DS"],
              "billingAddressRequired": true,
              "billingAddressParameters": {
                "format": "FULL",
                "phoneNumberRequired": true
              }
            }
          }
        ],
        "merchantInfo": {
          "merchantId": "01234567890123456789",
          "merchantName": "Example Merchant Name"
        },
        "transactionInfo": {"countryCode": "AU", "currencyCode": "AUD"}
      }
    };
    String paymentConfigrationGooglePayJson =
        jsonEncode(paymentConfigrationGooglePay);
    _payClient = Pay({
      PayProvider.google_pay:
          PaymentConfiguration.fromJsonString(paymentConfigrationGooglePayJson),
      PayProvider.apple_pay:
          PaymentConfiguration.fromJsonString(paymentConfigrationApplePayJson),
    });
  }

  void getShareLink() async {
    bool data = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_SHARELINKS);
    setState(() {
      share = data;
    });
  }

  Future<void> getValues() async {
    context
        .read<ItemBloc>()
        .add(ItemFetched(ITEM_MYOFFERS, await cmd.getItemRequestData()));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemType != 'MYOFFERS') {
      RXP2AppSpecific.browserViewContext = context;
      RXP2AppSpecific.browserViewItemtype = widget.itemType == ""
          ? Item.getItemText(ITEM_MEMBER).toUpperCase()
          : widget.itemType;
    }
    RXP2AppSpecific.profileupdate = 'profileupdate';
    bool showAppbar = (widget.itemType == 'MYOFFERS');

    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: widget.systemUiOverlayStyle ??
            SystemUiOverlayStyle.light.copyWith(
              statusBarColor:
                  AppColors.primary, // Use primary color for status bar
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
            ),
        child: PopScope(
            canPop: false, // Prevents back navigation
            onPopInvokedWithResult: (didPop, result) {},
            // onPopInvoked: (didPop) {
            // if (!didPop) {
            //   safePop(context);;
            // }
            // },
            child: Container(
              color: !GlobalController.isGameLaunch
                  ? AppColors.primary
                  : AppColors.background,
              child: SafeArea(
                // top: widget.itemType != 'MYOFFERS' ? false : true,
                bottom: false,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    BaseScaffold(
                      resizeToAvoidBottomInset: true,
                      backgroundColor:
                          // :!showAppbar?: Colors.black,
                          AppColors
                              .background, // Light blue background for content
                      extendBodyBehindAppBar:
                          false, // Don't extend, we'll handle manually
                      appBar: !showAppbar
                          ? AppBar(
                              surfaceTintColor: Colors.transparent,
                              centerTitle: true,
                              automaticallyImplyLeading: false,
                              title: Text(
                                widget.title,
                                textScaler: const TextScaler.linear(1.0),
                                style: CustomTextStyle.getAppBarTitleStyle(
                                    Colors.white),
                              ),
                              leading: InkWell(
                                overlayColor: const MaterialStatePropertyAll(
                                    Colors.transparent),
                                onTap: () {
                                  final nav = Navigator.of(context,
                                      rootNavigator: true);
                                  if (nav.canPop()) nav.pop();
                                },
                                child: const Icon(
                                  Icons.arrow_back_ios,
                                  color: ThemeColors
                                      .white, // add custom icons also
                                ),
                              ),
                              actions: <Widget>[
                                Visibility(
                                  visible: share
                                      ? (widget.transId.isEmpty ? false : true)
                                      : false,
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.share_rounded,
                                      color: Colors.white,
                                    ),
                                    onPressed: () async {
                                      if (await Common.userInfoTable
                                          .isRegistered()) {
                                        // if (!context.mounted) return;
                                        PopUpWidgets.shareLink(
                                            context,
                                            widget.itemType,
                                            widget.transId,
                                            widget.title);
                                      } else {
                                        //if (!context.mounted) return;
                                        // PersistentNavBarNavigator.pushNewScreen(
                                        //   context,
                                        //   screen: CustomWidgetExample(
                                        //     menuScreenContext: context,
                                        //     // dirPath: widget.dirPath,
                                        //     initIndex: 1,
                                        //   ),
                                        //   withNavBar:
                                        //       false, // OPTIONAL VALUE. True by default.
                                        //   pageTransitionAnimation:
                                        //       PageTransitionAnimation.cupertino,
                                        // );

                                        redirectToRegisterPage(context);
                                      }
                                      /*    onPressed: () async {
                          
                           const url = "https://pub.dev/packages/share_plus/example";
                          await Share.share(url);  */
                                      //  PopUpWidgets.shareLink(context,widget.itemType,widget.transId);
                                      // do something
                                    },
                                  ),
                                )
                              ],
                              backgroundColor: ThemeColors.primaryColor,
                              shadowColor: Colors.transparent,
                            )
                          : null,
                      // : null,
                      body: Stack(
                          alignment: Alignment.topRight,
                          children: <Widget>[
                            InAppWebView(
                              initialUrlRequest:
                                  URLRequest(url: WebUri(widget.clickevent)),
                              initialSettings: InAppWebViewSettings(
                                useHybridComposition: true,
                                disableDefaultErrorPage: false,
                                allowsInlineMediaPlayback: true,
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
                              onReceivedError:
                                  (controller, request, error) async {
                                debugPrint('=== WebView onReceivedError ===');
                                debugPrint('URL: ${request.url}');
                                debugPrint('Error Type: ${error.type}');
                                debugPrint(
                                    'Error Description: ${error.description}');

                                if (!mounted || webViewController == null) {
                                  debugPrint(
                                      'Widget not mounted or controller not available');
                                  return;
                                }
                                setState(() {
                                  isLoading = false;
                                });

                                bool isConnected =
                                    await RXCommon.isInternetConnected();
                                debugPrint('Internet connected: $isConnected');

                                String errorMessage;

                                if (!isConnected) {
                                  errorMessage = await Common.messageTable
                                      .getMessagesByCode('100');
                                } else {
                                  // Page failed to load but internet is connected (404, SSL error, etc.)
                                  errorMessage =
                                      'Unable to load the page. Please try again later.';
                                }

                                debugPrint(
                                    'Loading error message in HTML: $errorMessage');

                                // Load error message as HTML instead of showing popup (like iOS reference)
                                String errorHtmlContent =
                                    WebViewErrorHelper.generateErrorHtml(
                                  errorMessage,
                                );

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
                                    '=== WebView WebContent Process Terminated ===');

                                if (!mounted || webViewController == null) {
                                  return;
                                }

                                // Only handle for external URLs (like iOS reference)
                                bool shouldHandle =
                                    widget.itemType == 'EXTERNALURLS' ||
                                        widget.itemType == 'JOIN' ||
                                        widget.clickevent.isNotEmpty;

                                if (shouldHandle) {
                                  String errorCode1204 = await Common
                                      .messageTable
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
                                }
                              },
                              onReceivedHttpError:
                                  (controller, request, errorResponse) async {
                                debugPrint(
                                    '=== WebView onReceivedHttpError ===');
                                debugPrint('URL: ${request.url}');
                                debugPrint(
                                    'HTTP Status Code: ${errorResponse.statusCode}');
                                debugPrint(
                                    'Reason Phrase: ${errorResponse.reasonPhrase}');
                                // Note: HTTP errors (4xx, 5xx) don't always mean we should close the page
                                // Some pages may partially load. Only log for debugging.
                                if (!mounted) return;
                                setState(() {
                                  isLoading = false;
                                });
                              },
                              onLoadStart: (controller, url) {
                                if (widget.gameB64 != null ||
                                    widget.gameB64 != '') {
                                  if (widget.itemType == 'MYOFFERS') {
                                    Future.delayed(const Duration(seconds: 7),
                                        () {
                                      if (mounted) {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    });
                                  } else if (widget.title == ("RENEW NOW")) {
                                    Future.delayed(const Duration(seconds: 7),
                                        () {
                                      if (mounted) {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    });
                                  } else if (widget.title == "JOIN NOW") {
                                    Future.delayed(const Duration(seconds: 7),
                                        () {
                                      if (mounted) {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    });
                                  } else if (widget.title == "JOIN") {
                                    Future.delayed(const Duration(seconds: 7),
                                        () {
                                      if (mounted) {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    });
                                  } else {
                                    Future.delayed(const Duration(seconds: 2),
                                        () {
                                      if (mounted) {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    });
                                  }
                                } else {
                                  setState(() {
                                    isLoading = true;
                                  });
                                }
                                // if (!isLoaded) {
                                //   setState(() {
                                //     isLoaded = true;
                                //   });
                                // } else {
                                //   if (!isLoading) {

                                //   }
                                // }
                              },
                              onLoadStop: (controller, url) async {
                                // Inject CSS to set body background to primary color
                                await controller.evaluateJavascript(source: """
                                  (function() {
                                    var style = document.createElement('style');
                                    style.innerHTML = 'body, html { background-color: transparent !important; margin: 0; padding: 0; }';
                                    document.head.appendChild(style);
                                    document.body.style.backgroundColor = 'transparent';
                                  })();
                                """);

                                String errorMessage = await Common.messageTable
                                    .getMessagesByCode('100');

                                if (Platform.isAndroid) {
                                  if (!await RXCommon.isInternetConnected()) {
                                    if (!context.mounted) return;
                                    await PopUpWidgets.iosStylePopup(
                                        context,
                                        await RXP2AppSpecific.getSystemName(),
                                        errorMessage, ok: () {
                                      if (!mounted) return;
                                      // Pop with rootNavigator to properly close nested screens
                                      GlobalController.isBubblePage = false;
                                      final navigator = Navigator.of(context,
                                          rootNavigator: true);
                                      if (navigator.canPop()) navigator.pop();
                                    });
                                  } else {
                                    if (widget.gameB64 == null ||
                                        widget.gameB64 == '') {
                                      if (widget.input!.isNotEmpty) {
                                        if (!isLoaded) {
                                          await controller.evaluateJavascript(
                                            source:
                                                "Update_Info('${widget.input}')",
                                          );
                                          // if(widget.gameB64==null){
                                          if (widget.title == ("RENEW NOW")) {
                                            Future.delayed(
                                                const Duration(seconds: 7), () {
                                              if (mounted) {
                                                setState(() {
                                                  isLoading = false;
                                                });
                                              }
                                            });
                                          } else if (widget.title ==
                                              "JOIN NOW") {
                                            Future.delayed(
                                                const Duration(seconds: 7), () {
                                              if (mounted) {
                                                setState(() {
                                                  isLoading = false;
                                                });
                                              }
                                            });
                                          } else {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }

                                          //  }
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
                                      }
                                    } else {
                                      await controller.evaluateJavascript(
                                        source:
                                            "Update_Info('${widget.input}')",
                                      );
                                    }
                                  }
                                } else {
                                  await controller.evaluateJavascript(
                                    source: "Update_Info('${widget.input}')",
                                  );
                                  if (!await RXCommon.isInternetConnected()) {
                                    if (!context.mounted) return;
                                    await PopUpWidgets.iosStylePopup(
                                        context,
                                        await RXP2AppSpecific.getSystemName(),
                                        errorMessage, ok: () {
                                      if (!mounted) return;
                                      // Pop with rootNavigator to properly close nested screens
                                      GlobalController.isBubblePage = false;
                                      final navigator = Navigator.of(context,
                                          rootNavigator: true);
                                      if (navigator.canPop()) navigator.pop();
                                    });
                                  } else {
                                    if (showAppbar) {
                                      if (!isLoaded) {
                                        await controller.evaluateJavascript(
                                          source:
                                              "Update_Info('${widget.input}')",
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
                                      if (widget.title == ("RENEW NOW")) {
                                        Future.delayed(
                                            const Duration(seconds: 7), () {
                                          if (mounted) {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        });
                                      } else if (widget.title == "JOIN NOW") {
                                        Future.delayed(
                                            const Duration(seconds: 7), () {
                                          if (mounted) {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        });
                                      } else if (widget.title == "JOIN") {
                                        Future.delayed(
                                            const Duration(seconds: 7), () {
                                          if (mounted) {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        });
                                      } else {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    }
                                  }
                                }
                              },
                              onWebViewCreated: (controller) {
                                webViewController = controller;
                              },
                              shouldOverrideUrlLoading:
                                  (controller, navigationAction) async {
                                final uri = navigationAction.request.url!;
                                if (kDebugMode) {
                                  debugPrint("data here-->$uri");
                                }
                                if (uri.toString().startsWith('intent://') ||
                                    uri.toString().startsWith("fb://")) {
                                  var fallbackUrl = uri;
                                  String newUrl = widget.clickevent;

                                  if (await canLaunchUrl(fallbackUrl)) {
                                    await launchUrl(uri,
                                        mode: LaunchMode.externalApplication);
                                    if (!context.mounted) {
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                    safePop(context, rootNavigator: true);
                                  } else {
                                    if (await canLaunchUrl(Uri.parse(newUrl))) {
                                      await launchUrl(Uri.parse(newUrl),
                                          mode: LaunchMode.externalApplication);
                                      if (!context.mounted) {
                                        return NavigationActionPolicy.CANCEL;
                                      }
                                      _safePopRoute(rootNavigator: true);
                                    } else {
                                      if (kDebugMode) {
                                        debugPrint('Could not launch the URL');
                                      }
                                    }
                                  }

                                  return NavigationActionPolicy.CANCEL;
                                }
                                if (uri.scheme.toLowerCase() == "mailto") {
                                  handleMailTo(uri);
                                  return NavigationActionPolicy.CANCEL;
                                }

                                if (uri.host.toLowerCase() ==
                                        "maps.google.com" &&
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
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (context, animation,
                                              secondaryAnimation) =>
                                          MyWebView(
                                              locationUrl: weburl,
                                              title: widget.title),
                                      transitionsBuilder: (context, animation,
                                          secondaryAnimation, child) {
                                        return SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0.0, 0.0),
                                            end: const Offset(0.0, 0.0),
                                          ).animate(animation),
                                          child: child,
                                        );
                                      },
                                    ),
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
                                if (uri
                                        .toString()
                                        .contains("itunes.apple.com") ||
                                    uri.toString().contains("apps.apple.com") ||
                                    uri
                                        .toString()
                                        .contains("play.google.com") ||
                                    uri
                                        .toString()
                                        .contains("play.app.goo.gl") ||
                                    uri
                                        .toString()
                                        .contains("maps.app.goo.gl")) {
                                  setState(() {
                                    isLoading =
                                        false; // Set loading to false after the function completes
                                  });
                                  if (Platform.isAndroid) {
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri);
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                  } else {
                                    return NavigationActionPolicy.ALLOW;
                                  }
                                }
                                if (uri.toString().contains(
                                    "buttontap://actionButton/CALLME")) {
                                  // [NGBrowserViewController callMeButton:l_absoluteUrl];
                                  setState(() {
                                    isLoading =
                                        false; // Set loading to false after the function completes
                                  });
                                  return NavigationActionPolicy.CANCEL;
                                } else if (uri.toString().contains(
                                    'buttontap://actionbutton/CompRedirect')) {
                                  final uriData = Uri.parse(uri.toString());
                                  final itemType =
                                      uriData.queryParameters['ITEMTYPE'];
                                  final transId =
                                      uriData.queryParameters['TXID'];

                                  if (!context.mounted) {
                                    return NavigationActionPolicy.CANCEL;
                                  }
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
                                    .contains('buttontap://displayhome')) {
                                  await Future.delayed(
                                      const Duration(milliseconds: 100));
                                  if (!context.mounted) {
                                    return NavigationActionPolicy.CANCEL;
                                  }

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
                                    .contains('buttontap://nmchtml?')) {
                                  setState(() {
                                    isLoading = true;
                                    preventClickAction = true;
                                  });
                                  if (kDebugMode) {
                                    debugPrint(
                                        "================>JoinSuccess111111");
                                  }

                                  String? nmchtmlData =
                                      uri.queryParameters['nmcdata'];
                                  if (nmchtmlData != null) {
                                    String decodedNmchtmlData =
                                        utf8.decode(base64.decode(nmchtmlData));
                                    if (kDebugMode) {
                                      debugPrint(
                                          "================>JoinSuccess111111${decodedNmchtmlData.toString()}");
                                    }
                                    GlobalController.isBubblePage = true;

                                    // Parse the JSON
                                    Map<String, dynamic> parsedData =
                                        jsonDecode(decodedNmchtmlData);

                                    if (parsedData['NMCData']['F1'] == '0') {
                                      PatronUserInfo().parseMemberInfo_723(
                                          parsedData['NMCData']['F3']);
                                      CommandCall cmd = CommandCall();
                                      await cmd.getOnlineAttendance160();
                                      if (await Common.userInfoTable
                                          .isRegistered()) {
                                        await getValues();
                                        if (!context.mounted) {
                                          return NavigationActionPolicy.CANCEL;
                                        }
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    const BubblePage(
                                                        profile: true,
                                                        showCloseButton:
                                                            false)));
                                        setState(() {
                                          isLoading = false;
                                          preventClickAction = false;
                                        });

                                        if (kDebugMode) {
                                          debugPrint(GlobalController
                                              .isBubblePage
                                              .toString());
                                        }
                                      }
                                    } else {
                                      GlobalController.isBubblePage = false;
                                      String errorMessage = await Common
                                          .messageTable
                                          .getMessagesByCode(
                                              parsedData['NMCData']['F1']);
                                      setState(() {
                                        isLoading = false;
                                        preventClickAction = false;
                                      });
                                      if (!context.mounted) {
                                        return NavigationActionPolicy.CANCEL;
                                      }
                                      PopUpWidgets.iosStylePopup(
                                        context,
                                        await RXP2AppSpecific.getSystemName(),
                                        errorMessage,
                                      );
                                    }
                                  }
                                  if (Platform.isIOS) {
                                    return NavigationActionPolicy.ALLOW;
                                  } else {
                                    return NavigationActionPolicy.CANCEL;
                                  }
                                } else if (uri.toString().contains(
                                    "buttontap://actionButton/EMAIL")) {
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
                                } else if (uri
                                    .toString()
                                    .toLowerCase()
                                    .contains('buttontap://htmlgame')) {
                                  var success =
                                      uri.queryParameters['success'] ?? "";
                                  // var message = uri.queryParameters['message'] ?? "";
                                  var tickets =
                                      uri.queryParameters['tickets'] ?? "";
                                  var points =
                                      uri.queryParameters['points'] ?? "";
                                  final currentDate = DateTime.now();
                                  final formattedCurrentDate =
                                      DateFormat('yyyy-MM-ddTHH:mm:ss')
                                          .format(currentDate);
                                  // debugPrint("am testing game$uri");

                                  if (widget.gamePurpose ==
                                      'ATTENDANCEHTMLGAME') {
                                    await Common.setPreferenceString(
                                        'AttendanceGameData', '');
                                  } else if (widget.gamePurpose ==
                                      'GAME_APPREG') {
                                    await Common.setPreferenceString(
                                        'RegistrationGameData', '');
                                  }

                                  if (success == '0') {
                                    await Common.uiMsgstackTable
                                        .writeUIMsgStackData(
                                      UIMsgStackCompanion(
                                        popupSource: const d.Value(
                                            "GAME_PERFORMACTION4"),
                                        performActionMessage:
                                            d.Value('${widget.gameB64}~$uri'),
                                        recordedDateTime:
                                            d.Value(formattedCurrentDate),
                                      ),
                                      'GAME_PERFORMACTION4',
                                    );
                                    print(widget.gameB64);
                                    await Common.ticketCompTable
                                        .deleteTicketgameCompData(
                                            widget.transId);
                                    //Navigator.of(context, rootNavigator: true).pop();
                                    await Common.handleSilentPush(
                                        Item.getItemText(ITEM_MYOFFERS));
                                    safePop(context, rootNavigator: true);

                                    //  uiMsgStackStreamListener = false;
                                    // PersistentNavBarNavigator.pushNewScreen(
                                    //   context,
                                    //   screen: CustomWidgetExample(
                                    //     menuScreenContext: context,
                                    //     // dirPath: widget.dirPath,
                                    //     initIndex: 0,
                                    //   ),
                                    //   withNavBar:
                                    //       false, // OPTIONAL VALUE. True by default.
                                    // );
                                  } else if (success == '1' &&
                                      points.isNotEmpty) {
                                    await Common.uiMsgstackTable
                                        .writeUIMsgStackData(
                                      UIMsgStackCompanion(
                                        popupSource: const d.Value(
                                            "GAME_PERFORMACTION2"),
                                        performActionMessage:
                                            d.Value('${widget.gameB64}~$uri'),
                                        recordedDateTime:
                                            d.Value(formattedCurrentDate),
                                      ),
                                      'GAME_PERFORMACTION2',
                                    );
                                    await Common.ticketCompTable
                                        .deleteTicketgameCompData(
                                            widget.transId);
                                    // Navigator.of(context).pop();

                                    //  uiMsgStackStreamListener = false;
                                    // PersistentNavBarNavigator.pushNewScreen(
                                    //   context,
                                    //   screen: CustomWidgetExample(
                                    //     menuScreenContext: context,
                                    //     // dirPath: widget.dirPath,
                                    //     initIndex: 0,
                                    //   ),
                                    //   withNavBar:
                                    //       false, // OPTIONAL VALUE. True by default.
                                    // );
                                    // return NavigationActionPolicy.CANCEL;
                                    Future.microtask(() {
                                      if (mounted) _popGameComplete();
                                    });
                                  } else if (success == '1' &&
                                      tickets.isNotEmpty) {
                                    await Common.uiMsgstackTable
                                        .writeUIMsgStackData(
                                      UIMsgStackCompanion(
                                        popupSource: const d.Value(
                                            "GAME_PERFORMACTION1"),
                                        performActionMessage:
                                            d.Value('${widget.gameB64}~$uri'),
                                        recordedDateTime:
                                            d.Value(formattedCurrentDate),
                                      ),
                                      'GAME_PERFORMACTION1',
                                    );
                                    print(widget.gameB64);
                                    await Common.ticketCompTable
                                        .deleteTicketgameCompData(
                                            widget.transId);
                                    // Navigator.of(context).pop();

                                    //  uiMsgStackStreamListener = false;
                                    // PersistentNavBarNavigator.pushNewScreen(
                                    //   context,
                                    //   screen: CustomWidgetExample(
                                    //     menuScreenContext: context,
                                    //     // dirPath: widget.dirPath,
                                    //     initIndex: 0,
                                    //   ),
                                    //   withNavBar:
                                    //       false, // OPTIONAL VALUE. True by default.
                                    // );
                                    // return NavigationActionPolicy.CANCEL;
                                    Future.microtask(() {
                                      if (mounted) _popGameComplete();
                                    });
                                    return NavigationActionPolicy.CANCEL;
                                  } else {
                                    await Common.uiMsgstackTable
                                        .writeUIMsgStackData(
                                      UIMsgStackCompanion(
                                        popupSource: const d.Value(
                                            "GAME_PERFORMACTION3"),
                                        performActionMessage:
                                            d.Value('${widget.gameB64}~$uri'),
                                        recordedDateTime:
                                            d.Value(formattedCurrentDate),
                                      ),
                                      'GAME_PERFORMACTION3',
                                    );
                                    await Common.ticketCompTable
                                        .deleteTicketgameCompData(
                                            widget.transId);
                                    // Navigator.of(context).pop();
                                    //  uiMsgStackStreamListener = false;
                                    // PersistentNavBarNavigator.pushNewScreen(
                                    //   context,
                                    //   screen: CustomWidgetExample(
                                    //     menuScreenContext: context,
                                    //     // dirPath: widget.dirPath,
                                    //     initIndex: 0,
                                    //   ),
                                    //   withNavBar:
                                    //       false, // OPTIONAL VALUE. True by default.
                                    // );
                                    // return NavigationActionPolicy.CANCEL;
                                    Future.microtask(() {
                                      if (mounted) _popGameComplete();
                                    });
                                  }

                                  if (uri.toString().contains(
                                          'buttontap://actionbutton/GOOGLEPAY') ||
                                      uri.toString().contains(
                                          'buttontap://actionbutton/ApplePay')) {
                                    if (await RXCommon.isInternetConnected()) {
                                      _isPaymentProcessed = false;
                                    }
                                    if (_isPaymentProcessed) {
                                      return NavigationActionPolicy.CANCEL;
                                      // }
                                    }
                                    debugPrint(
                                        "================>ApplePay11233424234234234");
                                    try {
                                      // String? Data = uri.queryParameters['Data'] ?? "";
                                      // debugPrint("DATAFORGOOGLEPAY======>$Data");
                                      _isPaymentProcessed =
                                          true; // Set the flag to indicate payment processing has started
                                      String absoluteUrl = uri.toString();
                                      String payData = '';

                                      if (absoluteUrl.isNotEmpty) {
                                        String data =
                                            RXP2AppSpecific.getQueryStringValue(
                                                absoluteUrl, "Data");

                                        if (data.isNotEmpty) {
                                          payData =
                                              Common.decodeBase64String(data);
                                        }
                                      }

                                      String compSummary = '';

                                      String compSummaryData = '';

                                      if (payData.isNotEmpty) {
                                        compType =
                                            RXP2AppSpecific.getQueryStringValue(
                                                payData, "compType");
                                        compSummary = RXP2AppSpecific
                                            .getQueryStringValue1(
                                                payData, "compSummary");
                                        compTotalAmount =
                                            RXP2AppSpecific.getQueryStringValue(
                                                payData, "totalAmt");

                                        if (compSummary.isNotEmpty) {
                                          compSummaryData =
                                              Common.decodeBase64String(
                                                  compSummary);
                                        }
                                      }

                                      if (compTotalAmount.isNotEmpty &&
                                          compSummary.isNotEmpty) {
                                        Map<String, dynamic> resData =
                                            jsonDecode(compSummaryData);
                                        // Extract CompSummary array
                                        List<dynamic> compSummaryDataList =
                                            resData['CompSummary'];
                                        _paymentItems.clear();
                                        // Assuming compSummaryDataList is a list of maps with keys 'Name' and 'Amt'
                                        if (compSummaryDataList.isNotEmpty) {
                                          for (int i = 0;
                                              i < compSummaryDataList.length;
                                              i++) {
                                            Map<String, dynamic> dict =
                                                compSummaryDataList[i];

                                            String summaryItemName =
                                                dict['Name'];
                                            String summaryItemAmount =
                                                dict['Amt'];

                                            // Adjust the type based on your PaymentItem class
                                            double summaryAmount =
                                                double.parse(summaryItemAmount);

                                            _paymentItems.add(PaymentItem(
                                              label: summaryItemName,
                                              amount: summaryAmount.toString(),
                                              status:
                                                  PaymentItemStatus.final_price,
                                            ));
                                          }
                                        }

                                        // Assuming compType and compTotalAmount are defined
                                        _paymentItems.add(PaymentItem(
                                          label: compType,
                                          amount: compTotalAmount,
                                          status: PaymentItemStatus.final_price,
                                        ));
                                      }

                                      if (Platform.isIOS) {
                                        final result = await _payClient
                                            .showPaymentSelector(
                                                PayProvider.apple_pay,
                                                _paymentItems);
                                        onApplePayResult(result);
                                        String token = result['token'];
                                        Map<String, dynamic> paymentMethod =
                                            result['paymentMethod'];
                                        String transactionIdentifier =
                                            result['transactionIdentifier'];
                                        Map<String, dynamic> requestItemData = {
                                          "paymentData": token.toString(),
                                          "paymentMethod":
                                              paymentMethod.toString(),
                                          "transactionIdentifier":
                                              transactionIdentifier.toString()
                                        };
                                        debugPrint(
                                            "iOSpaymentMethod=========================>${paymentMethod.toString()}");
                                        debugPrint(
                                            "iOStransactionIdentifier=================>${transactionIdentifier.toString()}");
                                        debugPrint(
                                            "iOSrequestItemData=======================>${requestItemData.toString()}");
                                        String paymentrequestItemData =
                                            jsonEncode(requestItemData);
                                        String base64Token =
                                            Common.encodeBase64String(
                                                paymentrequestItemData
                                                    .toString());
                                        //to invoke the js for payment suceess
                                        await controller.evaluateJavascript(
                                            source:
                                                "ApplePaymentJS('$base64Token')");
                                        debugPrint(
                                            "iOStokendata=========================>${base64Token.toString()}");
                                        debugPrint(
                                            'ApplePayResult=========================>$result');
                                      } else if (Platform.isAndroid) {
                                        final result = await _payClient
                                            .showPaymentSelector(
                                                PayProvider.google_pay,
                                                _paymentItems);
                                        onGooglePayResult(result);

                                        Map<String, dynamic> paymentMethodData =
                                            result['paymentMethodData'];

                                        Map<String, dynamic> tokenizationData =
                                            paymentMethodData[
                                                'tokenizationData'];

                                        String token =
                                            tokenizationData['token'];
                                        String base64Token =
                                            Common.encodeBase64String(token);
                                        //to invoke the js for payment suceess
                                        await controller.evaluateJavascript(
                                            source:
                                                "GooglePaymentJS('$base64Token')");
                                        debugPrint(
                                            "tokendata=========================>${base64Token.toString()}");
                                        debugPrint(
                                            'onGooglePayResult=========================>$result');
                                      }
                                    } catch (error) {
                                      _isPaymentProcessed =
                                          true; // Set the flag to indicate payment processing has started
                                      debugPrint(
                                          "RXPAYERROR==========>${error.toString()}");
                                      // onError?.call(error);
                                    }
                                    return NavigationActionPolicy.CANCEL;
                                  } else if (uri.toString().contains(
                                          'buttontap://googleresponse') ||
                                      uri.toString().contains(
                                          'buttontap://applepayresponse')) {
                                    _isPaymentProcessed =
                                        false; // Reset the flag on error to allow retry
                                    debugPrint(
                                        "DATAFORGOOGLEPAY======>${uri.toString()}");
                                    var success =
                                        uri.queryParameters['success'] ?? "";
                                    var message =
                                        uri.queryParameters['message'] ?? "";
                                    var ticketData =
                                        uri.queryParameters['ticketData'] ?? "";
                                    debugPrint(
                                        "ticketData======>${ticketData.toString()}");
                                    if (success == '0') {
                                      if (!context.mounted) {
                                        return NavigationActionPolicy.CANCEL;
                                      }
                                      PopUpWidgets.iosStylePopup(
                                        context,
                                        await RXP2AppSpecific.getSystemName(),
                                        message,
                                        ok: () async {
                                          // Pop with rootNavigator to properly close nested screens
                                          GlobalController.isBubblePage = false;
                                          Navigator.of(context,
                                                  rootNavigator: true)
                                              .pop();
                                        },
                                      );
                                    } else {
                                      var ticketuuid = const Uuid();
                                      final currentDate = DateTime.now();
                                      final formattedCurrentDate =
                                          DateFormat('yyyy-MM-ddTHH:mm:ss')
                                              .format(currentDate);

                                      String randommUUID = ticketuuid.v4();
                                      Common.uiMsgstackTable.writeUIMsgStackData(
                                          UIMsgStackCompanion(
                                              popupSource: d.Value(
                                                  "PERFORMACTION_$randommUUID"),
                                              performActionMessage:
                                                  d.Value(message),
                                              performActionImageURL:
                                                  const d.Value(""),
                                              itemTitle: d.Value(widget.title),
                                              recordedDateTime: d.Value(
                                                  formattedCurrentDate)),
                                          'PERFORMACTION_$randommUUID');
                                    }

                                    return NavigationActionPolicy.CANCEL;
                                  } else if (uri
                                      .toString()
                                      .contains('buttontap://c?')) {
                                    if (kDebugMode) {
                                      debugPrint(
                                          "================>membershipexpiry11111111");
                                    }
                                    String? expDate =
                                        uri.queryParameters['membershipexpiry'];
                                    await Common.userInfoTable
                                        .insertOrUpdateUserInfoData(
                                            await Common.userInfoTable
                                                .getUserAccountID(),
                                            UserInfoCompanion(
                                                expiryDate: d.Value(
                                                    expDate.toString())));
                                    if (Platform.isIOS) {
                                      return NavigationActionPolicy.ALLOW;
                                    } else {
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                  }
                                  GlobalController.isBubblePage = false;
                                  await Common.setPreferenceString(
                                      'PlayToWin', "Gamefinished");
                                  return NavigationActionPolicy.CANCEL;
                                } else {
                                  _isPaymentProcessed = false;

                                  return NavigationActionPolicy.ALLOW;
                                }
                                return null;
                              },
                            ), // Closes Padding around InAppWebView
                            if ((widget.itemType == 'MYOFFERS'))
                              Padding(
                                padding: EdgeInsets.only(top: 5.h, right: 15.w),
                                child: IconButton(
                                  style: IconButton.styleFrom(
                                    backgroundColor:
                                        Colors.black.withValues(alpha: 0.45),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    fixedSize: Size(33.w,
                                        33.w), // slightly larger than 30.w icon
                                  ),
                                  highlightColor: Colors.transparent,
                                  splashColor: Colors.transparent,
                                  icon: svgPicture(
                                    assetPath: DefaulImage.gameClose,
                                    color: Colors.white,
                                    height: 30.w,
                                    fit: BoxFit.contain,
                                  ),
                                  onPressed: () async {
                                    GlobalController.isBubblePage = false;
                                    await Common.setPreferenceString(
                                        'PlayToWin', "Gamefinished");

                                    if (!context.mounted) return;

                                    _popGameComplete();
                                  },
                                ),
                              ),
                            if (!showAppbar && isLoading) const NativeLoading(),
                          ]), // Closes SafeArea
                    ),
                    if (showAppbar && isLoading)
                      Platform.isAndroid
                          ? const CircularProgressIndicator(
                              backgroundColor:
                                  Color.fromARGB(42, 255, 255, 255),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            )
                          : CupertinoActivityIndicator(
                              radius: 14,
                              color: ThemeColors.primaryColor,
                            ),
                  ],
                ), // Closes Stack
              ),
            ) // Closes PopScope
            )); // Closes AnnotatedRegion
  }

  void handleMailTo(Uri uri) async {
    setState(() {
      isLoading = false;
    });
    final email = uri.path.replaceAll('/', '');
    final mailtoUri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(mailtoUri)) {
      await launchUrl(mailtoUri);
    }
  }

  void applyOpacityToContent() async {
    // Use transparent background to let container background show through
    await webViewController?.evaluateJavascript(source: """
      var style = document.createElement('style');
      style.innerHTML = 'body { background-color: transparent; }';
      document.head.appendChild(style);
    """);
  }

  void onGooglePayResult(paymentResult) {
    debugPrint(paymentResult.toString());
    _isPaymentProcessed = false; // Reset the flag on error to allow retry
  }

  void onApplePayResult(paymentResult) {
    debugPrint(paymentResult.toString());
    _isPaymentProcessed = false; // Reset the flag on error to allow retry
  }
}
