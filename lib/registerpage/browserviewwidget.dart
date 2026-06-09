import 'package:wtlc/app_imports.dart';
import 'dart:async';

import 'package:drift/drift.dart' as d;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/app/presentation/common/pages/mapwebview.dart';
import 'package:wtlc/app/presentation/common/pages/quickviewclick.dart';
import 'package:wtlc/app/utils/tap_debouncer.dart';
import 'package:wtlc/bubble/loginbyData.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:wtlc/registerpage/commonregister.dart';
import 'package:wtlc/registerpage/utils/authentication.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';
import 'package:pay/pay.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../app/constant/asset_images.dart';
import '../app/constant/custom_text_style.dart';
import '../app/constant/strings.dart';
import '../app/presentation/registration/common_registration.dart';
import '../common/webview_error_helper.dart';
import '../app/presentation/common/pages/pdfviewer.dart';
import '../bubble/selet_bubble.dart';
import '../command_call.dart';
import '../common/widget/svg_image.dart';
import '../custom-widget-tabs.widget.dart';
import 'memberregister.dart';

List paymentItems = [];
var _paymentItems = [
  const PaymentItem(
    label: "",
    amount: "",
    status: PaymentItemStatus.final_price,
  )
];
String compTotalAmount = '';
String compType = '';

class BrowserViewWidget extends StatefulWidget {
  //final  String dirPath;
  final String? htmlData;
  final String? guest;
  final String? nxtHTML;
  final String? title;
  final bool? hideStatus;
  final bool home;
  final String previewImagePath;
  final String transId;
  final String itemType;
  final String? updateInfoString;
  final String? actionDescription;
  final String? isMem;
  final String? uniqueID;
  final String? urlRequest;
  final String? input;
  final String? pageType;
  final String? gameB64; // Make it optional by adding a "?".
  final String? gamePurpose; // Make it optional by adding a "?".

  const BrowserViewWidget(
      {super.key,
      this.htmlData = '',
      this.guest = '',
      this.nxtHTML = '',
      this.title = '',
      this.hideStatus = false,
      this.home = false,
      this.previewImagePath = "",
      this.transId = '',
      this.itemType = '',
      this.updateInfoString = '',
      this.actionDescription = '',
      this.isMem = '',
      this.uniqueID = '',
      this.urlRequest = '',
      this.input = '',
      this.pageType = '',
      this.gameB64 = '',
      this.gamePurpose = ''});

  @override
  BrowserViewWidgetStete createState() => BrowserViewWidgetStete();
}

// ignore: duplicate_ignore
class BrowserViewWidgetStete extends State<BrowserViewWidget>
    with WidgetsBindingObserver {
  late String memberpath;
  late String phone;
  late String mail;
  late String guest;
  late final Pay _payClient;
  bool _isPaymentProcessed = false;
  InAppWebViewController? webViewController;

  AppLifecycleState? appLifecycleState;

  bool isSigningIn = false;
  String? url;
  bool hideNavBar = false;
  bool isLoaded = false;
  late bool isPatronSignin;
  final bool isLoggedIn = false;
  bool isLoading = true;

  //bool isCommandLoading = false;
  final Map userObj = {};
  late PersistentTabController _controller;
  bool share = false;
  String receivedMsgFromJS = '';
  bool preventClickAction =
      false; // Start as false to allow initial interactions
  final TapDebouncer _tapDebouncer = TapDebouncer();
  @override
  void initState() {
    //  setInit();
    super.initState();
    isSigninEnabled();
    WidgetsBinding.instance.addObserver(this);
    _controller = PersistentTabController();
    hideNavBar = widget.hideStatus!;
    getRegistrationFilesData();
    getShareLink();
    getPaymentDetails();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    // Reset isBubblePage when browser view is disposed to prevent incorrect navigation
    GlobalController.isBubblePage = false;

    // Reset tap debouncer to prevent stuck state
    _tapDebouncer.reset();

    // Reset click prevention flag
    preventClickAction = false;

    // Clear browser view type when leaving this screen
    if (widget.itemType == 'MEMBER') {
      RXP2AppSpecific.browserViewItemtype = '';
    }

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      appLifecycleState = state;
    });

    if (state == AppLifecycleState.resumed) {
      debugPrint("User returned to the app!");
      Common.setPreferenceBool("CONTACT", false);

      // Reset click prevention mechanisms when app resumes
      preventClickAction = false;
      _tapDebouncer.reset();
    }
  }

  CommandCall cmd = CommandCall();

  Future<void> getValues() async {
    context
        .read<ItemBloc>()
        .add(ItemFetched(ITEM_MYOFFERS, await cmd.getItemRequestData()));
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

  Future<void> getRegistrationFilesData() async {
    String dirPath = await RXP2AppSpecific.getdirPath();
    await isSigninEnabled();
    File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
    File pageJsFile = File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');
    if (kDebugMode) {
      debugPrint(pageCssFile.toString());
      debugPrint(pageJsFile.toString());
    }
    File pageMemberFile =
        File('$dirPath/${Strings.memberdirectory}/ValidateMember.html');
    File pageMobileFile =
        File('$dirPath/${Strings.memberdirectory}/MobileNumAuth.html');
    File pageEmailFile =
        File('$dirPath/${Strings.memberdirectory}/EmailAuth.html');
    File pageGuestFile =
        File('$dirPath/${Strings.memberdirectory}/MemberConnect.html');

    String cssContent = '';
    if (pageCssFile.existsSync()) {
      cssContent = await pageCssFile.readAsString();
      if (kDebugMode) {
        debugPrint(cssContent);
      }
    }

    String jsContent = '';
    if (pageJsFile.existsSync()) {
      jsContent = await pageJsFile.readAsString();
      if (kDebugMode) {
        debugPrint(jsContent);
      }
    }

    String pageMemberContent = '';
    if (pageMemberFile.existsSync()) {
      pageMemberContent = await pageMemberFile.readAsString();
      if (kDebugMode) {
        debugPrint(pageMemberContent);
      }
    }

    String pageMobileContent = '';
    if (pageMobileFile.existsSync()) {
      pageMobileContent = await pageMobileFile.readAsString();
    }

    String pageEmailContent = '';
    if (pageEmailFile.existsSync()) {
      pageEmailContent = await pageEmailFile.readAsString();
      if (kDebugMode) {
        debugPrint(pageEmailContent);
      }
    }

    String pageGuestContent = '';
    if (pageGuestFile.existsSync()) {
      pageGuestContent = await pageGuestFile.readAsString();
      if (kDebugMode) {
        debugPrint(pageGuestContent);
      }
    }

    final memberPageContent = cssContent + jsContent + pageMemberContent;
    final mobilePageContent = cssContent + jsContent + pageMobileContent;
    final emailPageContent = cssContent + jsContent + pageEmailContent;
    final guestPageContent = cssContent + jsContent + pageGuestContent;
    if (kDebugMode) {
      debugPrint(memberPageContent);
    }
    setState(() {
      memberpath = memberPageContent;
      phone = mobilePageContent;
      mail = emailPageContent;
      guest = guestPageContent;
    });
  }

  Map<String, dynamic>? decodeGameDataUponRegistrationJsonB64(
      String outJsonB64) {
    // Trim the input string to remove any leading or trailing whitespace
    String outputB64FromReg = outJsonB64.trim();

    // Check if the input string is not empty and is a valid Base64 encoded string
    if (outputB64FromReg.isNotEmpty && isValidBase64(outputB64FromReg)) {
      // Decode the Base64 string to get the JSON string
      String base64DecodedJson = utf8.decode(base64.decode(outputB64FromReg));

      try {
        // Parse the JSON string into a map
        final Map<String, dynamic> jsonMap = json.decode(base64DecodedJson);

        // Return the map representing the decoded data
        return jsonMap['PatronAdditionData'] as Map<String, dynamic>?;
      } catch (e) {
        // Handle any exceptions that occur during JSON decoding
        if (kDebugMode) {
          debugPrint("Exception while decoding JSON: $e");
        }
      }
    }

    // Return null if the decoding fails
    return null;
  }

  bool isValidBase64(String str) {
    try {
      // Try to decode the Base64 string to check if it's valid
      base64.decode(str);
      return true;
    } catch (e) {
      // If an exception occurs, the string is not valid Base64
      return false;
    }
  }

  // Function to invoke JavaScript in InAppWebView
  Future<void> invokeJavaScriptInfo(
    InAppWebViewController controller,
    String authCodeInfo,
    Map<String, dynamic> receivedHashMap,
  ) async {
    bool isAuth = false,
        isRegister = false,
        isPinValidation = false,
        isTandC = false,
        isMemberValidation = false,
        isGuestValidation = false,
        isEmailAuth = false,
        isMobileAuth = false,
        isPinVerification = false;

    String javascriptString = "";

    if (receivedHashMap.isNotEmpty) {
      isAuth = receivedHashMap['auth_validation'] == '1';
      isRegister = receivedHashMap['register_validation'] == '1';
      isPinValidation = receivedHashMap['pin_validation'] == '1';
      isTandC = receivedHashMap['tc_validation'] == '1';
      isMemberValidation = receivedHashMap['member_validation'] == '1';
      isGuestValidation = receivedHashMap['guest_validation'] == '1';
      isEmailAuth = receivedHashMap['email_validation'] == '1';
      isMobileAuth = receivedHashMap['mobile_validation'] == '1';
      isPinVerification = receivedHashMap['verify_pin'] == '1';
    }

    debugPrint("authCodeInfo $authCodeInfo");

    if (isAuth) {
      javascriptString = "AuthCode_Member('$authCodeInfo')";
    } else if (isRegister) {
      javascriptString = "PatronDetails('$authCodeInfo')";
    } else if (isPinValidation) {
      javascriptString = "showPinNumber('$authCodeInfo')";
    } else if (isTandC) {
      javascriptString = "TandC_layout('$authCodeInfo')";
    } else if (isMemberValidation) {
      javascriptString = "Validate_Member('$authCodeInfo')";
    } else if (isGuestValidation) {
      javascriptString = "Connect_Member('$authCodeInfo')";
    } else if (isEmailAuth) {
      javascriptString = "Email_Auth('$authCodeInfo')";
    } else if (isMobileAuth) {
      javascriptString = "MobileNum_Auth('$authCodeInfo')";
    } else if (isPinVerification) {
      javascriptString = "VerifyPin_Member('$authCodeInfo')";
    }

    final jsCode = "javascript:$javascriptString";

    try {
      final result = await controller.evaluateJavascript(source: jsCode);

      if (result != null && result.isNotEmpty) {
        // Clean the result string, which might be in the form of a string literal (e.g., '"myResult"')
        String cleanedResult = result;

        // Check if the result is wrapped in quotes (indicating it's a string literal)
        if (cleanedResult.startsWith('"') && cleanedResult.endsWith('"')) {
          // Remove the surrounding quotes
          cleanedResult = cleanedResult.substring(1, cleanedResult.length - 1);
        }

        // Try to decode as JSON
        try {
          final decodedResult = json.decode(cleanedResult);

          // If decoding as JSON works, handle it
          if (decodedResult is String) {
            setState(() {
              receivedMsgFromJS = decodedResult;
            });
            debugPrint("Received message from JS: $receivedMsgFromJS");
          } else {
            debugPrint("Received non-string JSON from JS: $decodedResult");
          }
        } catch (jsonException) {
          // If JSON decoding fails, treat it as a plain string
          setState(() {
            receivedMsgFromJS = cleanedResult;
          });
          if (kDebugMode) {
            debugPrint("Received plain string from JS: $receivedMsgFromJS");
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error executing JavaScript: $e");
      }
    }
  }

  // Function to handle the auth code response
  Future<void> handleAuthCodeResponse(
    String url,
    String uid,
    InAppWebViewController controller,
  ) async {
    String strToAuth = url.split("?")[1];

    Map<String, dynamic> hashMapToJS = {
      'auth_validation': '1', // Adjust as needed
    };

    await invokeJavaScriptInfo(controller, strToAuth, hashMapToJS);

    // Example delay to wait for JavaScript execution (you might need to adjust this)
    await Future.delayed(const Duration(milliseconds: 300));

    if (receivedMsgFromJS.isNotEmpty) {
      List<String> errorCodeAndMsgSplitted = receivedMsgFromJS.split("|");

      if (errorCodeAndMsgSplitted.length > 1) {
        String errorCode = errorCodeAndMsgSplitted[0];
        String errorMessage = errorCodeAndMsgSplitted[1];

        String errorMsgEncoded =
            Uri.decodeFull(errorMessage); // Equivalent to URLDecoder.decode

        Map<String, dynamic> paramsMap = {}; // Parse query string if needed
        // Example parsing - adjust based on your needs
        final uri = Uri.parse("?$errorMsgEncoded");
        paramsMap = uri.queryParameters;

        String authCode = paramsMap['acode'] ?? "";

        if (errorCode == '1') {
          // Retrieve values as needed
          String smartLinkID = widget.uniqueID!; // Retrieve values as needed
          String isMember = widget.isMem!; // Retrieve values as needed
          String patronType = isMember == '1' ? "MEMBER" : "GUEST";

          Map<String, dynamic> patronData = {
            'smartLinkID': smartLinkID,
            'authCode': authCode,
            'patronType': patronType,
          };

          await triggerRegisterPatronTask(
              patronData, 'PR', authCode, patronType, smartLinkID);
        }
      }
    }
  }

  String getPatronDataJson(Map<String, dynamic> patronData) {
    String json = '';

    try {
      // Wrapping the patronData map inside another map with "MemberData" as the key
      final Map<String, dynamic> memData = {'MemberData': patronData};

      // Convert the map to a JSON string
      json = jsonEncode(memData);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Exception: ${e.toString()}');
      }
    }

    return json;
  }

  // Example implementation of the triggerRegisterPatronTask callback function
  Future<void> triggerRegisterPatronTask(
    Map<String, dynamic> patronData,
    String purpose,
    String authCode,
    String patronType,
    String smartLinkID,
  ) async {
    // Implement your registration logic here
    // List<String> isMember = [""];
    // List<String> isShowError = [""];
    // List<String> isJoin = [""];

    if (kDebugMode) {
      debugPrint('Patron Data: $patronData');

      debugPrint(
          'Param1: $purpose, Param2: $authCode, SmartLinkID: $smartLinkID');
    }
    // String patronDataJsonB64 = "", patronDataJson = "";
    String jsonResult = getPatronDataJson(patronData);
    if (kDebugMode) {
      debugPrint(jsonResult);
    }
    // patronDataJsonB64 = Common.encodeBase64String(jsonResult);

    Map<String, dynamic> registerRequestData = {};
    registerRequestData['purpose'] = PATRON_REGISTRATION_PURPOSE;
    registerRequestData['appSystemID'] = Constant.systemID;
    registerRequestData['smartSID'] = Constant.systemID;
    registerRequestData['patronType'] = patronType;
    registerRequestData['appSpecificVersion'] =
        await RXP2AppSpecific.getAppSpecificVersion();
    registerRequestData['appSpecificBuild'] =
        await RXP2AppSpecific.getAppSpecificBuild();
    registerRequestData['deviceType'] = 'RXMEMBER';
    registerRequestData['skinType'] = await RXP2AppSpecific.getSkinType();
    registerRequestData['authCode'] = authCode;
    registerRequestData['smartLinkID'] = smartLinkID;
    if (!mounted) return;
    PopUpWidgets.showonlyLoadingDialog(context);
    CommandCall cmd = CommandCall();

    // Perform your asynchronous operation, e.g., making a network request
    final result = await cmd.get871requestdata(registerRequestData);
    if (!mounted) return;
    await handleSignInResult(context, result, (isSigningIn) {
      setState(() {
        isSigningIn = isSigningIn;
      });
    });
  }

// Function to parse query string into a map
  // Map<String, String> _parseQueryString(String query) {
  //   final uri = Uri.parse(query);
  //   return uri.queryParameters;
  // }

  Future<void> isSigninEnabled() async {
    bool isPatronSignInEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXPATRONSIGNIN);
    setState(() {
      isPatronSignin = isPatronSignInEnabled;
    });
  }

// Function to handle patron data and trigger registration task
  Future<void> handlePatronData(
    String uid,
    String authCode,
  ) async {
    final patronData = <String, dynamic>{};

    // Replace these with actual values from storage or preferences
    const memberID = ''; // Get from storage or preferences
    const postalCode = ''; // Get from storage or preferences
    const smartLinkID = ''; // Get from storage or preferences
    const firstName = ''; // Get from storage or preferences
    const lastName = ''; // Get from storage or preferences
    const email = ''; // Get from storage or preferences
    const mobilePhone = ''; // Get from storage or preferences
    const patronType = ''; // Determine member or guest

    if (memberID.isNotEmpty) patronData['memberID'] = memberID;
    if (postalCode.isNotEmpty) {
      patronData['Address'] = {'postalCode': postalCode};
    }
    if (smartLinkID.isNotEmpty) patronData['smartLinkID'] = smartLinkID;
    if (authCode.isNotEmpty) patronData['authCode'] = authCode;
    if (firstName.isNotEmpty) patronData['firstName'] = firstName;
    if (lastName.isNotEmpty) patronData['lastName'] = lastName;
    if (email.isNotEmpty) patronData['email'] = email;
    if (mobilePhone.isNotEmpty) patronData['mobilePhone'] = mobilePhone;
    if (patronType.isNotEmpty) patronData['patronType'] = patronType;
    if (uid.isNotEmpty) patronData['smartLinkID'] = uid;

    await triggerRegisterPatronTask(
        patronData, 'PR', '', smartLinkID, authCode);
  }

  @override
  Widget build(BuildContext context) {
    RXP2AppSpecific.browserViewContext = context;
    RXP2AppSpecific.profileupdate = 'profileupdate';
    RXP2AppSpecific.browserViewItemtype = widget.itemType.toUpperCase();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.primary, // Use primary color for status bar
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          // Back navigation is disabled
        },
        child: Container(
          color: AppColors.background, // Use background color for content
          child: Stack(
            children: [
              SafeArea(
                top:
                    false, // Don't apply top safe area to extend header into status bar
                bottom: isLoading ? false : true,
                child: BaseScaffold(
                  resizeToAvoidBottomInset: false,
                  backgroundColor: Colors.transparent,
                  appBar: !isLoading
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
                                  isPatronSignin &&
                                          widget.title!
                                              .contains(Strings.memberReg)
                                      ? const SizedBox(width: 48)
                                      : IconButton(
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            color: Colors.white,
                                            size: 28,
                                          ),
                                          onPressed: () {
                                            GlobalController.isBubblePage =
                                                false;
                                            Navigator.of(context,
                                                    rootNavigator: true)
                                                .pop();
                                          },
                                        ),
                                  Expanded(
                                    child: Text(
                                        textAlign: TextAlign.center,
                                        textScaler:
                                            const TextScaler.linear(1.0),
                                        widget.htmlData!.isEmpty &&
                                                widget.title!.toUpperCase() ==
                                                    'REGISTER'
                                            ? widget.title!.toUpperCase()
                                            : widget.htmlData!.isEmpty
                                                ? widget.title!
                                                : "",
                                        style:
                                            CustomTextStyle.getAppBarTitleStyle(
                                                Colors.white)),
                                  ),
                                  Visibility(
                                    visible: share
                                        ? widget.transId == '' ||
                                                widget.title!.toUpperCase() ==
                                                    "FEEDBACK"
                                            ? false
                                            : true
                                        : false,
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.share_rounded,
                                        size: 22.w,
                                        color: Colors.white,
                                      ),
                                      onPressed: () async {
                                        final isLogin = await Common
                                            .userInfoTable
                                            .getLoggedInStatus();
                                        final isRegister = await Common
                                            .userInfoTable
                                            .isRegistered();
                                        if (isRegister) {
                                          if (isLogin == "1") {
                                            PopUpWidgets.shareLink(
                                                context,
                                                widget.itemType,
                                                widget.transId,
                                                widget.title!);
                                          } else {
                                            userLogin(context);
                                          }
                                        } else {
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
                  body: Column(
                    children: [
                      Expanded(
                        child: Stack(children: [
                          InAppWebView(
                            initialUrlRequest: URLRequest(
                              url: WebUri(widget.urlRequest!),
                            ),
                            initialData:
                                widget.pageType?.toUpperCase() != 'INBOX'
                                    ? InAppWebViewInitialData(
                                        data: widget.htmlData!)
                                    : null,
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
                            onWebViewCreated: (controller) {
                              webViewController = controller;
                            },
                            onJsAlert: (controller, jsAlertRequest) async {
                              // Handle JavaScript alerts - show popup (like iOS reference)
                              if (!mounted) {
                                return JsAlertResponse(handledByClient: true);
                              }

                              String systemname =
                                  await RXP2AppSpecific.getSystemName();

                              await PopUpWidgets.iosStylePopup(
                                context,
                                systemname,
                                jsAlertRequest.message ?? '',
                                ok: () async {
                                  // Reset click prevention flags after alert is dismissed
                                  // Don't reload to preserve user's entered data
                                  if (mounted) {
                                    setState(() {
                                      preventClickAction = false;
                                      _tapDebouncer.reset();
                                    });
                                    // Also reset the global flag
                                    GlobalController.isClickDisabled = false;
                                    await _restoreFormInteractivity();
                                  }
                                },
                              );
                              return JsAlertResponse(handledByClient: true);
                            },
                            onWebContentProcessDidTerminate:
                                (controller) async {
                              // Handle web content process termination (crash)
                              debugPrint(
                                  '=== BrowserViewWidget WebContent Process Terminated ===');

                              if (!mounted || webViewController == null) {
                                return;
                              }

                              // Only handle for external URLs and specific item types (like iOS)
                              bool shouldHandle =
                                  widget.itemType == 'EXTERNALURLS' ||
                                      widget.itemType == 'JOIN' ||
                                      (widget.urlRequest != null &&
                                          widget.urlRequest!.isNotEmpty);

                              if (shouldHandle) {
                                String errorCode1204 = await Common.messageTable
                                    .getMessagesByCode('1204');

                                String errorHtmlContent =
                                    WebViewErrorHelper.generateErrorHtml(
                                  errorCode1204,
                                  url: widget.urlRequest != null &&
                                          widget.urlRequest!.isNotEmpty
                                      ? widget.urlRequest!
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
                            onLoadStart: (controller, url) {
                              handleLoadStart();
                            },
                            onLoadStop: (controller, url) async {
                              await handleLoadStop();
                            },
                            onReceivedError:
                                (controller, request, error) async {
                              await handleLoadError();
                            },
                            onReceivedHttpError:
                                (controller, request, errorResponse) async {
                              await handleLoadHttpError();
                            },
                            shouldOverrideUrlLoading:
                                (webViewController, navigationAction) async {
                              final uri = navigationAction.request.url!;
                              if (kDebugMode) {
                                debugPrint("data here-->$uri");
                              }
                              String isLogout = await Common.userInfoTable
                                  .getLoggedInStatus();
                              bool isMember = await Common.userInfoTable
                                      .isMemberRegistered() ==
                                  '1';
                              if (uri.toString() == "about:blank") {
                                return NavigationActionPolicy
                                    .ALLOW; // Allow navigation if needed
                              }

                              if (uri
                                  .toString()
                                  .contains('buttontap://membernobutton')) {
                                handleMemberNoButton(uri, widget.guest,
                                    widget.nxtHTML, webViewController);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri.toString().endsWith('.pdf')) {
                                handlePdfView(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .toLowerCase()
                                  .contains('buttontap://htmlgame')) {
                                return handleHtmlGame(uri, webViewController);
                              } else if (uri.scheme.toLowerCase() == "mailto") {
                                handleMailTo(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri.scheme.toLowerCase() == "tel" ||
                                  (uri.scheme.toLowerCase() == "buttontap" &&
                                      uri.path.toLowerCase() == "/callme" &&
                                      uri.queryParameters
                                          .containsKey('number'))) {
                                handlePhoneCall(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri.toString().contains("itms-apps") ||
                                  uri.scheme.toLowerCase() == "sms") {
                                setState(() {
                                  isLoading = false;
                                });
                                return NavigationActionPolicy.ALLOW;
                              } else if (uri.toString().contains("external:")) {
                                handleExternalLink(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri.toString().contains("http") ||
                                  uri.toString().contains("https")) {
                                return handleHttpLink(uri, webViewController);
                              } else if (uri.toString().contains("itunes.apple.com") ||
                                  uri.toString().contains("apps.apple.com") ||
                                  uri.toString().contains("play.google.com") ||
                                  uri.toString().contains("play.app.goo.gl") ||
                                  uri
                                      .toString()
                                      .contains("google.co.in/maps/") ||
                                  uri.toString().contains("google.com/maps/") ||
                                  uri
                                      .toString()
                                      .contains("google.co.au/maps/")) {
                                handleAppStoreLink(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://displayhome')) {
                                handleDisplayHome();
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://nmchtml?')) {
                                return handleNmchtml(uri);
                              } else if (uri.toString().contains(
                                  'buttontap://actionbutton/CompRedirect')) {
                                handleCompRedirect(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://memberyesbutton')) {
                                handleMemberYesButton(webViewController);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .toLowerCase()
                                  .contains("buttontap://actionbutton/email")) {
                                handleEmailButton(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://patronauthclose')) {
                                handlePatronAuthClose(webViewController);
                                return NavigationActionPolicy.ALLOW;
                              } else if (uri.toString().startsWith(
                                  'buttontap://actionbutton/PAYWITHPOINTS?')) {
                                // String errorMessage = await Common.messageTable
                                //     .getMessagesByCode('116');
                                // if (!context.mounted) {
                                //   return NavigationActionPolicy.CANCEL;
                                // }
                                // PopUpWidgets.iosStylePopup(
                                //     context, Constant.systemID, errorMessage);
                                bool isregister =
                                    await Common.userInfoTable.isRegistered();
                                String isLogIn = await Common.userInfoTable
                                    .getLoggedInStatus();
                                bool isConnected =
                                    await RXCommon.isInternetConnected();
                                if (isConnected) {
                                  if (isregister) {
                                    if (isLogIn == "1") {
                                      return NavigationActionPolicy.ALLOW;
                                    } else {
                                      userLogin(context);
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                  } else {
                                    redirectToRegisterPage(context);
                                    return NavigationActionPolicy.CANCEL;
                                  }
                                } else {
                                  String errorMessage = await Common
                                      .messageTable
                                      .getMessagesByCode('100');
                                  if (!context.mounted) {
                                    return NavigationActionPolicy.CANCEL;
                                  }
                                  PopUpWidgets.iosStylePopup(
                                      context,
                                      await RXP2AppSpecific.getSystemName(),
                                      errorMessage);
                                  return NavigationActionPolicy.CANCEL;
                                }
                              } else if (uri.toString().contains('TXID')) {
                                _tapDebouncer.run(() => handleTxid(uri));
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri.toString().contains('buttontap://actionbutton/GOOGLEPAY') ||
                                  uri.toString().contains(
                                      'buttontap://actionbutton/ApplePay')) {
                                return handlePayment(uri, webViewController);
                              } else if (uri
                                      .toString()
                                      .contains('buttontap://googleresponse') ||
                                  uri.toString().contains(
                                      'buttontap://applepayresponse')) {
                                handlePaymentResponse(uri);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri.toString().contains(
                                  'buttontap://actionbutton/MobileNumAuth')) {
                                handleMobileNumAuth(webViewController);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri.toString().contains(
                                  "buttontap://actionbutton/EmailAuth")) {
                                handleEmailAuth(webViewController);
                                return NavigationActionPolicy.CANCEL;
                              } else if (uri
                                  .toString()
                                  .contains('buttontap://actionbutton/GoogleAuth')) {
                                return handleGoogleAuth(webViewController);
                              } else if (uri.toString().contains('buttontap://actionbutton/AppleAuth')) {
                                return handleAppleAuth(webViewController);
                              } else if (uri.toString().contains('buttontap://actionbutton/FBAuth')) {
                                return handleFBAuth(webViewController);
                              } else {
                                _isPaymentProcessed = false;
                                if (Platform.isIOS) {
                                  return NavigationActionPolicy.ALLOW;
                                } else {
                                  return NavigationActionPolicy.CANCEL;
                                }
                              }
                            },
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
                                  GlobalController.isBubblePage = false;
                                  await Common.setPreferenceString(
                                      'PlayToWin', "Gamefinished");
                                  if (!context.mounted) return;
                                  Navigator.of(context, rootNavigator: true)
                                      .pop();
                                },
                              ),
                            ),
                          if (isLoading) const LoadingScreen(),
                        ]),
                      ),
                    ],
                  ),
                ),
              ), // SafeArea
            ], // Stack children
          ), // Stack
        ), // Container
      ), // PopScope
    ); // AnnotatedRegion
  }

  void handleLoadStart() {
    if (widget.gameB64 != null && widget.gameB64 != '') {
      if (widget.itemType == 'MYOFFERS' ||
          widget.title == 'RENEW NOW' ||
          widget.title == 'JOIN NOW' ||
          widget.title == 'JOIN') {
        Future.delayed(const Duration(seconds: 7), () {
          setState(() {
            isLoading = false;
          });
        });
      } else {
        Future.delayed(const Duration(seconds: 2), () {
          setState(() {
            isLoading = false;
          });
        });
      }
    } else {
      setState(() {
        isLoading = true;
      });
    }
  }

  Future<void> handleLoadStop() async {
    if (!mounted) return;
    setState(() => isLoading = false);

    if (!isLoaded) {
      applyOpacityToContent();
      setState(() => isLoaded = true);
    }

    // Inject CSS to prevent content from being cut by header
    // if (webViewController != null) {
    //   try {
    //     await webViewController!.evaluateJavascript(source: """
    //       (function() {
    //         // Add padding to body to account for header height
    //         if (!document.body.style.paddingTop) {
    //           document.body.style.paddingTop = '0px';
    //         }
    //         // Ensure content doesn't go under header
    //         var style = document.createElement('style');
    //         style.innerHTML = 'body { padding-top: 0px !important; }';
    //         document.head.appendChild(style);
    //       })();
    //     """);
    //   } catch (e) {
    //     if (kDebugMode) {
    //       debugPrint('BrowserViewWidget CSS injection error: $e');
    //     }
    //   }
    // }

    // Invoke Update_Info with member/transaction data (same as popup_browser.dart)
    final updateInfo = widget.updateInfoString?.trim() ?? '';
    if (updateInfo.isNotEmpty && webViewController != null) {
      try {
        await webViewController!.evaluateJavascript(
          source: "Update_Info('${widget.updateInfoString}')",
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('BrowserViewWidget Update_Info error: $e');
        }
      }
    }
  }

  Future<void> handleLoadError() async {
    debugPrint('=== BrowserViewWidget handleLoadError ===');
    debugPrint('HTML Data length: ${widget.htmlData?.length ?? 0}');
    debugPrint('URL Request: ${widget.urlRequest}');

    setState(() {
      isLoading = false;
    });

    bool isConnected = await RXCommon.isInternetConnected();
    debugPrint('Internet connected: $isConnected');

    String systemname = await RXP2AppSpecific.getSystemName();
    String errorMessage;

    if (!isConnected) {
      errorMessage = await Common.messageTable.getMessagesByCode('100');
    } else {
      // Page failed to load but internet is connected (404, SSL error, etc.)
      errorMessage = 'Unable to load the page. Please try again later.';
    }

    debugPrint('Showing error popup: $errorMessage');

    if (!mounted || webViewController == null) {
      debugPrint('Widget not mounted or controller not available');
      return;
    }

    // Load error message as HTML instead of showing popup (like iOS reference)
    String errorHtmlContent =
        WebViewErrorHelper.generateErrorHtml(errorMessage);

    try {
      // Load the error HTML directly into the webview
      await webViewController!.loadData(
        data: errorHtmlContent,
        mimeType: 'text/html',
        encoding: 'utf-8',
      );
    } catch (e) {
      debugPrint('Error loading error HTML: $e');
    }
  }

  Future<void> handleLoadHttpError() async {
    debugPrint('=== BrowserViewWidget handleLoadHttpError ===');
    debugPrint('HTML Data length: ${widget.htmlData?.length ?? 0}');
    debugPrint('URL Request: ${widget.urlRequest}');

    setState(() {
      isLoading = false;
    });

    // Note: HTTP errors (4xx, 5xx) don't always mean we should close the page
    // Some pages may partially load. Only close on critical errors.
    // For now, we'll just stop the loading indicator and let the user see the content
    // or use the close button if needed.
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

// Helper functions
  void handlePdfView(Uri uri) {
    setState(() {
      isLoading = false;
    });
    PersistentNavBarNavigator.pushNewScreen(
      pageTransitionAnimation: PageTransitionAnimation.fade,
      context,
      screen: PDFViewerCachedFromUrl(
        url: uri.toString(),
        title: 'PDF Document',
      ),
      withNavBar: false,
    );
  }

  Future<NavigationActionPolicy> handleHtmlGame(
      Uri uri, webViewController) async {
    var success = uri.queryParameters['success'] ?? "";
    var tickets = uri.queryParameters['tickets'] ?? "";
    var points = uri.queryParameters['points'] ?? "";
    final currentDate = DateTime.now();
    final formattedCurrentDate =
        DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);

    if (widget.gamePurpose == 'ATTENDANCEHTMLGAME') {
      await Common.setPreferenceString('AttendanceGameData', '');
    } else if (widget.gamePurpose == 'GAME_APPREG') {
      await Common.setPreferenceString('RegistrationGameData', '');
    }

    if (success == '0') {
      await Common.uiMsgstackTable.writeUIMsgStackData(
        UIMsgStackCompanion(
          popupSource: const d.Value("GAME_PERFORMACTION4"),
          performActionMessage: d.Value('${widget.gameB64}~$uri'),
          recordedDateTime: d.Value(formattedCurrentDate),
        ),
        'GAME_PERFORMACTION4',
      );

      if (kDebugMode) {
        debugPrint('${widget.gameB64}~$uri');
      }
      await Common.ticketCompTable.deleteTicketgameCompData(widget.transId);
      safePop(context, rootNavigator: true);
    } else if (success == '1' && points.isNotEmpty) {
      await Common.uiMsgstackTable.writeUIMsgStackData(
        UIMsgStackCompanion(
          popupSource: const d.Value("GAME_PERFORMACTION2"),
          performActionMessage: d.Value('${widget.gameB64}~$uri'),
          recordedDateTime: d.Value(formattedCurrentDate),
        ),
        'GAME_PERFORMACTION2',
      );
      await Common.ticketCompTable.deleteTicketgameCompData(widget.transId);
      safePop(context, rootNavigator: true);
    } else if (success == '1' && tickets.isNotEmpty) {
      context.read<ItemBloc>().add(ItemFetched(
            ITEM_MYOFFERS,
            await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString(),
          ));
      await Common.uiMsgstackTable.writeUIMsgStackData(
        UIMsgStackCompanion(
          popupSource: const d.Value("GAME_PERFORMACTION1"),
          performActionMessage: d.Value('${widget.gameB64}~$uri'),
          recordedDateTime: d.Value(formattedCurrentDate),
        ),
        'GAME_PERFORMACTION1',
      );
      if (kDebugMode) {
        debugPrint(widget.gameB64);
      }
      await Common.ticketCompTable.deleteTicketgameCompData(widget.transId);
      safePop(context, rootNavigator: true);
    } else {
      await Common.uiMsgstackTable.writeUIMsgStackData(
        UIMsgStackCompanion(
          popupSource: const d.Value("GAME_PERFORMACTION3"),
          performActionMessage: d.Value('${widget.gameB64}~$uri'),
          recordedDateTime: d.Value(formattedCurrentDate),
        ),
        'GAME_PERFORMACTION3',
      );
      await Common.ticketCompTable.deleteTicketgameCompData(widget.transId);
      safePop(context, rootNavigator: true);
    }
    GlobalController.isBubblePage = false;
    await Common.setPreferenceString('PlayToWin', "Gamefinished");
    return NavigationActionPolicy.CANCEL;
  }

  void handleMailTo(Uri uri) {
    setState(() {
      isLoading = false;
    });
    final email = uri.path.replaceAll('/', '');
    launch('mailto:$email');
  }

  void handleMemberNoButton(Uri uri, guest, html, webViewController) async {
    if (widget.guest!.isEmpty) {
      String errorMessage = await Common.messageTable.getMessagesByCode('100');

      if (await RXCommon.isInternetConnected() == false) {
        if (!mounted) return;
        PopUpWidgets.iosStylePopup(
            context, await RXP2AppSpecific.getSystemName(), errorMessage);
      }
    } else {
      if (!isNavigated) {
        isNavigated = true;
        FocusManager.instance.primaryFocus?.unfocus();
        webViewController.goBack();
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: memregister(
            w: guest,
            memberpath: html,
            home: true,
          ),
          pageTransitionAnimation: PageTransitionAnimation.fade,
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
      }
    }
  }

  void handlePhoneCall(Uri uri) {
    if (Platform.isIOS) {
      Common.setPreferenceBool("CONTACT", true);
    }
    setState(() {
      isLoading = false;
    });
    final phoneNumber = uri.scheme.toLowerCase() == "tel"
        ? uri.toString().replaceAll('tel:', '')
        : uri.queryParameters['number'];
    launch('tel:$phoneNumber');
    debugPrint("Came Out");
  }

  void handleExternalLink(Uri uri) async {
    String str1 = uri.toString();
    str1 = str1.substring(str1.indexOf("external:") + "external:".length);

    setState(() {
      isLoading = false;
    });
    final Uri uris = Uri.parse(str1);
    if (await canLaunchUrl(uris)) {
      await launchUrl(uris, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Could not launch $uris");
    }
  }

  Future<NavigationActionPolicy> handleHttpLink(
      Uri uri, webViewController) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isLoading = false;
    });

    if (uri.toString().startsWith('intent://')) {
      final fallbackUrlPattern = RegExp(r'S\.browser_fallback_url=([^;|]+)');
      final match = fallbackUrlPattern.firstMatch(uri.toString());

      String fallbackUrl = match?.group(1) ?? '';
      if (fallbackUrl.isNotEmpty) {
        fallbackUrl = Uri.decodeComponent(fallbackUrl);
      }
      if (kDebugMode) {
        debugPrint("Fallback URL: $fallbackUrl");
      }

      if (fallbackUrl.isNotEmpty) {
        final uri = Uri.parse(fallbackUrl);

        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);

          safePop(context, rootNavigator: true);
        } else {
          if (kDebugMode) {
            debugPrint("Cannot launch fallback URL");
          }
        }
      } else {
        if (kDebugMode) {
          debugPrint("Fallback URL not found or empty in the intent URI");
        }
      }
    } else if (uri.host.toLowerCase() == "maps.google.com" && Platform.isIOS) {
      await Common.setPreferenceString('mapstring', uri.toString());
      setState(() {
        isLoading = false;
      });

      final weburl = await Common.getPreferenceString('mapstring');
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => MyWebView(
            locationUrl: weburl,
            title: widget.title!,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
    } else {
      return NavigationActionPolicy.ALLOW;
    }

    String urlData = prefs.getString('urlData') ?? '';

    if (await canLaunchUrl(urlData as Uri)) {
      await launchUrl(uri).then((value) => prefs.remove('urlData'));
    }

    return NavigationActionPolicy.CANCEL;
  }

  void handleAppStoreLink(Uri uri) async {
    setState(() {
      isLoading = false;
    });

    final email = uri.queryParameters['emailid'];
    if (email != null && await canLaunch('mailto:$email')) {
      launch('mailto:$email');
    }
  }

  void handleDisplayHome() async {
    await PersistentNavBarNavigator.pushNewScreen(
      context,
      screen: CustomWidgetExample(
        menuScreenContext: context,
        initIndex: 0,
      ),
      withNavBar: false,
    );
  }

  Future<NavigationActionPolicy> handleNmchtml(Uri uri) async {
    // Don't set preventClickAction = true here yet
    // Only set it after we know validation passed
    setState(() {
      isLoading = true;
    });

    String? nmchtmlData = uri.queryParameters['nmcdata'];
    if (nmchtmlData != null) {
      String decodedNmchtmlData = utf8.decode(base64.decode(nmchtmlData));
      if (kDebugMode) {
        debugPrint(
            "================>JoinSuccess111111${decodedNmchtmlData.toString()}");
      }
      GlobalController.isBubblePage = true;

      Map<String, dynamic> parsedData = jsonDecode(decodedNmchtmlData);

      if (parsedData['NMCData']['F1'] == '0') {
        // Success - NOW set preventClickAction to avoid duplicate submissions
        setState(() {
          preventClickAction = true;
        });

        PatronUserInfo().parseMemberInfo_723(parsedData['NMCData']['F3']);
        CommandCall cmd = CommandCall();
        await cmd.getOnlineAttendance160();
        if (await Common.userInfoTable.isRegistered()) {
          await getValues();
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const BubblePage(profile: true, showCloseButton: false),
              ),
            );
          }
          setState(() {
            isLoading = false;
            preventClickAction = false;
          });

          if (kDebugMode) {
            debugPrint(GlobalController.isBubblePage.toString());
          }
        }
      } else {
        // Error - validation failed, show alert but DON'T block further submissions
        GlobalController.isBubblePage = false;
        String errorMessage = await Common.messageTable
            .getMessagesByCode(parsedData['NMCData']['F1']);
        setState(() {
          isLoading = false;
          preventClickAction = false; // Allow retry
        });
        await _restoreFormInteractivity();
        if (mounted) {
          //RX_TESTING
          PopUpWidgets.iosStylePopup(
            context,
            await RXP2AppSpecific.getSystemName(),
            errorMessage,
          );
        }
      }
    }
    if (Platform.isIOS) {
      return NavigationActionPolicy.ALLOW;
    } else {
      return NavigationActionPolicy.CANCEL;
    }
  }

  void handleCompRedirect(Uri uri) async {
    final uriData = Uri.parse(uri.toString());
    final itemType = uriData.queryParameters['ITEMTYPE'];
    final transId = uriData.queryParameters['TXID'];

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
  }

  void handleMemberYesButton(controller) {
    controller.goBack();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => Commonregister(
          memberpath: memberpath,
          guest: guest,
          w: widget.htmlData!,
        ),
      ),
    );
  }

  void handleEmailButton(Uri uri) async {
    setState(() {
      isLoading = false;
    });

    final email = uri.queryParameters['emailid'];
    if (email != null) {
      final emailUri = Uri(
        scheme: 'mailto',
        path: email,
      );

      try {
        if (await launchUrl(emailUri, mode: LaunchMode.externalApplication)) {
          if (kDebugMode) {
            debugPrint('Launching email client');
          }
        } else {
          if (kDebugMode) {
            debugPrint('Could not find an email app installed!');
          }
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Error launching email client: $e');
        }
      }
    } else {
      if (kDebugMode) {
        debugPrint('No email found in URI');
      }
    }
  }

  void handlePatronAuthClose(controller) {
    controller.goBack();
    safePop(context, rootNavigator: true);
  }

  Future<NavigationActionPolicy> handleTxid(Uri uri) async {
    String? txid = uri.queryParameters['TXID'] ?? "";
    String? txdid = uri.queryParameters['TXDID'] ?? "";
    String? getURI = uri.query.toString();
    String isLogout = await Common.userInfoTable.getLoggedInStatus();
    if (kDebugMode) {
      debugPrint("claim URL=======>${uri.toString()}");
      debugPrint("claim URL=======>$getURI");
    }
    String errorMessage = await Common.messageTable.getMessagesByCode('100');

    if (await RXCommon.isInternetConnected() == false) {
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        errorMessage,
      );
    } else {
      bool isMember =
          await Common.userInfoTable.isMemberRegistered() == '1' ? true : false;
      if (await Common.userInfoTable.isRegistered() &&
          uri
              .toString()
              .startsWith('buttontap://actionbutton/PAYWITHPOINTS?') &&
          isMember == false) {
        String errorMessage =
            await Common.messageTable.getMessagesByCode('116');
        PopUpWidgets.iosStylePopup(
          context,
          await RXP2AppSpecific.getSystemName(),
          errorMessage,
        );
        return NavigationActionPolicy.CANCEL;
      }

      if (widget.itemType == 'PROMOTION' || widget.itemType == 'EVENT') {
        if (await Common.userInfoTable.isRegistered()) {
          if (await Common.userInfoTable.isRegistered()) {
            String res = await Common.userInfoTable.getLoggedInStatus();
            String isLogIn = res;
            if (isLogIn == '0') {
              CustomWidgetExample.updateIndex(0);
              userLogin(context, close: () {
                CustomWidgetExample.updateIndex(0);
                Navigator.of(context, rootNavigator: true).pop();
              });
            } else {
              if (!context.mounted) {
                return NavigationActionPolicy.CANCEL;
              }
              PopUpWidgets.showonlyLoadingDialog(context);
              CommandCall cmd = CommandCall();

              // Perform your asynchronous operation, e.g., making a network request
              final result =
                  await cmd.getClickItem202("PROMOTION", txid, txdid, getURI);

              if (!context.mounted) {
                return NavigationActionPolicy.CANCEL;
              }
              Navigator.of(context, rootNavigator: true).pop();

              if (result['errorCode'] == '0' &&
                  result['serverResult'] == true) {
                String modifiedString =
                    result['responseData'].replaceAll("|", "");
                if (kDebugMode) {
                  print(modifiedString);
                }
                var uuid = const Uuid();
                final currentDate = DateTime.now();
                final formattedCurrentDate =
                    DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
                // Generate a random UUID
                String randomUUID = uuid.v4();
                await Common.uiMsgstackTable.writeUIMsgStackData(
                    UIMsgStackCompanion(
                        popupSource: d.Value("PERFORMACTION_$randomUUID"),
                        performActionMessage: const d.Value(
                            "Your offer was claimed successfully"),
                        performActionImageURL: d.Value(widget.previewImagePath),
                        itemTitle: d.Value(widget.title),
                        recordedDateTime: d.Value(formattedCurrentDate)),
                    'PERFORMACTION');
                return NavigationActionPolicy.CANCEL;
              } else if (result['responseData'] == '' &&
                  result['serverResult'] == false) {
                if (!context.mounted) {
                  return NavigationActionPolicy.CANCEL;
                }
                RXP2AppSpecific.handleSignIn(
                    result['errorCode'],
                    result['responseData'],
                    result['serverResult'].toString(),
                    context);
              } else if (result['responseData'].isNotEmpty &&
                  result['serverResult'] == false) {
                if (!context.mounted) {
                  return NavigationActionPolicy.CANCEL;
                }
                RXP2AppSpecific.handleSignIn(
                    result['errorCode'],
                    result['responseData'],
                    result['serverResult'].toString(),
                    context);
              }

              return NavigationActionPolicy.CANCEL;
            }
          } else {
            // openLoadingDialog(context);
            // await RXP2AppSpecific
            //     .downloadRegistrationHTML(context);
            // Navigator.of(context, rootNavigator: true)
            //     .pop();
            redirectToRegisterPage(context);
            if (!context.mounted) {
              return NavigationActionPolicy.CANCEL;
            }
          }
        } else {
          if (await Common.userInfoTable.isRegistered()) {
            if (isLogout == "1") {
              String? getURI = uri.query.toString() ?? "";
              print("claim URL=======>${uri.toString()}");
              print("claim URL=======>$getURI");
              if (!context.mounted) {
                return NavigationActionPolicy.CANCEL;
              }
              PopUpWidgets.showonlyLoadingDialog(context);
              CommandCall cmd = CommandCall();

              // Perform your asynchronous operation, e.g., making a network request
              final result = await cmd.getClickItem208(
                  widget.itemType, txid, txdid, getURI);

              if (!context.mounted) {
                return NavigationActionPolicy.CANCEL;
              }
              Navigator.of(context, rootNavigator: true).pop();

              if (result['errorCode'] == '0' &&
                  result['serverResult'] == true) {
                String modifiedString = result['responseData'];
                var ticketuuid = const Uuid();
                final currentDate = DateTime.now();
                final formattedCurrentDate =
                    DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
                // Generate a random UUID
                String randommUUID = ticketuuid.v4();
                await Common.uiMsgstackTable.writeUIMsgStackData(
                    UIMsgStackCompanion(
                        popupSource: d.Value("PERFORMACTION_$randommUUID"),
                        performActionMessage: d.Value(modifiedString),
                        performActionImageURL: d.Value(widget.previewImagePath),
                        itemTitle: d.Value(widget.title),
                        recordedDateTime: d.Value(formattedCurrentDate)),
                    'PERFORMACTION_$randommUUID');
                if (!context.mounted) {
                  return NavigationActionPolicy.CANCEL;
                }
                // PopUpWidgets.ticketSuccess(
                //   context,
                //   content: modifiedString,
                //   imgUrl: widget.previewImagePath,
                //   title: widget.title,
                //   ok: () {
                //     if (modifiedString == 'points') {
                //       PersistentNavBarNavigator
                //           .pushNewScreen(
                //         context,
                //         screen: CustomWidgetExample(
                //           menuScreenContext: context,
                //           initIndex: 1,
                //         ),
                //         pageTransitionAnimation:
                //             PageTransitionAnimation
                //                 .cupertino,
                //       );
                //     } else if (modifiedString
                //             .toString() ==
                //         'TICKETS') {
                //       PersistentNavBarNavigator
                //           .pushNewScreen(
                //         context,
                //         screen: CustomWidgetExample(
                //           menuScreenContext: context,
                //           initIndex: 2,
                //         ),
                //         pageTransitionAnimation:
                //             PageTransitionAnimation
                //                 .cupertino,
                //       );
                //     }
                //   },
                // );
                return NavigationActionPolicy.CANCEL;
              } else if (result['responseData'] == '' &&
                  result['serverResult'] == false) {
                if (!context.mounted) {
                  return NavigationActionPolicy.CANCEL;
                }
                RXP2AppSpecific.handleSignIn(
                    result['errorCode'],
                    result['responseData'],
                    result['serverResult'].toString(),
                    context);
                return NavigationActionPolicy.CANCEL;
              }
            } else {
              CustomWidgetExample.updateIndex(0);
              userLogin(context, close: () {
                CustomWidgetExample.updateIndex(0);
                Navigator.of(context, rootNavigator: true).pop();
              });
            }
          } else {
            if (!context.mounted) {
              return NavigationActionPolicy.CANCEL;
            }
            // openLoadingDialog(context);
            // await RXP2AppSpecific
            //     .downloadRegistrationHTML(context);
            // Navigator.of(context, rootNavigator: true)
            //     .pop();
            redirectToRegisterPage(context);
            if (!context.mounted) {
              return NavigationActionPolicy.CANCEL;
            }
          }
        }
      } else {
        if (await Common.userInfoTable.isRegistered()) {
          if (isLogout == '1') {
            String? getURI = uri.query.toString();
            if (kDebugMode) {
              debugPrint("claim URL=======>${uri.toString()}");

              debugPrint("claim URL=======>$getURI");
            }
            if (!context.mounted) {
              return NavigationActionPolicy.CANCEL;
            }
            PopUpWidgets.showonlyLoadingDialog(context);
            CommandCall cmd = CommandCall();

            final result =
                await cmd.getClickItem208(widget.itemType, txid, txdid, getURI);

            if (!context.mounted) {
              return NavigationActionPolicy.CANCEL;
            }
            Navigator.of(context, rootNavigator: true).pop();

            if (result['errorCode'] == '0' && result['serverResult'] == true) {
              String modifiedString = result['responseData'];
              var ticketuuid = const Uuid();
              final currentDate = DateTime.now();
              final formattedCurrentDate =
                  DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
              String randommUUID = ticketuuid.v4();
              await Common.uiMsgstackTable.writeUIMsgStackData(
                UIMsgStackCompanion(
                  popupSource: d.Value("PERFORMACTION_$randommUUID"),
                  performActionMessage: d.Value(modifiedString),
                  performActionImageURL: d.Value(widget.previewImagePath),
                  itemTitle: d.Value(widget.title),
                  recordedDateTime: d.Value(formattedCurrentDate),
                ),
                'PERFORMACTION_$randommUUID',
              );
              if (!context.mounted) {
                return NavigationActionPolicy.CANCEL;
              }
              if (!context.mounted) {
                return NavigationActionPolicy.CANCEL;
              }
              PopUpWidgets.ticketSuccess(
                context,
                content: modifiedString,
                imgUrl: widget.previewImagePath,
                title: widget.title,
                ok: () {
                  if (modifiedString == 'points') {
                    PersistentNavBarNavigator.pushNewScreen(
                      context,
                      screen: CustomWidgetExample(
                        menuScreenContext: context,
                        initIndex: 1,
                      ),
                      pageTransitionAnimation:
                          PageTransitionAnimation.cupertino,
                    );
                  } else if (modifiedString.toString() == 'TICKETS') {
                    PersistentNavBarNavigator.pushNewScreen(
                      context,
                      screen: CustomWidgetExample(
                        menuScreenContext: context,
                        initIndex: 2,
                      ),
                      pageTransitionAnimation:
                          PageTransitionAnimation.cupertino,
                    );
                  }
                },
              );
              return NavigationActionPolicy.CANCEL;
            } else if (result['responseData'] == '' &&
                result['serverResult'] == false) {
              if (!context.mounted) {
                return NavigationActionPolicy.CANCEL;
              }
              RXP2AppSpecific.handleSignIn(
                result['errorCode'],
                result['responseData'],
                result['serverResult'].toString(),
                context,
              );
              return NavigationActionPolicy.CANCEL;
            }
          } else {
            CustomWidgetExample.updateIndex(0);
            userLogin(context, close: () {
              CustomWidgetExample.updateIndex(0);
              Navigator.of(context, rootNavigator: true).pop();
            });
          }
        } else {
          if (!context.mounted) {
            return NavigationActionPolicy.CANCEL;
          }
          redirectToRegisterPage(
            context,
          );
        }
      }

      return NavigationActionPolicy.CANCEL;
    }
    return NavigationActionPolicy.CANCEL;
  }

  Future<NavigationActionPolicy> handlePayment(Uri uri, controller) async {
    if (await RXCommon.isInternetConnected()) {
      _isPaymentProcessed = false;
    }
    if (_isPaymentProcessed) {
      return NavigationActionPolicy.CANCEL;
    }
    try {
      _isPaymentProcessed = true;
      String? data = uri.queryParameters['Data'] ?? "";
      debugPrint("DATAFORGOOGLEPAY======>$data");

      String absoluteUrl = uri.toString();
      String payData = '';

      if (absoluteUrl.isNotEmpty) {
        // String data = RXP2AppSpecific.getQueryStringValue(absoluteUrl, "Data");

        if (data.isNotEmpty) {
          payData = Common.decodeBase64String(data);
        }
      }

      String compSummary = '';
      String compSummaryData = '';

      if (payData.isNotEmpty) {
        compType = RXP2AppSpecific.getQueryStringValue(payData, "compType");
        compSummary =
            RXP2AppSpecific.getQueryStringValue1(payData, "compSummary");
        compTotalAmount =
            RXP2AppSpecific.getQueryStringValue(payData, "totalAmt");

        if (compSummary.isNotEmpty) {
          compSummaryData = Common.decodeBase64String(compSummary);
        }
      }

      if (compTotalAmount.isNotEmpty && compSummary.isNotEmpty) {
        Map<String, dynamic> resData = jsonDecode(compSummaryData);
        List<dynamic> compSummaryDataList = resData['CompSummary'];
        _paymentItems.clear();
        if (compSummaryDataList.isNotEmpty) {
          for (int i = 0; i < compSummaryDataList.length; i++) {
            Map<String, dynamic> dict = compSummaryDataList[i];

            String summaryItemName = dict['Name'];
            String summaryItemAmount = dict['Amt'];

            double summaryAmount = double.parse(summaryItemAmount);

            _paymentItems.add(PaymentItem(
              label: summaryItemName,
              amount: summaryAmount.toString(),
              status: PaymentItemStatus.final_price,
            ));
          }
        }

        _paymentItems.add(PaymentItem(
          label: compType,
          amount: compTotalAmount,
          status: PaymentItemStatus.final_price,
        ));
      }

      if (Platform.isIOS) {
        final result = await _payClient.showPaymentSelector(
            PayProvider.apple_pay, _paymentItems);
        onApplePayResult(result);
        String token = result['token'];
        Map<String, dynamic> paymentMethod = result['paymentMethod'];
        String transactionIdentifier = result['transactionIdentifier'];
        Map<String, dynamic> requestItemData = {
          "paymentData": token.toString(),
          "paymentMethod": paymentMethod.toString(),
          "transactionIdentifier": transactionIdentifier.toString()
        };
        debugPrint(
            "iOSpaymentMethod=========================>${paymentMethod.toString()}");
        debugPrint(
            "iOStransactionIdentifier=================>${transactionIdentifier.toString()}");
        debugPrint(
            "iOSrequestItemData=======================>${requestItemData.toString()}");
        String paymentrequestItemData = jsonEncode(requestItemData);
        String base64Token =
            Common.encodeBase64String(paymentrequestItemData.toString());
        await controller.evaluateJavascript(
            source: "ApplePaymentJS('$base64Token')");
        debugPrint(
            "iOStokendata=========================>${base64Token.toString()}");
        debugPrint('ApplePayResult=========================>$result');
      } else if (Platform.isAndroid) {
        final result = await _payClient.showPaymentSelector(
            PayProvider.google_pay, _paymentItems);
        onGooglePayResult(result);

        Map<String, dynamic> paymentMethodData = result['paymentMethodData'];
        Map<String, dynamic> tokenizationData =
            paymentMethodData['tokenizationData'];
        String token = tokenizationData['token'];
        String base64Token = Common.encodeBase64String(token);
        await controller.evaluateJavascript(
            source: "GooglePaymentJS('$base64Token')");
        debugPrint(
            "tokendata=========================>${base64Token.toString()}");
        debugPrint('onGooglePayResult=========================>$result');
      }
    } catch (error) {
      _isPaymentProcessed = false;
      if (kDebugMode) {
        debugPrint("RXPAYERROR==========>${error.toString()}");
      }
    }
    return NavigationActionPolicy.CANCEL;
  }

  void handlePaymentResponse(Uri uri) async {
    debugPrint("DATAFORGOOGLEPAY======>${uri.toString()}");
    var success = uri.queryParameters['success'] ?? "";
    var message = uri.queryParameters['message'] ?? "";
    var ticketData = uri.queryParameters['ticketData'] ?? "";
    debugPrint("ticketData======>${ticketData.toString()}");
    if (success == '0') {
      final systemname = await RXP2AppSpecific.getSystemName();
      if (!mounted) return;
      PopUpWidgets.iosStylePopup(
        context,
        systemname,
        message,
        ok: () async {
          // Pop with rootNavigator to properly close nested screens
          GlobalController.isBubblePage = false;
          safePop(context, rootNavigator: true);
        },
      );
    } else {
      // String modifiedString = "TICKETS";
      var ticketuuid = const Uuid();
      final currentDate = DateTime.now();
      final formattedCurrentDate =
          DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
      String randommUUID = ticketuuid.v4();
      Common.uiMsgstackTable.writeUIMsgStackData(
        UIMsgStackCompanion(
          popupSource: d.Value("PERFORMACTION_$randommUUID"),
          performActionMessage: d.Value(message),
          performActionImageURL: d.Value(widget.previewImagePath),
          itemTitle: d.Value(widget.title),
          recordedDateTime: d.Value(formattedCurrentDate),
        ),
        'PERFORMACTION_$randommUUID',
      );
    }
  }

  void handleMobileNumAuth(controller) {
    controller.goBack();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => Commonregister(
          memberpath: phone,
          guest: guest,
          w: widget.htmlData!,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
  }

  void handleEmailAuth(controller) {
    controller.goBack();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => Commonregister(
          memberpath: mail,
          guest: guest,
          w: widget.htmlData!,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
  }

  Future<NavigationActionPolicy> handleGoogleAuth(controller) async {
    final prefs = await SharedPreferences.getInstance();
    controller.goBack();
    if (!context.mounted) {
      return NavigationActionPolicy.ALLOW;
    }
    User? user = await Authentication.signInWithGoogle(context: context);
    final GoogleSignIn googleSignIn = GoogleSignIn();

    final GoogleSignInAccount? googleSignInAccount =
        await googleSignIn.signIn();

    if (googleSignInAccount != null) {
      final GoogleSignInAuthentication googleSignInAuthentication =
          await googleSignInAccount.authentication;

      if (user != null) {
        http.Response response = await http.get(
          Uri.parse(
              'https://www.googleapis.com/oauth2/v3/userinfo?access_token=${googleSignInAuthentication.accessToken}'),
        );

        if (response.statusCode == 200) {
          Map<String, dynamic> userData = jsonDecode(response.body);

          Map<String, dynamic> registerRequestData = {};

          registerRequestData['purpose'] = PATRON_SIGNIN_PURPOSE;
          registerRequestData['appSystemID'] = Constant.systemID;
          registerRequestData['appSpecificVersion'] =
              await RXP2AppSpecific.getAppSpecificVersion();
          registerRequestData['appSpecificBuild'] =
              await RXP2AppSpecific.getAppSpecificBuild();
          registerRequestData['deviceType'] = 'RXMEMBER';
          registerRequestData['skinType'] = await RXP2AppSpecific.getSkinType();
          registerRequestData['signInProvider'] = "GOOGLE";

          registerRequestData['emailid'] = userData['email'];
          registerRequestData['firstname'] = userData['given_name'];
          registerRequestData['lastname'] = userData['family_name'];
          registerRequestData['photoURL'] = user.photoURL;
          registerRequestData['firebaseUUID'] = user.uid;
          await prefs.setString('email', userData['email'].toString());
          await prefs.setString('firstName', userData['given_name'].toString());
          await prefs.setString('lastName', userData['family_name'].toString());

          PopUpWidgets.showonlyLoadingDialog(context);
          CommandCall cmd = CommandCall();

          final result = await cmd.get871requestdata(registerRequestData);

          safePop(context, rootNavigator: true);
          if (result['errorCode'] == '0' && result['serverResult'] == true) {
            if (await Common.userInfoTable.isRegistered()) {
              if (!context.mounted) {
                return NavigationActionPolicy.ALLOW;
              }
              GlobalController.isBubblePage = true;
              PersistentNavBarNavigator.pushNewScreen(
                context,
                screen: const BubblePage(profile: true, showCloseButton: false),
                pageTransitionAnimation: PageTransitionAnimation.cupertino,
              );
              setState(() {
                isSigningIn = false;
              });
            }
          } else if (result['responseData'] == '' &&
              result['serverResult'] == false) {
            if (!context.mounted) {
              return NavigationActionPolicy.ALLOW;
            }
            RXP2AppSpecific.handleSignIn(
              result['errorCode'],
              result['responseData'],
              result['serverResult'].toString(),
              context,
            );
          } else if (result['responseData'].isNotEmpty &&
              result['serverResult'] == false) {
            if (!context.mounted) {
              return NavigationActionPolicy.ALLOW;
            }
            RXP2AppSpecific.handleSignIn(
              result['errorCode'],
              result['responseData'],
              result['serverResult'].toString(),
              context,
            );
          }
        }
      }

      return NavigationActionPolicy.ALLOW;
    }
    return NavigationActionPolicy.ALLOW;
  }

  Future<NavigationActionPolicy> handleAppleAuth(controller) async {
    controller.goBack();

    UserCredential? userCredential = await _signInWithApple();
    if (userCredential != null) {
      Map<String, dynamic> registerRequestData = {};
      registerRequestData['purpose'] = PATRON_SIGNIN_PURPOSE;
      registerRequestData['appSystemID'] = Constant.systemID;
      registerRequestData['patronType'] = "APPLE";
      registerRequestData['appSpecificVersion'] =
          await RXP2AppSpecific.getAppSpecificVersion();
      registerRequestData['appSpecificBuild'] =
          await RXP2AppSpecific.getAppSpecificBuild();
      registerRequestData['deviceType'] = 'RXMEMBER';
      registerRequestData['skinType'] = await RXP2AppSpecific.getSkinType();

      PopUpWidgets.showonlyLoadingDialog(context);
      CommandCall cmd = CommandCall();

      final result = await cmd.get871requestdata(registerRequestData);

      safePop(context, rootNavigator: true);

      if (result['errorCode'] == '0' && result['serverResult'] == true) {
        if (await Common.userInfoTable.isRegistered()) {
          if (!context.mounted) {
            return NavigationActionPolicy.ALLOW;
          }
          GlobalController.isBubblePage = true;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: const BubblePage(profile: true, showCloseButton: false),
            withNavBar: false,
            pageTransitionAnimation: PageTransitionAnimation.cupertino,
          );
          setState(() {
            isSigningIn = false;
          });
        }
      } else if (result['responseData'] == '' &&
          result['serverResult'] == false) {
        if (!context.mounted) {
          return NavigationActionPolicy.ALLOW;
        }
        RXP2AppSpecific.handleSignIn(
          result['errorCode'],
          result['responseData'],
          result['serverResult'].toString(),
          context,
        );
      } else if (result['responseData'].isNotEmpty &&
          result['serverResult'] == false) {
        if (!context.mounted) {
          return NavigationActionPolicy.ALLOW;
        }
        RXP2AppSpecific.handleSignIn(
          result['errorCode'],
          result['responseData'],
          result['serverResult'].toString(),
          context,
        );
      } else {
        if (!context.mounted) {
          return NavigationActionPolicy.ALLOW;
        }
        RXP2AppSpecific.handleSignIn(
          result['errorCode'],
          result['responseData'],
          result['serverResult'].toString(),
          context,
        );
      }

      return NavigationActionPolicy.ALLOW;
    }

    return NavigationActionPolicy.ALLOW;
  }

  Future<NavigationActionPolicy> handleFBAuth(controller) async {
    controller.goBack();

    setState(() {
      isSigningIn = true;
    });

    UserCredential? userCredential = await signInWithFacebook();

    setState(() {
      isSigningIn = false;
    });

    if (userCredential != null) {
      if (!context.mounted) {
        return NavigationActionPolicy.ALLOW;
      }
      GlobalController.isBubblePage = true;
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: const BubblePage(profile: true, showCloseButton: false),
        withNavBar: false,
        pageTransitionAnimation: PageTransitionAnimation.cupertino,
      );
    }

    return NavigationActionPolicy.ALLOW;
  }

  Future<UserCredential?> signInWithFacebook() async {
    return null;

    // final LoginResult result = await FacebookAuth.instance.login();
    // if (result.status == LoginStatus.success) {
    //   // Create a credential from the access token
    //   final OAuthCredential credential =
    //       FacebookAuthProvider.credential(result.accessToken!.token);
    //   // Once signed in, return the UserCredential
    //   final userData = await FacebookAuth.instance.getUserData();

    //   setState(() {
    //     _userObj = userData;
    //   });
    //   return await FirebaseAuth.instance.signInWithCredential(credential);
    // }
    // return null;
  }

  Future<UserCredential?> _signInWithApple() async {
    try {
      final appleIdCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final oAuthProvider = OAuthProvider('apple.com');
      final credential = oAuthProvider.credential(
        idToken: appleIdCredential.identityToken,
        accessToken: appleIdCredential.authorizationCode,
      );

      var userId = appleIdCredential.userIdentifier;
      var userID = await FlutterKeychain.get(key: 'RXMEMBER_APPLE_$userId');
      // ignore: avoid_print

      if (userID == null) {
        await FlutterKeychain.put(
          key: 'RXMEMBER_APPLE_$userId',
          value: userId.toString(),
        );
        // ignore: avoid_print
        debugPrint('KeyChain Data-----$userId----------------------');
      } else {
        // ignore: avoid_print
        debugPrint('KeyChain Data----------$userID----------------------');
      }

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } on PlatformException catch (error) {
      // ignore: avoid_print
      debugPrint(error.toString());
      return null;
    } on Exception catch (error) {
      // ignore: avoid_print
      debugPrint(error.toString());
      return null;
    }
  }

  void applyOpacityToContent() async {
    await webViewController?.evaluateJavascript(source: """
      var style = document.createElement('style');
      style.innerHTML = 'body { background-color: transparent; }';
      document.head.appendChild(style);
    """);
  }

  void onGooglePayResult(paymentResult) {
    debugPrint(paymentResult.toString());
    _isPaymentProcessed = false;
  }

  void onApplePayResult(paymentResult) {
    debugPrint(paymentResult.toString());
    _isPaymentProcessed = false;
  }
}
