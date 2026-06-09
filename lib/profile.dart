import 'package:kbbc/app_imports.dart';
import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/presentation/common/widgets/textfield.dart';
import 'package:kbbc/new_ui/theme/theme_service.dart';
import 'package:kbbc/new_ui/widgets/header/app_header.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:kbbc/profilescreen/card.dart';
import 'package:kbbc/profilescreen/membership.dart';
import 'package:kbbc/profilescreen/model.dart';
import 'package:kbbc/profilescreen/nextier.dart';
import 'package:kbbc/profilescreen/pointcard.dart';
import 'package:kbbc/profilescreen/pointvalidity.dart';
import 'package:kbbc/profilescreen/prefrencesstatic.dart';
import 'package:kbbc/profilescreen/profileheader.dart';
import 'package:kbbc/profilescreen/profilequick.dart';
import 'app/constant/asset_images.dart';
import 'app/constant/deviceappfeatures.dart';

import 'custom-widget-tabs.widget.dart';
import 'profilescreen/interest.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.profileScreenContext,
    required this.onScreenHideButtonPressed,
    // required this.dirPath,
    // required this.user,
    this.hideStatus = false,
    required this.userInfo,
  });

  final Map<String, dynamic> userInfo;
  final BuildContext profileScreenContext;
  final VoidCallback onScreenHideButtonPressed;
  final bool hideStatus;

  @override
  // ignore: library_private_types_in_public_api
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  var userType = true;
  bool isLoggedIn = false;
  String isLogIn = '';
  late bool hideNavBar;
  PersistentTabController? _controller;

  // String pointBalanceTitle = '';
  // String pointWalletTitle = '';
  // String pointsExpiryTitle = '';
  // String patronTierTitle = '';
  // List<dynamic> _quickdata = [];
  // bool isMember = false;
  // bool isCheckRenewal = false;

  final String refreshKey = 'refreshProfile';
  ProfileItems item = const ProfileItems();
  Timer? _dataTimer;
  late final StreamController<Map<String, dynamic>> _dataStreamController;

  @override
  void initState() {
    _dataStreamController = StreamController<Map<String, dynamic>>.broadcast();

    RXP2AppSpecific.profileViewContext = widget.profileScreenContext;
    _getRecords();
    getProfileData().then((data) {
      if (!_dataStreamController.isClosed) _dataStreamController.add(data);
    }).catchError((_) {});
    _dataTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      try {
        final data = await getProfileData();
        if (!_dataStreamController.isClosed) _dataStreamController.add(data);
      } catch (_) {}
    });
    isRegistered();
    hideNavBar = false;
    _controller = PersistentTabController(initialIndex: 0);
    _controller!.index = 0;
    checkReRegister();
    super.initState();
  }

  Future<void> checkReRegister() async {
    bool userTable = await Common.userInfoTable.isRegistered();
    if (!userTable) {
      redirectToRegisterPage(context);
      await Future.delayed(const Duration(milliseconds: 500));
      CustomWidgetExample.updateIndex(0);
    }
  }

  Future<void> isRegistered() async {
    bool user = await Common.userInfoTable.isRegistered();
    String res = await Common.userInfoTable.getLoggedInStatus();

    setState(() {
      isLoggedIn = user;
      isLogIn = res;
    });
  }

  Future<void> _getRecords() async {
    var res = await Common.userInfoTable.getUserInfoData();

    if (res.isNotEmpty) {
      if (mounted) {
        setState(() {
          item = item.copyWith(
            smsOptIn: res.first.sMSOptInOutStatus,
            emailOptIn: res.first.emailOptInOutStatus,
          );
        });
      }
    } else {
      if (mounted) {
        setState(() {
          item = item.copyWith(
            smsOptIn: '',
            emailOptIn: '',
          );
        });
      }
    }
  }

  Future<Map<String, dynamic>> getProfileData() async {
    bool isPassEnabled = false;
    List<dynamic> quickViewData = [];

    try {
      if (Platform.isIOS) {
        isPassEnabled =
            await RXP2AppSpecific.applePasskitPlugin.canAddPasses() &&
                await RXP2AppSpecific.isAppFeatureEnabled(
                    DeviceAppFeatures.DAF_RXPASSWALLET);
      } else if (Platform.isAndroid) {
        isPassEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_RXPASSWALLET);
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    bool isMemberRegistered =
        await Common.userInfoTable.isMemberRegistered() == '1' ? true : false;

    var jsonData = await Common.getPreferenceString('profileQuickView');
    if (jsonData.isNotEmpty) {
      var decoded = base64.decode(jsonData);
      if (decoded.isNotEmpty) {
        final String response = utf8.decode(decoded);
        if (response.isNotEmpty) {
          final data = await json.decode(response);

          var patronItemsData = data["PatronItems"];
          patronItemsData.removeWhere((element) =>
              element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
              "TIERINFO");
          patronItemsData.removeWhere((element) =>
              element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
              "MARKETINGPREF");
          patronItemsData.removeWhere((element) =>
              element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
              "LANGUAGEPREF");
          if (isMemberRegistered == false) {
            patronItemsData.removeWhere((element) =>
                element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
                "PINCHANGE");
            patronItemsData.removeWhere((element) =>
                element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
                "GSL");
            patronItemsData.removeWhere((element) =>
                element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
                "MEMBERSHIPEXPIRY");
            patronItemsData.removeWhere((element) =>
                element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
                "RXCHAT");
          } else {
            patronItemsData.removeWhere((element) =>
                element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
                "JOIN");
          }
          setState(() {
            quickViewData = patronItemsData;
          });
        }
      }
    }

    bool isPatronTierDistanceEnabled =
        await RXP2AppSpecific.isTierDistanceOptionEnabled();

    Map<String, dynamic> dafData = {
      'isRXWallet': isPassEnabled,
      'isPoints': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_ENABLEPOINTS),
      'isPatronWallet': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_ENABLEPATRONWALLET),
      'isExpiry': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXPOINTSEXPIRY),
      'isTier': isPatronTierDistanceEnabled,
      'isRenewenabled': await RXP2AppSpecific.isAppFeatureEnabled(
              DeviceAppFeatures.DAF_MEMBERSHIPRENEWAL) &&
          await isRenewNowAvailable(),
      'isPatronRegisteredAsMember':
          await Common.userInfoTable.isMemberRegistered() == '1' ? true : false,
      'isProfileUpdateEnable': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_UPDATEPROFILE),
      'isProfileLock': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXPATRONPROFILELOCK),
      'pointBalance': await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_ENABLEPOINTS),
      'pointWallet': await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_ENABLEPATRONWALLET),
      'pointsExpiry': await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_RXPOINTSEXPIRY),
      'patronTier': await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_PATRONTIER),
      'pointsValidity': await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_RXPOINTSEXPIRY),
      'showTotalPoints': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_SHOWTOTALPOINTS),
      'totalPoints': await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_SHOWTOTALPOINTS),
      'quickViewData': quickViewData,
      "isRXInterest": await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_RXINTEREST),
    };

    return dafData;
  }

  @override
  void dispose() {
    // cancel periodic timer and close the stream controller
    try {
      _dataTimer?.cancel();
    } catch (_) {}
    try {
      if (!_dataStreamController.isClosed) _dataStreamController.close();
    } catch (_) {}
    super.dispose();
  }

  Future<bool> isRenewNowAvailable() async {
    bool isCheckRenewal = false;
    try {
      var res = await Common.userInfoTable.getUserInfoData();
      String dueToRenew = "";
      if (res.isNotEmpty) {
        dueToRenew = res.first.dueToRenew.toString();
      }
      bool isRegistered = await Common.userInfoTable.isRegistered();

      if (isRegistered && dueToRenew.isNotEmpty) {
        isCheckRenewal = true;
      }
    } catch (e) {
      print(e);
    }
    return isCheckRenewal;
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    return StreamBuilder<Map<String, dynamic>>(
      stream: _dataStreamController.stream,
      builder: (context, snapshot) {
        bool isEnablePoints = false;
        bool isEnablePatronWallet = false;
        bool isRXPassWallet = false;
        bool isPointsExpiry = false;
        bool isPatronTier = false;
        bool isRenewenabled = false;
        bool isEnableProfileUpdate = false;
        bool isProfileLock = false;
        bool showTotalPoints = false;
        List<dynamic> quickViewData = [];
        String pointBalanceTitle = '';
        String pointWalletTitle = '';
        String pointsExpiryTitle = '';
        String patronTierTitle = '';
        String totalPointsText = '';
        String isRXInterestTitle = '';

        bool isMemberRegistered = false;

        if (snapshot.hasData && snapshot.data != null) {
          isRenewNowAvailable();
          isRenewenabled = snapshot.data?['isRenewenabled'];
          isRXPassWallet = snapshot.data?['isRXWallet'] ?? false;
          isEnablePoints = snapshot.data?['isPoints'] ?? false;
          isEnablePatronWallet = snapshot.data?['isPatronWallet'] ?? false;
          isPointsExpiry = snapshot.data?['isExpiry'] ?? false;
          isPatronTier = snapshot.data?['isTier'] ?? false;

          pointBalanceTitle = snapshot.data?['pointBalance'] ?? '';
          pointWalletTitle = snapshot.data?['pointWallet'] ?? '';
          pointsExpiryTitle = snapshot.data?['pointsExpiry'] ?? '';
          patronTierTitle = snapshot.data?['patronTier'] ?? '';
          pointsExpiryTitle = snapshot.data?['pointsValidity'] ?? '';
          totalPointsText = snapshot.data?['totalPoints'] ?? '';
          isMemberRegistered =
              snapshot.data?['isPatronRegisteredAsMember'] ?? false;
          isEnableProfileUpdate =
              snapshot.data?['isProfileUpdateEnable'] ?? false;
          isProfileLock = snapshot.data?['isProfileLock'] ?? false;
          showTotalPoints = snapshot.data?['showTotalPoints'];
          quickViewData = snapshot.data?['quickViewData'];
          isRXInterestTitle = snapshot.data?['isRXInterest'] ?? '';

          // isMemberRegistered = snapshot.data?['isMemberRegistered'] ?? false;
        }

        // Use theme background color for consistent styling
        final bgColor = ThemeService.isInitialized
            ? ThemeService.current.background
            : const Color(0xFFF7F2E8);
        return BaseScaffold(
          backgroundColor: bgColor,
          body: Column(
            children: [
              // Tab page header - no back button for tab navigation
              AppHeader(
                isInnerPage: false, // Tab pages don't have back button
                skipSafeArea: true, // Allow header to extend under status bar
                showCategories: false, // Profile doesn't need category icons
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Column(
                      children: <Widget>[
                        MemberCard(
                          userInfo: widget.userInfo,
                        ),
                        Visibility(
                            visible: (isRXPassWallet && isMemberRegistered)
                                ? true
                                : false,
                            child: Platform.isIOS
                                ? appleWallet(context)
                                : googleWallet(context)),
                        const SizedBox(height: 0),
                        Membership(
                          height: height,
                          width: width,
                          userInfo: widget.userInfo,
                          renew: isRenewenabled,
                          isEnableProfileUpdate: isEnableProfileUpdate,
                        ),
                        Visibility(
                            visible: isMemberRegistered,
                            child: isEnablePoints
                                ? Visibility(
                                    visible: isEnablePoints,
                                    child: PointData(
                                      totalPointsText: totalPointsText,
                                      showTotalPoints: showTotalPoints,
                                      enablePoints: isEnablePoints,
                                      enableWallet: isEnablePatronWallet,
                                      textvalue: isEnablePoints &&
                                              isEnablePatronWallet
                                          ? pointWalletTitle.toUpperCase()
                                          : isEnablePoints
                                              ? pointBalanceTitle.toUpperCase()
                                              : pointWalletTitle.toUpperCase(),
                                      label: isEnablePoints &&
                                              isEnablePatronWallet
                                          ? pointWalletTitle.toUpperCase()
                                          : isEnablePoints
                                              ? pointBalanceTitle.toUpperCase()
                                              : pointWalletTitle.toUpperCase(),
                                    ),
                                  )
                                : Visibility(
                                    visible: isEnablePatronWallet,
                                    child: PointData(
                                        totalPointsText: totalPointsText,
                                        showTotalPoints: showTotalPoints,
                                        enablePoints: isEnablePoints,
                                        enableWallet: isEnablePatronWallet,
                                        textvalue: isEnablePoints &&
                                                isEnablePatronWallet
                                            ? pointWalletTitle.toUpperCase()
                                            : isEnablePatronWallet
                                                ? pointWalletTitle.toUpperCase()
                                                : pointBalanceTitle
                                                    .toUpperCase(),
                                        label: isEnablePoints &&
                                                isEnablePatronWallet
                                            ? pointWalletTitle.toUpperCase()
                                            : isEnablePatronWallet
                                                ? pointWalletTitle.toUpperCase()
                                                : pointBalanceTitle
                                                    .toUpperCase()),
                                  )),
                        Visibility(
                            visible: isPatronTier && isMemberRegistered,
                            child: Nexttier(
                              textvalue: patronTierTitle.toUpperCase(),
                            )),
                        Visibility(
                            visible: isPointsExpiry && isMemberRegistered,
                            child: Pointvalidity(
                                textvalue: pointsExpiryTitle.toUpperCase())),
                        const Prefrencesstatic(),
                        Interest(
                          textvalue: isRXInterestTitle.toUpperCase(),
                          // label: "FAVOURITES",
                          label: isRXInterestTitle.toUpperCase(),
                        ),
                        Visibility(
                          visible: true,
                          child: Profilequick(
                              userInfo: widget.userInfo,
                              isGuest: isMemberRegistered,
                              quickData: quickViewData),
                        ),
                      ],
                    ),
                  ),
                ),
              ), // End Expanded
            ], // End Column children
          ), // End body Column
        ); // End BaseScaffold
      },
    );
  }
}
