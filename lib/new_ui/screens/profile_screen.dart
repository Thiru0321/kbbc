import 'dart:async';
import 'package:flutter/services.dart';
import 'package:rxp2_common/data/datasources/deviceappfeature_datasource.dart';
import 'package:drift/drift.dart' as d;
import 'package:kbbc/app/services/refresh_service.dart';
import 'package:kbbc/app_imports.dart';
import '../../app/constant/deviceappfeatures.dart';
import '../../app/presentation/common/pages/item_click.dart';
import '../../app/presentation/common/pages/webview.dart';
import '../../custom-widget-tabs.widget.dart';
import '../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../profilescreen/Nextier.dart';
import 'edit_profile_screen.dart';
import '../../registerpage/browserviewwidget.dart';
import '../../command_call.dart';
import '../theme/theme.dart';
import '../widgets/widgets.dart';

/// New Profile Screen using the redesigned UI components.
///
/// Features:
/// - MembershipInfoCard with dynamic data
/// - ProfileMenuList for menu items
/// - Theme-aware styling
class ProfileScreenNew extends StatefulWidget {
  const ProfileScreenNew({
    super.key,
    required this.profileScreenContext,
    required this.onScreenHideButtonPressed,
    this.hideStatus = false,
    required this.userInfo,
    this.showBackButton = true,
    this.onNavBarHide,
  });

  final Map<String, dynamic> userInfo;
  final BuildContext profileScreenContext;
  final VoidCallback onScreenHideButtonPressed;
  final bool hideStatus;
  final bool showBackButton;
  final VoidCallback? onNavBarHide;
  @override
  State<ProfileScreenNew> createState() => _ProfileScreenNewState();
}

class _ProfileScreenNewState extends State<ProfileScreenNew> {
  Timer? _dataTimer;
  late final StreamController<Map<String, dynamic>> _dataStreamController;
  StreamSubscription<RefreshEvent>? _refreshSubscription;

  // Communication preferences state
  bool _promotionalSms = false;
  bool _promotionalEmail = false;
  bool _gamingSms = false;
  bool _gamingEmail = false;
  bool _isProfileUpdateEnable = false;
  String? _updatedEmail;
  String? _updatedPhone;

  @override
  void initState() {
    super.initState();
    _dataStreamController = StreamController<Map<String, dynamic>>.broadcast();

    RXP2AppSpecific.profileViewContext = widget.profileScreenContext;

    // Initial load
    _loadProfileData();
    _loadCommunicationPreferences();

    // Periodic refresh
    _dataTimer =
        Timer.periodic(const Duration(seconds: 10), (_) => _loadProfileData());

    // Listen for refresh events from silent push
    _setupRefreshListener();
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      debugPrint(
          '🔄 Profile Screen: Received refresh event - ${event.toString()}');

      // Refresh profile data on any update (profile data can be affected by various changes)
      if (event.itemType == -1 || event.source == 'profile') {
        _handleSilentPushRefresh();
      }
    });
  }

  Future<void> _handleSilentPushRefresh() async {
    debugPrint('🔄 Profile Screen: Handling refresh');
    try {
      await _loadProfileData();
      await _loadCommunicationPreferences();
      debugPrint('✅ Profile Screen: Refresh completed');
    } catch (e) {
      debugPrint('❌ Profile Screen: Error refreshing: $e');
    }
  }

  Future<void> _loadProfileData() async {
    try {
      final data = await _getProfileData();
      if (mounted) {
        setState(() {
          _isProfileUpdateEnable = data['isProfileUpdateEnable'] ?? false;
        });
      }
      if (!_dataStreamController.isClosed) {
        _dataStreamController.add(data);
      }
    } catch (e) {
      debugPrint('ProfileScreenNew._loadProfileData error: $e');
    }
  }

  /// Pull-to-refresh handler
  Future<void> _onRefresh() async {
    await _loadProfileData();
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<Map<String, dynamic>> _getProfileData() async {
    List<dynamic> quickViewData = [];

    bool isMemberRegistered =
        await Common.userInfoTable.isMemberRegistered() == '1';

    // Load quick view data
    var jsonData = await Common.getPreferenceString('profileQuickView');
    if (jsonData.isNotEmpty) {
      var decoded = base64.decode(jsonData);
      if (decoded.isNotEmpty) {
        final String response = utf8.decode(decoded);
        if (response.isNotEmpty) {
          final data = await json.decode(response);
          var patronItemsData = List<dynamic>.from(data["PatronItems"] ?? []);

          // Filter items based on membership status
          patronItemsData.removeWhere(
              (element) => _normalizeAction(element["AD"]) == "TIERINFO");
          patronItemsData.removeWhere(
              (element) => _normalizeAction(element["AD"]) == "MARKETINGPREF");
          patronItemsData.removeWhere(
              (element) => _normalizeAction(element["AD"]) == "LANGUAGEPREF");

          if (!isMemberRegistered) {
            patronItemsData.removeWhere(
                (element) => _normalizeAction(element["AD"]) == "PINCHANGE");
            patronItemsData.removeWhere(
                (element) => _normalizeAction(element["AD"]) == "GSL");
            patronItemsData.removeWhere((element) =>
                _normalizeAction(element["AD"]) == "MEMBERSHIPEXPIRY");
            patronItemsData.removeWhere(
                (element) => _normalizeAction(element["AD"]) == "RXCHAT");
          } else {
            patronItemsData.removeWhere(
                (element) => _normalizeAction(element["AD"]) == "JOIN");
          }

          quickViewData = patronItemsData;
        }
      }
    }

    final bool isProfileLock = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXPATRONPROFILELOCK);

    return {
      'quickViewData': quickViewData,
      'isMemberRegistered': isMemberRegistered,
      'isProfileUpdateEnable': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_UPDATEPROFILE),
      'isProfileLock': isProfileLock,
    };
  }

  String _normalizeAction(dynamic action) {
    return action?.toString().toUpperCase().replaceAll(' ', '') ?? '';
  }

  @override
  void dispose() {
    _dataTimer?.cancel();
    _refreshSubscription?.cancel();
    if (!_dataStreamController.isClosed) {
      _dataStreamController.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = ThemeService.isInitialized
        ? ThemeService.current.background
        : AppColors.background;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        // do nothing — swallow the back press
      },
      child: Container(
        color: bgColor,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: BaseScaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                AppHeader(
                  isInnerPage: true,
                  title: 'Profile',
                  onBackTap: widget.showBackButton
                      ? () => Navigator.of(context).maybePop()
                      : null,
                ),

                // StreamBuilder only for menu list
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _onRefresh,
                    color: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),

                          // ✅ Inside scroll but outside StreamBuilder — setState rebuilds instantly
                          MembershipInfoCard(
                            overrideEmail: _updatedEmail,
                            overridePhone: _updatedPhone,
                            onEditTap: _isProfileUpdateEnable
                                ? () => _showEditProfileDialog()
                                : null,
                          ),

                          const SizedBox(height: 24),

                          // StreamBuilder only wraps the menu list
                          StreamBuilder<Map<String, dynamic>>(
                            stream: _dataStreamController.stream,
                            builder: (context, snapshot) {
                              final quickViewData =
                                  snapshot.data?['quickViewData']
                                          as List<dynamic>? ??
                                      [];
                              final isProfileLock =
                                  snapshot.data?['isProfileLock'] ?? true;

                              return Column(
                                children: [
                                  if (quickViewData.isNotEmpty)
                                    _buildProfileMenuList(quickViewData,
                                        showLogout: isProfileLock),
                                  if (quickViewData.isEmpty &&
                                      isProfileLock) ...[
                                    const SizedBox(height: 8),
                                    _buildLogoutButton(),
                                  ],
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 220),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileMenuList(List<dynamic> quickViewData,
      {bool showLogout = false}) {
    return Column(
      children: [
        // Add Notifications Setup as expandable accordion
        _buildNotificationsSetup(),

        const SizedBox(height: 8),

        // Rest of the profile menu items
        ProfileMenuList.fromQuickData(
          quickData: quickViewData,
          backgroundColor: AppColors.surfaceVariant,
          textColor: AppColors.textPrimary,
          iconColor: AppColors.textPrimary,
          onItemTap: (item) => _handleMenuItemTap(item),
        ),

        if (showLogout) ...[
          const SizedBox(height: 8),
          _buildLogoutButton(),
        ],
      ],
    );
  }

  Future<void> _showEditProfileDialog() async {
    final res = await Common.userInfoTable.getUserInfoData();
    if (res.isEmpty || !mounted) return;

    final user = res.first;
    String mobileNo = user.mobilePhone ?? '';

    String validTill = '';
    if (user.expiryDate != null && user.expiryDate!.isNotEmpty) {
      try {
        final date = DateTime.parse(user.expiryDate!);
        validTill = '${date.day} ${_monthName(date.month)} ${date.year}';
      } catch (_) {
        validTill = user.expiryDate ?? '';
      }
    }

    if (!mounted) return;
    widget.onScreenHideButtonPressed();

    final result = await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          memberId: user.memberID ?? '',
          validTill: validTill,
          email: user.email ?? '',
          mobile: RXP2AppSpecific.handleMobileNoFormat(mobileNo),
          emailOptIn: user.emailOptInOutStatus ?? '',
          smsOptIn: user.sMSOptInOutStatus ?? '',
        ),
      ),
    );

    // ✅ Instantly update UI with returned values
    if (result != null && result is Map && mounted) {
      setState(() {
        _updatedEmail = result['email'];
        _updatedPhone = result['mobile'];
      });
    }

    if (!mounted) return;
    if (widget.hideStatus) widget.onScreenHideButtonPressed();
    if (mounted) {
      await _loadCommunicationPreferences();
      await _loadProfileData();
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  Future<void> _loadCommunicationPreferences() async {
    try {
      final res = await Common.userInfoTable.getUserInfoData();
      if (res.isEmpty || !mounted) return;

      final user = res.first;
      setState(() {
        _promotionalSms =
            user.sMSOptInOutStatus?.toString().contains('IN') ?? false;
        _promotionalEmail =
            user.emailOptInOutStatus?.toString().contains('IN') ?? false;
        // Gaming Material preferences - using the same opt-in status for now
        // TODO: Update when separate gaming material fields are available in database
        _gamingSms = false; // Default to false until we have actual data
        _gamingEmail = false; // Default to false until we have actual data
      });
    } catch (e) {
      debugPrint('Error loading communication preferences: $e');
    }
  }

  Widget _buildNotificationsSetup() {
    return ProfileMenuItem(
      data: ProfileMenuItemData(
        title: 'Communication Preferences',
        iconAsset: AppAssets.iconNotificationSettings,
        type: ProfileMenuItemType.expandable,
        expandedContent: _buildCommunicationPreferences(),
      ),
      backgroundColor: AppColors.surfaceVariant,
      textColor: AppColors.textPrimary,
      iconColor: AppColors.textPrimary,
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        height: AppColors.buttonHeightMedium,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.textOnPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppColors.buttonRadius),
            ),
            elevation: 0,
          ),
          onPressed: () => _handleLogout(),
          // Temporarily add a test button for points transfer popup
          // onLongPress: () {
          //   PopUpWidgets.pointsTransfer(
          //     context,
          //     pointBalance: "12345",
          //     minValue: 10,
          //     maxValue: 1000,
          //     pointBalanceText: "Available Points",
          //     cardBalanceText: "Ultimate Card Balance",
          //     name: "Test User",
          //     memberID: "123456",
          //     imgUrl: "https://via.placeholder.com/150",
          //     title: "TEST POINTS TRANSFER",
          //   );
          // },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.logout,
                size: 20,
                color: AppColors.textOnPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                'Logout',
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.textOnPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    // Update user info to logged out status
    await Common.userInfoTable.insertOrUpdateUserInfoData(
      await Common.userInfoTable.getUserAccountID(),
      const UserInfoCompanion(isLoggedIn: d.Value("0")),
    );

    if (!mounted) return;

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }

    CustomWidgetExample.updateIndex(0);
    await AuthService.checkAuth();

    // Navigate to home screen (index 0)
    // PersistentNavBarNavigator.pushNewScreen(
    //   context,
    //   screen: CustomWidgetExample(
    //     menuScreenContext: context,
    //     initIndex: 0,
    //   ),
    //   withNavBar: false,
    // );
    GlobalController.isClickDisabled = false;
  }

  Widget _buildCommunicationPreferences() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Opt for Marketing',
            style: AppTypography.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          // Headers row
          Row(
            children: [
              const Expanded(child: SizedBox()),
              SizedBox(
                width: 80,
                child: Center(
                  child: Text(
                    'SMS',
                    style: AppTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 80,
                child: Center(
                  child: Text(
                    'Email',
                    style: AppTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Promotional row - read-only
          _buildPreferenceRow(
            label: 'Promotional',
            smsValue: _promotionalSms,
            emailValue: _promotionalEmail,
          ),
          const SizedBox(height: 12),
          // Gaming Material row - read-only
          // _buildPreferenceRow(
          //   label: 'Gaming Material',
          //   smsValue: _gamingSms,
          //   emailValue: _gamingEmail,
          // ),
          const SizedBox(height: 16),
          // Info message
          Text(
            'To change these settings, go to Edit Profile',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceRow({
    required String label,
    required bool smsValue,
    required bool emailValue,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Center(
            child: Text(
              smsValue ? 'ON' : 'OFF',
              style: AppTypography.bodyMedium.copyWith(
                color: smsValue ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: Center(
            child: Text(
              emailValue ? 'ON' : 'OFF',
              style: AppTypography.bodyMedium.copyWith(
                color: emailValue ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleMenuItemTap(ProfileMenuItemData item) async {
    final action = item.normalizedAction;

    debugPrint('=== Profile Menu Item Tapped ===');
    debugPrint('Title: ${item.title}');
    debugPrint('Action: $action');
    debugPrint('URL: ${item.url}');

    // Check internet connection
    String errorMessage = await Common.messageTable.getMessagesByCode('100');
    final systemName = await RXP2AppSpecific.getSystemName();

    if (await RXCommon.isInternetConnected() == false) {
      if (!mounted) return;
      PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
      return;
    }

    switch (action) {
      case 'GSL':
        await _handleGSL(item);
        break;

      case 'SENDAPPLINK':
        if (mounted) {
          widget.onNavBarHide?.call(); // hide nav + QR
          await PopUpWidgets.sendAppLink(
            context,
            onFullyDone: () {
              // restore only when everything done
              if (mounted) widget.onNavBarHide?.call();
            },
          );
        }
        break;

      case 'PINCHANGE':
        if (mounted) TapToExpandNextier.resetPin(context);
        break;

      case 'EXTERNALURLS':
        if (mounted && item.url != null) {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: WebView(
              clickevent: item.url!,
              input: '',
              title: item.title,
              itemType: '',
              transId: '',
            ),
            withNavBar: false,
          );
        }
        break;

      case 'CONTENTREDIRECT':
        if (item.url != null) {
          await _handleContentRedirect(item.url!, item.title);
        }
        break;

      case 'EXTERNAL':
        if (item.url != null && item.url!.isNotEmpty) {
          debugPrint('Opening EXTERNAL URL: ${item.url}');
          final uri = Uri.tryParse(item.url!);
          if (uri != null && await canLaunchUrl(uri)) {
            try {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
              debugPrint('EXTERNAL URL launched successfully');
            } catch (e) {
              debugPrint('EXTERNAL URL launch error: $e');
            }
          } else {
            debugPrint('Cannot launch EXTERNAL URL: ${item.url}');
            if (!mounted) return;
            PopUpWidgets.iosStylePopup(
                context, systemName, 'Unable to open the link.');
          }
        }
        break;

      case 'APPBROWSER':
        if (item.url != null && item.url!.isNotEmpty) {
          debugPrint('Opening APPBROWSER URL: ${item.url}');
          final uri = Uri.tryParse(item.url!);
          if (uri != null && await canLaunchUrl(uri)) {
            try {
              await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
              debugPrint('APPBROWSER URL launched successfully');
            } catch (e) {
              debugPrint('APPBROWSER URL launch error: $e');
            }
          } else {
            debugPrint('Cannot launch APPBROWSER URL: ${item.url}');
            if (!mounted) return;
            PopUpWidgets.iosStylePopup(
                context, systemName, 'Unable to open the link.');
          }
        }
        break;

      case 'RXINBOX':
        if (mounted) {
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: const NotificationsPage(),
            withNavBar: false,
          );
        }
        break;

      case 'JOIN':
        await _handleJoin(item);
        break;
    }
  }

  Future<void> _handleGSL(ProfileMenuItemData item) async {
    var dafMessage =
        await RXP2AppSpecific.getDafMessage(DeviceAppFeatures.DAF_GSL);
    List<String> messages = dafMessage.split('^');

    if (messages.length >= 8) {
      int min = int.tryParse(messages[1]) ?? 0;
      int max = int.tryParse(messages[2]) ?? 0;
      String gslType = messages[3];
      String gslHeaderURL = messages[7];
      String gslAvailableBalanceText = messages.length > 8 ? messages[8] : '';
      String gslUltimateCardBalanceText =
          messages.length > 10 ? messages[10] : '';

      if (gslType.toUpperCase().isEmpty) gslType = "API";

      if (gslType.contains('URL-REDIRECT')) {
        Map<String, dynamic> inputData = {"amount": "", "purpose": "GSL"};
        if (!mounted) return;
        PopUpWidgets.showonlyLoadingDialog(context);
        var data = await CommandCall.get407requestdata(inputData);
        if (!mounted) return;
        safePop(context, rootNavigator: true);

        if (data["errorCode"] == '0' && data["responseData"] != '') {
          var dafValue = await RXP2AppSpecific.isAppFeatureValue(
              DeviceAppFeatures.DAF_GSL);
          String urlString = data["responseData"];
          Uri uri = Uri.parse(urlString);
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: WebView(
              gameB64: '',
              gamePurpose: '',
              clickevent: uri.toString(),
              input: '',
              title: dafValue,
              itemType: '',
              transId: '',
            ),
            withNavBar: false,
          );
        }
      } else {
        List res = await Common.userInfoTable.getUserInfoData();
        String userName = '${res.first.firstName} ${res.first.lastName}';
        String memberID = res.first.memberID!.toString();

        if (!mounted) return;
        PopUpWidgets.showonlyLoadingDialog(context);
        var response = await CommandCall.get720requestdata();
        if (!mounted) return;
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).pop();
        }

        if (response["errorCode"] == '0') {
          var pointBalance = await RXP2AppSpecific.getPointBalanceData(
              response['responseData']);
          PopUpWidgets.pointsTransfer(
            context,
            pointBalance: pointBalance,
            minValue: min,
            maxValue: max,
            pointBalanceText: gslAvailableBalanceText,
            cardBalanceText: gslUltimateCardBalanceText,
            name: userName,
            memberID: memberID,
            imgUrl: '${Constant.storageRootPath}/$gslHeaderURL',
            title: item.title.toUpperCase(),
          );
        } else {
          var errorMsg = await Common.messageTable
              .getMessagesByCode(response["errorCode"]);
          await PopUpWidgets.iosStylePopup(
              context, await RXP2AppSpecific.getSystemName(), errorMsg);
        }
      }
    }
  }

  Future<void> _handleJoin(ProfileMenuItemData item) async {
    RXCommon rxCommon = RXCommon();
    DeviceAppFeaturesMessageRecord renew =
        await rxCommon.renewURL(DeviceAppFeatures.DAF_NEWMEMBERCREATION);

    if (!mounted) return;
    await handleClickItem(
      context,
      item.title.toUpperCase(),
      "",
      renew.actionDesc,
      "",
      "",
      "",
      item.url ?? "",
      "",
      renew.message2,
      renew.message3,
      renew.message4,
      "",
      "",
    );
  }

  Future<void> _handleContentRedirect(
      String decodedAppdata, String title) async {
    debugPrint('=== _handleContentRedirect ===');
    debugPrint('decodedAppdata: $decodedAppdata');
    debugPrint('title: $title');

    List<String> parts = decodedAppdata.split('^');
    if (parts.length > 1) {
      debugPrint('Parts > 1, returning early');
      return;
    }

    String query = parts[0];
    List<String> queryParams = query.split('&');
    Map<String, String> queryParamsMap = {};

    for (String param in queryParams) {
      List<String> keyValue = param.split('=');
      if (keyValue.length == 2) {
        queryParamsMap[keyValue[0]] = keyValue[1];
      }
    }

    String linkitemType = queryParamsMap['ITEMTYPE'] ?? '';
    String linktxid = queryParamsMap['TXID'] ?? '';

    debugPrint('linkitemType: $linkitemType');
    debugPrint('linktxid: $linktxid');

    bool isExists =
        await Common.itemInfoTable.isItemInfoDataExists(linktxid, linkitemType);
    debugPrint('isExists: $isExists');

    if (isExists) {
      if (!mounted) return;
      PopUpWidgets.showonlyLoadingDialog(context);
      CommandCall cmd = CommandCall();
      final result = await cmd.getClickItem(linkitemType, linktxid);
      if (!mounted) return;
      // Safely pop the loading dialog
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();

      debugPrint(
          'Opening BrowserViewWidget with HTML length: ${result.toString().length}');

      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: BrowserViewWidget(
          title: title,
          htmlData: result.toString(),
          hideStatus: false,
          itemType: linkitemType,
        ),
        withNavBar: false,
      );
    } else {
      if (!mounted) return;
      PopUpWidgets.showonlyLoadingDialog(context);
      final RXCommon command502 = RXCommon();

      Map<String, dynamic> itemRequestData = {
        'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
        'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
        'appSystemID': Constant.systemID,
        'deviceType': 'RXMEMBER',
        'skinType': await RXP2AppSpecific.getSkinType(),
      };

      debugPrint('Calling get502CmdForItemComp...');
      Map<String, dynamic> result = await command502.get502CmdForItemComp(
          Item.getItemInt(linkitemType), itemRequestData);
      if (!mounted) return;
      // Safely pop the loading dialog
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();

      debugPrint('502 result serverResult: ${result['serverResult']}');

      if (result['serverResult'] == true) {
        bool exists = await Common.itemInfoTable
            .isItemInfoDataExists(linktxid, linkitemType);
        debugPrint('After 502, exists: $exists');
        if (exists) {
          if (!mounted) return;
          PopUpWidgets.showonlyLoadingDialog(context);
          CommandCall cmd = CommandCall();
          final clickResult = await cmd.getClickItem(linkitemType, linktxid);
          if (!mounted) return;
          // Safely pop the loading dialog
          final nav2 = Navigator.of(context, rootNavigator: true);
          if (nav2.canPop()) nav2.pop();

          debugPrint(
              'Opening BrowserViewWidget with HTML length: ${clickResult.toString().length}');

          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: BrowserViewWidget(
              title: title,
              htmlData: clickResult.toString(),
              hideStatus: false,
              itemType: linkitemType,
            ),
            withNavBar: false,
          );
        } else {
          debugPrint('No data available for $linkitemType / $linktxid');
          if (!mounted) return;
          PopUpWidgets.iosStylePopup(
            context,
            await RXP2AppSpecific.getSystemName(),
            'No data available',
          );
        }
      }
    }
  }
}
