import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:kbbc/app/constant/custom_text_style.dart';
import 'package:kbbc/command_call.dart';
import 'package:kbbc/registerpage/commonregister.dart';
import 'package:rxp2_common/data/datasources/deviceappfeature_datasource.dart';
// import 'package:rxp2_comms/commonheader.dart';
import '../app/constant/deviceappfeatures.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';
import '../app/presentation/common/pages/item_click.dart';
import '../app_imports.dart';
import '../bubble/selet_bubble.dart';

// ignore: must_be_immutable, camel_case_types
class memregister extends StatefulWidget {
  String memberpath;
  String w;
  final bool home;

  memregister({
    super.key,
    required this.memberpath,
    required this.w,
    this.home = false,
  });

  @override
  State<memregister> createState() => _memregisterState();
}

// ignore: camel_case_types
class _memregisterState extends State<memregister> {
  InAppWebViewController? webViewController;
  bool isLoaded = false;
  String url = "";
  bool isLoading = true;
  int scrollY = 0;

  CommandCall cmd = CommandCall();

  @override
  void initState() {
    RXP2AppSpecific.browserViewItemtype =
        Item.getItemText(ITEM_MEMBER).toUpperCase();
    super.initState();
  }

  Future<Map<String, dynamic>> getItemRequestData() async {
    return {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };
  }

  Future<void> getValues() async {
    context
        .read<ItemBloc>()
        .add(ItemFetched(ITEM_MYOFFERS, await cmd.getItemRequestData()));
  }

  @override
  void dispose() {
    RXP2AppSpecific.browserViewItemtype = '';
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    RXP2AppSpecific.browserViewContext = context;
    RXP2AppSpecific.browserViewItemtype =
        Item.getItemText(ITEM_MEMBER).toUpperCase();
    if (kDebugMode) {
      debugPrint('memreg$context');
    }
    return PopScope(
      canPop: Platform.isIOS ? true : false,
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
                title: Text('Guest Details'.toUpperCase(),
                    textScaler: const TextScaler.linear(1.0),
                    style: CustomTextStyle.getAppBarTitleStyle(Colors.white)),
                leading: InkWell(
                  overlayColor:
                      const WidgetStatePropertyAll(Colors.transparent),
                  onTap: () async {
                    FocusManager.instance.primaryFocus?.unfocus();
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    prefs.setBool('oneTimeGuest', false);
                    isNavigated = false;
                    RXP2AppSpecific.browserGuest = false;
                    if (!context.mounted) return;
                    safePop(context, rootNavigator: true);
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
                padding: EdgeInsets.only(bottom: 0),
                child: InAppWebView(
                    initialData:
                        InAppWebViewInitialData(data: widget.memberpath),
                    initialSettings: InAppWebViewSettings(
                        disableDefaultErrorPage: true,
                        useHybridComposition: false,
                        useShouldOverrideUrlLoading: true,
                        javaScriptEnabled: true,
                        transparentBackground: true),
                    onWebViewCreated: (controller) {
                      webViewController = controller;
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
                      if (!isLoaded) {
                        // applyOpacityToContent();
                        setState(() {
                          isLoaded = true;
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
                        final systemName =
                            await RXP2AppSpecific.getSystemName();
                        final errMsg = await Common.messageTable
                            .getDefaultErrorCodeMessage('202');
                        if (!context.mounted) return;
                        PopUpWidgets.iosStylePopup(context, systemName, errMsg);
                      }
                      await controller.evaluateJavascript(
                        source: "PatronDetails('$patronDetailsData')",
                      );
                    },
                    shouldOverrideUrlLoading:
                        (controller, navigationAction) async {
                      final uri = navigationAction.request.url!;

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
                      debugPrint("data here-->$uri");
                      final resultsubmit = await controller.evaluateJavascript(
                        source: """
                                    var submitButton = document.querySelector('input[type=submit]');
                                    document.activeElement.blur();
                                    var outerHTML = submitButton.outerHTML;
                                    outerHTML;
                                    """,
                      );

                      debugPrint("resultsubmit = $resultsubmit");

                      if (resultsubmit != null &&
                          resultsubmit.contains('input type="submit"')) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        String myParam = uri.query;
                        // Replace + with %20 to handle spaces correctly
                        myParam = myParam.replaceAll('+', '%20');

                        // Decode the string
                        String decodedString = Uri.decodeComponent(myParam);

                        debugPrint(decodedString);

                        var result = await controller.evaluateJavascript(
                            source: 'Connect_Member("$decodedString")');

                        List validateresult = result.split('|');

                        String errCode = "0";
                        String errDescOrData = "Invalid Response.";

                        if (validateresult.length == 2) {
                          errCode = validateresult[0];
                          errDescOrData = validateresult[1];
                        }

                        if (errCode == '0') {
                          if (!context.mounted) {
                            return NavigationActionPolicy.CANCEL;
                          }
                          // PopUpWidgets.iosStylePopup(
                          //     context,
                          //     await RXP2AppSpecific.getSystemName(),
                          //     errDescOrData);

                          await _showErrorLayoutInWebView(
                              await RXP2AppSpecific.getSystemName(),
                              errDescOrData);

                          return NavigationActionPolicy.CANCEL;
                        } else if (uri
                            .toString()
                            .contains('buttontap://actionButton/Join')) {
                          RXCommon rxCommon = RXCommon();
                          DeviceAppFeaturesMessageRecord renew =
                              await rxCommon.renewURL(
                                  DeviceAppFeatures.DAF_NEWMEMBERCREATION);

                          if (!context.mounted) {
                            return NavigationActionPolicy.CANCEL;
                          }
                          await handleClickItem(
                              context,
                              "NEWMEMBERCREATION",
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
                              "");
                        } else if (uri
                            .toString()
                            .contains('buttontap://nmchtml?')) {
                          debugPrint("================>JoinSuccess");
                        } else {
                          registerAsGuest(result, "GUEST");
                        }
                        return NavigationActionPolicy.CANCEL;
                      }

                      if (Platform.isIOS) {
                        return NavigationActionPolicy.ALLOW;
                      } else {
                        return NavigationActionPolicy.CANCEL;
                      }
                    }),
              ),
            ),
          ),
          if (isLoading)
            const NativeLoading(
              isRegisterPage: true,
            ),
        ],
      ),
    );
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

  Future<NavigationActionPolicy> registerAsGuest(result, String source) async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      isLoading = true;
    });
    String errorMessage = await Common.messageTable.getMessagesByCode('100');
    final isConnected = await RXCommon.isInternetConnected();
    if (!mounted) return NavigationActionPolicy.CANCEL;

    if (!isConnected) {
      PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
      setState(() {
        isLoading = false;
      });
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
        List<String> keyValuePairs = errDescOrData.split('&');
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
        registerRequestData['purpose'] = PATRON_REGISTRATION_PURPOSE;
        registerRequestData['appSpecificVersion'] =
            await RXP2AppSpecific.getAppSpecificVersion();
        registerRequestData['appSpecificBuild'] =
            await RXP2AppSpecific.getAppSpecificBuild();
        registerRequestData['deviceType'] = 'RXMEMBER';
        registerRequestData['skinType'] = await RXP2AppSpecific.getSkinType();
        registerRequestData['isLoggedIn'] = '1';
        CommandCall cmd = CommandCall();
        setState(() {
          isLoading = true; // Set loading to true when the button is pressed
        });
        final result = await cmd.get871requestdata(registerRequestData);
        setState(() {
          isLoading =
              false; // Set loading to false after the function completes
        });
        if (result['errorCode'] == '0' && result['serverResult'] == true) {
          // await cmd.getOnlineAttendance160();
          if (await Common.userInfoTable.isRegistered()) {
            await getValues();

            if (!mounted) return NavigationActionPolicy.CANCEL;
            GlobalController.isBubblePage = true;
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const BubblePage(profile: true)));

            return NavigationActionPolicy.ALLOW;
          }
        } else {
          String errorMessage =
              await Common.messageTable.getMessagesByCode(result['errorCode']);
          if (!mounted) return NavigationActionPolicy.CANCEL;
          PopUpWidgets.iosStylePopup(
              context, await RXP2AppSpecific.getSystemName(), errorMessage);
          return NavigationActionPolicy.CANCEL;
        }
      } else {
        if (!mounted) return NavigationActionPolicy.CANCEL;
        PopUpWidgets.iosStylePopup(
            context, await RXP2AppSpecific.getSystemName(), errDescOrData);
        return NavigationActionPolicy.CANCEL;
      }
    }
    setState(() {
      isLoading = false;
    });
    return NavigationActionPolicy.CANCEL;
  }

// void applyOpacityToContent() async {
//   await webViewController?.evaluateJavascript(source: """
//     var style = document.createElement('style');
//     style.innerHTML = 'body { background: transparent; }';
//     document.head.appendChild(style);
//   """);
// }
}
