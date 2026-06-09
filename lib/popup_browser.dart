import 'package:kbbc/app_imports.dart';
import 'package:drift/drift.dart' as d;
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';
import '../app/constant/deviceappfeatures.dart';
import '../app/constant/strings.dart';
import '../common/webview_error_helper.dart';
import '../app/presentation/common/pages/pdfviewer.dart';
import '../bubble/selet_bubble.dart';
import '../command_call.dart';
import '../custom-widget-tabs.widget.dart';
import '../registerpage/commonregister.dart';
import '../registerpage/utils/authentication.dart';

// import 'package:url_launcher/url_launcher.dart';
// ignore: must_be_immutable
class PopUpBrowserViewWidget extends StatefulWidget {
  //final  String dirPath;
  final String htmlData;
  final String title;
  final bool hideStatus;
  final bool home;
  final String previewImagePath;
  final String transId;
  final String itemType;
  final String? updateInfoString;

  const PopUpBrowserViewWidget({
    super.key,
    required this.htmlData,
    required this.title,
    required this.hideStatus,
    this.home = false,
    this.previewImagePath = "",
    this.transId = '',
    this.itemType = '',
    this.updateInfoString = '',
  });

  @override
  PopUpBrowserViewWidgetStete createState() => PopUpBrowserViewWidgetStete();
}

// ignore: duplicate_ignore
class PopUpBrowserViewWidgetStete extends State<PopUpBrowserViewWidget> {
  String? memberpath;
  String? phone;
  String? mail;
  String? guest;

  InAppWebViewController? webViewController;

  bool isSigningIn = false;
  String? url;
  bool hideNavBar = false;
  bool isLoaded = false;
  final bool isLoggedIn = false;
  bool isLoading = true;

  //bool isCommandLoading = false;
  final Map userObj = {};
  late PersistentTabController controller;
  bool share = false;

  @override
  void initState() {
    //  setInit();
    super.initState();
    controller = PersistentTabController();
    hideNavBar = widget.hideStatus;
    getRegistrationFilesData();
    getShareLink();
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
    // Reset isBubblePage when popup browser is disposed to prevent incorrect navigation
    GlobalController.isBubblePage = false;
    super.dispose();
  }

  Future<void> getRegistrationFilesData() async {
    String dirPath = await RXP2AppSpecific.getdirPath();

    File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
    File pageJsFile = File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');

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
    }

    String jsContent = '';
    if (pageJsFile.existsSync()) {
      jsContent = await pageJsFile.readAsString();
    }

    String pageMemberContent = '';
    if (pageMemberFile.existsSync()) {
      pageMemberContent = await pageMemberFile.readAsString();
    }

    String pageMobileContent = '';
    if (pageMobileFile.existsSync()) {
      pageMobileContent = await pageMobileFile.readAsString();
    }

    String pageEmailContent = '';
    if (pageEmailFile.existsSync()) {
      pageEmailContent = await pageEmailFile.readAsString();
    }

    String pageGuestContent = '';
    if (pageGuestFile.existsSync()) {
      pageGuestContent = await pageGuestFile.readAsString();
    }

    final memberPageContent = cssContent + jsContent + pageMemberContent;
    final mobilePageContent = cssContent + jsContent + pageMobileContent;
    final emailPageContent = cssContent + jsContent + pageEmailContent;
    final guestPageContent = cssContent + jsContent + pageGuestContent;

    setState(() {
      memberpath = memberPageContent;
      phone = mobilePageContent;
      mail = emailPageContent;
      guest = guestPageContent;
    });
  }

  @override
  Widget build(BuildContext context) {
    RXP2AppSpecific.browserViewContext = context;
    RXP2AppSpecific.browserViewItemtype = widget.itemType;
    return PopScope(
      canPop: Platform.isIOS, // allow pop only on iOS
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !Platform.isIOS) {
          // Android: pop manually
          safePop(context);
        }
      },
      child: Container(
        color: AppColors.background,
        child: Stack(
          children: [
            BaseScaffold(
              resizeToAvoidBottomInset: true,
              backgroundColor: Colors.transparent,
              body: Column(
                children: [
                  Expanded(
                    child: Stack(children: [
                      InAppWebView(
                          initialData:
                              InAppWebViewInitialData(data: widget.htmlData),
                          initialSettings: InAppWebViewSettings(
                              useHybridComposition: true,
                              disableDefaultErrorPage: false,
                              useOnLoadResource: true,
                              mediaPlaybackRequiresUserGesture: false,
                              useShouldOverrideUrlLoading: true,
                              transparentBackground: true),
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
                            // Set isLoading to true when WebView starts loading
                            setState(() {
                              isLoading = true;
                            });
                          },
                          onLoadStop: (controller, url) async {
                            setState(() {
                              isLoading = false;
                            });
                            if (!isLoaded) {
                              applyOpacityToContent();
                              setState(() {
                                isLoaded = true;
                              });
                            }

                            await controller.evaluateJavascript(
                              source:
                                  "Update_Info('${widget.updateInfoString}')",
                            );
                          },
                          onReceivedError: (controller, request, error) async {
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
                          onWebContentProcessDidTerminate: (controller) async {
                            // Handle web content process termination (crash)
                            debugPrint(
                                '=== PopupBrowser WebContent Process Terminated ===');

                            if (!mounted || webViewController == null) {
                              return;
                            }

                            String errorCode1204 = await Common.messageTable
                                .getMessagesByCode('1204');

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
                          shouldOverrideUrlLoading:
                              (controller, navigationAction) async {
                            final uri = navigationAction.request.url!;
                            if (Platform.isAndroid &&
                                uri.toString().endsWith('.pdf')) {
                              setState(() {
                                isLoading = false;
                              });
                              PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: PDFViewerCachedFromUrl(
                                  url: uri.toString(),
                                  title: widget.title,
                                ),
                                withNavBar: false,
                              );
                              return NavigationActionPolicy.CANCEL;
                            } else if (uri.scheme.toLowerCase() == "mailto") {
                              setState(() {
                                isLoading = false;
                              });
                              final email = uri.path
                                  .replaceAll('/', ''); // Extract email address
                              launch('mailto:$email');
                              return NavigationActionPolicy.CANCEL;
                            } else if (uri.scheme.toLowerCase() == "tel") {
                              setState(() {
                                isLoading = false;
                              });
                              final phoneNumber = uri.toString().replaceAll(
                                  'tel:', ''); // Extract phone number
                              launch('tel:$phoneNumber');
                              return NavigationActionPolicy.CANCEL;
                            } else if (uri.toString().contains("itms-apps")) {
                              setState(() {
                                isLoading =
                                    false; // Set loading to false after the function completes
                              });
                              return NavigationActionPolicy.ALLOW;
                            } else if (uri.toString().contains("external:")) {
                              String str1 = uri.toString();
                              str1 = str1.substring(str1.indexOf("external:") +
                                  "external:".length);

                              setState(() {
                                isLoading = false;
                              });

                              if (str1.isNotEmpty &&
                                  await canLaunchUrl(str1 as Uri)) {
                                await launchUrl(str1 as Uri);
                              }

                              return NavigationActionPolicy.CANCEL;
                            } else if (uri.toString().contains("http") ||
                                uri.toString().contains("https")) {
                              String str1 = uri.toString();
                              setState(() {
                                isLoading = false;
                              });

                              if (str1.isNotEmpty &&
                                  await canLaunchUrl(str1 as Uri)) {
                                await launchUrl(str1 as Uri);
                              }

                              return NavigationActionPolicy.CANCEL;
                            } else if (uri
                                    .toString()
                                    .contains("itunes.apple.com") ||
                                uri.toString().contains("apps.apple.com") ||
                                uri.toString().contains("play.google.com") ||
                                uri.toString().contains("play.app.goo.gl") ||
                                uri.toString().contains("google.co.in/maps/") ||
                                uri.toString().contains("google.com/maps/") ||
                                uri.toString().contains("google.co.au/maps/")) {
                              setState(() {
                                isLoading =
                                    false; // Set loading to false after the function completes
                              });
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri);
                              }
                              return NavigationActionPolicy.CANCEL;
                            }
                            /* else if (uri.scheme.toLowerCase() == "http" ||
                          uri.scheme.toLowerCase() == "https") {
                        final cleanedUrl =
                            uri.toString().replaceFirst("http://#", "");

                        setState(() {
                          isLoading = false;
                        });

                        if (cleanedUrl.startsWith("http://") ||
                            cleanedUrl.startsWith("https://")) {
                          // PersistentNavBarNavigator.pushNewScreen(
                          //   context,
                          //   screen: WebView(
                          //       gameB64: '',
                          //       gamePurpose: '',
                          //       clickevent: '',
                          //       input: '',
                          //       title: '',
                          //       itemType: '',
                          //       transId: ''),
                          //   withNavBar: false,
                          // );
                          // PersistentNavBarNavigator.pushNewScreen(
                          //   context,
                          //   screen: WebView(
                          //     clickevent: cleanedUrl,
                          //     input: widget.updateInfoString ?? '',
                          //     title: widget.title,
                          //     itemType: widget.itemType,
                          //     transId: widget.transId,
                          //     gameB64: "",
                          //     gamePurpose: "",
                          //   ),
                          //   withNavBar: false,
                          // );
                        }
                        // Cancel the navigation action
                        return NavigationActionPolicy.CANCEL;
                      }*/
                            else if (uri.toString().toLowerCase().contains(
                                "buttontap://actionbutton/appbrowser")) {
                              String appBrowser =
                                  "buttontap://actionbutton/appbrowser?";
                              String extUrl = uri.toString().toLowerCase();
                              extUrl = extUrl.substring(
                                  extUrl.indexOf(appBrowser) +
                                      appBrowser.length);

                              setState(() {
                                isLoading =
                                    false; // Set loading to false after the function completes
                              });

                              if (extUrl.isNotEmpty &&
                                  await canLaunchUrl(extUrl as Uri)) {
                                await launchUrl(extUrl as Uri,
                                    mode: LaunchMode.inAppBrowserView);
                              }

                              return NavigationActionPolicy.CANCEL;
                            } else if (uri
                                .toString()
                                .toLowerCase()
                                .contains("buttontap://actionbutton/callme")) {
                              // [NGBrowserViewController callMeButton:l_absoluteUrl];
                              setState(() {
                                isLoading =
                                    false; // Set loading to false after the function completes
                              });

                              String phno = uri.queryParameters['number'] ?? '';

                              if (await canLaunchUrl('tel:$phno' as Uri)) {
                                launch('tel:$phno');
                              }

                              return NavigationActionPolicy.CANCEL;
                            } else if (uri
                                .toString()
                                .toLowerCase()
                                .contains("buttontap://actionbutton/sms")) {
                              setState(() {
                                isLoading = false;
                              });

                              // String number = uri.queryParameters['no'] ?? '';
                              // String text = uri.queryParameters['text'] ?? '';

                              // if (await canLaunchUrl('tel:$phno' as Uri)) {
                              //   launch('tel:$phno');
                              // }

                              return NavigationActionPolicy.CANCEL;
                            } else if (uri
                                .toString()
                                .toLowerCase()
                                .contains("buttontap://actionbutton/email")) {
                              setState(() {
                                isLoading =
                                    false; // Set loading to false after the function completes
                              });

                              String email =
                                  uri.queryParameters['emailid'] ?? '';

                              if (email.isNotEmpty &&
                                  await canLaunchUrl('mailto:$email' as Uri)) {
                                launch('mailto:$email');
                              }

                              return NavigationActionPolicy.CANCEL;
                            } else if (uri.toString().toLowerCase().contains(
                                "buttontap://actionbutton/locationmap")) {
                              setState(() {
                                isLoading =
                                    false; // Set loading to false after the function completes
                              });

                              String geoTagLatitude =
                                  uri.queryParameters['GeoTagLatitude'] ?? '';
                              String geoTagLongitude =
                                  uri.queryParameters['GeoTagLongitude'] ?? '';

                              String mapURL =
                                  "https://maps.google.com/maps?daddr=$geoTagLatitude,$geoTagLongitude";

                              if (await canLaunchUrl(mapURL as Uri)) {
                                launch(mapURL);
                              }

                              return NavigationActionPolicy.CANCEL;
                            } else if (uri
                                .toString()
                                .contains('buttontap://memberyesbutton')) {
                              controller.goBack();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => Commonregister(
                                        memberpath: memberpath!,
                                        guest: guest!,
                                        w: widget.htmlData)),
                              );

                              return NavigationActionPolicy.ALLOW;
                            } else if (uri
                                .toString()
                                .contains('buttontap://patronauthclose')) {
                              controller.goBack();
                              safePop(context);
                              return NavigationActionPolicy.ALLOW;
                            } else if (uri.toString().contains('TXID')) {
                              String? txid = uri.queryParameters['TXID'] ?? "";
                              String? txdid =
                                  uri.queryParameters['TXDID'] ?? "";
                              String? getURI = uri.query.toString();
                              if (kDebugMode) {
                                debugPrint(
                                    "claim URL=======>${uri.toString()}");
                                debugPrint("claim URL=======>$getURI");
                              }
                              String errorMessage = await Common.messageTable
                                  .getMessagesByCode('100');

                              if (await RXCommon.isInternetConnected() ==
                                  false) {
                                String systemname =
                                    await RXP2AppSpecific.getSystemName();
                                PopUpWidgets.iosStylePopup(
                                    context, systemname, errorMessage);
                              } else {
                                bool isMember = await Common.userInfoTable
                                            .isMemberRegistered() ==
                                        '1'
                                    ? true
                                    : false;
                                if (await Common.userInfoTable.isRegistered() &&
                                    uri.toString().startsWith(
                                        'buttontap://actionbutton/PAYWITHPOINTS?') &&
                                    isMember == false) {
                                  String errorMessage = await Common
                                      .messageTable
                                      .getMessagesByCode('116');
                                  String systemname =
                                      await RXP2AppSpecific.getSystemName();
                                  PopUpWidgets.iosStylePopup(
                                      context, systemname, errorMessage);
                                  return NavigationActionPolicy.CANCEL;
                                }

                                if (widget.itemType == 'PROMOTION' ||
                                    widget.itemType == 'EVENT') {
                                  if (await Common.userInfoTable
                                      .isRegistered()) {
                                    PopUpWidgets.showonlyLoadingDialog(context);
                                    CommandCall cmd = CommandCall();

                                    // Perform your asynchronous operation, e.g., making a network request
                                    final result = await cmd.getClickItem202(
                                        "PROMOTION", txid, txdid, getURI);

                                    safePop(context, rootNavigator: true);

                                    if (result['errorCode'] == '0' &&
                                        result['serverResult'] == true) {
                                      String errorMsg =
                                          result['errorMessage'] ?? '';
                                      String modifiedString =
                                          result['responseData']
                                              .replaceAll("|", "");
                                      if (kDebugMode) {
                                        debugPrint(modifiedString);
                                      }
                                      var uuid = const Uuid();
                                      final currentDate = DateTime.now();
                                      final formattedCurrentDate =
                                          DateFormat('yyyy-MM-ddTHH:mm:ss')
                                              .format(currentDate);
                                      // Generate a random UUID
                                      String randomUUID = uuid.v4();
                                      await Common.uiMsgstackTable.writeUIMsgStackData(
                                          UIMsgStackCompanion(
                                              popupSource: d.Value(
                                                  "PERFORMACTION_$randomUUID"),
                                              performActionMessage: d.Value(
                                                  errorMsg.isEmpty
                                                      ? "Your offer was claimed successfully"
                                                      : errorMsg),
                                              performActionImageURL: d.Value(
                                                  widget.previewImagePath),
                                              itemTitle: d.Value(widget.title),
                                              recordedDateTime: d.Value(
                                                  formattedCurrentDate)),
                                          'PERFORMACTION');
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
                                    } else if (result['responseData']
                                            .isNotEmpty &&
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
                                  } else {
                                    if (!context.mounted) {
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                    if (!context.mounted) {
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                    redirectToRegisterPage(context);
                                  }
                                } else {
                                  if (await Common.userInfoTable
                                      .isRegistered()) {
                                    PopUpWidgets.showonlyLoadingDialog(context);
                                    CommandCall cmd = CommandCall();

                                    // Perform your asynchronous operation, e.g., making a network request
                                    final result = await cmd.getClickItem208(
                                        widget.itemType, txid, txdid, getURI);
                                    safePop(context, rootNavigator: true);

                                    if (result['errorCode'] == '0' &&
                                        result['serverResult'] == true) {
                                      String modifiedString =
                                          result['responseData'];
                                      var ticketuuid = const Uuid();
                                      final currentDate = DateTime.now();
                                      final formattedCurrentDate =
                                          DateFormat('yyyy-MM-ddTHH:mm:ss')
                                              .format(currentDate);
                                      // Generate a random UUID
                                      String randommUUID = ticketuuid.v4();
                                      Common.uiMsgstackTable.writeUIMsgStackData(
                                          UIMsgStackCompanion(
                                              popupSource: d.Value(
                                                  "PERFORMACTION_$randommUUID"),
                                              performActionMessage:
                                                  d.Value(modifiedString),
                                              performActionImageURL: d.Value(
                                                  widget.previewImagePath),
                                              itemTitle: d.Value(widget.title),
                                              recordedDateTime: d.Value(
                                                  formattedCurrentDate)),
                                          'PERFORMACTION_$randommUUID');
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
                                            PersistentNavBarNavigator
                                                .pushNewScreen(
                                              context,
                                              screen: CustomWidgetExample(
                                                menuScreenContext: context,
                                                initIndex: 4,
                                              ),
                                              pageTransitionAnimation:
                                                  PageTransitionAnimation
                                                      .cupertino,
                                            );
                                          } else if (modifiedString
                                                  .toString() ==
                                              'TICKETS') {
                                            PersistentNavBarNavigator
                                                .pushNewScreen(
                                              context,
                                              screen: CustomWidgetExample(
                                                menuScreenContext: context,
                                                initIndex: 1,
                                              ),
                                              pageTransitionAnimation:
                                                  PageTransitionAnimation
                                                      .cupertino,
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
                                          context);
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                  } else {
                                    if (!context.mounted) {
                                      return NavigationActionPolicy.CANCEL;
                                    }

                                    if (!context.mounted) {
                                      return NavigationActionPolicy.CANCEL;
                                    }
                                    redirectToRegisterPage(context);
                                  }
                                }
                              }
                              return NavigationActionPolicy.CANCEL;
                            } else if (uri.toString().contains(
                                'buttontap://actionbutton/MobileNumAuth')) {
                              controller.goBack();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => Commonregister(
                                        memberpath: phone!,
                                        guest: guest!,
                                        w: widget.htmlData)),
                              );

                              return NavigationActionPolicy.ALLOW;
                            } else if (uri.toString().contains(
                                'buttontap://actionbutton/EmailAuth')) {
                              controller.goBack();
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => Commonregister(
                                        memberpath: mail!,
                                        guest: guest!,
                                        w: widget.htmlData)),
                              );

                              return NavigationActionPolicy.ALLOW;
                              // ignore: dead_code
                            } else if (uri.toString().contains(
                                'buttontap://actionbutton/GoogleAuth')) {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              controller.goBack();
                              if (!context.mounted) {
                                return NavigationActionPolicy.ALLOW;
                              }
                              User? user =
                                  await Authentication.signInWithGoogle(
                                      context: context);
                              final GoogleSignIn googleSignIn = GoogleSignIn();

                              final GoogleSignInAccount? googleSignInAccount =
                                  await googleSignIn.signIn();

                              if (googleSignInAccount != null) {
                                final GoogleSignInAuthentication
                                    googleSignInAuthentication =
                                    await googleSignInAccount.authentication;

                                // ignore: unused_local_variable
                                final AuthCredential credential =
                                    GoogleAuthProvider.credential(
                                  accessToken:
                                      googleSignInAuthentication.accessToken,
                                  idToken: googleSignInAuthentication.idToken,
                                );

                                if (user != null) {
                                  http.Response response = await http.get(
                                    Uri.parse(
                                        'https://www.googleapis.com/oauth2/v3/userinfo?access_token=${googleSignInAuthentication.accessToken}'),
                                  );

                                  if (response.statusCode == 200) {
                                    Map<String, dynamic> userData =
                                        jsonDecode(response.body);

                                    Map<String, dynamic> registerRequestData =
                                        {};

                                    registerRequestData['purpose'] =
                                        PATRON_SIGNIN_PURPOSE;
                                    registerRequestData['appSystemID'] =
                                        Constant.systemID;

                                    registerRequestData['appSpecificVersion'] =
                                        await RXP2AppSpecific
                                            .getAppSpecificVersion();
                                    registerRequestData['appSpecificBuild'] =
                                        await RXP2AppSpecific
                                            .getAppSpecificBuild();
                                    registerRequestData['deviceType'] =
                                        'RXMEMBER';
                                    registerRequestData['skinType'] =
                                        await RXP2AppSpecific.getSkinType();
                                    registerRequestData['signInProvider'] =
                                        "GOOGLE";

                                    registerRequestData['emailid'] =
                                        userData['email'];
                                    registerRequestData['firstname'] =
                                        userData['given_name'];
                                    registerRequestData['lastname'] =
                                        userData['family_name'];
                                    registerRequestData['photoURL'] =
                                        user.photoURL;
                                    registerRequestData['firebaseUUID'] =
                                        user.uid;
                                    await prefs.setString(
                                        'email', userData['email'].toString());
                                    await prefs.setString('firstName',
                                        userData['given_name'].toString());
                                    await prefs.setString('lastName',
                                        userData['family_name'].toString());

                                    PopUpWidgets.showonlyLoadingDialog(context);
                                    CommandCall cmd = CommandCall();

                                    // Perform your asynchronous operation, e.g., making a network request
                                    final result = await cmd
                                        .get871requestdata(registerRequestData);

                                    safePop(context, rootNavigator: true);
                                    if (result['errorCode'] == '0' &&
                                        result['serverResult'] == true) {
                                      if (await Common.userInfoTable
                                          .isRegistered()) {
                                        if (!context.mounted) {
                                          return NavigationActionPolicy.ALLOW;
                                        }
                                        GlobalController.isBubblePage = true;
                                        PersistentNavBarNavigator.pushNewScreen(
                                          context,
                                          screen: const BubblePage(
                                              profile: true,
                                              showCloseButton: false),
                                          pageTransitionAnimation:
                                              PageTransitionAnimation.cupertino,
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
                                          context);
                                    } else if (result['responseData']
                                            .isNotEmpty &&
                                        result['serverResult'] == false) {
                                      if (!context.mounted) {
                                        return NavigationActionPolicy.ALLOW;
                                      }
                                      RXP2AppSpecific.handleSignIn(
                                          result['errorCode'],
                                          result['responseData'],
                                          result['serverResult'].toString(),
                                          context);
                                    }
                                  }
                                }

                                return NavigationActionPolicy.ALLOW;
                              }
                              return NavigationActionPolicy.ALLOW;
                            } else if (uri.toString().contains(
                                'buttontap://actionbutton/AppleAuth')) {
                              controller.goBack();

                              UserCredential? userCredential =
                                  await _signInWithApple();
                              if (userCredential != null) {
                                Map<String, dynamic> registerRequestData = {};
                                registerRequestData['purpose'] =
                                    PATRON_SIGNIN_PURPOSE;
                                registerRequestData['appSystemID'] =
                                    Constant.systemID;
                                registerRequestData['patronType'] = "APPLE";
                                registerRequestData['appSpecificVersion'] =
                                    await RXP2AppSpecific
                                        .getAppSpecificVersion();
                                registerRequestData['appSpecificBuild'] =
                                    await RXP2AppSpecific.getAppSpecificBuild();
                                registerRequestData['deviceType'] = 'RXMEMBER';
                                registerRequestData['skinType'] =
                                    await RXP2AppSpecific.getSkinType();

                                PopUpWidgets.showonlyLoadingDialog(context);
                                CommandCall cmd = CommandCall();

                                // Perform your asynchronous operation, e.g., making a network request
                                final result = await cmd
                                    .get871requestdata(registerRequestData);
                                safePop(context, rootNavigator: true);

                                if (result['errorCode'] == '0' &&
                                    result['serverResult'] == true) {
                                  if (await Common.userInfoTable
                                      .isRegistered()) {
                                    if (!context.mounted) {
                                      return NavigationActionPolicy.ALLOW;
                                    }
                                    GlobalController.isBubblePage = true;
                                    PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: const BubblePage(
                                          profile: true,
                                          showCloseButton: false),
                                      withNavBar:
                                          false, // OPTIONAL VALUE. True by default.
                                      pageTransitionAnimation:
                                          PageTransitionAnimation.cupertino,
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
                                      context);
                                } else if (result['responseData'].isNotEmpty &&
                                    result['serverResult'] == false) {
                                  if (!context.mounted) {
                                    return NavigationActionPolicy.ALLOW;
                                  }
                                  RXP2AppSpecific.handleSignIn(
                                      result['errorCode'],
                                      result['responseData'],
                                      result['serverResult'].toString(),
                                      context);
                                } else {
                                  if (!context.mounted) {
                                    return NavigationActionPolicy.ALLOW;
                                  }
                                  RXP2AppSpecific.handleSignIn(
                                      result['errorCode'],
                                      result['responseData'],
                                      result['serverResult'].toString(),
                                      context);
                                }

                                return NavigationActionPolicy.ALLOW;
                              }

                              return NavigationActionPolicy.ALLOW;
                              // ignore: dead_code
                            } else if (uri
                                .toString()
                                .contains('buttontap://actionbutton/FBAuth')) {
                              controller.goBack();

                              //  controller.loadData(data: mail);
                              setState(() {
                                isSigningIn = true;
                              });
                              // Navigator.push(
                              //   context,
                              //   MaterialPageRoute(builder: (context) => Facebk()),
                              // );
                              UserCredential? userCredential =
                                  await signInWithFacebook();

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
                                  screen: const BubblePage(
                                      profile: true, showCloseButton: false),
                                  withNavBar:
                                      false, // OPTIONAL VALUE. True by default.
                                  pageTransitionAnimation:
                                      PageTransitionAnimation.cupertino,
                                );
                              }

                              return NavigationActionPolicy.ALLOW;
                              // ignore: dead_code
                            } else {
                              if (Platform.isIOS) {
                                return NavigationActionPolicy.ALLOW;
                              } else {
                                return NavigationActionPolicy.CANCEL;
                              }
                            }
                          }),
                      if (isLoading) const LoadingScreen(),
                    ]),
                  ),
                ],
              ),
            ), // BaseScaffold
          ],
        ), // Stack
      ), // Container
    );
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

      // final fullName = appleIdCredential;
      // final displayName = '${fullName.givenName} ${fullName.familyName}';
      // ignore: avoid_print

      // Get the user's email
      // var email = appleIdCredential.email;
      // ignore: avoid_print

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
}
