import 'package:wtlc/app_imports.dart';
import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' as d;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:push/push.dart';
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/app/presentation/facilities/myrewards.dart';
import 'package:wtlc/bubble/selet_bubble.dart';
import 'package:wtlc/common/widget/svg_image.dart';
import 'package:wtlc/main.dart';
import 'package:wtlc/popup_reward.dart';
import 'package:wtlc/new_ui/new_ui.dart';
import 'package:wtlc/registerpage/browserviewwidget.dart';
import 'package:wtlc/registerpage/commonregister.dart';
import 'package:wtlc/upgrader/src/upgrade_messages.dart';
import 'package:wtlc/upgrader/src/upgrade_now.dart';
import 'package:wtlc/upgrader/src/upgrader.dart';
import 'package:wtlc/app/services/refresh_service.dart';
import 'package:rxp2_rbase/enhanced_deeplink.dart'
    show EnhancedDeeplink, DeeplinkConfiguration, DeeplinkData;
import 'app/constant/asset_images.dart';
import 'app/constant/strings.dart';
import 'app/presentation/common/pages/quickviewclick.dart';
import 'app/presentation/common/pages/webview.dart';
import 'app/presentation/home/view/home_page.dart';
import 'app/presentation/item/view/item_page.dart';

import 'new_ui/pages/features_page.dart';
import 'bubble/loginbyData.dart';
import 'command_call.dart';
import 'persistentBottomNavigationBar/persistent_tab_view.dart';
import 'push/rxp2app.dart';

// Request permission for push notifications
bool isExpandPointBalance = true;
bool isExpandPatronWallet = true;
bool isExpandInterest = true;
bool isExpandNextier = true;
PersistentTabController? _controller;
bool? isMyRewards;
String? patronAuthHTMLData = '';
String? patronGuestHTMLData = '';
bool isRegisterPage = false;
int lastUIMsgStackID = 0;

final GlobalKey<_CustomWidgetExampleState> customWidgetExampleStateKey =
    GlobalKey<_CustomWidgetExampleState>();

Future<void> checkAndFetchAttendance() async {
  // if (prefs.containsKey("updateRecordInitialSetup") == false) {
  await invokeOnlineAttendance();
  // if (invokeOnlineAttendanceCall) {
  // CommandCall cmd = CommandCall();
  // await cmd.getOnlineAttendance160();
  customWidgetExampleStateKey.currentState?.startListeningIfNeeded();
  await Future.delayed(Duration.zero);
  // }
  // }
}

Future<bool> invokeOnlineAttendance() async {
  try {
    bool user = await Common.userInfoTable.isRegistered();
    CommandCall cmd = CommandCall();
    if (user) {
      if (await cmd.shouldExecuteFunctionOncePerDay() == true) {
        String result = await cmd.getOnlineAttendance160();
        await Future.delayed(Duration.zero);
        // await writeBeaconPrefs();

        if (result == '0') {
          return false;
        } else if (result == '124' || result == '2124') {
          return false;
        } else {
          return true;
        }
        // }
      }
    }
    return false;
  } catch (ex) {
    debugPrint("Attendance exception : $ex");
    return false;
  }
}

// ignore: must_be_immutable
class CustomWidgetExample extends StatefulWidget {
  // CustomWidgetExample(
  //     {super.key, required this.menuScreenContext, required this.initIndex});
  final BuildContext menuScreenContext;
  final int initIndex;
  final bool isGuest;
  static bool isDialogOpen = false;
  const CustomWidgetExample({
    super.key,
    Key? customWidgetExampleStateKey,
    required this.menuScreenContext,
    required this.initIndex,
    this.isGuest = false,
  });

  // BuildContext menuScreenContext;
  // int initIndex;
  static VoidCallback? onIndexUpdate;

  /// Called when tab 2 (MyOffers) is selected (View All or footer tap). MyRewardsListPage uses this to run getSharedItem() and invoke 502.
  static void Function()? onTab2Selected;

  /// When tab 3 is set via [updateIndex] (e.g. LISTITEMREDIRECT PROMOTION deeplink).
  static void Function()? onTab3Selected;

  /// Called when bubble page "Update" is pressed so tab view re-runs initState-like refresh (records, footer, home data).
  static void Function()? onBubbleUpdateComplete;

  static void updateIndex(int index) {
    if (_controller != null) {
      _controller!.index = index;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        GlobalController.activeTabIndex.value = index;
      });
      onIndexUpdate?.call();
      if (index == 2) onTab2Selected?.call();
      if (index == 3) onTab3Selected?.call();
    }
  }

  static void setFooterText() async {
    Strings.footerTextIndex0 = await RXP2AppSpecific.getFooterText(0);
    Strings.footerTextIndex1 = await RXP2AppSpecific.getFooterText(1);
    Strings.footerTextIndex2 = await RXP2AppSpecific.getFooterText(2);
    Strings.footerTextIndex3 = await RXP2AppSpecific.getFooterText(3);
    Strings.footerTextIndex4 = await RXP2AppSpecific.getFooterText(4);
    onIndexUpdate?.call();
  }

  @override
  _CustomWidgetExampleState createState() => _CustomWidgetExampleState();
}

class _CustomWidgetExampleState extends State<CustomWidgetExample>
    with WidgetsBindingObserver, RouteAware {
  Uint8List? createdCodeBytes;
  ModalRoute<void>? _currentRoute;

  bool isMultiScan = false;
  late File pageHtmlFile;
  late File pagecssFile;
  late File pagejsFile;

  bool showDebugInfo = true;
  int successScans = 0;
  int failedScans = 0;
  late bool _hideNavBar;
  String? isLogged = '';
  bool isAppInBackground = false;

  Map<String, dynamic> userInfo = {};
  bool isSeen = false;
  late bool isProcessing = false;
  bool isListening = false;

  // late Stream<List<UIMsgStackData>> dataStream;

  String? errorMessage212 = '';
  // FirebaseDynamicLinks dynamicLinks = FirebaseDynamicLinks.instance; // REMOVED
  bool isButtonDisabled = false;

  // Deduplication guard: prevents the same deeplink URL from being processed
  // twice when both onIncomingURL (RBase SDK) and _manualDlChannel (native iOS)
  // fire for the same cold-start URL within a short window (issue 36026358).
  String? _lastDeeplinkUrl;
  DateTime? _lastDeeplinkTime;
  static const Duration _deeplinkDedupeWindow = Duration(seconds: 3);
  UIMsgStackData? uiMsgStackItem;
  bool isRegisterPage = false;

  // Future<Map<String, dynamic>> itemfor502() async {
  //   Map<String, dynamic> itemRequestData = {
  //     'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
  //     'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
  //     'appSystemID': Constant.systemID,
  //     'deviceType': 'RXMEMBER',
  //     'skinType': await RXP2AppSpecific.getSkinType(),
  //   };
  //   return itemRequestData;
  // }
  CommandCall cmd = CommandCall();
  Future<void> _getRecords() async {
    var res = await Common.userInfoTable.getUserInfoData();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Common.setPreferenceString(
        'versionNumber', await RXP2AppSpecific.getAppSpecificVersion());
    if (res.isNotEmpty) {
      await prefs.setString('memberID', res.first.memberID.toString());
      await prefs.setString('AccountID', res.first.accountID.toString());
      await prefs.setString('memberDOB', res.first.dob.toString());

      setState(() {
        userInfo = {
          'memberPhoto': res.first.memberPhotoPath,
          'membershipname': '${res.first.firstName} ${res.first.lastName}',
          'memberid': res.first.memberID!,
          'membervalid':
              Common.userInfoTable.convertDateFormat('${res.first.expiryDate}'),
          'membertier': res.first.tierLevel!,
        };
      });
    } else {
      setState(() {
        userInfo = {
          'memberPhoto': '',
          'membershipname': '',
          'memberid': '',
          'membervalid': '',
          'membertier': '',
        };
      });
    }
  }

  Future checkAppUpdate() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Common.removePreference('isNotFirstCall');
    int isUpdateAvailable = prefs.getInt('isUpdateAvailable') ?? 0;
    String updateMessage = prefs.getString('updateMessage') ?? '';
    if (isUpdateAvailable != 0) {
      if (!mounted) return;
      showUpgradeDialog(
        context: context,
        updateFlag: isUpdateAvailable,
        updateMessage: updateMessage,
        upgrader: Upgrader(
          debugLogging: true,
          debugDisplayAlways: false,
          languageCode: "en",
          messages: UpgraderMessages(code: "en"),
          countryCode: "AU",
          minAppVersion: "1.0.0",
          durationUntilAlertAgain: const Duration(days: 1),
        ),
      );
    }
  }

  // Future<void> isCheckAuth() async {
  //   bool registered = await Common.userInfoTable.isRegistered();
  //   String login = await Common.userInfoTable.getLoggedInStatus();

  //   setState(() {
  //     GlobalController.isRegistered = registered;
  //     GlobalController.isLogIn = login;
  //   });
  // }

  @override
  void initState() {
    super.initState();

    // getBubblePage();
    AuthService.checkAuth();
    checkAndFetchAttendance();
    // startDateCheckTimer();
    checkAppUpdate();
    WidgetsBinding.instance.addObserver(this);
    checkAndRequestPermissions();
    _controller = PersistentTabController(initialIndex: widget.initIndex);
    _controller!.index = widget.initIndex;
    GlobalController.activeTabIndex.value = widget.initIndex;
    getsharedprefrencefor802();
    // Set the callback function
    CustomWidgetExample.onIndexUpdate = () {
      if (mounted) {
        setState(() {});
      }
    };

    // if (!DyncamicLinkStreamListener) {
    //   DyncamicLinkStreamListener = true;
    //   startListeningToDynamicLink();
    // }
    CustomWidgetExample.setFooterText();
    Common.setPreferenceBool('seen', true);
    clean();
    _getRecords();
    CustomWidgetExample.onBubbleUpdateComplete = _runAfterBubbleUpdate;

    // Download registration HTML (async operation - no setState needed)
    RXP2AppSpecific.downloadRegistrationHTML(context);

    // _controller = PersistentTabController(initialIndex: widget.initIndex);
    _hideNavBar = false;

    CommandCall.getNotificationInbox();
    set1229ErrorText();
    initialization();
    startListeningIfNeeded();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _processPendingBackgroundPush();
    });

    if (widget.isGuest) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        redirectToRegisterPage(context, isGuest: true);
      });
    }

    // Cold start / deeplink opens What's On (tab 3): footer onItemSelected(3)
    // is skipped, so the empty-cache refresh path never ran — mirror it here.
    if (widget.initIndex == 3) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        unawaited(_syncWhatsOnPromotionData(
          refreshSource: 'initial_whats_on_tab',
          notifyWhenOfflineEmpty: false,
        ));
      });
    }

    CustomWidgetExample.onTab3Selected = () {
      // Let PersistentTabView build tab 3 so ItemList registers RefreshService.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_syncWhatsOnPromotionData(
          refreshSource: 'programmatic_tab3',
          notifyWhenOfflineEmpty: true,
        ));
      });
    };
  }

  /// Promotion list priming for What's On: matches footer tab 3 behaviour when cache is empty.
  Future<void> _syncWhatsOnPromotionData({
    required String refreshSource,
    required bool notifyWhenOfflineEmpty,
  }) async {
    if (!mounted) return;
    _fetchAndProcessData();
    final isEmpty = (await Common.itemCompTable.getItemCompDataforItemType(
            Constant.systemID, Item.getItemText(ITEM_PROMOTION)))
        .isEmpty;
    if (!mounted) return;
    final online = await RXCommon.isInternetConnected();
    if (notifyWhenOfflineEmpty && !online && isEmpty && context.mounted) {
      final systemName = await RXP2AppSpecific.getSystemName();
      final offlineMsg =
          await Common.messageTable.getMessagesByCode('100');
      if (context.mounted) {
        PopUpWidgets.iosStylePopup(
          context,
          systemName,
          offlineMsg,
        );
      }
    }
    if (isEmpty && online) {
      RefreshService().notifyRefresh(ITEM_PROMOTION, source: refreshSource);
    }
  }

  /// Re-runs initState-like refresh (records, footer text, home data). Called when bubble page "Update" is pressed.
  Future<void> _runAfterBubbleUpdate() async {
    if (!mounted) return;
    await _getRecords();
    await checkAndFetchAttendance();
    CustomWidgetExample.setFooterText(); // refreshes footer labels
    RefreshService().notifyRefreshAll(source: 'bubble_update');
    if (mounted) setState(() {});
  }

  /// Applies FCM data saved while the app was killed (see [main.dart] `_firebaseBackgroundHandler`).
  Future<void> _processPendingBackgroundPush() async {
    if (!mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();

      final String? patronData = prefs.getString('pendingPatronData');
      if (patronData != null && patronData.isNotEmpty) {
        await applyPendingPatronDataFromKillState(patronData);
        await prefs.remove('pendingPatronData');
      }

      final int? pendingRefresh = prefs.getInt('pendingPushRefresh');
      if (pendingRefresh != 1) return;

      final String? rawPending = prefs.getString('pendingPushData');
      await prefs.remove('pendingPushRefresh');
      await prefs.remove('pendingPushData');

      String? updateCode;
      if (rawPending != null && rawPending.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawPending);
          if (decoded is Map) {
            final u = decoded['update'];
            if (u != null) updateCode = u.toString();
          }
        } catch (_) {
          final m =
              RegExp(r'update\s*[:=]\s*([^\s,}\]]+)').firstMatch(rawPending);
          if (m != null) updateCode = m.group(1)?.trim();
        }
      }

      if (updateCode != null && updateCode.isNotEmpty) {
        final itemType = Common.getUpdateCodeType(updateCode);
        if (itemType == ITEM_DAF) {
          final cmd = CommandCall();
          await cmd.getDeviceAppFeature();
          await Future<void>.delayed(Duration.zero);
          await CommandCall.getNotificationInbox();
          if (!mounted) return;
          RefreshService().notifyRefresh(-1, source: 'pending_push_daf');
          return;
        }
      }

      await CommandCall.getNotificationInbox();
      if (!mounted) return;
      RefreshService().notifyRefresh(-1, source: 'notification');
    } catch (e, st) {
      debugPrint('pending background push failed: $e\n$st');
    }
  }

  Future<void> rxmServerCall() async {
    CommunicationApiCall call = CommunicationApiCall();
    try {
      String systemID = Constant.systemID;
      String memberService = '1';
      String deepLink = '1';
      Map<String, dynamic> response = await call.rxmServerApiCall(
          systemID: systemID, memberService: memberService, deepLink: deepLink);
      if (response['serverResult'] == true) {
        if (response['errorCode'] == '0') {
          final responseData = response['responseData'];

          // Set AppLinkKey safely
          appLinkKey = responseData["AppLinkKey"]?.toString() ?? '';

          // Get domain URL safely
          String? domainUrl = responseData["AppLinkDomainURL"]?.toString();

          if (domainUrl != null &&
              !domainUrl.startsWith(RegExp(r'https?://'))) {
            // Prepend https:// if scheme missing
            appLinkDomainURL = 'https://$domainUrl';
          } else {
            // Keep as is if it already has http:// or https://
            appLinkDomainURL = domainUrl ?? '';
          }
        }
      } else {
        // Handle server failure
      }
    } catch (e) {
      debugPrint("Error in rxmServerCall: $e");
    }
  }

  Future<void> initializeRbase(BuildContext context) async {
    try {
      if ((appLinkKey.isNotEmpty) && (appLinkDomainURL.isNotEmpty)) {
        final deeplink = await EnhancedDeeplink.initialize(
          apiKey: appLinkKey,
          baseURL: appLinkDomainURL,
          configuration: DeeplinkConfiguration(
            enableDebugLogging: true,
            timeout: 30000,
            retryCount: 3,
            enableAnalytics: true,
          ),
        );
        debugPrint('[RBase] Incoming URL received');

        // ✅ STEP 1: Check for cached pending link from native (cold-start fallback)
        try {
          final prefs = await SharedPreferences.getInstance();
          final pendingLink = prefs.getString('deferred_link');

          // ✅ STEP 2: Handle deferred deep link (only works once after first install)
          // We check both sources (local prefs from native, and RBase server deferred data)
          DeeplinkData? deferredData;
          try {
            deferredData = await deeplink.handleDeferredData();
          } catch (e) {
            debugPrint('[RBase] Error fetching deferred data: $e');
          }

          if (pendingLink != null && pendingLink.isNotEmpty) {
            debugPrint(
                '[RBase] Found pending local deferred_link: $pendingLink');

            if (!mounted) return;
            await handleDynamicDeeplink(
              context: context,
              url: pendingLink,
            );

            // Clear after processing
            await prefs.remove('deferred_link');
          } else if (deferredData != null) {
            debugPrint('[RBase] Server deferred data received: $deferredData');

            String dynamicUrl = '';
            final customData = deferredData.customData;

            if (customData["canonical_url"] != null &&
                customData["canonical_url"].toString().contains("appdata")) {
              dynamicUrl = customData["canonical_url"].toString();
            } else if (customData.containsKey("appdata") &&
                (customData["appdata"]?.toString().isNotEmpty ?? false)) {
              dynamicUrl =
                  "https://anlxn.app.link?appdata=${customData["appdata"]}";
            } else if (customData.containsKey("~referring_link") &&
                (customData["~referring_link"]?.toString().isNotEmpty ??
                    false)) {
              dynamicUrl = customData["~referring_link"].toString();
            }

            if (dynamicUrl.isNotEmpty) {
              debugPrint(
                  '[RBase] Processing deferred dynamic URL: $dynamicUrl');
              if (!mounted) return;
              await handleDynamicDeeplink(
                context: context,
                url: dynamicUrl,
              );
            }
          }
        } catch (e) {
          debugPrint('[RBase] Error in deferred link handling: $e');
        }
        debugPrint('[RBase] completed RBase Initialization');
        // if (Platform.isAndroid) {
        // ✅ STEP 3: Live deep links while app is open
        EnhancedDeeplink.instance.onIncomingURL.listen((String url) async {
          debugPrint('[RBase] Incoming URL received: $url');
          if (!mounted) return;
          await handleDynamicDeeplink(
            context: context,
            url: url,
          );
        });
        // } else if (Platform.isIOS) {
        // ✅ STEP 4: Native to Dart via MethodChannel for cold start iOS
        await setupUniversalLinkHandler(false);
        // }
      } else {
        debugPrint(
            '[RBase] Initialization skipped — missing appLinkKey or DomainURL');
      }
    } catch (e) {
      debugPrint('[RBase] Error in InitializeRbase: $e');
    }
  }

  Future<void> setupUniversalLinkHandler(bool isInitial) async {
    debugPrint('[Deeplink] Setting up universal link handler...');

    // Set up method call handler for ALL providers
    _manualDlChannel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'incomingURL') {
        final String? url = call.arguments as String?;
        debugPrint('[Deeplink] _manualDlChannel received URL: $url');

        if (url != null && url.isNotEmpty) {
          try {
            // Check which provider is configured
            debugPrint('[Deeplink] Using RBASE provider');

            // All deeplinks now use RBASE handling
            if (!mounted) return;
            await handleDynamicDeeplink(
              context: context,
              url: url,
            );
          } catch (e) {
            debugPrint('[Deeplink] Error routing link: $e');
          }
        }
      }
      return null;
    });

    debugPrint('[Deeplink] Universal link handler setup complete');
  }

  // Timer? timer;
  // void startDateCheckTimer() {
  //   timer = Timer.periodic(const Duration(minutes: 1), (timer) {
  //     checkAndFetchAttendance();
  //   });
  // }
  Future<void> handleDynamicDeeplink({
    required BuildContext context,
    required String url,
  }) async {
    try {
      if (url.isEmpty) return;

      // Deduplicate: skip if this exact URL was already processed within the window.
      // Prevents double navigation when onIncomingURL + _manualDlChannel both fire
      // for the same cold-start URL (issue 36026358).
      final now = DateTime.now();
      if (_lastDeeplinkUrl == url &&
          _lastDeeplinkTime != null &&
          now.difference(_lastDeeplinkTime!) < _deeplinkDedupeWindow) {
        debugPrint(
            '[Deeplink] Skipping duplicate URL within deduplication window: $url');
        return;
      }
      _lastDeeplinkUrl = url;
      _lastDeeplinkTime = now;
      // RXP2App()/

      // 🔹 Step 2: Parse the incoming URL
      final data = await EnhancedDeeplink.instance.handleIncomingURL(url);
      if (data == null) {
        debugPrint('[Deeplink] handleIncomingURL returned null');
        return;
      }

      // 🔹 Step 3: Extract deep link data
      String dynamicUrl = '';
      final customData = data.customData;
      if (customData["canonical_url"] != null &&
          customData["canonical_url"].toString().contains("appdata")) {
        dynamicUrl = customData["canonical_url"].toString();
      } else if (customData.containsKey("appdata") &&
          (customData["appdata"]?.toString().isNotEmpty ?? false)) {
        dynamicUrl = "https://anlxn.app.link?appdata=${customData["appdata"]}";
      } else if (customData.containsKey("~referring_link") &&
          (customData["~referring_link"]?.toString().isNotEmpty ?? false)) {
        dynamicUrl = customData["~referring_link"].toString();
      }

      // 🔹 Step 4: If a valid dynamic link found, handle it
      if (dynamicUrl.isNotEmpty) {
        final String userEmail =
            await Common.getPreferenceString('emailidshared');
        if (!context.mounted) return;
        await RXP2AppSpecific.handleDynamicLink(dynamicUrl, userEmail, context);
      }
    } catch (inner) {
      debugPrint('[Deeplink] Common handler error: $inner');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) {
      GlobalController.uiMsgStackStreamListener = false;

      setState(() {
        isAppInBackground = true;
      });

      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          closeAllPopupScreens();
          // beaconScanner.initialize(context, true);
          CustomWidgetExample.isDialogOpen = false;
          lastUIMsgStackID = 0;
        }
      });
    } else if (state == AppLifecycleState.resumed) {
      setState(() {
        isAppInBackground = false;
      });
      startListeningIfNeeded();
      unawaited(processPendingPushPayload());
      // beaconScanner.initialize(context, true);
      checkAndFetchAttendance();
      Future.delayed(const Duration(milliseconds: 150), () async {
        bool notificationPermission =
            await Common.getPreferenceBool('notificationPermission');
        var res = await Common.deviceConfigTable.getDeviceConfigData();
        String deviceTokenDBValue = res.map((e) => e.deviceToken).join();
        String? deviceTokenValue = await Push.instance.token;

        if (!notificationPermission ||
            Common.decodeBase64String(deviceTokenDBValue) != deviceTokenValue) {
          await RXP2AppSpecific.checkNotificationPermissionOnResume(context);
        }
      });
    }
  }

  void startListeningIfNeeded() {
    if (!GlobalController.uiMsgStackStreamListener) {
      GlobalController.uiMsgStackStreamListener = true;
      startListeningToDataStream();
      processUiMsgStack();
      unawaited(processPendingPushPayload());
    } else {
      debugPrint("No stack");
    }
  }

  Future<void> processUiMsgStack() async {
    // Deliberately NOT cancelling system-tray notifications here.
    // Notifications stay until the user taps or swipes them away, which is
    // standard mobile behaviour and prevents the notification from vanishing
    // when the user manually opens the app (killed-state issue).
  }

  bool uiMsgStackIsProcessed() {
    return true;
  }

  // final BeaconScanner beaconScanner = BeaconScanner.instance;

  getBubblePage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool? interest = prefs.getBool("interestPage");

    interest ?? false;
    bool check = interest ?? false;
    if (kDebugMode) {
      debugPrint("intreset is $interest");
    }

    if (check) {
      // Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(
      //         builder: (context) => BubblePage(
      //               profile: true,
      //             )));
      GlobalController.isBubblePage = true;
      if (!mounted) return;
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: const BubblePage(profile: true, showCloseButton: false),
        withNavBar: false,
      );
    }
  }

  // REMOVED - Firebase Dynamic Links discontinued
  // Future<void> startListeningToDynamicLink() async { ... }

  Future<File> downloadFile({
    required String url,
    required String filename,
    required String systemID,
    required String folderName,
  }) async {
    final httpClient = HttpClient();
    final request = await httpClient.getUrl(Uri.parse(url));
    final response = await request.close();
    final bytes = await consolidateHttpClientResponseBytes(response);
    String tempDocumentsDirectoryPath =
        await RedeemxDB.getAppDataRootDirectory();
    final directoryName = '$systemID/$folderName';
    final directory = Directory('$tempDocumentsDirectoryPath/$directoryName');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final file = File('${directory.path}/$filename');
    await file.writeAsBytes(bytes);

    if (kDebugMode) {
      debugPrint(
          '-----------------------------------------------------------------------------------------------------------------------------------------------');
    }
    if (kDebugMode) {
      debugPrint("Downloaded file is ======$file ");
    }

    return file;
  }

  static const MethodChannel _manualDlChannel = MethodChannel(
    'enhanced_deeplink_manual',
  );

  Future<void> getsharedprefrencefor802() async {
    bool isSeen = await Common.isPreferencesBoolForKey('seen');
    bool launch802 = await Common.getPreferenceBool('Launch802');

    if (isSeen && launch802 == false) {
      await Common.setPreferenceString(
          'updateRecordInitialSetup', 'learningKilledstate');
      await Common.setPreferenceBool('Launch802', true);
      //  await Common.setPreferenceString('updateRecordInitialSetup', 'learning');
      bool isSuccessdevice = await RXP2AppSpecific.invokeDeviceConfig();
      await Future.delayed(Duration.zero);
      if (isSuccessdevice) {
        CommandCall a = CommandCall();
        await a.getDeviceAppFeature();
        await Future.delayed(Duration.zero);

        var res = await Common.deviceConfigTable.getDeviceConfigData();
        debugPrint('Device Config Data: ${res[0].deepLinkProvider.toString()}');
        await rxmServerCall();
        handleDeepLinkProvider(context, res);
        bool isInternetConnected = await RXCommon.isInternetConnected();
        bool isGiftshopEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_RXGIFTSHOP);
        bool isInterestEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_RXINTEREST);
        if (isInternetConnected) {
          if (GlobalController.isRegistered) {
            if (!mounted) return;
            context.read<ItemBloc>().add(
                ItemFetched(ITEM_MYOFFERS, await cmd.getItemRequestData()));
            await Future.delayed(Duration.zero);
          }
          if ((await Common.itemCompTable.getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_MASTER)))
              .isEmpty) {
            if (!mounted) return;
            context
                .read<ItemBloc>()
                .add(ItemFetched(ITEM_MASTER, await cmd.getItemRequestData()));
            await Future.delayed(Duration.zero);
          }
          if ((await Common.itemCompTable.getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_QUICKVIEWS)))
              .isEmpty) {
            if (!mounted) return;
            context.read<ItemBloc>().add(
                ItemFetched(ITEM_QUICKVIEWS, await cmd.getItemRequestData()));
            await Future.delayed(Duration.zero);
          }

          if ((await Common.itemCompTable.getItemCompDataforItemType(
                      Constant.systemID, Item.getItemText(ITEM_GIFTSHOP)))
                  .isEmpty &&
              isGiftshopEnabled) {
            if (!mounted) return;
            context.read<ItemBloc>().add(
                ItemFetched(ITEM_GIFTSHOP, await cmd.getItemRequestData()));
            await Future.delayed(Duration.zero);
          }
          if ((await Common.itemCompTable.getItemCompDataforItemType(
                      Constant.systemID, Item.getItemText(ITEM_INTERESTS)))
                  .isEmpty &&
              isInterestEnabled) {
            if (!mounted) return;
            context.read<ItemBloc>().add(ItemFetched(
                ITEM_INTERESTS, await cmd.getItemRequestData(),
                status: ItemStatus.initial.toString()));
            await Future.delayed(Duration.zero);
          }

          if ((await Common.itemCompTable.getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_MOREMENU)))
              .isEmpty) {
            if (!mounted) return;
            context.read<ItemBloc>().add(
                ItemFetched(ITEM_MOREMENU, await cmd.getItemRequestData()));
            await Future.delayed(Duration.zero);
          }
          if ((await Common.itemCompTable.getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_PROMOTION)))
              .isEmpty) {
            if (!mounted) return;
            context.read<ItemBloc>().add(
                ItemFetched(ITEM_PROMOTION, await cmd.getItemRequestData()));
            await Future.delayed(Duration.zero);
          }

          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.remove('updateRecordInitialSetup');
          await prefs.remove('updateRecordfinal');
          if (!GlobalController.isBubblePage) {
            if (!mounted) return;
            permissions(context);
          }
          // CommandCall.updateDeviceFeaturesStatus();
          await Future.delayed(Duration.zero);
        }
        //setState(() {

        // });
      }
    } else {
      var res = await Common.deviceConfigTable.getDeviceConfigData();
      debugPrint('Device Config Data: ${res[0].deepLinkProvider.toString()}');
      await rxmServerCall();
      if (res.isNotEmpty) {
        handleDeepLinkProvider(context, res);
      } else {
        bool isSuccessdevice = await RXP2AppSpecific.invokeDeviceConfig();
        if (isSuccessdevice) {
          var res = await Common.deviceConfigTable.getDeviceConfigData();
          debugPrint(
              'Device Config Data: ${res[0].deepLinkProvider.toString()}');
          await rxmServerCall();
          handleDeepLinkProvider(context, res);
        }
      }
    }
  }

  // Future<void> startListeningToDynamicLink() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final String? userEmail = prefs.getString('emailidshared');

  //   try {
  //     final PendingDynamicLinkData? initialLink =
  //         await FirebaseDynamicLinks.instance.getInitialLink();
  //     if (initialLink?.link != null) {
  //       if (kDebugMode) {
  //         debugPrint('[DynamicLinks] Initial link: ${initialLink!.link}');
  //       }
  //       await RXP2AppSpecific.handleDynamicLink(
  //           initialLink, userEmail, context);
  //     }

  //     // Cancel any existing subscription before creating new one
  //     await linkStreamSubscription?.cancel();

  //     linkStreamSubscription = FirebaseDynamicLinks.instance.onLink.listen(
  //       (dynamicLink) async {
  //         if (!mounted) return;

  //         try {
  //           if (kDebugMode) {
  //             debugPrint('[DynamicLinks] onLink received: ${dynamicLink.link}');
  //           }
  //           await RXP2AppSpecific.handleDynamicLink(
  //               dynamicLink, userEmail, context);
  //         } catch (e) {
  //           debugPrint('[DynamicLinks] Error handling link: $e');
  //         }
  //       },
  //       onError: (error) {
  //         debugPrint('[DynamicLinks] onLink error: $error');
  //       },
  //       cancelOnError: false,
  //     );
  //   } catch (e, st) {
  //     debugPrint('[DynamicLinks] Setup error: $e\n$st');
  //   }
  // }

  Future<void> handleDeepLinkProvider(
    BuildContext context,
    List<dynamic> res,
  ) async {
    if (res.isEmpty) return;

    // All deeplinks now use RBASE - Firebase Dynamic Links is discontinued
    if (!mounted) return;
    await initializeRbase(context);
  }

  Future<void> restartBeaconServices(context) async {
    if (kDebugMode) {
      debugPrint('Restarting beacon services...');
    }
    // await beaconScanner.clearRangingAndMonitoringAllRegions();
    await Future.delayed(const Duration(milliseconds: 500));

    // await flutterBeacon.initializeScanning;
    // await beaconScanner.initialize(context, true);
  }

  void initialization() async {
    await Future.delayed(const Duration(seconds: 2));
    FlutterNativeSplash.remove();
  }

  Future<void> set1229ErrorText() async {
    var eText = await Common.messageTable.getMessagesByCode('1229');
    await Common.setPreferenceString('1229', eText);
    var error212 = await Common.messageTable.getMessagesByCode('212');
    setState(() {
      errorMessage212 = error212;
    });
  }

  Future<void> deleteUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String dirPath = await RXP2AppSpecific.getdirPath();
    String csspath = '$dirPath/${Constant.systemID.toUpperCase()}_CSS';
    String jspath = '$dirPath/${Constant.systemID.toUpperCase()}_JS';
    String htmlpath = '$dirPath/${Constant.systemID.toUpperCase()}_html';
    Directory cssdirectory = Directory(csspath);
    deleteFilesInsideDirectory(cssdirectory);
    Directory jsdirectory = Directory(jspath);
    deleteFilesInsideDirectory(jsdirectory);
    Directory htmldirectory = Directory(htmlpath);
    deleteFilesInsideDirectory(htmldirectory);
    prefs.remove('refreshItemtype');
    prefs.clear();

    var deleteResult = await Common.userInfoTable.deleteUserInfoData();
    if (deleteResult > 0) {
      if (kDebugMode) {
        debugPrint('All user info data deleted successfully');
      }
      await Common.ticketCompTable.deleteTicketCompData();
      await Common.notificationInboxTable.deleteAllNotifications();
      await AuthService.checkAuth();

      try {
        bool isPatronSignInEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_RXPATRONSIGNIN);
        if (!mounted) return;
        openLoadingDialog(context);
        await RXP2AppSpecific.downloadRegistrationHTML(context);
        if (!mounted) return;
        safePop(context, rootNavigator: true);
        Map<String, dynamic> result = await RXP2AppSpecific.accessingPage();

        patronAuthHTMLData = result['patronAuthHTMLData'];
        patronGuestHTMLData = result['guestPageContentData'];
        if (!mounted) return;
        Common.setPreferenceBool('seen', true);
        if (!GlobalController.isBubblePage) {
          if (!mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: isPatronSignInEnabled
                ? BrowserViewWidget(
                    htmlData: patronAuthHTMLData!,
                    title: Strings.memberReg,
                    hideStatus: true,
                    home: true,
                    itemType: 'MEMBER')
                : Commonregister(
                    memberpath: patronAuthHTMLData!,
                    guest: patronGuestHTMLData!,
                    w: patronAuthHTMLData!,
                    home: true,
                    profileRewards: true),
            withNavBar: false, // OPTIONAL VALUE. True by default.
          ).then((value) => CustomWidgetExample.updateIndex(0));
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    } else {
      if (kDebugMode) {
        debugPrint('Failed to delete user info data');
      }
    }
  }

  Future<void> startListeningToDataStream() async {
    if (!mounted) return;
    final debouncer = Debouncer(const Duration(milliseconds: 300));

    GlobalController.dataStream.listen(
      (data) async {
        await debouncer.run(
          () async {
            final isForceReRegister =
                await Common.getPreferenceBool('isForceReRegister');

            if (isForceReRegister) {
              await handlePopup();
              await closeAllPopupScreens();

              Common.setPreferenceBool("isForceReRegister", false);
            }
            String game = await Common.getPreferenceString('PlayToWin');
            if (game == 'Gamefinished') {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.remove('PlayToWin');
              await handlePopup();
            }
            debugPrint("isProcessing: $isProcessing");
            if (!isProcessing) {
              isProcessing = true;
              uiMsgStackItem =
                  await Common.uiMsgstackTable.getTopUIMsgStackData();
              debugPrint(
                  "Stack Data All = ${await Common.uiMsgstackTable.getUIMsgStackData()}");
              debugPrint(
                  "Stack Data All Count = ${(await Common.uiMsgstackTable.getUIMsgStackData()).length}");
              if (uiMsgStackItem != null) {
                if (uiMsgStackItem!.popupSource!.startsWith('SILENTPUSH_')) {
                  String updateRecordData =
                      uiMsgStackItem!.performActionMessage ?? '';
                  if (updateRecordData.isNotEmpty) {
                    int itemtype = Common.getUpdateCodeType(updateRecordData);
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();

                    await prefs.setInt('refreshItemtype', itemtype);
                    // Notify RefreshService for reactive UI updates
                    RefreshService()
                        .notifyRefresh(itemtype, source: 'silent_push');
                    if (itemtype == ITEM_FACILITIES12) {
                      await prefs.setInt('ITEM_FACILITIES12', itemtype);
                    }
                    if (itemtype == ITEM_MYOFFERS) {
                      await prefs.setInt('gameRefresh', itemtype);
                    }

                    await Common.uiMsgstackTable
                        .deleteItem(uiMsgStackItem!.uIMsgStackID);
                    if (itemtype == ITEM_REREGISTER) {
                      await AuthService.checkAuth();
                      ();
                      Common.setPreferenceBool("isForce", true);

                      RXP2AppSpecific.browserViewInnerContext = null;
                      RXP2AppSpecific.browserViewContext = null;
                      if (GlobalController.isRegistered) {
                        if (!mounted) return;
                        await openLoadingDialog(context);
                        String dirPath = await RXP2AppSpecific.getdirPath();
                        // String csspath =
                        //     '$dirPath/${Constant.systemID.toUpperCase()}_CSS';
                        // String jspath =
                        //     '$dirPath/${Constant.systemID.toUpperCase()}_JS';
                        String htmlpath =
                            '$dirPath/${Constant.systemID.toUpperCase()}_html';
                        // Directory cssdirectory = Directory(csspath);
                        // deleteFilesInsideDirectory(cssdirectory);
                        // Directory jsdirectory = Directory(jspath);
                        // deleteFilesInsideDirectory(jsdirectory);
                        Directory htmldirectory = Directory(htmlpath);
                        deleteFilesInsideDirectory(htmldirectory);
                        final bool isGiftshopEnabled =
                            await RXP2AppSpecific.isAppFeatureEnabled(
                                DeviceAppFeatures.DAF_RXGIFTSHOP);

                        final bool isInterestEnabled =
                            await RXP2AppSpecific.isAppFeatureEnabled(
                                DeviceAppFeatures.DAF_RXINTEREST);

                        // Fetch Giftshop items
                        if (isGiftshopEnabled) {
                          final giftshopData = await Common.itemCompTable
                              .getItemCompDataforItemType(Constant.systemID,
                                  Item.getItemText(ITEM_GIFTSHOP));

                          if (giftshopData.isEmpty && mounted) {
                            context.read<ItemBloc>().add(
                                  ItemFetched(
                                    ITEM_GIFTSHOP,
                                    await cmd.getItemRequestData(),
                                  ),
                                );
                          }
                        }

                        // Fetch Interest items
                        if (isInterestEnabled) {
                          final interestData = await Common.itemCompTable
                              .getItemCompDataforItemType(Constant.systemID,
                                  Item.getItemText(ITEM_INTERESTS));

                          if (interestData.isEmpty && mounted) {
                            context.read<ItemBloc>().add(
                                  ItemFetched(
                                    ITEM_INTERESTS,
                                    await cmd.getItemRequestData(),
                                    status: ItemStatus.initial.toString(),
                                  ),
                                );
                          }
                        }
                        prefs.remove('refreshItemtype');
                        prefs.clear();
                        await Common.userInfoTable.deleteUserInfoData();
                        await Common.ticketCompTable.deleteTicketCompData();
                        await Common.notificationInboxTable
                            .deleteAllNotifications();
                        await AuthService.checkAuth();
                        //   safePop(context, rootNavigator: true);
                        // bool isPatronSignInEnabled =
                        //     await RXP2AppSpecific.isAppFeatureEnabled(
                        //         DeviceAppFeatures.DAF_RXPATRONSIGNIN);
                        if (!mounted) return;
                        await RXP2AppSpecific.downloadRegistrationHTML(context);

                        Map<String, dynamic> result =
                            await RXP2AppSpecific.accessingPage();

                        // bool isPatronSignEnabled =
                        //     await RXP2AppSpecific.isAppFeatureEnabled(
                        //         DeviceAppFeatures.DAF_RXPATRONSIGNIN);
                        patronAuthHTMLData = result['patronAuthHTMLData'];
                        patronGuestHTMLData = result['guestPageContentData'];

                        if (!mounted) return;
                        // Navigator.pop(context);
                        // safePop(context, rootNavigator: true);
                        if (Navigator.of(context, rootNavigator: true)
                            .canPop()) {
                          Navigator.of(context, rootNavigator: true).pop();
                        }
                        Common.setPreferenceBool("isForce", false);
                        if (!GlobalController.isBubblePage) {
                          bool user = await Common.userInfoTable.isRegistered();

                          if (!user) {
                            if (!mounted) return;
                            redirectToRegisterPage(context,
                                forceReregister: true);

                            isRegisterPage = true;
                          }
                        }
                      }
                    }

                    await prefs.setInt('refreshItemtype', itemtype);
                    lastUIMsgStackID = 0;
                    if (!mounted) return;
                    await RXP2AppSpecific.performBrowserPop(context, itemtype);

                    setState(() {
                      CustomWidgetExample.setFooterText();
                    });

                    if (itemtype == ITEM_MASTER && _controller != null) {
                      CustomWidgetExample.updateIndex(_controller!.index);
                    }
                    await handlePopup();
                  }
                }
                // else if (uiMsgStackItem?.popupSource
                //         ?.startsWith('RBASEURL_') ??
                //     false) {
                //   bool isSuccessdevice =
                //       await RXP2AppSpecific.invokeDeviceConfig();
                //   if (isSuccessdevice) {
                //     var res =
                //         await Common.deviceConfigTable.getDeviceConfigData();
                //     print(
                //         'Device Config Data: ${res[0].deepLinkProvider.toString()}');
                //     await rxmServerCall();
                //     if (res[0].deepLinkProvider == 'RBASE') {
                //       await InitializeRbase();
                //     } else if (res[0].deepLinkProvider == 'GOOGLEFB') {
                //       if (!DyncamicLinkStreamListener) {
                //         DyncamicLinkStreamListener = true;
                //         startListeningToDynamicLink();
                //       }
                //     }
                //   }
                // }
                else {
                  await showNextDialog(uiMsgStackItem);
                  await handlePopup();
                }
              } else {
                if (uiMsgStackItem == null) {
                  await handlePopup();
                }
              }
            }
          },
        );
      },
    );
  }

  Future<void> clean() async {
    await Common.uiMsgstackTable.cleanOldRecords();
  }

  Future<void> closeAllPopupScreens() async {
    CustomWidgetExample.isDialogOpen = false;
    lastUIMsgStackID = 0;
    final isForceReRegister =
        await Common.getPreferenceBool('isForceReRegister');
    // List of all popup contexts
    List<BuildContext?> popupContexts = [
      PopUpWidgets.iosStylePopupContext,
      PopUpWidgets.attendanceTicketPopupContext,
      PopUpWidgets.attendancePointsPopupContext,
      PopUpWidgets.attendanceGamePopupContext,
      PopUpWidgets.ticketSuccessPopupContext,
      PopUpWidgets.ticketWithQrPopupContext,
      PopUpWidgets.ticketWithOutQrPopupContext,
      PopUpWidgets.gameSuccessPointPopupContext,
      PopUpWidgets.gameSuccessTicketPopupContext,
      PopUpWidgets.gameFailurePopupContext,
      PopUpWidgets.registrationGamePopupContext,
      PopUpWidgets.beaconPopUpContext,
      PopUpWidgets.showHtmlPagePopUp,
      PopUpWidgets.userLoginGamePopupContext,
      PdfViewerPopup.showPdfViewerPopupContext,
      PopUpWidgets.shareLinkPopupContext,
      isForceReRegister ? RXP2AppSpecific.browserViewContext : null
    ];

    try {
      for (var popupContext in popupContexts) {
        if (popupContext != null) {
          if (!popupContext.mounted) return;
          bool isDisplayed =
              PopUpWidgets.isThereCurrentDialogShowing(popupContext);

          // Additional check for DEFUNCT StatelessElement
          // if (!isDisplayed && popupContext.toString().contains('DEFUNCT')) {
          //   isDisplayed = true;
          // }

          if (isDisplayed) {
            final nav = Navigator.of(popupContext, rootNavigator: true);
            if (nav.canPop()) {
              nav.pop();
              await Future.delayed(const Duration(seconds: 1));
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(e.toString());
      }
    }
  }

  Future<void> showNextDialog(UIMsgStackData? item) async {
    if (kDebugMode) {
      debugPrint('_showNextDialog');
    }

    if (GlobalController.isGameLaunch) {
      GlobalController.isGameLaunch = false;
      return;
    }

    if (!mounted) return;
    if (CustomWidgetExample.isDialogOpen) {
      if (lastUIMsgStackID != 0) {
        CustomWidgetExample.isDialogOpen = false;
      } else {
        return;
      }
    }
    String fName = '';
    var res = await Common.userInfoTable.getUserInfoData();
    if (res.isNotEmpty) {
      fName = res.first.firstName ?? '';
    }

    if (item != null &&
        lastUIMsgStackID != item.uIMsgStackID &&
        !CustomWidgetExample.isDialogOpen) {
      if (!GlobalController.isBubblePage) {
        CustomWidgetExample.isDialogOpen = true;
      }

      lastUIMsgStackID = item.uIMsgStackID;
      await closeAllPopupScreens();
      String systemName = await RXP2AppSpecific.getSystemName();
      if (GlobalController.isRegistered &&
          !GlobalController.isBubblePage &&
          item.popupSource == 'ATTENDANCEPOINTS') {
        if (!mounted) return;
        await _showAttendancePointsDialog(item, name: fName);
      } else if (GlobalController.isRegistered &&
          !GlobalController.isBubblePage &&
          item.popupSource == 'ATTENDANCETICKETS') {
        if (!mounted) return;
        await _showAttendanceTicketDialog(item, name: fName);
      } else if (GlobalController.isRegistered &&
          !GlobalController.isBubblePage &&
          item.popupSource == 'ATTENDANCEHTMLGAME') {
        if (!mounted) return;
        await _showAttendanceGameDialog(item, name: fName);
      } else if (GlobalController.isRegistered &&
          !GlobalController.isBubblePage &&
          item.popupSource!.startsWith('GAME_PERFORMACTION')) {
        if (!mounted) return;
        await _showGameDialog(item, name: fName);
      } else if (GlobalController.isRegistered &&
          !GlobalController.isBubblePage &&
          item.popupSource == 'GAME_APPREG') {
        if (item.attendanceGameInfo!.isNotEmpty) {
          var jsonData =
              Common.decodeBase64String(item.attendanceGameInfo.toString());
          var jsonDataMap = json.decode(jsonData.toString());
          List<dynamic> gameData =
              jsonDataMap['PatronAdditionData']['GameData'];

          var playGameCaption = '';
          var url = '';
          var txID = '';
          var txDID = '';
          var gameTxID = '';

          for (var game in gameData) {
            url = game['URL'];
            txID = game['TxID'];
            txDID = game['TxDID'];
            gameTxID = game['GameTxID'];
            String captions = game['Captions'];
            if (captions.contains('|')) {
              List<String> captionParts = captions.split('|');
              playGameCaption = captionParts[0].trim();
              // debugPrint('Play Game: $playGameCaption');
            }
          }
          String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
              gameTxID, 'MYOFFERS', 'LOADHTMLGAMEURL', '', '', txID, txDID);
          await Future.delayed(const Duration(milliseconds: 1500));
          if (!mounted) return; //RX_TESTING
          await PopUpWidgets.registrationGame(
            context,
            gameCount: '1',
            buttonText: playGameCaption,
            title: fName.toString(),
            close: () async {
              lastUIMsgStackID = 0;

              await Common.setPreferenceString(
                  'RegistrationGameData', item.attendanceGameInfo ?? '');
              await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
              CustomWidgetExample.isDialogOpen = false;
              await Common.handleSilentPush(
                  Common.getUpdateRecordPack(ITEM_MYOFFERS));
              // await Common.handleSilentPush(Item.getItemText(ITEM_MYOFFERS));
              await handlePopup();

              if (!mounted) return; //RX_TESTING
              safePop(context, rootNavigator: true);
            },
            onPressed: () async {
              await Common.setPreferenceString(
                  'RegistrationGameData', item.attendanceGameInfo ?? '');

              lastUIMsgStackID = 0;
              await Common.handleSilentPush(
                  Common.getUpdateRecordPack(ITEM_MYOFFERS));

              // debugPrint(item.attendanceGameInfo.toString());
              GlobalController.isBubblePage = true;
              if (!mounted) return; //RX_TESTING
              safePop(context, rootNavigator: true);
              PersistentNavBarNavigator.pushNewScreen(
                context,
                screen: WebView(
                  gameB64: item.attendanceGameInfo.toString(),
                  clickevent: url,
                  input: updateInfoString,
                  title: '',
                  itemType: 'MYOFFERS',
                  transId: txID,
                  gamePurpose: 'GAME_APPREG',
                ),
                withNavBar: false,
              ).then((result) async {
                lastUIMsgStackID = 0;

                await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
                CustomWidgetExample.isDialogOpen = false;
              });
              await handlePopup();
            },
          );
        }
      } else if (GlobalController.isRegistered &&
          !GlobalController.isBubblePage &&
          item.popupSource != null &&
          item.popupSource!.startsWith('PERFORMACTION_')) {
        if (!mounted) return; //RX_TESTING
        await PopUpWidgets.ticketSuccess(
          context,
          content: item.performActionMessage,
          imgUrl: item.performActionImageURL,
          title: item.itemTitle,
          close: () async {
            lastUIMsgStackID = 0;

            await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
            CustomWidgetExample.isDialogOpen = false;
            await Common.handleSilentPush(
                Common.getUpdateRecordPack(ITEM_MYOFFERS));
            await handlePopup();

            if (!mounted) return; //RX_TESTING
            safePop(context, rootNavigator: true);
          },
          ok: () async {
            lastUIMsgStackID = 0;

            await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
            CustomWidgetExample.isDialogOpen = false;
            await Common.handleSilentPush(
                Common.getUpdateRecordPack(ITEM_MYOFFERS));
            if (!mounted) return;
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
            // PersistentNavBarNavigator.pushNewScreen(
            //   context,
            //   screen: CustomWidgetExample(
            //     menuScreenContext: context,
            //     // dirPath: widget.dirPath,
            //     initIndex: 2,
            //   ),
            //   withNavBar: false, // OPTIONAL VALUE. True by default.
            // );
            CustomWidgetExample.updateIndex(2);
            await handlePopup();
          },
        );
      } else if (
          // isLoggedIn &&
          !GlobalController.isBubblePage &&
              item.popupSource!.startsWith('LOCATIONOFFER_')
          // &&
          /*!PopUpWidgets.beaconPopUpContext.toString().contains('DEFUNCT')*/
          // (!PopUpWidgets.beaconPopUpContext
          //         .toString()
          //         .contains('DEFUNCT') ||
          //     msUpdateBeacon)
          ) {
        String nodeID = item.nodeID.toString();
        final nodeDataList =
            await getDataByNodeID(int.parse(nodeID.toString()));
        if (nodeDataList.isNotEmpty) {
          String discription = Common.replaceNullsWithEmpty(
              nodeDataList[0]['nodeEntryImagePath']);
          String nodeDescription =
              Common.replaceNullsWithEmpty(nodeDataList[0]["nodeDescription"]);
          String compTypeButtonText = Common.replaceNullsWithEmpty(
              nodeDataList[0]["compTypeButtonText"]);
          List confirmText = compTypeButtonText.split('|');
          int itemTransactionID = nodeDataList[0]["itemTransactionID"] ?? 0;
          int itemTransactionDetailID =
              nodeDataList[0]["itemTransactionDetailID"] ?? 0;
          String uri =
              "TXID=$itemTransactionID&TXDID=$itemTransactionDetailID&uniqueid=&smartSID=";
          String compTypeDescription = Common.replaceNullsWithEmpty(
              nodeDataList[0]["compTypeDescription"]);
          String compTypeImageURL =
              Common.replaceNullsWithEmpty(nodeDataList[0]["compTypeImageURL"]);
          // await closeAllPopupScreens();
          if (!GlobalController.isBubblePage) {
            msUpdateBeacon = false;
            await Future.delayed(Duration.zero);
            if (!mounted) return; //RX_TESTING
            PopUpWidgets.beaconPopUp(
              context,
              confirmTexts: confirmText[0].toString(),
              title: nodeDescription,
              content: discription,
              registered: GlobalController.isRegistered,
              isLogIn: GlobalController.isLogIn,
              cancel: () async {
                bool registerStatus = await Common.userInfoTable.isRegistered();
                String logInStatus =
                    await Common.userInfoTable.getLoggedInStatus();
                if (registerStatus && logInStatus == '1') {
                  lastUIMsgStackID = 0;

                  await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
                  CustomWidgetExample.isDialogOpen = false;
                  // await Common.handleSilentPush(
                  //     Common.getUpdateRecordPack(ITEM_MYOFFERS));
                  await handlePopup();
                  if (!mounted) return; //RX_TESTING
                  safePop(context, rootNavigator: true);
                  // deleteBeaconPrefs();
                  PopUpWidgets.beaconPopUpContext = null;
                } else {
                  if (!mounted) return; //RX_TESTING
                  safePop(context, rootNavigator: true);
                  await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);

                  // await Common.handleSilentPush(
                  //     Common.getUpdateRecordPack(ITEM_MYOFFERS));
                  if (RXP2AppSpecific.browserViewItemtype.toUpperCase() !=
                      Item.getItemText(ITEM_MEMBER).toUpperCase()) {
                    if (!mounted) return; //RX_TESTING
                    if (registerStatus) {
                      await userLogin(context);
                    } else {
                      await redirectToRegisterPage(context);
                    }
                  }
                  if (!RXP2AppSpecific.browserGuest &&
                      RXP2AppSpecific.browserViewItemtype.toUpperCase() !=
                          Item.getItemText(ITEM_MEMBER).toUpperCase()) {
                    RXP2AppSpecific.browserViewItemtype = '';
                  }
                  CustomWidgetExample.isDialogOpen = false;
                  lastUIMsgStackID = 0;
                }
              },
              ok: () async {
                CustomWidgetExample.isDialogOpen = false;
                String errorMessage =
                    await Common.messageTable.getMessagesByCode('100');
                if (await RXCommon.isInternetConnected() == false) {
                  if (!mounted) return; //RX_TESTING
                  PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
                } else {
                  lastUIMsgStackID = 0;

                  await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);

                  await Common.handleSilentPush(
                      Common.getUpdateRecordPack(ITEM_MYOFFERS));
                  await handlePopup();
                  if (!mounted) return; //RX_TESTING
                  safePop(context, rootNavigator: true);
                  CommandCall cmd = CommandCall();
                  final result = await cmd.getClickItem202(
                      "PROMOTION",
                      itemTransactionID.toString(),
                      itemTransactionDetailID.toString(),
                      uri);
                  if (result['errorCode'] == '0' &&
                      result['serverResult'] == true) {
                    String errorMsg = result['errorMessage'] ?? '';
                    String modifiedString =
                        result['responseData'].replaceAll("|", "");
                    if (kDebugMode) {
                      debugPrint(modifiedString);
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
                            performActionMessage: d.Value(errorMsg.isEmpty
                                ? "Your offer was claimed successfully"
                                : errorMsg),
                            performActionImageURL: d.Value(compTypeImageURL),
                            itemTitle: d.Value(compTypeDescription),
                            recordedDateTime: d.Value(formattedCurrentDate)),
                        'PERFORMACTION');
                  } else if (result['responseData'] == '' &&
                      result['serverResult'] == false) {
                    if (!mounted) return; //RX_TESTING
                    RXP2AppSpecific.handleSignIn(
                        result['errorCode'],
                        result['responseData'],
                        result['serverResult'].toString(),
                        context);
                  } else if (result['responseData'].isNotEmpty &&
                      result['serverResult'] == false) {
                    if (!mounted) return; //RX_TESTING
                    RXP2AppSpecific.handleSignIn(
                        result['errorCode'],
                        result['responseData'],
                        result['serverResult'].toString(),
                        context);
                  }
                }
              },
            );
          }
        } else {
          nodeDataList.clear();
          if (kDebugMode) {
            debugPrint('No data found for the nodeID: $nodeID');
          }
        }
      } else if (item.popupSource!.startsWith('NOTIFICATION_')) {
        if (item.performActionMessage!.isNotEmpty) {
          await Future.delayed(const Duration(milliseconds: 400));
          if (!mounted) return;
          await PopUpWidgets.iosStylePopup(
            context,
            systemName,
            item.performActionMessage!,
            ok: () async {
              lastUIMsgStackID = 0;

              await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
              await rxp2LocalNotificationsPlugin.cancel(pushPopupNotificationId);
              CustomWidgetExample.isDialogOpen = false;
              await Common.handleSilentPush(
                  Common.getUpdateRecordPack(ITEM_MYOFFERS));
              await handlePopup();
              // if (!mounted) return; //RX_TESTING
              // safePop(context, rootNavigator: true);
            },
          );
        }
      } else if (item.popupSource!.startsWith('COMP_NOTIFICATION_')) {
        if (item.performActionMessage!.isNotEmpty) {
          await Future.delayed(const Duration(milliseconds: 400));
          if (!mounted) return;
          final uriData = Uri.parse(item.performActionImageURL!.toString());
          final itemType = uriData.queryParameters['ITEMTYPE'];
          final transId = uriData.queryParameters['TXID'];
          final cancelButtonName = uriData.queryParameters['CANCEL'];
          final okButtonName = uriData.queryParameters['OK'];
          if (!mounted) return; //RX_TESTING
          await PopUpWidgets.iosStylePopupForCompRedirect(
            context,
            systemName,
            item.performActionMessage!,
            item.performActionImageURL!,
            okButtonName!,
            cancelButtonName!,
            cancel: () async {
              lastUIMsgStackID = 0;
              await Common.uiMsgstackTable
                  .deleteItem(item.uIMsgStackID);
              await rxp2LocalNotificationsPlugin
                  .cancel(pushPopupNotificationId);
              CustomWidgetExample.isDialogOpen = false;
              await Common.handleSilentPush(
                  Common.getUpdateRecordPack(ITEM_MYOFFERS));
              await handlePopup();
            },
            ok: () async {
              lastUIMsgStackID = 0;
              await Common.uiMsgstackTable
                  .deleteItem(item.uIMsgStackID);
              await rxp2LocalNotificationsPlugin
                  .cancel(pushPopupNotificationId);
              CustomWidgetExample.isDialogOpen = false;
              await Common.handleSilentPush(
                  Common.getUpdateRecordPack(ITEM_MYOFFERS));
              await handlePopup();
              if (!mounted) return;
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
            },
          );
        }
      } else if (item.popupSource! == 'PROFILEUPDATEPUSH') {
        if (GlobalController.isRegistered &&
            !GlobalController.isBubblePage &&
            await Common.userInfoTable.getLoggedInStatus() == '1') {
          await Future.delayed(const Duration(milliseconds: 200));
          SharedPreferences prefs = await SharedPreferences.getInstance();
          int sharedItem = prefs.getInt('refreshItemtype') ?? 0;
          if (sharedItem == ITEM_PROFILEUPDATE) {
            prefs.remove('refreshItemtype');
          }
          RXP2AppSpecific.browserViewInnerContext = null;
          RXP2AppSpecific.browserViewContext = null;
          if (!mounted) return; //RX_TESTING
          await PopUpWidgets.iosStylePopup(
              context, systemName, 'Profile updated successfully',
              ok: () async {
            try {
              lastUIMsgStackID = 0;

              await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
              await Common.uiMsgstackTable
                  .deleteItemWithSource(item.popupSource ?? '');

              CustomWidgetExample.isDialogOpen = false;

              if (!mounted) return;

              /// 1️⃣ Close only the dialog (NOT entire root stack)
              if (Navigator.of(context, rootNavigator: true).canPop()) {
                Navigator.of(context, rootNavigator: true).pop();
              }

              /// 2️⃣ If this was profile update case
              if (RXP2AppSpecific.profileupdate == 'profileupdate') {
                RXP2AppSpecific.profileupdate = '';
              }

              /// 3️⃣ Switch to tab index 1 (More tab)
              CustomWidgetExample.updateIndex(1);

              /// 4️⃣ Small delay ensures tab switch completes before popup handling
              await Future.delayed(const Duration(milliseconds: 200));

              /// 5️⃣ Call your popup handler safely
              await handlePopup();
            } catch (e) {
              if (kDebugMode) {
                debugPrint("Error in Back to More : $e");
              }
            }
          });
        } else {
          lastUIMsgStackID = 0;
          await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
          CustomWidgetExample.isDialogOpen = false;
        }
      } else if (item.popupSource! == 'REMOVEPASSUPDATE') {
        lastUIMsgStackID = 0;
        await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
        String passTypeIDBase64 = item.performActionMessage ?? '';

        SharedPreferences prefs = await SharedPreferences.getInstance();
        int sharedItem = prefs.getInt('refreshItemtype') ?? 0;
        if (sharedItem == REMOVE_PASS) {
          await prefs.remove('refreshItemtype');
        }

        if (passTypeIDBase64.isNotEmpty && Platform.isIOS) {
          await RXP2AppSpecific().removePass(passTypeIDBase64);
        }
        CustomWidgetExample.isDialogOpen = false;
        await handlePopup();
      } else if (item.popupSource! == 'APPUPDATE') {
        lastUIMsgStackID = 0;
        String forceUpdateData = item.itemTitle ?? '';
        String appUpdateMsg = item.performActionMessage ?? '';
        SharedPreferences prefs = await SharedPreferences.getInstance();
        int sharedItem = prefs.getInt('refreshItemtype') ?? 0;
        if (sharedItem == REMOVE_PASS) {
          await prefs.remove('refreshItemtype');
        }
        List<String> data = forceUpdateData.split('|');
        int forceUpdateFlag = int.parse(data[0]);
        // String appleId = data[1];
        // int appVersion = int.parse(data[2]);
        await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
        if (forceUpdateFlag != 0) {
          prefs.setInt('isUpdateAvailable', forceUpdateFlag);
          prefs.setString('updateMessage', appUpdateMsg);
          final upgrader = Upgrader(
            debugLogging: true,
            debugDisplayAlways: true, // always show popup during testing
            durationUntilAlertAgain: Duration.zero,
            languageCode: "en",
            messages: UpgraderMessages(code: "en"),
            countryCode: "AU",
            minAppVersion: "1.0.0",
          );

          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await upgrader.initialize(); // ensure Upgrader data loaded

            if (!mounted) return;

            showUpgradeDialog(
              context: context,
              updateFlag: forceUpdateFlag,
              updateMessage: appUpdateMsg,
              upgrader: upgrader,
              dialogStyle: Platform.isIOS
                  ? UpgradeDialogStyle.cupertino
                  : UpgradeDialogStyle.material,
            );
          });
          // PopUpWidgets.iosStylePopup(
          //   context,
          //   Constant.systemID,
          //   await Common.messageTable.getMessagesByCode('212'),
          //   ok: () {
          //     safePop(context, rootNavigator: true);
          //     CustomWidgetExample.updateIndex(0);
          //   },
          // );
        } else {
          await prefs.remove('updateMessage');
          prefs.setInt('isUpdateAvailable', forceUpdateFlag);
          if (kDebugMode) {
            debugPrint('up to date');
          }
        }
        CustomWidgetExample.isDialogOpen = false;
        await handlePopup();
      }
    } else {
      if (kDebugMode) {
        debugPrint("No records found.");
      }
    }
  }

  Future<void> performOperations(BuildContext context, int uIMsgStackID) async {
    // Set initial variables
    lastUIMsgStackID = 0;
    CustomWidgetExample.isDialogOpen = false;

    try {
      await Common.uiMsgstackTable.deleteItem(uIMsgStackID);
      CustomWidgetExample.isDialogOpen = false;
      await Common.handleSilentPush(Common.getUpdateRecordPack(ITEM_MYOFFERS));

      await handlePopup();
      if (!context.mounted) return;
      Navigator.pop(context);
      if (kDebugMode) {
        debugPrint('All operations completed successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error performing operations: $e');
      }
    }
  }

  Future<List<Map<String, dynamic>>> getDataByNodeID(int nodeID) async {
    List<Map<String, dynamic>> allData = await Common.nodesTable.getAllData();
    List<Map<String, dynamic>> filteredData = allData.where((item) {
      return item['nodeID'] == nodeID;
    }).toList();

    return filteredData;
  }

  Future<void> _showGameDialog(UIMsgStackData item, {String? name}) async {
    await Future.delayed(const Duration(seconds: 2));
    var performActionMessage = item.performActionMessage;
    var parts = performActionMessage!.split('~');
    var base64String = parts.isNotEmpty ? parts.first : '';
    var urlString = parts.last;
    var uri = Uri.parse(urlString);
    var queryParameters = uri.queryParametersAll;
    var message = '';
    var success = queryParameters['success']?.first;
    var tickets = queryParameters['tickets']?.first;
    var points = queryParameters['points']?.first;
    var msgB64 = base64.decode(queryParameters['message']!.first);
    var decodedString = utf8.decode(msgB64);
    message = decodedString;
    var gameName = '';
    try {
      var decodedBytes = base64.decode(base64String);
      var decodedString = utf8.decode(decodedBytes);
      if (decodedString.isNotEmpty) {
        try {
          final data = json.decode(decodedString);

          var gameData = data['PatronAdditionData']['GameData'];
          if (gameData is List) {
            for (var game in gameData) {
              setState(() {
                gameName = game['Name'];
              });
            }
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Error parsing JSON: $e');
          }
        }
      } else {
        if (kDebugMode) {
          debugPrint('No JSON data found in decoded string');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error decoding base64: $e');
      }
    }
    if (success == '1') {
      if (tickets != null && tickets.isNotEmpty) {
        if (!mounted) return; //RX_TESTING
        await PopUpWidgets.gameSuccessTicket(context,
            ticket: tickets.toString(), gameName: gameName, close: () async {
          lastUIMsgStackID = 0;

          await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
          CustomWidgetExample.isDialogOpen = false;
          await Common.handleSilentPush(
              Common.getUpdateRecordPack(ITEM_MYOFFERS));

          await handlePopup();
          if (!mounted) return;
          safePop(context, rootNavigator: true);
        }, ok: () async {
          lastUIMsgStackID = 0;

          await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
          CustomWidgetExample.isDialogOpen = false;

          await Common.handleSilentPush(
              Common.getUpdateRecordPack(ITEM_MYOFFERS));
          if (!mounted) return;
          Navigator.of(PopUpWidgets.gameSuccessTicketPopupContext!).pop();
          final rootNav = Navigator.of(context, rootNavigator: true);
          if (rootNav.canPop()) {
            rootNav.popUntil((route) => route.isFirst);
          }
          CustomWidgetExample.updateIndex(2);
          await handlePopup();
        });
      }
      if (points != null && points.isNotEmpty) {
        if (!mounted) return;
        await PopUpWidgets.gameSuccessPoint(context,
            point: points.toString(), gameName: gameName, close: () async {
          lastUIMsgStackID = 0;

          await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
          CustomWidgetExample.isDialogOpen = false;

          await handlePopup();
          if (!mounted) return;
          safePop(context, rootNavigator: true);
        }, ok: () async {
          lastUIMsgStackID = 0;

          await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
          CustomWidgetExample.isDialogOpen = false;
          if (!mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: CustomWidgetExample(
              menuScreenContext: context,
              // dirPath: widget.dirPath,
              initIndex: 1,
            ),
            withNavBar: false, // OPTIONAL VALUE. True by default.
          );
          await handlePopup();
        });
      }
      /*   else {
            lastUIMsgStackID = 0;
            await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
            // safePop(context, rootNavigator: true);
            CustomWidgetExample.isDialogOpen = false;
          } */
    } else {
      var msgData = message.isEmpty ? "Better luck next time" : message;
      if (!mounted) return;
      await PopUpWidgets.gameFailure(
        context,
        name: name,
        svgPath: AppAssets.wtlcGameLoss,
        message: msgData,
        close: () async {
          lastUIMsgStackID = 0;

          if (!mounted) return;
          await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);

          CustomWidgetExample.isDialogOpen = false;
          /*  await Common.handleSilentPush(
              Common.getUpdateRecordPack(ITEM_MYOFFERS)); */
          // await Common.handleSilentPush(Item.getItemText(ITEM_MYOFFERS));
          await handlePopup();
          if (!mounted) return;
          safePop(context, rootNavigator: true);
        },
      );
    }
  }

  Future<void> handlePopup() async {
    // await Future.delayed(const Duration(milliseconds: 1000));
    isProcessing = false;
  }

  Future<void> _showAttendancePointsDialog(UIMsgStackData item,
      {String? name}) async {
    await Future.delayed(const Duration(milliseconds: 1500)); // 2 sec delay
    if (!mounted) return; //RX_TESTING
    await PopUpWidgets.attendancePoints(
      context,
      title: name.toString(),
      points: item.attendancePoints ?? '0',
      close: () async {
        lastUIMsgStackID = 0;
        await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
        CustomWidgetExample.isDialogOpen = false;

        // if (PopUpWidgets.attendancePointsPopupKey.currentContext != null) {
        //   safePop(context);
        // }

        bool isDisplay = PopUpWidgets.isThereCurrentDialogShowing(
            PopUpWidgets.attendancePointsPopupContext!);
        await handlePopup();
        if (isDisplay) {
          Navigator.of(PopUpWidgets.attendancePointsPopupContext!,
                  rootNavigator: true)
              .pop();
        }

        // if (PopUpWidgets.attendancePointsPopupKey.currentContext?.mounted ??
        //     false) {
        //   Navigator.of(PopUpWidgets.attendancePointsPopupKey.currentContext!)
        //       .pop();
        // }
        //  if (!context.mounted) return;

        // Navigator.of(PopUpWidgets.attendancePointsPopupContext,
        //         rootNavigator: true)
        //     .pop();
        // _showNextDialog();
      },
      onPressed: () async {
        lastUIMsgStackID = 0;
        await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
        CustomWidgetExample.isDialogOpen = false;

        if (!mounted) return;
        // PersistentNavBarNavigator.pushNewScreen(
        //   context,
        //   screen: CustomWidgetExample(
        //     menuScreenContext: context,
        //     // dirPath: widget.dirPath,
        //     initIndex: 4,
        //   ),
        //   withNavBar: false, // OPTIONAL VALUE. True by default.
        // );
        Navigator.of(PopUpWidgets.attendancePointsPopupContext!).pop();
        final rootNav = Navigator.of(context, rootNavigator: true);
        if (rootNav.canPop()) {
          rootNav.popUntil((route) => route.isFirst);
        }
        CustomWidgetExample.updateIndex(1);
        await handlePopup();

        // _showNextDialog();
      },
    );
  }

  Future<void> _showAttendanceTicketDialog(UIMsgStackData items,
      {String? name}) async {
    await Future.delayed(const Duration(milliseconds: 1500)); // 2 sec delay
    if (!mounted) return;
    await PopUpWidgets.attendanceTicket(
      context,
      count: items.attendanceTicketCount ?? '0',
      title: name.toString(),
      close: () async {
        lastUIMsgStackID = 0;

        await Common.uiMsgstackTable.deleteItem(items.uIMsgStackID);
        CustomWidgetExample.isDialogOpen = false;
        await Common.handleSilentPush(
            Common.getUpdateRecordPack(ITEM_MYOFFERS));
        bool isDisplay = PopUpWidgets.isThereCurrentDialogShowing(
            PopUpWidgets.attendanceTicketPopupContext!);
        await handlePopup();
        if (isDisplay) {
          Navigator.of(PopUpWidgets.attendanceTicketPopupContext!,
                  rootNavigator: true)
              .pop();

          // await Common.uiMsgstackTable.writeUIMsgStackData(
          //     UIMsgStackCompanion(
          //         popupSource: const d.Value(ONLINE_POINT),
          //         recordedDateTime: d.Value(Common.getCurrentDate()),
          //         attendanceTicketCount: d.Value('10'.toString()),
          //         performActionMessage:
          //             d.Value('Successfully claimed a ticket')),
          //     ONLINE_POINT);
        }

        // if (PopUpWidgets.attendanceTicketPopupKey.currentState?.mounted ??
        //     false) {
        //   Navigator.of(PopUpWidgets.attendanceTicketPopupKey.currentContext!)
        //       .pop();
        // }

        // if (PopUpWidgets.attendanceTicketPopupKey.currentContext != null) {
        //   safePop(context);
        // }

        // if (!context.mounted) return;
        // safePop(context, rootNavigator: true);
        // _showNextDialog();
      },
      onPressed: () async {
        lastUIMsgStackID = 0;
        if (!mounted) return;
        await Common.uiMsgstackTable.deleteItem(items.uIMsgStackID);
        CustomWidgetExample.isDialogOpen = false;

        await handlePopup();
        if (!mounted) return;
        Navigator.of(PopUpWidgets.attendanceTicketPopupContext!).pop();
        final rootNav = Navigator.of(context, rootNavigator: true);
        if (rootNav.canPop()) {
          rootNav.popUntil((route) => route.isFirst);
        }
        CustomWidgetExample.updateIndex(2);
        // PersistentNavBarNavigator.pushNewScreen(
        //   context,
        //   screen: CustomWidgetExample(
        //     menuScreenContext: context,
        //     initIndex: 1,
        //   ),
        //   withNavBar: false,
        // );
      },
    );
  }

  Future<void> _showAttendanceGameDialog(UIMsgStackData item,
      {String? name}) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    var jsonData =
        Common.decodeBase64String(item.attendanceGameInfo.toString());
    Map<String, dynamic> jsonDataMap = json.decode(jsonData);
    List<dynamic> gameData = jsonDataMap['PatronAdditionData']['GameData'];
    var playGameCaption = '';
    var url = '';
    var txID = '';
    var txDID = '';
    var gameTxID = '';

    for (var game in gameData) {
      url = game['URL'];
      txID = game['TxID'];
      txDID = game['TxDID'];
      gameTxID = game['GameTxID'];
      String captions = game['Captions'];
      if (captions.contains('|')) {
        List<String> captionParts = captions.split('|');
        playGameCaption = captionParts[0].trim();
        // debugPrint('Play Game: $playGameCaption');
      }
    }
    String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
        gameTxID, '', 'LOADHTMLGAMEURL', '', '', txID, txDID);

    await Future.delayed(const Duration(seconds: 2)); // 2 sec delay
    if (!mounted) return;
    await PopUpWidgets.attendanceGame(
      context,
      svgPath: AppAssets.attendanceGame,
      gameCount: '1',
      buttonText: playGameCaption,
      title: name.toString(),
      close: () async {
        await Common.setPreferenceString(
            'AttendanceGameData', item.attendanceGameInfo ?? '');
        await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
        CustomWidgetExample.isDialogOpen = false;
        await Common.handleSilentPush(
            Common.getUpdateRecordPack(ITEM_MYOFFERS));
        lastUIMsgStackID = 0;
        /*     await Common.handleSilentPush(
            await Common.getUpdateRecordPack(ITEM_MYOFFERS)); */
        // if (!context.mounted) return;
        // await Common.handleSilentPush(Item.getItemText(ITEM_MYOFFERS));
        await handlePopup();
        if (!mounted) return; //RX_TESTING
        safePop(context, rootNavigator: true);
      },
      onPressed: () async {
        await Common.setPreferenceString(
            'AttendanceGameData', item.attendanceGameInfo ?? '');

        lastUIMsgStackID = 0;
        await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
        CustomWidgetExample.isDialogOpen = false;
        await Common.handleSilentPush(
            Common.getUpdateRecordPack(ITEM_MYOFFERS));
        GlobalController.isBubblePage = true;
        /*    await Common.handleSilentPush(
            await Common.getUpdateRecordPack(ITEM_MYOFFERS)); */
        if (!mounted) return; //RX_TESTING
        // Pop the dialog first, then push WebView after the frame completes
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop();
        }
        // Wait for the pop to complete before pushing
        await Future.delayed(const Duration(milliseconds: 100));
        if (!mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: WebView(
            gameB64: item.attendanceGameInfo.toString(),
            clickevent: url,
            input: updateInfoString,
            title: '',
            itemType: 'MYOFFERS',
            transId: txID,
            gamePurpose: 'ATTENDANCEHTMLGAME',
          ),
          withNavBar: false,
        );
        await handlePopup();
        /* .then((result) async {
          await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
          CustomWidgetExample.isDialogOpen = false;
         // await Common.handleSilentPush(Item.getItemText(ITEM_MYOFFERS));
        } );*/
      },
    );
  }

  Future<void> navigateHome() async {
    // Do not block navigation with a "no internet" popup - connectivity check is
    // unreliable (e.g. returns false in simulator or right after reconnecting).
    // Just navigate home; My Rewards will show cached data or empty state.
    if (isMyRewards == true) {
      setState(() {
        isMyRewards = false;
      });
    }
    CustomWidgetExample.updateIndex(0);
  }

  Future<void> _fetchAndProcessData() async {
    List selectedInterest = [];

    List interestList = [];
    // 1. Get device configuration data and storage path
    var res = await Common.deviceConfigTable.getDeviceConfigData();
    // 2. Retrieve and process interest data
    if (res.isNotEmpty) {
      var tagsJsonB64 =
          jsonDecode(Common.decodeBase64String(res[0].tagsJsonB64.toString()));
      if (tagsJsonB64[0]['Type'] == 'Interest') {
        interestList.clear(); // Clear existing bubbles before processing
        for (var item in tagsJsonB64) {
          if (item['Type'] == 'Interest' &&
              item['Tags'] != null &&
              item['Tags'] is List) {
            for (var tag in item['Tags']) {
              if (tag['Cap'] != null &&
                  tag['ImgURL'] != null &&
                  tag['TagID'] != null) {
                interestList.add(tag);
              }
            }
          }
        }

        // 3. Retrieve and apply user selections
        if (GlobalController.isRegistered) {
          selectedInterest.clear();
          var res = await Common.userInfoTable.getUserInfoData();
          var tagsJsonB64 = jsonDecode(
              Common.decodeBase64String(res[0].patronTagsB64.toString()));

          List interestsTagIDList = tagsJsonB64['Interest'] ??
              []; // Handle potential absence of 'Interest' key

          // Combine debug printing for clarity

          if (kDebugMode) {
            debugPrint('Retrieved interests: $interestsTagIDList');

            debugPrint('Retrieved bubbles: $interestList');
          }

          // Batch collect interests first, then update state once
          final newInterests = <String>[];
          for (int i = 0; i < interestList.length; i++) {
            String tagID = interestList[i]['TagID'];
            bool tagIDExists = interestsTagIDList.any((data) {
              return data["TagID"] == tagID;
            });
            if (tagIDExists) {
              newInterests.add(interestList[i]["Cap"]);
            }
          }
          if (newInterests.isNotEmpty) {
            setState(() {
              selectedInterest.addAll(newInterests);
            });
          }

          if (kDebugMode) {
            debugPrint('-------------------------------$selectedInterest');
          }
        } else {
          // 4. Retrieve selections from SharedPreferences (if Non-registered user)
          try {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            List<String>? storedIndexes =
                prefs.getStringList('selectedIndexes');
            if (storedIndexes != null) {
              var selectedIndexes = storedIndexes.map(int.parse).toList();
              // Batch collect interests first, then update state once
              final newInterests = <String>[];
              for (int index in selectedIndexes) {
                if (index >= 0 && index < interestList.length) {
                  newInterests.add(interestList[index]["Cap"]);
                }
              }
              if (newInterests.isNotEmpty) {
                setState(() {
                  selectedInterest.addAll(newInterests);
                });
              }
              if (kDebugMode) {
                debugPrint('-------------------------------$selectedInterest');
              }
            } else {
              setState(() {
                selectedInterest = [];
              });
              if (kDebugMode) {
                debugPrint('-------------------------------$selectedInterest');
              }
            }
          } catch (error) {
            if (kDebugMode) {
              debugPrint('Error retrieving selected indexes: $error');
            }
          }
        }
      } else {
        if (kDebugMode) {
          debugPrint('none');
        }
      }
    }
  }

  @override
  void dispose() {
    CustomWidgetExample.onTab3Selected = null;
    CustomWidgetExample.onBubbleUpdateComplete = null;
    // RefreshService.routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose(); // Properly dispose controller
    super.dispose();
  }

  List<Widget> _buildScreens() => [
        HomePage(
          logout: isLogged!,
          menuScreenContext: widget.menuScreenContext,
          hideStatus: _hideNavBar,
          // dirPath: widget.dirPath,
          onScreenHideButtonPressed: () {
            setState(() {
              _hideNavBar = !_hideNavBar;
            });
            // ignore: unused_label
            settings:
            const RouteSettings(name: 'homepage');
          },
          // logout:widget.logout??1
        ),
        visibilitycheck(
          patronAuthHTMLData,
          GlobalController.isRegistered,
          widget.menuScreenContext,
          _hideNavBar, // hiding nav bar
          0,
          '',
          GlobalController.isLogIn,
          () {
            setState(() {
              _hideNavBar = !_hideNavBar;
            });
          },
          userInfo,
        ),

        visibilitycheck(
          patronAuthHTMLData,
          GlobalController.isRegistered,
          widget.menuScreenContext,
          _hideNavBar, // hiding nav bar
          ITEM_MYOFFERS,
          Strings.footerTextIndex2,
          GlobalController.isLogIn,
          () {
            setState(() {
              _hideNavBar = !_hideNavBar;
            });
          },
          userInfo,
        ),
        ItemPage(
          menuScreenContext: widget.menuScreenContext,
          hideStatus: _hideNavBar,
          onScreenHideButtonPressed: () {
            setState(() {
              _hideNavBar = !_hideNavBar;
            });
          },
          itemType: ITEM_PROMOTION,
          title: Strings.footerTextIndex1,
          headerType: 0,
          isFavFooterPage: 0,
          showBackButton: false, // No back button for main tab pages
        ),
        FeaturesPage(
          menuScreenContext: widget.menuScreenContext,
        ),
        // visibilitycheck(patronAuthHTMLData, isLoggedIn,
        //     widget.menuScreenContext, true, 0, '', isLogIn, userInfo),
      ];

  List<PersistentBottomNavBarItem> _navBarsItems() {
    return [
      PersistentBottomNavBarItem(
        icon: svgPicture(
            assetPath: FooterImages.home,
            color: _controller!.index == 0
                ? ThemeColors.footerActiveColor // Active color
                : ThemeColors.secondaryColor,
            height: 24,
            width: 24),
        title: Strings.footerTextIndex0,
        activeColorPrimary: ThemeColors.footerActiveColor,
        inactiveColorPrimary: ThemeColors.footerInActiveColor,
        inactiveIcon: svgPicture(
          assetPath: FooterImages.home,
          color: ThemeColors.footerInActiveColor,
          height: 24,
          width: 24,
        ),
      ),
      PersistentBottomNavBarItem(
        icon: svgPicture(
          assetPath: FooterImages.profile,
          color: _controller!.index == 1
              ? ThemeColors.footerActiveColor // Active color
              : ThemeColors.secondaryColor,
          height: 24,
          width: 24,
        ),
        title: Strings.footerTextIndex1,
        activeColorPrimary: ThemeColors.footerActiveColor,
        inactiveColorPrimary: ThemeColors.footerInActiveColor,
        inactiveIcon: svgPicture(
          assetPath: FooterImages.profile,
          color: ThemeColors.footerInActiveColor,
          height: 24,
          width: 24,
        ),
      ),
      PersistentBottomNavBarItem(
        icon: svgPicture(
          assetPath: FooterImages.rewards,
          color: _controller!.index == 2
              ? ThemeColors.footerActiveColor // Active color
              : ThemeColors.secondaryColor,
          height: 24,
          width: 24,
        ),
        title: Strings.footerTextIndex2,
        activeColorPrimary: ThemeColors.footerActiveColor,
        inactiveColorPrimary: ThemeColors.footerInActiveColor,
        inactiveIcon: svgPicture(
          assetPath: FooterImages.rewards,
          color: ThemeColors.footerInActiveColor,
          height: 24,
          width: 24,
        ),
      ),
      PersistentBottomNavBarItem(
        icon: svgPicture(
          assetPath: FooterImages.whatsOn,
          color: _controller!.index == 3
              ? ThemeColors.footerActiveColor // Active color
              : ThemeColors.secondaryColor,
          height: 24,
          width: 24,
        ),
        title: Strings.footerTextIndex3.toUpperCase(),
        activeColorPrimary: ThemeColors.footerActiveColor,
        inactiveColorPrimary: ThemeColors.footerInActiveColor,
        inactiveIcon: svgPicture(
          assetPath: FooterImages.whatsOn,
          color: ThemeColors.footerInActiveColor,
          height: 24,
          width: 24,
        ),
      ),
      PersistentBottomNavBarItem(
        icon: svgPicture(
          assetPath: FooterImages.more,
          color: _controller!.index == 4
              ? ThemeColors.footerActiveColor // Active color
              : ThemeColors.secondaryColor,
          height: 24,
          width: 24,
        ),
        title: Strings.footerTextIndex4.toUpperCase(),
        activeColorPrimary: ThemeColors.footerActiveColor,
        inactiveColorPrimary: ThemeColors.footerInActiveColor,
        inactiveIcon: svgPicture(
          assetPath: FooterImages.more,
          color: ThemeColors.footerInActiveColor,
          height: 24,
          width: 24,
        ),
      ),
    ];
  }

  @override
  Widget build(context) {
    final mediaQueryData = MediaQuery.of(context);
    final tabScaffoldBackground = ThemeService.isInitialized
        ? ThemeService.current.background
        : AppColors.background;

    return MediaQuery(
      data: mediaQueryData.copyWith(textScaler: const TextScaler.linear(1.0)),
      child: PopScope(
        canPop: false, // Prevents the app from being popped
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            if (_controller!.index != 0) {
              if (mounted) {
                setState(() {
                  _controller!.index = 0;
                  GlobalController.activeTabIndex.value = 0;
                });
              }
            }
          }
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              stops: const [0.1, 0.5, 0.7, 0.9],
              colors: [
                ThemeColors.primaryColor,
                ThemeColors.primaryColor,
                ThemeColors.white,
                ThemeColors.white,
              ],
            ),
          ),
          child: BaseScaffold(
            backgroundColor: const Color.fromARGB(0, 255, 0, 0),
            resizeToAvoidBottomInset: false,
            body: SafeArea(
              top:
                  false, // Allow content to extend under status bar (removes black band)
              bottom: false, // Allow nav bar to extend to screen edge
              left: false, // Allow nav bar to extend to left edge
              right: false, // Allow nav bar to extend to right edge
              child: SizedBox.expand(
                child: PersistentTabView.custom(
                  context,
                  handleAndroidBackButtonPress: true,
                  resizeToAvoidBottomInset: true,
                  controller: _controller,
                  backgroundColor: Colors.transparent,
                  screens: _buildScreens(),
                  itemCount: 5,
                  stateManagement: true,
                  hideNavigationBar: _hideNavBar,
                  confineInSafeArea: false,
                  navBarHeight: 70.0 +
                      MediaQuery.of(context)
                          .padding
                          .bottom, // Icons (60) + padding (10) + safe area
                  hideNavigationBarWhenKeyboardShows: false,
                  screenTransitionAnimation: const ScreenTransitionAnimation(
                      duration: Duration(microseconds: 100),
                      animateTabTransition: true),
                  customWidget: CustomNavBarWidget(
                    _navBarsItems(),
                    hideQr: _hideNavBar,
                    onItemSelected: (index) async {
                      if (kDebugMode) {
                        debugPrint(RXP2AppSpecific.profileupdate);
                      }
                      if (!isButtonDisabled) {
                        setState(() {
                          isButtonDisabled = true;
                        });
                        RXP2AppSpecific.profileupdate = 'profilepage';
            
                        setState(() {
                          isMyRewards = false;
                        });
                        backToHome();
            
                        if (GlobalController.isRegistered &&
                            GlobalController.isLogIn == '0' &&
                            (index == 1 || index == 2)) {
                          if (!context.mounted) return; //RX_TESTING
                          userLogin(context, close: () {
                            setState(() {
                              _controller!.index = 0;
                            });
                            _controller!.jumpToTab(_controller!.index);
                            safePop(context, rootNavigator: true);
                          });
                        }
                        /* if(isLoggedIn &&
                              isLogIn == '0' &&
                              (index == 1 || index == 2)) {
                            await userLogin(context, close: () {
                              setState(() {
                                _controller!.index = 0;
                              });
                              _controller!.jumpToTab(0);
                              Navigator.of(context, rootNavigator: true)
                                  .pop();
                              CustomWidgetExample.updateIndex(0);
                            });
                          } */
                        else if (GlobalController.isRegistered &&
                            index == 2 &&
                            GlobalController.isLogIn == '1') {
                          setState(() {
                            isMyRewards = true;
                          });
                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();
                          // var previousCall =
                          //     await Common.getPreferenceInt('previousCall');
                          // if (previousCall != ITEM_MYOFFERS) {
                          var isNotFirstCall = await Common.getPreferenceBool(
                              'isNotFirstCall');
            
                          if (isNotFirstCall) {
                            await prefs.setInt(
                                'refreshItemtype', ITEM_MYOFFERS);
                          }
                          // }
            
                          // await Common.handleSilentPush(
                          //     Common.getUpdateRecordPack(ITEM_MYOFFERS));
                          //   }
            
                          navigateHome();
                        } else if (index == 3) {
                          await _syncWhatsOnPromotionData(
                            refreshSource: 'footer_tap',
                            notifyWhenOfflineEmpty: true,
                          );
                        }
                        setState(
                          () {
                            _controller!.index = index;
                            GlobalController.activeTabIndex.value = index;
                          },
                        );
                        if (index == 2)
                          CustomWidgetExample.onTab2Selected?.call();
            
                        // Enable the button after a delay (e.g., 2 seconds)
                        Future.delayed(
                          const Duration(milliseconds: 500),
                          () {
                            if (mounted) {
                              // Check if the widget is still mounted before updating the state
                              setState(
                                () {
                                  isButtonDisabled = false;
                                },
                              );
                            }
                          },
                        );
                        closeWidget();
                      }
                    },
                    selectedIndex: _controller!.index,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> backToHome() async {
    try {
      final notificationContext = RXP2AppSpecific.notificationViewContext;
      final moreMenuContext = RXP2AppSpecific.moreMenuViewContext;
      if (notificationContext != null && notificationContext.mounted) {
        if (notificationContext != widget.menuScreenContext) {
          while (Navigator.canPop(notificationContext)) {
            Navigator.pop(notificationContext);
          }
        }
      } else if (moreMenuContext != null && moreMenuContext.mounted) {
        if (moreMenuContext != widget.menuScreenContext) {
          while (Navigator.canPop(moreMenuContext)) {
            Navigator.pop(moreMenuContext);
          }
        }
      } else {
        // No overlay to pop (e.g. user opened Profile from tab bar, not from More list)
        if (kDebugMode) {
          debugPrint(
              "Back to home: no overlay context (notification/moreMenu not set or already disposed).");
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Back to home: $e");
      }
    }
  }

  void closeWidget() {
    if (!isExpandPointBalance) {
      isExpandPointBalance = true;
    }
    if (!isExpandPatronWallet) {
      isExpandPatronWallet = true;
    }
    if (!isExpandInterest) {
      isExpandInterest = true;
    }
    if (!isExpandNextier) {
      isExpandNextier = true;
    }
  }
}

Widget visibilitycheck(
    htmlData,
    bool isRegistered,
    BuildContext context,
    bool hideNavBar,
    int itemType,
    String? title, // Make this nullable if it can be null
    String? logOut, // Make this nullable if it can be null
    VoidCallback onHideNavBar,
    Map<String, dynamic>? userInfo) {
  // Make this nullable if it can be null

  if (isRegistered) {
    if (itemType == 0 && (title ?? '') == '') {
      if ((logOut ?? '') == '0') {
        return const CustomDialogBoxDob();
      } else {
        // NEW UI: Using ProfileScreenNew instead of ProfilePage
        return ProfileScreenNew(
          userInfo: userInfo ?? {},
          profileScreenContext: context,
          hideStatus: hideNavBar,
          onScreenHideButtonPressed: onHideNavBar,
          showBackButton: false, // No back button for main tab pages
          onNavBarHide: onHideNavBar,
        );
      }
    } else {
      if ((logOut ?? '') == '0') {
        return const CustomDialogBoxDob();
      } else {
        return MyRewardsListPage(itemType, title ?? '',
            showBackButton: false); // No back button for main tab pages
      }
    }
  } else {
    final bg = ThemeService.isInitialized
        ? ThemeService.current.background
        : AppColors.background;
    return ColoredBox(color: bg);
  }
}

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer(this.delay);

  run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }
}
