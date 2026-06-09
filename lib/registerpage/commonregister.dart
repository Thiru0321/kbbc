import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:rxp2_common/data/datasources/deviceappfeature_datasource.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';
import '../app/constant/custom_text_style.dart';
import '../app_imports.dart';
import '../common/webview_error_helper.dart';
import '../app/constant/deviceappfeatures.dart';
import '../app/constant/strings.dart';
import '../app/presentation/common/pages/item_click.dart';
import '../bubble/selet_bubble.dart';
import '../command_call.dart';
import '../common/common_function/commonFunction.dart';
import '../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../registerpage/memberregister.dart';
import 'mail_popup.dart';
import 'verify.dart';

bool isNavigated = false;

// ignore: must_be_immutable
class Commonregister extends StatefulWidget {
  String memberpath;

  // String dirPath;
  String guest;
  String w;
  final bool home;
  final bool profileRewards;
  final bool order;

  Commonregister({
    super.key,
    required this.w,
    required this.memberpath,
    required this.guest,
    this.home = false,
    this.order = false,
    this.profileRewards = false,
  });

  @override
  State<Commonregister> createState() => _CommonregisterState();
}

// ignore: duplicate_ignore
class _CommonregisterState extends State<Commonregister>
    with WidgetsBindingObserver {
  String url = "";
  InAppWebViewController? webViewController;

  // bool isLoaded = false;
  bool isLoading = false;

  // ignore: unused_field
  late PersistentTabController _controller;
  bool isSigningIn = false;

  late bool hideNavBar;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Get the actual current app lifecycle state from WidgetsBinding
    _appLifecycleState = WidgetsBinding.instance.lifecycleState;
    if (kDebugMode) {
      debugPrint(
          '[Register Page] initState - Current lifecycle state: $_appLifecycleState');
    }
    checkInternet();
    getBack();
    _controller = PersistentTabController();
    hideNavBar = false;
    RXP2AppSpecific.browserViewItemtype =
        Item.getItemText(ITEM_MEMBER).toUpperCase();
    // Note: Screenshot protection removed to prevent app freeze
    // Lifecycle handling will prevent crashes instead
  }

  @override
  void dispose() {
    // Remove lifecycle observer first
    WidgetsBinding.instance.removeObserver(this);

    // Clean up WebView controller to prevent memory access violations
    if (webViewController != null) {
      try {
        // Cancel any pending JavaScript operations
        webViewController = null;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[Register Page] Error cleaning up WebView: $e');
        }
      }
    }

    // Dispose controller
    _controller.dispose();

    // Clear state
    _appLifecycleState = null;
    _lastInactiveTime = null;

    // Clear browser view type when leaving registration screen
    RXP2AppSpecific.browserViewItemtype = '';

    super.dispose();
  }

  AppLifecycleState? _appLifecycleState;
  DateTime? _lastInactiveTime;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Always sync with actual app lifecycle state when widget becomes visible
    _syncLifecycleState();
  }

  void _syncLifecycleState() {
    // Check if widget is still mounted
    if (!mounted) {
      return;
    }

    try {
      final actualState = WidgetsBinding.instance.lifecycleState;
      if (_appLifecycleState != actualState) {
        if (kDebugMode) {
          debugPrint(
              '[Register Page] Syncing lifecycle state: $_appLifecycleState -> $actualState');
        }
        _appLifecycleState = actualState;
        // Reset timer if we're now resumed
        if (actualState == AppLifecycleState.resumed) {
          _lastInactiveTime = null;
        }
      }
      // If we're stuck in inactive/paused state for too long, force reset
      _checkAndResetStuckState();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Register Page] Error syncing lifecycle state: $e');
      }
    }
  }

  void _checkAndResetStuckState() {
    final actualState = WidgetsBinding.instance.lifecycleState;

    // Always trust the actual state - if it's resumed, we should be resumed too
    if (actualState == AppLifecycleState.resumed) {
      if (_appLifecycleState != AppLifecycleState.resumed) {
        if (kDebugMode) {
          debugPrint(
              '[Register Page] Actual state is resumed but cached is $_appLifecycleState - forcing reset');
        }
        _appLifecycleState = AppLifecycleState.resumed;
        _lastInactiveTime = null;
      }
      return;
    }

    // Only track time if we're actually inactive/paused
    if (_appLifecycleState == AppLifecycleState.inactive ||
        _appLifecycleState == AppLifecycleState.paused) {
      if (_lastInactiveTime != null) {
        final duration = DateTime.now().difference(_lastInactiveTime!);
        // If stuck in inactive/paused for more than 1 second, check actual state
        if (duration.inSeconds > 1) {
          if (actualState == AppLifecycleState.resumed) {
            if (kDebugMode) {
              debugPrint(
                  '[Register Page] Detected stuck state, forcing reset to resumed');
            }
            _appLifecycleState = AppLifecycleState.resumed;
            _lastInactiveTime = null;
          }
        }
      } else {
        _lastInactiveTime = DateTime.now();
      }
    } else {
      _lastInactiveTime = null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Check if widget is still mounted before handling lifecycle changes
    if (!mounted) {
      if (kDebugMode) {
        debugPrint(
            '[Register Page] Lifecycle change ignored - widget not mounted');
      }
      return;
    }

    super.didChangeAppLifecycleState(state);

    if (kDebugMode) {
      debugPrint(
          '[Register Page] Lifecycle state changed: $_appLifecycleState -> $state');
    }

    final previousState = _appLifecycleState;
    _appLifecycleState = state;

    // Handle app lifecycle changes to prevent crashes during screenshots
    // On iOS, screenshots trigger AppLifecycleState.inactive
    if (state == AppLifecycleState.inactive) {
      // When app becomes inactive (e.g., during screenshot on iOS)
      // Stop any ongoing WebView operations to prevent freeze/crash
      _lastInactiveTime = DateTime.now();
      if (kDebugMode) {
        debugPrint(
            '[Register Page] App became inactive - pausing WebView operations');
      }
      // The safeEvaluateJavascript method will prevent JS execution during this state
    } else if (state == AppLifecycleState.paused) {
      // App is paused - ensure WebView operations are safe
      _lastInactiveTime = DateTime.now();
      if (kDebugMode) {
        debugPrint('[Register Page] App paused - WebView operations paused');
      }
    } else if (state == AppLifecycleState.resumed) {
      // App has resumed - resume normal operations
      // IMPORTANT: Reset state to resumed to prevent getting stuck
      _lastInactiveTime = null;
      if (kDebugMode) {
        debugPrint(
            '[Register Page] App resumed - resuming normal operations (was: $previousState)');
      }
      // Ensure state is properly set to resumed
      _appLifecycleState = AppLifecycleState.resumed;
    }
  }

  /// Safely execute JavaScript in the WebView, checking lifecycle state first
  Future<void> safeEvaluateJavascript(String source) async {
    // First check if widget is still mounted
    if (!mounted) {
      if (kDebugMode) {
        debugPrint(
            '[Register Page] Widget not mounted, skipping JavaScript execution');
      }
      return;
    }

    // Check if WebView controller exists
    if (webViewController == null) {
      if (kDebugMode) {
        debugPrint(
            '[Register Page] WebViewController is null, cannot execute JavaScript');
      }
      return;
    }

    try {
      // Always check the actual WidgetsBinding state first - trust it over cached state
      final actualState = WidgetsBinding.instance.lifecycleState;

      // If actual state is resumed, always allow execution (don't trust cached state)
      if (actualState == AppLifecycleState.resumed) {
        // Sync our cached state
        if (_appLifecycleState != AppLifecycleState.resumed) {
          if (kDebugMode) {
            debugPrint(
                '[Register Page] Actual state is resumed, resetting cached state from $_appLifecycleState');
          }
          _appLifecycleState = AppLifecycleState.resumed;
          _lastInactiveTime = null;
        }
        // Continue to execute JavaScript
      } else {
        // Sync cached state with actual state
        if (_appLifecycleState != actualState) {
          if (kDebugMode) {
            debugPrint(
                '[Register Page] State mismatch - cached: $_appLifecycleState, actual: $actualState - syncing');
          }
          _appLifecycleState = actualState;
        }

        // Don't execute JavaScript if app is inactive or paused
        if (actualState == AppLifecycleState.inactive ||
            actualState == AppLifecycleState.paused) {
          if (kDebugMode) {
            debugPrint(
                '[Register Page] Skipping JavaScript execution - app is $actualState');
          }
          return;
        }
      }

      // Double-check mounted and controller before execution
      if (!mounted || webViewController == null) {
        if (kDebugMode) {
          debugPrint(
              '[Register Page] Widget disposed or controller null during execution check');
        }
        return;
      }

      if (kDebugMode) {
        debugPrint('[Register Page] Executing JavaScript safely');
      }
      await webViewController!.evaluateJavascript(source: source);
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('[Register Page] Error executing JavaScript: $e');
        debugPrint('[Register Page] Stack trace: $stackTrace');
      }
      // Don't rethrow - just log the error
    }
  }

  Future<void> getBack() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    isNavigated = prefs.getBool('oneTimeGuest') ?? false;
  }

  CommandCall cmd = CommandCall();

  Future<void> getValues() async {
    context
        .read<ItemBloc>()
        .add(ItemFetched(ITEM_MYOFFERS, await cmd.getItemRequestData()));
  }

  Future<void> checkInternet() async {
    if (widget.memberpath.isEmpty) {
      String errorMessage = await Common.messageTable.getMessagesByCode('100');

      if (await RXCommon.isInternetConnected() == false) {
        final systemName = await RXP2AppSpecific.getSystemName();
        if (!mounted) return;
        PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
      }
    }
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future signInWithEmailandLink(userEmail) async {
    final prefs = await SharedPreferences.getInstance();

    // ignore: no_leading_underscores_for_local_identifiers
    var _userEmail = userEmail;
    await prefs.setString('emailidshared', _userEmail);

    return await _auth
        .sendSignInLinkToEmail(
            email: _userEmail,
            actionCodeSettings: ActionCodeSettings(
              url: "https://cya.rxcx.au",
              handleCodeInApp: true,
              androidPackageName: "net.redeemx.patron.kbbc",
              androidMinimumVersion: "1",
              linkDomain: "cya.rxcx.au",
              iOSBundleId: "net.redeemx.patron.kbbc",
              androidInstallApp: false,
            ))
        .then((value) {
      if (!mounted) return;
      showModalBottomSheet(
          isDismissible: false,
          enableDrag: false,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25.0))),
          backgroundColor: const Color.fromARGB(255, 255, 255, 255),
          context: context,
          isScrollControlled: true,
          builder: (context) => Padding(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Container(
                    height: MediaQuery.of(context).size.height / 2.5,
                    // margin: const EdgeInsets.only(left: 25, right: 25),
                    alignment: Alignment.center,
                    child: const EmailBottomSheet()),
              ));
      if (kDebugMode) {
        debugPrint(
            "email sent, please check you mail, if doesn't exist check spam folder");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    RXP2AppSpecific.browserViewContext = context;

    // Sync lifecycle state every time widget is built to ensure it's correct
    // This is especially important when app comes back from background
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          _syncLifecycleState();
        } catch (e) {
          if (kDebugMode) {
            debugPrint('[Register Page] Error in postFrameCallback: $e');
          }
        }
      }
    });

    return PopScope(
      canPop: false, // block automatic pop
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (!context.mounted) return;
            safePop(context);
          });
        }
      },
      child: Stack(
        children: [
          Container(
              decoration: BoxDecoration(color: AppColors.background),
              child: BaseScaffold(
                resizeToAvoidBottomInset: false,
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  surfaceTintColor: Colors.transparent,
                  centerTitle: true,
                  automaticallyImplyLeading: false,
                  title: Text(Strings.memberReg.toUpperCase(),
                      textScaler: const TextScaler.linear(1.0),
                      style: CustomTextStyle.getAppBarTitleStyle(Colors.white)),
                  leading: InkWell(
                    overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                    onTap: () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      if (!context.mounted) return;
                      Future.delayed(const Duration(milliseconds: 500));
                      safePop(context);
                      // if (await RXP2AppSpecific.isAppFeatureEnabled(
                      //     DeviceAppFeatures.DAF_RXPATRONSIGNIN)) {
                      //   if (!context.mounted) return;
                      //   safePop(context);
                      // } else {
                      //   if (widget.profileRewards) {
                      //     PersistentNavBarNavigator.pushNewScreen(
                      //       context,
                      //       screen: CustomWidgetExample(
                      //         menuScreenContext: context,
                      //         // dirPath: widget.dirPath,
                      //         initIndex: 0,
                      //       ),
                      //       withNavBar: false, // OPTIONAL VALUE. True by default.
                      //     );
                      //   } else {
                      //     if (!context.mounted) return;
                      //     safePop(context);
                      //   }
                      // }
                    },
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: ThemeColors.white, // add custom icons also
                    ),
                  ),
                  backgroundColor: ThemeColors.primaryColor,
                  shadowColor: Colors.transparent,
                ),
                body: Padding(
                  padding: const EdgeInsets.only(bottom: 0
                      // MediaQuery.of(context).padding.bottom
                      ),
                  child: InAppWebView(
                    contextMenu: ContextMenu(),
                    initialData:
                        InAppWebViewInitialData(data: widget.memberpath),
                    initialSettings: InAppWebViewSettings(
                      disableDefaultErrorPage: true,
                      useHybridComposition: true,
                      useShouldOverrideUrlLoading: true,
                      javaScriptEnabled: true,
                      transparentBackground: true,
                      allowsInlineMediaPlayback: true,
                    ),
                    onWebViewCreated: (controller) {
                      if (mounted) {
                        webViewController = controller;
                      }
                    },
                    onJsAlert: (controller, jsAlertRequest) async {
                      // Handle JavaScript alerts - show popup (like iOS reference)
                      if (!mounted) {
                        return JsAlertResponse(handledByClient: true);
                      }

                      String systemname = await RXP2AppSpecific.getSystemName();

                      if (!mounted) {
                        return JsAlertResponse(handledByClient: true);
                      }

                      await _showErrorLayoutInWebView(
                          systemname, jsAlertRequest.message ?? '');

                      return JsAlertResponse(handledByClient: true);
                    },
                    onReceivedError: (controller, request, error) async {
                      debugPrint("WebView Load Error: $url | Error: $error");

                      if (!mounted || webViewController == null) {
                        return;
                      }

                      setState(() {
                        isLoading = false;
                      });

                      bool isConnected = await RXCommon.isInternetConnected();
                      String errorMessage;

                      if (!isConnected) {
                        errorMessage =
                            await Common.messageTable.getMessagesByCode('100');
                      } else {
                        errorMessage =
                            'Unable to load the page. Please try again later.';
                      }

                      // Load error message as HTML instead of showing popup (like iOS reference)
                      String errorHtmlContent =
                          WebViewErrorHelper.generateErrorHtml(errorMessage);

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
                    onWebContentProcessDidTerminate: (controller) async {
                      // Handle web content process termination (crash)
                      debugPrint(
                          '=== CommonRegister WebContent Process Terminated ===');

                      if (!mounted || webViewController == null) {
                        return;
                      }

                      String errorCode1204 =
                          await Common.messageTable.getMessagesByCode('1204');

                      String errorHtmlContent =
                          WebViewErrorHelper.generateErrorHtml(
                        errorCode1204,
                        url:
                            null, // No URL available for HTML data-based webview
                      );

                      try {
                        await webViewController!.loadData(
                          data: errorHtmlContent,
                          mimeType: 'text/html',
                          encoding: 'utf-8',
                        );
                      } catch (e) {
                        debugPrint('Error loading termination error HTML: $e');
                      }
                    },
                    onLoadStart: (controller, url) {
                      if (mounted) {
                        setState(() {
                          isLoading = true;
                        });
                      }
                    },
                    onLoadStop: (controller, url) async {
                      // Check if widget is still mounted before proceeding
                      if (!mounted) {
                        if (kDebugMode) {
                          debugPrint(
                              '[Register Page] onLoadStop - widget not mounted, skipping');
                        }
                        return;
                      }

                      try {
                        if (!isLoading) {
                          applyOpacityToContent();
                          if (mounted) {
                            setState(() {
                              isLoading = true;
                            });
                          }
                        }
                        if (mounted) {
                          setState(() {
                            isLoading = true;
                          });
                        }
                        String patronDetailsData = await RXP2AppSpecific()
                            .createPatronDetailsJsonString();
                        if (kDebugMode) {
                          debugPrint(patronDetailsData);
                        }
                        bool isInternetConnected =
                            await RXCommon.isInternetConnected();
                        if (!isInternetConnected && patronDetailsData == '') {
                          if (mounted && context.mounted) {
                            String errorMessage = await Common.messageTable
                                .getDefaultErrorCodeMessage('202');
                            await Common.messageTable.getMessagesByCode('100');
                            if (!context.mounted) return;
                            PopUpWidgets.iosStylePopup(
                                context,
                                await RXP2AppSpecific.getSystemName(),
                                errorMessage);
                          }
                        }
                        // Use safe method to prevent crashes during screenshot
                        if (mounted) {
                          await safeEvaluateJavascript(
                            "PatronDetails('$patronDetailsData')",
                          );
                        }
                      } catch (e) {
                        if (kDebugMode) {
                          debugPrint('[Register Page] Error in onLoadStop: $e');
                        }
                      }
                    },
                    shouldOverrideUrlLoading:
                        (controller, navigationAction) async {
                      final uri = navigationAction.request.url!;
                      debugPrint(uri.toString());
                      if (uri.toString() == "about:blank") {
                        return NavigationActionPolicy
                            .ALLOW; // Allow navigation if needed
                      }
                      if (uri
                          .toString()
                          .contains('buttontap://validationerror-dismissed')) {
                        await _restoreFormInteractivity();
                        return NavigationActionPolicy.CANCEL;
                      }
                      final resultsubmit = await controller.evaluateJavascript(
                        source:
                            "document.querySelector('input[type=submit]').outerHTML;",
                      );

                      if (uri
                          .toString()
                          .contains('buttontap://membernobutton')) {
                        if (widget.guest.isEmpty) {
                          String errorMessage = await Common.messageTable
                              .getMessagesByCode('100');
                          final isConnected =
                              await RXCommon.isInternetConnected();
                          if (!isConnected) {
                            if (!context.mounted) {
                              return NavigationActionPolicy.CANCEL;
                            }
                            await _showErrorLayoutInWebView(
                                await RXP2AppSpecific.getSystemName(),
                                errorMessage);
                            return NavigationActionPolicy.CANCEL;
                          }
                        } else {
                          if (!isNavigated) {
                            isNavigated = true;
                            FocusManager.instance.primaryFocus?.unfocus();
                            controller.goBack();
                            RXP2AppSpecific.browserGuest = true;
                            if (!context.mounted) {
                              return NavigationActionPolicy.CANCEL;
                            }
                            PersistentNavBarNavigator.pushNewScreen(
                              context,
                              screen: memregister(
                                w: widget.w,
                                memberpath: widget.guest,
                                home: true,
                              ),
                              pageTransitionAnimation:
                                  PageTransitionAnimation.fade,
                              // transitionsBuilder: (context, animation,
                              //     secondaryAnimation, child) {
                              //   return SlideTransition(
                              //     position: Tween<Offset>(
                              //       begin: const Offset(0.0, 0.0),
                              //       end: const Offset(0.0, 0.0),
                              //     ).animate(animation),
                              //     child: child,
                              //     );
                              //   },
                              // ),
                            ).then((value) {
                              setState(() {
                                isLoading = true;
                              });
                            });

                            return NavigationActionPolicy.CANCEL;
                          }

                          // PersistentNavBarNavigator.pushNewScreen(
                          //   context,
                          //   screen: memregister(
                          //       w: widget.w, memberpath: widget.guest, home: true),
                          // ).then((value) {
                          //   setState(() {
                          //     isLoading = true;
                          //   });
                          // });
                        }
                      } else if (uri
                          .toString()
                          .contains('buttontap://actionbutton/Join')) {
                        RXCommon rxCommon = RXCommon();
                        DeviceAppFeaturesMessageRecord renew = await rxCommon
                            .renewURL(DeviceAppFeatures.DAF_NEWMEMBERCREATION);

                        if (!context.mounted) {
                          return NavigationActionPolicy.CANCEL;
                        }

                        handleClickItem(
                                context,
                                "JOIN NOW",
                                "",
                                renew.actionDesc,
                                "",
                                "",
                                "",
                                renew.actionURL,
                                "",
                                renew.message2,
                                renew.message3,
                                renew.message4,
                                "")
                            .then((value) {
                          setState(() {
                            isLoading = true;
                          });
                        });
                      } else if (uri
                          .toString()
                          .contains('buttontap://nmchtml?')) {
                        debugPrint("================>JoinSuccess44444444444");
                      } else if (resultsubmit
                          .contains('input type="submit" id="RegisterMe"')) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        setState(() {
                          isLoading = false;
                        });
                        String myParam = uri.query;
                        // Replace + with %20 to handle spaces correctly
                        myParam = myParam.replaceAll('+', '%20');

                        // Decode the string
                        String decodedString = Uri.decodeComponent(myParam);

                        debugPrint(decodedString);

                        var result = await controller.evaluateJavascript(
                            source: 'Validate_Member("$decodedString")');
                        if (await Common.userInfoTable.isRegistered()) {
                          if (!context.mounted) {
                            return NavigationActionPolicy.CANCEL;
                          }
                          FocusScope.of(context).unfocus();
                          GlobalController.isBubblePage = true;
                          Future.delayed(const Duration(milliseconds: 500));
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const BubblePage(
                                        profile: true,
                                        showCloseButton: false,
                                      ))).then((value) {
                            setState(() {
                              isLoading = true;
                            });
                          });
                        } else {
                          //ConnectionAlert(index:0);
                          await register(result, "MEMBER");
                          // setState(() {
                          //   isLoading = true;
                          // });
                          print("==================");
                          print(result);
                          print("==================");
                          return NavigationActionPolicy.CANCEL;
                        }
                      } else if (resultsubmit
                          .contains('input type="submit" id="EmailAuth"')) {
                        String myParam = uri.query;
                        var result = await controller.evaluateJavascript(
                            source: 'Email_Auth("$myParam")');

                        register(result, "EMAIL");
                      } else if (resultsubmit
                          .contains('input type="submit" id="MobileNumAuth"')) {
                        String myParam = uri.query;
                        var result = await controller.evaluateJavascript(
                            source: 'MobileNum_Auth("$myParam")');
                        register(result, "MOBILE");
                      } else {
                        if (Platform.isIOS) {
                          return NavigationActionPolicy.ALLOW;
                        } else {
                          return NavigationActionPolicy.CANCEL;
                        }
                      }
                      return null;
                    },
                  ),
                ),
              )),
          if (!isLoading)
            const NativeLoading(
              isRegisterPage: true,
            ),
        ],
      ),
    );
  }

  String encodeString(String input) {
    return Uri.encodeFull(input);
  }

  Future<NavigationActionPolicy> register(result, String source) async {
    String errorMessage = await Common.messageTable.getMessagesByCode('100');
    if (await RXCommon.isInternetConnected() == false) {
      setState(() {
        isLoading = true;
      });
      if (!mounted) return NavigationActionPolicy.CANCEL;
      await _restoreFormInteractivity();
      // PopUpWidgets.iosStylePopup(
      //     context, await RXP2AppSpecific.getSystemName(), errorMessage);

      await _showErrorLayoutInWebView(
          await RXP2AppSpecific.getSystemName(), errorMessage);
      return NavigationActionPolicy.CANCEL;
    } else {
      List validateresult = result.split('|');

      String errCode = "0";
      String errDescOrData = "Invalid Response.";

      if (validateresult.length == 2) {
        errCode = validateresult[0];
        errDescOrData = validateresult[1];
      }

      if (errCode == '1') {
        // final RegisterSourceImpl reg = RegisterSourceImpl();
        // ignore: avoid_print
        //  List registerData = [];
        if (kDebugMode) {
          debugPrint(validateresult[1]);
        }

        List<String> keyValuePairs = validateresult[1].split('&');
        Map<String, dynamic> registerRequestData = {};

        String postalCode = '';

        for (String pair in keyValuePairs) {
          List<String> keyValue = pair.split('=');
          if (keyValue.length == 2) {
            String key = keyValue[0];
            String value = keyValue[1];

            if (key == 'postalCode') {
              postalCode = value;
            }
            registerRequestData[key] = value;
          }
        }

        Map<String, dynamic> addressData = {};
        if (postalCode.isNotEmpty) {
          addressData['postalCode'] = postalCode;
        }

        if (addressData.isNotEmpty) {
          registerRequestData['Address'] = addressData;
        }
        registerRequestData['appSystemID'] = Constant.systemID;
        registerRequestData['patronType'] = source;
        registerRequestData['appSpecificVersion'] =
            await RXP2AppSpecific.getAppSpecificVersion();
        registerRequestData['appSpecificBuild'] =
            await RXP2AppSpecific.getAppSpecificBuild();
        registerRequestData['deviceType'] = 'RXMEMBER';
        registerRequestData['skinType'] = await RXP2AppSpecific.getSkinType();
        registerRequestData['isLoggedIn'] = '1';
        CommandCall cmd = CommandCall();

        String input = validateresult[1];
        String urlString = Uri.decodeFull(input);

        if (source == 'MEMBER') {
          registerRequestData['purpose'] = PATRON_REGISTRATION_PURPOSE;
          final result = await cmd.get871requestdata(registerRequestData);
          GlobalController.isBubblePage = true;

          setState(() {
            isLoading = false;
          });
          if (result['errorCode'] == '0' && result['serverResult'] == true) {
            // await cmd.getOnlineAttendance160();
            if (await Common.userInfoTable.isRegistered()) {
              await getValues();
              if (!mounted) return NavigationActionPolicy.CANCEL;
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const BubblePage(
                            profile: true,
                            showCloseButton: false,
                          )));
              setState(() {
                isSigningIn = false;
              });
              debugPrint(GlobalController.isBubblePage.toString());
            }
          } else {
            GlobalController.isBubblePage = false;

            String errorMessage = await Common.messageTable
                .getMessagesByCode(result['errorCode'], Constant.systemID);
            setState(() {
              isLoading =
                  true; // Set loading to true when the button is pressed
            });
            if (!mounted) return NavigationActionPolicy.CANCEL;
            await _restoreFormInteractivity();
            String systemName = await RXP2AppSpecific.getSystemName();
            await _showErrorLayoutInWebView(systemName, errorMessage);
          }
          /* else if (result['responseData'] == '' &&
              result['serverResult'] == false) {
            if (!context.mounted) return NavigationActionPolicy.CANCEL;
            RXP2AppSpecific.handleSignIn(
                result['errorCode'],
                result['responseData'].toString(),
                result['serverResult'].toString(),
                context);
          } else {
            if (!context.mounted) return NavigationActionPolicy.CANCEL;
            RXP2AppSpecific.handleSignIn(
                result['errorCode'],
                result['responseData'].toString(),
                result['serverResult'].toString(),
                context);
          }*/
        } else if (source == "EMAIL") {
          GlobalController.isBubblePage = true;
          registerRequestData['purpose'] = PATRON_SIGNIN_PURPOSE;

          String? gmaillogin =
              RXP2AppSpecific.getQueryStringValue(urlString, "emailid");

          setState(() {
            isSigningIn = true;
          });
          signInWithEmailandLink(gmaillogin);

          setState(() {
            isSigningIn = false;
          });
          return NavigationActionPolicy.ALLOW;
        } else if (source == "MOBILE") {
          GlobalController.isBubblePage = true;
          // registerRequestData['purpose'] = PATRON_SIGNIN_PURPOSE;
          String number =
              RXP2AppSpecific.getQueryStringValue(urlString, "phoneno");

          if (kDebugMode) {
            debugPrint(number);
          }
          if (!mounted) return NavigationActionPolicy.CANCEL;
          showModalBottomSheet(
              isDismissible: false,
              enableDrag: false,
              shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25.0))),
              backgroundColor: const Color.fromARGB(255, 255, 255, 255),
              context: context,
              isScrollControlled: true,
              builder: (context) => SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom),
                      child: Container(
                          height: MediaQuery.of(context).size.height / 1.8,
                          // margin: const EdgeInsets.only(left: 25, right: 25),
                          alignment: Alignment.center,
                          child: MyVerify(
                            phone: number,
                            //dirPath: dirPath,
                          )),
                    ),
                  ));
        } else {
          if (await Common.userInfoTable.isRegistered()) {
            setState(() {
              isLoading = true;
            });
            if (!mounted) return NavigationActionPolicy.CANCEL;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BubblePage(
                  profile: true,
                  showCloseButton: false,
                ),
              ),
            );
            setState(
              () {
                isSigningIn = false;
              },
            );
          }

          return NavigationActionPolicy.ALLOW;
        }

        setState(
          () {
            isSigningIn = false;
          },
        );
        return NavigationActionPolicy.ALLOW;
      } else {
        setState(
          () {
            isLoading = true;
          },
        );
        if (!mounted) return NavigationActionPolicy.CANCEL;
        await _restoreFormInteractivity();
        final systemName = await RXP2AppSpecific.getSystemName();
        await _showErrorLayoutInWebView(systemName, errDescOrData);
        return NavigationActionPolicy.CANCEL;
      }
    }
  }

  /// Show validation error as an HTML overlay inside the WebView (no Flutter dialog).
  Future<void> _showErrorLayoutInWebView(
      String systemName, String errorMessage) async {
    if (!mounted || webViewController == null) return;
    final escTitle = _escapeForJs(systemName);
    final escMsg = _escapeForJs(errorMessage);
    const overlayId = 'rx_validation_error_overlay';

    // Get theme colors and convert to hex
    final buttonColor = AppColors.primary;
    final buttonHex =
        '#${(buttonColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final textOnButton = AppColors.textOnPrimary;
    final textOnButtonHex =
        '#${(textOnButton.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final bgColor = AppColors.background;
    final bgHex =
        '#${(bgColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final titleColor = AppColors.textPrimary;
    final titleHex =
        '#${(titleColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final textColor = AppColors.textSecondary;
    final textHex =
        '#${(textColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

    final js = """
      (function() {
        var existing = document.getElementById('$overlayId');
        if (existing) existing.remove();
        var overlay = document.createElement('div');
        overlay.id = '$overlayId';
        overlay.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,0.5);display:flex;align-items:center;justify-content:center;z-index:99999;font-family:NunitoSans,sans-serif;';
        overlay.innerHTML = '<div style="background:$bgHex;border-radius:12px;max-width:90%;min-width:280px;padding:20px;box-shadow:0 4px 20px rgba(0,0,0,0.2);font-family:NunitoSans,sans-serif;">' +
          '<div style="font-size:18px;font-weight:700;margin-bottom:12px;color:$titleHex;font-family:NunitoSans,sans-serif;">$escTitle</div>' +
          '<div style="font-size:15px;color:$textHex;line-height:1.5;margin-bottom:20px;white-space:pre-wrap;font-family:NunitoSans,sans-serif;">$escMsg</div>' +
          '<div style="text-align:right;">' +
            '<button id="rx_error_ok_btn" style="padding:10px 24px;background:$buttonHex;color:$textOnButtonHex;border:none;border-radius:8px;font-size:15px;font-weight:600;cursor:pointer;font-family:NunitoSans,sans-serif;">OK</button>' +
          '</div></div>';
        overlay.onclick = function(e) {
          if (e.target === overlay) { overlay.remove(); location.href = 'buttontap://validationerror-dismissed'; }
        };
        document.body.appendChild(overlay);
        var btn = document.getElementById('rx_error_ok_btn');
        if (btn) btn.onclick = function() {
          overlay.remove();
          location.href = 'buttontap://validationerror-dismissed';
        };
      })();
    """;
    try {
      await webViewController!.evaluateJavascript(source: js);
    } catch (e) {
      if (kDebugMode) debugPrint('WebView error layout failed: $e');
    }
  }

  String _escapeForJs(String s) {
    return s
        .replaceAll('\\', '\\\\')
        .replaceAll("'", "\\'")
        .replaceAll('"', '\\"')
        .replaceAll('\n', '\\n')
        .replaceAll('\r', '\\r')
        .replaceAll('<', '\\u003c')
        .replaceAll('>', '\\u003e');
  }

  Future<void> _restoreFormInteractivity() async {
    if (!mounted || webViewController == null) {
      return;
    }
    const js = """
      (function() {
        try {
          // Re-enable submit buttons
          var ids = ['RegisterMe', 'EmailAuth', 'MobileNumAuth'];
          ids.forEach(function(id) {
            var el = document.getElementById(id);
            if (el) {
              el.disabled = false;
              el.removeAttribute('disabled');
              el.style.pointerEvents = 'auto';
              el.style.opacity = '1';
            }
          });

          // Re-enable all buttons and inputs
          var selectors = 'button, input[type="submit"], input[type="button"]';
          document.querySelectorAll(selectors).forEach(function(el) {
            el.disabled = false;
            el.removeAttribute('disabled');
            el.style.pointerEvents = 'auto';
          });

          // Reset body pointer events
          if (document.body) {
            document.body.style.pointerEvents = 'auto';
          }

          // Reset all forms to allow resubmission
          var forms = document.querySelectorAll('form');
          forms.forEach(function(form) {
            // Remove any 'submitted' class or attribute that might exist
            form.classList.remove('submitted');
            form.removeAttribute('data-submitted');
            
            // Re-enable form submission by removing onsubmit return false
            form.onsubmit = null;
          });

          // Force click event to be re-enabled
          window.onclick = null;
          document.onclick = null;
        } catch (e) {
          // no-op
        }
        return true;
      })();
    """;
    try {
      await webViewController!.evaluateJavascript(source: js);
      if (kDebugMode) {
        debugPrint('Form interactivity restored');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Restore form interactivity failed: $e');
      }
    }
  }

  void applyOpacityToContent() async {
    // Check if widget is mounted before applying opacity
    if (!mounted || webViewController == null) {
      if (kDebugMode) {
        debugPrint(
            '[Register Page] Cannot apply opacity - widget not mounted or controller null');
      }
      return;
    }

    // Use safe method to prevent crashes during screenshot
    await safeEvaluateJavascript("""
      var style = document.createElement('style');
      style.innerHTML = 'body { background: background: transparent;  }';
      document.head.appendChild(style);
    """);
  }
}
