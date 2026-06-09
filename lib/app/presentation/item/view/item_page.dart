import 'dart:async';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:wtlc/app/utils/safe_pop.dart';
import 'package:wtlc/popup/popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wtlc/app/constant/colors.dart';
import 'package:wtlc/app/services/refresh_service.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../command_call.dart';
import '../../../../common/rxp2appspecific.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../../custom-widget-tabs.widget.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../../registerpage/commonregister.dart';
import '../../../../registerpage/memberregister.dart';
import '../../../../screens/loadingscreen.dart';
import '../../../constant/asset_images.dart';
import '../../../constant/constant.dart';
import 'package:shimmer/shimmer.dart';
import '../../../constant/strings.dart';
import '../../../injection.dart';
import '../../common/pages/webview.dart';
import '../../common/widgets/item_more_widget.dart';
import '../../common/widgets/textfield.dart';
import '../../../../new_ui/widgets/cards/whats_on_card.dart';
import '../../../../new_ui/widgets/cards/reward_card.dart';
import '../../../../new_ui/theme/app_colors.dart';
import '../../../../new_ui/theme/theme_service.dart';
import '../../common/pages/item_click.dart';
// import 'package:rxp2_comms/commonheader.dart';

import '../../facilities/giftshop_page.dart';
import '../../facilities/mygame.dart';
import '../../registration/common_registration.dart';

class ItemPage extends StatefulWidget {
  const ItemPage(
      {super.key,
      required this.menuScreenContext,
      required this.itemType,
      required this.onScreenHideButtonPressed,
      required this.title,
      this.headerImageName = '',
      this.headerType = 1,
      this.hideStatus = false,
      this.isFavFooterPage = 0,
      this.showBackButton = true,
      this.withNavBar = true});
  final BuildContext menuScreenContext;
  final int itemType;
  final String title;
  final String headerImageName;
  final int headerType;
  final VoidCallback onScreenHideButtonPressed;
  final bool hideStatus;
  final int isFavFooterPage;
  final bool showBackButton;

  /// When true, list bottom padding accounts for nav bar (footer visible). Use false when pushed without nav bar (e.g. pushItemPage).
  final bool withNavBar;

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  late final ItemBloc itemBloc;
  late final int itemType;
  late final String title;

  @override
  Widget build(BuildContext context) {
    return homeBaseScaffold(
        context,
        widget.title,
        widget.headerImageName,
        blocProvider(widget.itemType, widget.title, widget.isFavFooterPage,
            widget.withNavBar),
        widget.headerType,
        showBackButton: widget.showBackButton);
  }
}

Widget blocProvider(itemType, title, isShowTags, [bool withNavBar = true]) {
  return BlocProvider(
      create: (_) => ItemBloc(locator()),
      child: ItemList(itemType, title, isShowTags, withNavBar: withNavBar));
}

class ItemList extends StatefulWidget {
  final int itemType;
  final int isShowTags;

  final String title;
  final bool withNavBar;
  const ItemList(this.itemType, this.title, this.isShowTags,
      {super.key, this.withNavBar = true});

  @override
  State<ItemList> createState() => _ItemListState(itemType, title);
}

class _ItemListState extends State<ItemList> {
  final int itemType;
  final String title;
  bool isInternetConnected = false;
  // List responseData = [];
  List itemData = [];
  String? errorText = '';
  String errorMessage = '';
  bool isLoading = false;
  bool isCalledOnce = false;
  List selectedInterest = [];
  List favouritesList = [];
  List promotionList = [];
  String actionItemtype = '';
  String actionSystemID = '';
  String pressAction = '';
  String decodedAppdata = '';
  String email = '';
  StreamSubscription<RefreshEvent>? _refreshSubscription;
  StreamSubscription? _itemCompWatchSubscription;
  Timer? _watchDebounceTimer;
  bool _isFirstWatchEmission = true;
  DateTime? _last502At;

  static const Duration _502Cooldown = Duration(seconds: 15);

  _ItemListState(this.itemType, this.title);

  CommandCall cmd = CommandCall();
  final StreamController<void> _dataStreamController =
      StreamController<void>.broadcast();
  Timer? _dataTimer;
  @override
  void initState() {
    super.initState();
    getSharedItems().then((data) {
      if (!_dataStreamController.isClosed) _dataStreamController.add(data);
    }).catchError((_) {});
    _dataTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      try {
        final data = await getSharedItems();
        if (!_dataStreamController.isClosed) _dataStreamController.add(data);
      } catch (_) {}
    });
    // Single initial load: getListItemData() handles both empty DB (502) and
    // existing DB (emit from cache). Avoid calling itemCommandCall() here too,
    // else two ItemFetched events both emit loading -> shimmer shows twice.
    _fetchAndProcessData();
    getListItemData();

    getErrorText('1229');
    RXP2AppSpecific.browserViewItemtype = Item.getItemText(widget.itemType);
    RXP2AppSpecific.browserViewContext = null;

    // Listen for refresh events from silent push
    _setupRefreshListener();

    // Watch ItemComp for this item type; reload list when DB changes
    // Cooldown prevents our own 502 write from triggering another 502 (same as giftshop)
    _itemCompWatchSubscription = Common.itemCompTable
        .watchItemCompByType(Constant.systemID, Item.getItemText(itemType))
        .listen((_) {
      if (!mounted) return;
      if (_isFirstWatchEmission) {
        _isFirstWatchEmission = false;
        return;
      }
      _watchDebounceTimer?.cancel();
      _watchDebounceTimer = Timer(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        _maybeRefreshFromWatch();
      });
    });
  }

  void _maybeRefreshFromWatch() {
    if (!mounted) return;
    final now = DateTime.now();
    if (_last502At != null && now.difference(_last502At!) < _502Cooldown) {
      return;
    }
    getListItemData();
    if (itemType == ITEM_PROMOTION) {
      _fetchAndProcessData();
    }
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      // Check if this item type matches or is a global refresh
      if (event.itemType == itemType || event.itemType == -1) {
        debugPrint(
            '🔄 What\'s On Page (itemType: $itemType): Received refresh event - ${event.toString()}');
        _handleSilentPushRefresh();
      }
    });
  }

  Future<void> _handleSilentPushRefresh() async {
    debugPrint('🔄 What\'s On Page (itemType: $itemType): Handling refresh');
    try {
      final online = await RXCommon.isInternetConnected();
      if (mounted) {
        setState(() {
          isInternetConnected = online;
        });
      }
      if (!online) {
        if (itemType == ITEM_PROMOTION && mounted) {
          errorMessage =
              await Common.messageTable.getMessagesByCode('100');
          if (mounted) setState(() {});
        }
        debugPrint(
            '⏭ What\'s On Page (itemType: $itemType): Skipped refresh (offline)');
        return;
      }
      if (mounted) {
        _last502At = DateTime.now();
        context.read<ItemBloc>().add(ItemFetched(
              itemType,
              await cmd.getItemRequestData(),
              status: ItemStatus.refresh.toString(),
            ));
      }
      debugPrint('✅ What\'s On Page (itemType: $itemType): Refresh completed');
    } catch (e) {
      debugPrint(
          '❌ What\'s On Page (itemType: $itemType): Error refreshing: $e');
    }
  }

  Future<void> getListItemData() async {
    if (!mounted) return;
    _last502At = DateTime.now();
    context
        .read<ItemBloc>()
        .add(ItemFetched(itemType, await cmd.getItemRequestData()));
    isInternetConnected = await RXCommon.isInternetConnected();
    errorMessage = await Common.messageTable.getMessagesByCode('100');
  }

  Future<void> getErrorText(String errorCode) async {
    var errorMessage = await Common.messageTable.getMessagesByCode(errorCode);

    setState(() {
      errorText = errorMessage;
    });
  }

  /// Pull-to-refresh handler (sets cooldown so watch does not invoke 502 again)
  Future<void> _onRefresh() async {
    try {
      if (mounted) {
        _last502At = DateTime.now();
        context.read<ItemBloc>().add(ItemFetched(
            itemType, await cmd.getItemRequestData(),
            status: ItemStatus.refresh.toString()));
      }

      if (itemType == ITEM_PROMOTION) {
        await _fetchAndProcessData();
      }

      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('Error refreshing: $e');
    }
  }

  Future<void> redirectionData(
      BuildContext context, String decodedAppdata) async {
    if (decodedAppdata.contains("CONTENTREDIRECT")) {
      // RXP2AppSpecific r = RXP2AppSpecific();
      return RXP2AppSpecific.commonAppData(decodedAppdata, context);
    } else if (decodedAppdata.contains("EXTERNALURLS")) {
      if (kDebugMode) {
        debugPrint(decodedAppdata.toString());
      }
      RegExp titleRegExp = RegExp(r'CONTENTTITLE=([^&]+)');
      RegExp urlRegExp = RegExp(r'URL=([^&]+)');

      String title = titleRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
      String url = urlRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";

      // ignore: unrelated_type_equality_checks
      if (title.isNotEmpty) {
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: WebView(
            clickevent: url,
            input: "",
            title: title,
            itemType: '',
            transId: '',
          ),
          withNavBar: false,
        );
      }
    } else if (decodedAppdata.contains("LISTITEMREDIRECT")) {
      RegExp itemTypeRegExp = RegExp(r'ITEMTYPE=([^&]+)');
      RegExp itemTitleRegExp = RegExp(r'ITEMTITLE=([^&]+)');

      String listItemType =
          itemTypeRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
      String itemTitle =
          itemTitleRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
      debugPrint("item title is $itemTitle");
      if (itemTitle.isEmpty) {
        itemTitle = listItemType;
      }
      RegExp regex = RegExp(r'SystemID=[^&]+');
      Match? match = regex.firstMatch(decodedAppdata);
      String sysId = '';
      String value = '';
      if (match != null) {
        sysId = match.group(0)!;
        if (kDebugMode) {
          debugPrint("======================$sysId");
        } // This will print: SystemID=venuemetro
        String input = sysId;

        List<String> parts = input.split('=');

        if (parts.length == 2) {
          String key = parts[0]; // This will be "SystemID"
          value = parts[1]; // This will be "venuemetro"

          if (kDebugMode) {
            debugPrint("Key: $key");
          }
          if (kDebugMode) {
            debugPrint("Value: $value");
          }
        } else {
          if (kDebugMode) {
            debugPrint("Invalid input format");
          }
        }
      } else {
        if (kDebugMode) {
          debugPrint('No match found');
        }
      }
      if (listItemType != "GIFTSHOP" && listItemType != "MYOFFERS") {
        if (listItemType == 'PROMOTION' || listItemType == 'MOREMENU') {
          // Tab order in CustomWidgetExample._buildScreens: 0 Home, 1 Profile,
          // 2 Rewards, 3 What's On (ITEM_PROMOTION), 4 More.
          int listindex = listItemType == 'PROMOTION' ? 3 : 0;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: CustomWidgetExample(
              menuScreenContext: context,
              // dirPath: widget.dirPath,
              initIndex: listindex,
            ),
            withNavBar: false, // OPTIONAL VALUE. True by default.
          );
        } else {
          if (!context.mounted) return;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ItemPage(
                menuScreenContext: context,
                hideStatus: true,
                onScreenHideButtonPressed: () {},
                itemType: Item.getItemInt(listItemType),
                title: itemTitle,
                withNavBar: false,
              ),
            ),
          );
        }
      } else if (listItemType == "GIFTSHOP") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GiftshopListPage(ITEM_GIFTSHOP, itemTitle),
          ), // OPTIONAL VALUE. True by default.
        );
      }
    } else if (decodedAppdata.contains("SCREENREDIRECT")) {
      RegExp actionDescriptionRegExp = RegExp(r'ACTIONDESCRIPTION=([^&]+)');
      RegExp externalUrlRegExp = RegExp(r'EXTERNALURL=([^&]+)');
      RegExp isMRegExp = RegExp(r'isM=([^&]+)');
      RegExp tXIDRegExp = RegExp(r'TXID=([^&]+)');
      String actionDescription =
          actionDescriptionRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
      String isM = isMRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
      String externalUrl =
          externalUrlRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";
      String txID = tXIDRegExp.firstMatch(decodedAppdata)?.group(1) ?? "";

      if (kDebugMode) {
        debugPrint("test external $externalUrl");
      }

      /*    HandleQuickClickItem(
                context,
               contentTitle,
               "",
               actionDescription,
                "",
              systemID,
                "",
                "",
                "",
                "",
                "",
                "", 
                "");*/
      if (actionDescription == 'PROFILE') {
        String dirPath = await RXP2AppSpecific.getdirPath();

        File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
        File pageJsFile =
            File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');

        File pageMemberFile =
            File('$dirPath/${Strings.memberdirectory}/ValidateMember.html');

        File pageGuestFile =
            File('$dirPath/${Strings.memberdirectory}/MemberConnect.html');
        File pagePatronAuthFile =
            File('$dirPath/${Strings.memberdirectory}/PatronAuth.html');

        String cssContent = await pageCssFile.readAsString();
        String jsContent = await pageJsFile.readAsString();

        final memberPageContent =
            cssContent + jsContent + await pageMemberFile.readAsString();
        // ignore: unused_local_variable

        final guestPageContent =
            cssContent + jsContent + await pageGuestFile.readAsString();
        final patronAuthPageContent =
            cssContent + jsContent + await pagePatronAuthFile.readAsString();

        if (await Common.userInfoTable.isRegistered()) {
          if (!context.mounted) return;
          // PersistentNavBarNavigator.pushNewScreen(
          //   context,
          //   screen: CustomWidgetExample(
          //     menuScreenContext: context,
          //     initIndex: 1,
          //   ),
          // );
          CustomWidgetExample.updateIndex(1);
        } else if (isM == '1') {
          if (!context.mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: Commonregister(
                memberpath: memberPageContent,
                guest: guestPageContent,
                w: patronAuthPageContent),
            withNavBar: false,
          );
        } else {
          if (!context.mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: memregister(
              w: patronAuthPageContent,
              memberpath: guestPageContent,
            ),
            withNavBar: false,
          );
        }
      } else if (actionDescription == 'GAMELIST') {
        if (await Common.userInfoTable.isRegistered() == false) {
          if (!context.mounted) return;
          redirectToRegisterPage(context);
        } else {
          if (!context.mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: const MyGameWidget(ITEM_MYOFFERS, "GAMES"),
            withNavBar: true, // OPTIONAL VALUE. True by default.
          );
        }
      } else if (actionDescription == 'ORDERNOW') {
        if (await Common.userInfoTable.isRegistered() == false) {
          if (!context.mounted) return;
          redirectToRegisterPage(context);
        } else {
          var res = await Common.deviceConfigTable.getDeviceConfigData();

          String subSys = res.map((e) => e.subSystemsJsonB64).join();
          var actionDecode = Common.decodeBase64String(subSys);
          if (kDebugMode) {
            debugPrint("item data is uuu $actionDecode");
          }

          Map<String, dynamic> parsedJson = jsonDecode(actionDecode);
          List<dynamic> subsystems = parsedJson['SubSystems'];

          String? fnbOrdering;

          for (var subsystem in subsystems) {
            if (subsystem['SID'] == Constant.systemID.toUpperCase()) {
              fnbOrdering = subsystem['FnBOrdering'];
              break;
            }
          }
          if (fnbOrdering != null) {
            if (kDebugMode) {
              debugPrint('FnBOrdering: $fnbOrdering');
            }
          } else {
            if (kDebugMode) {
              debugPrint('No matching SID found.');
            }
          }
          Map<String, dynamic>? fnbOrderingMap;
          if (fnbOrdering != null) {
            fnbOrderingMap = jsonDecode(fnbOrdering);

            String t = fnbOrderingMap!['T'];
            String img = fnbOrderingMap['IMG'];
            String url = fnbOrderingMap['URL'];
            String pimg = fnbOrderingMap['PIMG'];
            if (kDebugMode) {
              debugPrint('T: $t');
              debugPrint('IMG: $img');
              debugPrint('URL: $url');
              debugPrint('PIMG: $pimg');
            }
            //AccountID|SerialNo|isRegistered|isMember|MemberID|ItemType|PurPose|AuthFlag|UniqueID|DeviceType|// CardID
//'340328|6AB0B8546911|1|1|999140|||||RXMEMBER|6AB0B8546911|||||1'

            var res = await Common.userInfoTable.getUserInfoData();

            String email = res.first.email ?? '';
            if (kDebugMode) {
              debugPrint("test---->$email");
            }
            String updateInfoString =
                await RXP2AppSpecific.frameUpdateInfoJSCode(
                    '', '', '', '', '', '', '');
            if (kDebugMode) {
              debugPrint(updateInfoString);

              debugPrint(updateInfoString);
            }

            if (email.isEmpty) {
              if (!context.mounted) return;
              showEmailOrderPopup(context, url, t, updateInfoString,
                  onUpdate: handleEmailUpdate, onClose: handleClose);
            } else {
              if (!context.mounted) return;
              PersistentNavBarNavigator.pushNewScreen(
                context,
                screen: WebView(
                    clickevent: url,
                    input: updateInfoString,
                    title: t,
                    itemType: '',
                    transId: ''),
                withNavBar: false,
              );
            }
          } else {
            if (kDebugMode) {
              debugPrint('No matching SID found.');
            }
          }
        }
      } else if (actionDescription == "CLUBCAB") {
        if (await Common.userInfoTable.isRegistered() == false) {
          if (!context.mounted) return;
          redirectToRegisterPage(context);
        } else {
          var res = await Common.deviceConfigTable.getDeviceConfigData();

          String subSys = res.map((e) => e.subSystemsJsonB64).join();
          var actionDecode = Common.decodeBase64String(subSys);
          if (kDebugMode) {
            debugPrint("item data is uuu $actionDecode");
          }

          Map<String, dynamic> parsedJson = jsonDecode(actionDecode);
          List<dynamic> subsystems = parsedJson['SubSystems'];

          if (kDebugMode) {
            debugPrint("item data is uuu $actionDecode");
          }

          String? transportBooking;

          for (var subsystem in subsystems) {
            if (subsystem['SID'] == Constant.systemID.toUpperCase()) {
              transportBooking = subsystem['TransportBooking'];
              break;
            }
          }
          if (transportBooking != null) {
            if (kDebugMode) {
              debugPrint('TransportBooking: $transportBooking');
            }
          } else {
            if (kDebugMode) {
              debugPrint('No matching SID found.');
            }
          }
          Map<String, dynamic>? tableBookingMap;
          if (transportBooking != null) {
            tableBookingMap = jsonDecode(transportBooking);

            String t = tableBookingMap!['T'];
            String img = tableBookingMap['IMG'];
            String url = tableBookingMap['URL'];
            String pimg = tableBookingMap['PIMG'];
            if (kDebugMode) {
              debugPrint('for T: $t');
              debugPrint('for IMG: $img');
              debugPrint('for URL: $url');
              debugPrint('for PIMG: $pimg');
            }

            //AccountID|SerialNo|isRegistered|isMember|MemberID|ItemType|PurPose|AuthFlag|UniqueID|DeviceType|// CardID
//'340328|6AB0B8546911|1|1|999140|||||RXMEMBER|6AB0B8546911|||||1'
            String updateInfoString =
                await RXP2AppSpecific.frameUpdateInfoJSCode(
                    '', '', '', '', '', '', '');
            if (kDebugMode) {
              debugPrint(updateInfoString);
            }
            if (!context.mounted) return;
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: WebView(
                  clickevent: url,
                  input: updateInfoString,
                  title: t,
                  itemType: "CLUBCAB",
                  transId: ''),
              withNavBar: false,
            );
          } else {
            if (kDebugMode) {
              debugPrint('No matching SID found.');
            }
          }
        }
      } else if (actionDescription == "BOOKING") {
        String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
            '', '', '', '', '', '', '');
        if (kDebugMode) {
          debugPrint(updateInfoString);
        }
        if (!context.mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: WebView(
              clickevent: externalUrl,
              input: updateInfoString,
              title: actionDescription,
              itemType: "BOOKING",
              transId: txID),
          withNavBar: false,
        );
      }
    }
  }

  Future<void> showEmailOrderPopup(
    BuildContext context,
    String url,
    String title,
    String updateInfo, {
    required Function(String email) onUpdate,
    Function()? onClose,
  }) async {
    TextEditingController emailController = TextEditingController();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () {
                    if (onClose != null) {
                      onClose();
                    }
                    safePop(context);
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.close, size: 28, color: Colors.white),
                      Container(
                        color: Colors.transparent,
                        height: 50,
                        width: 40,
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 35.0, sigmaY: 35.0),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          border: Border.all(
                            color:
                                Colors.blue, // Replace with your primary color
                            width: 3.0,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(
                                      top: 30, bottom: 20, right: 15, left: 15),
                                  child: Text(
                                    "Oops!\nYou must have an email address to continue. Please enter your email below",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color.fromARGB(255, 255, 255, 255),
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                  ),
                                  elevation: 10,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 30, vertical: 20),
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: TextField(
                                      controller: emailController,
                                      style: const TextStyle(
                                        fontSize: 14.0, // Reduced font size
                                      ),
                                      decoration: const InputDecoration(
                                        hintText:
                                            "Tap to enter your Email address",
                                        hintStyle: TextStyle(
                                          fontSize:
                                              14.0, // Reduced font size for hint text
                                        ),
                                        border: InputBorder.none,
                                        prefixIcon: Padding(
                                          padding: EdgeInsets.all(
                                              10.0), // Adjust this value as needed
                                          child: Icon(Icons.email),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical:
                                                15), // Adjust this value as needed
                                      ),
                                      onChanged: (val) {
                                        setState(() {
                                          email = val;
                                        });
                                      },
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                  ),
                                ),
                                const Visibility(
                                  visible: false,
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 20),
                                    child: Text(
                                      "If you do not have an email address you can order at the counter McFly",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color:
                                            Color.fromARGB(255, 249, 249, 249),
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 30),
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      // onUpdate(emailController.text);

                                      // safePop(context);
                                      String emailErrorMessage = await Common
                                          .messageTable
                                          .getMessagesByCode('229');
                                      bool isEmailValid(String email) {
                                        String emailPattern =
                                            r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$';
                                        RegExp regex = RegExp(emailPattern);
                                        return regex.hasMatch(email);
                                      }

                                      if (!isEmailValid(emailController.text)) {
                                        if (!context.mounted) return;
                                        // Show error popup for invalid email
                                        PopUpWidgets.iosStylePopup(
                                          context,
                                          await RXP2AppSpecific.getSystemName(),
                                          emailErrorMessage,
                                        );
                                      } else {
                                        Map<String, dynamic>
                                            registerUpdateRequestData = {};

                                        registerUpdateRequestData[
                                                'purpose'] = /* PATRON_UPDATEPROFILE */
                                            'U';
                                        registerUpdateRequestData[
                                            'appSystemID'] = Constant.systemID;

                                        registerUpdateRequestData[
                                                'appSpecificVersion'] =
                                            await RXP2AppSpecific
                                                .getAppSpecificVersion();
                                        registerUpdateRequestData[
                                                'appSpecificBuild'] =
                                            await RXP2AppSpecific
                                                .getAppSpecificBuild();
                                        registerUpdateRequestData[
                                            'deviceType'] = 'RXMEMBER';
                                        registerUpdateRequestData['skinType'] =
                                            await RXP2AppSpecific.getSkinType();

                                        registerUpdateRequestData['emailid'] =
                                            email;

                                        // Perform your asynchronous operation, e.g., making a network request
                                        CommandCall cmd = CommandCall();
                                        if (!context.mounted) return;
                                        openLoadingDialog(context);

                                        // Perform your asynchronous operation, e.g., making a network request
                                        var response =
                                            await cmd.get723requestdata(
                                                registerUpdateRequestData);

                                        // Dismiss the loading dialog

                                        // Dismiss the loading dialog
                                        if (!context.mounted) return;
                                        Navigator.of(context,
                                                rootNavigator: true)
                                            .pop();
                                        // setState(() {
                                        //   isShowEditProfilePopup = true;
                                        // });
                                        if (response["errorCode"] == '0') {
                                          if (!context.mounted) return;
                                          safePop(context);

                                          // Future.delayed(
                                          //     const Duration(milliseconds: 500),
                                          //     () {
                                          //   PopUpWidgets.iosStylePopup(
                                          //    context,
                                          //     Constant.systemID,
                                          //     "Email updated successfully",
                                          //     ok: () {
                                          //       if (!context.mounted) return;
                                          //       PersistentNavBarNavigator
                                          //           .pushNewScreen(
                                          //         context,
                                          //         screen: WebView(
                                          //             clickevent: url,
                                          //             input: updateInfo,
                                          //             title: title,
                                          //             itemType: '',
                                          //             transId: ''),
                                          //         withNavBar: false,
                                          //       );
                                          //     },
                                          //   );
                                          // });

                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return CupertinoAlertDialog(
                                                title: const Text("Success"),
                                                content: const Text(
                                                    "Email updated successfully"),
                                                actions: [
                                                  TextButton(
                                                    child: const Text("OK"),
                                                    onPressed: () {
                                                      Navigator.of(context)
                                                          .pop(); // Close the success popup
                                                      PersistentNavBarNavigator
                                                          .pushNewScreen(
                                                        context,
                                                        screen: WebView(
                                                          clickevent: url,
                                                          input: updateInfo,
                                                          title: title,
                                                          itemType: '',
                                                          transId: '',
                                                        ),
                                                        withNavBar: false,
                                                      );
                                                    },
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        } else {
                                          String errorMessage = await Common
                                              .messageTable
                                              .getMessagesByCode(
                                                  response["errorCode"]);
                                          if (!RXP2AppSpecific
                                              .profileViewContext.mounted) {
                                            return;
                                          }
                                          PopUpWidgets.iosStylePopup(
                                            RXP2AppSpecific.profileViewContext,
                                            await RXP2AppSpecific
                                                .getSystemName(),
                                            errorMessage,
                                          );
                                        }

                                        // Show success popup after a short delay

                                        // safePop(context);

                                        // Show success message

                                        // Navigate to the next screen
                                        // Navigator.push(
                                        //   context,
                                        //   MaterialPageRoute(
                                        //       builder: (context) {
                                        //     return CustomWidgetExample(
                                        //       menuScreenContext:
                                        //           context,
                                        //       initIndex: 1,
                                        //     );
                                        //   }),
                                        // );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors
                                          .blue, // Replace with your primary color
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(30.0),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 50, vertical: 10),
                                    ),
                                    child: const Text(
                                      "UPDATE",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 23),
              ],
            ),
          ),
        );
      },
    );
  }

  void handleEmailUpdate(String email) {
    // Handle email update logic here
    debugPrint("Email updated to: $email");
  }

  void handleClose() {
    // Handle close button logic here
    debugPrint("Popup closed");
  }

  Future<void> getSharedItems() async {
    if (itemType == ITEM_PROMOTION) {
      await _fetchAndProcessData();
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('refreshItemtype');
    bool selectFavourites = prefs.getBool('selectFavourites') ?? false;
    // debugPrint('----------------->${Common.getUpdateRecordPack(itemType)}');
    // debugPrint('----------------->${itemType}');
    // debugPrint('----------------->${Item.getItemText(itemType)}');

    if (sharedItem == itemType) {
      if (!mounted) return;
      context.read<ItemBloc>().add(ItemFetched(
          itemType, await cmd.getItemRequestData(),
          status: ItemStatus.refresh.toString()));

      if (itemType == ITEM_PROMOTION) {
        await _fetchAndProcessData();
      }
      await prefs.remove('refreshItemtype');
    }
    if (selectFavourites) {
      _fetchAndProcessData();
      await prefs.remove('selectFavourites');
    }
  }

  Future<void> itemCommandCall() async {
    if ((await Common.itemCompTable.getItemCompDataforItemType(
            Constant.systemID, Item.getItemText(itemType)))
        .isEmpty) {
      if (!mounted) return;
      context.read<ItemBloc>().add(ItemFetched(
          itemType, await cmd.getItemRequestData(),
          status: ItemStatus.initial.toString()));
    }
  }

  @override
  void dispose() {
    _watchDebounceTimer?.cancel();
    _itemCompWatchSubscription?.cancel();
    try {
      _dataTimer?.cancel();
    } catch (_) {}
    try {
      if (!_dataStreamController.isClosed) _dataStreamController.close();
    } catch (_) {}
    _refreshSubscription?.cancel();
    super.dispose();
  }

  Future<void> _fetchAndProcessData() async {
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
        if (await Common.userInfoTable.isRegistered()) {
          var res = await Common.userInfoTable.getUserInfoData();
          var tagsJsonB64 = jsonDecode(
              Common.decodeBase64String(res[0].patronTagsB64.toString()));

          List interestsTagIDList = tagsJsonB64['Interest'] ??
              []; // Handle potential absence of 'Interest' key

          // Combine debug printing for clarity

          // debugPrint('Retrieved interests: $interestsTagIDList');
          // debugPrint('Retrieved bubbles: $interestList');
          selectedInterest.clear();

          for (int i = 0; i < interestList.length; i++) {
            String tagID = interestList[i]['TagID'];
            bool tagIDExists = interestsTagIDList.any((data) {
              return data["TagID"] == tagID;
            });
            if (tagIDExists) {
              setState(() {
                selectedInterest.add(interestList[i]["Cap"]);
              });
            }
          }
        } else {
          // 4. Retrieve selections from SharedPreferences (if Non-registered user)
          try {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            List<String>? storedIndexes =
                prefs.getStringList('selectedIndexes');
            if (storedIndexes != null) {
              var selectedIndexes = storedIndexes.map(int.parse).toList();
              selectedInterest.clear();
              for (int index in selectedIndexes) {
                if (index >= 0 && index < interestList.length) {
                  setState(() {
                    selectedInterest.add(interestList[index]["Cap"]);
                  });
                }
              }
            } else {
              setState(() {
                selectedInterest = [];
              });
            }
          } catch (error) {
            debugPrint('Error retrieving selected indexes: $error');
          }
        }
      } else {
        // debugPrint('none');
      }
    }
  }

  // bool getCompTagData(String compTagsB64) {
  //   final bytes = base64.decode(compTagsB64);
  //   final compTagsJsonData = jsonDecode(utf8.decode(bytes));
  //   // Extract the "Interest" property from object a
  //   List<String> interestList = List<String>.from(compTagsJsonData["Interest"]);

  //   // Sort both arrays
  //   interestList.sort();
  //   selectedInterest.sort();

  //   // Check if arrays are equal
  //   if (interestList.length != selectedInterest.length) {
  //     return false;
  //   }
  //   for (int i = 0; i < interestList.length; i++) {
  //     if (interestList[i] != selectedInterest[i]) {
  //       return false;
  //     }
  //   }
  //   return true;
  // }

// Function to create the action button widget
  Widget actionButton({
    required String actionImageUrl,
    required String actionBtnTitle,
  }) {
    final hasImage = actionImageUrl.isNotEmpty &&
        actionImageUrl != 'null' &&
        Uri.tryParse(actionImageUrl)?.hasAbsolutePath == true;

    return Center(
      child: Container(
        margin: const EdgeInsetsDirectional.only(bottom: 10),
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: hasImage ? 10 : 16),
        decoration: BoxDecoration(
          color: ThemeColors.primaryColor, // Use primary/gold color
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: ThemeColors.primaryColor.withValues(alpha: 0.8),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              spreadRadius: 2,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Only show image if URL is valid
            if (hasImage)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  margin: const EdgeInsetsDirectional.only(end: 5),
                  child: ClipOval(
                    child: FadeInImage(
                      imageErrorBuilder: (context, error, stackTrace) {
                        return const SizedBox.shrink(); // Hide on error
                      },
                      placeholder:
                          const AssetImage(AppImages.placholderImagepath),
                      image: NetworkImage(actionImageUrl),
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                ),
              ),
            Text(
              actionBtnTitle,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

// Method to filter out expired items
  List<dynamic> _filterExpiredItems(List<dynamic> dataSource) {
    return dataSource.where((item) {
      final endDate = item.endDate != null
          ? DateTime.tryParse(item.endDate.toString())
          : null;
      final isExpired = endDate != null && endDate.isBefore(DateTime.now());
      return !isExpired;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    // RXP2AppSpecific.notificationViewContext = context;
    if (itemType == ITEM_MOREMENU) {
      RXP2AppSpecific.notificationViewContext = null;
      RXP2AppSpecific.moreMenuViewContext = context;
    }

    String assetName = itemType == ITEM_PROMOTION
        ? ListEmptyImages.whatson
        : ListEmptyImages.defaultImage;

    String favListAssetName = itemType == ITEM_PROMOTION
        ? ListEmptyImages.whatson
        : ListEmptyImages.defaultImage;

    return PopScope(
        canPop: Platform.isIOS, // Allows back navigation only on iOS

        child: StreamBuilder<void>(
            stream: _dataStreamController
                .stream, // Replace getData() with the function that fetches your data
            builder: (context, snapshot) {
              return BlocConsumer<ItemBloc, ItemState>(
                listener: (context, state) {},
                builder: (context, state) {
                  if (state.status == ItemStatus.initial ||
                      state.status == ItemStatus.loading ||
                      state.status == ItemStatus.refresh) {
                    if (itemType == ITEM_MOREMENU) {
                      return placeholderList();
                    } else {
                      return placeholderCard();
                    }
                  } else if (state.status == ItemStatus.error) {
                    if (itemType == ITEM_PROMOTION &&
                        widget.isShowTags == 1 &&
                        favouritesList.isEmpty) {
                      return emptyMessage(favListAssetName);
                    } else {
                      return emptyMessage(assetName);
                    }
                  } else {
                    final shouldUseItemData =
                        state.posts["responseData"].isNotEmpty;
                    final dataSource =
                        shouldUseItemData ? state.posts["responseData"] : [];
                    final filteredDataSource = _filterExpiredItems(dataSource);
                    if (filteredDataSource.isNotEmpty) {
                      if (itemType == ITEM_PROMOTION) {
                        favouritesList.clear();
                        promotionList.clear();
                        if (widget.isShowTags == 1) {
                          for (var item in filteredDataSource) {
                            var tagsB64 = item.compTags;
                            if (tagsB64 != '') {
                              final bytes = base64.decode(tagsB64);
                              final compTagsJsonData =
                                  jsonDecode(utf8.decode(bytes));
                              List<String> interestList =
                                  List<String>.from(
                                      compTagsJsonData["Interest"]);
                              interestList.sort();
                              selectedInterest.sort();
                              for (var tagData in interestList) {
                                if (selectedInterest.contains(tagData)) {
                                  favouritesList.add(item);
                                }
                              }
                            }
                          }

                          promotionList.addAll(filteredDataSource);

                          promotionList.removeWhere(
                              (item) => favouritesList.contains(item));
                          favouritesList = Set.of(favouritesList).toList();
                          promotionList = Set.of(promotionList).toList();
                          if (favouritesList.isEmpty) {
                            return emptyMessage(assetName);
                          }
                        } else {
                          // Main What's On tab (isShowTags == 0): list all promos.
                          promotionList.addAll(filteredDataSource);
                          promotionList = Set.of(promotionList).toList();
                          if (promotionList.isEmpty) {
                            return emptyMessage(assetName);
                          }
                        }
                      }

                      return RefreshIndicator(
                        color: ThemeColors.primaryColor,
                        onRefresh: () async {
                          debugPrint(
                              '--------->>>>>>>>>>>>>${Common.getUpdateRecordPack(itemType)}');

                          String errorMessage = await Common.messageTable
                              .getMessagesByCode('100');
                          _fetchAndProcessData();

                          if (await RXCommon.isInternetConnected() == false) {
                            if (!context.mounted) return;
                            PopUpWidgets.iosStylePopup(
                              context,
                              await RXP2AppSpecific.getSystemName(),
                              errorMessage,
                            );
                          } else {
                            if (!context.mounted) return;
                            context.read<ItemBloc>().add(ItemFetched(
                                itemType, await cmd.getItemRequestData(),
                                status: ItemStatus.initial.toString()));

                            if (itemType == ITEM_PROMOTION) {
                              favouritesList.clear();
                              promotionList.clear();
                              if (widget.isShowTags == 1) {
                                for (var item in filteredDataSource) {
                                  var tagsB64 = item.compTags;
                                  if (tagsB64 != '') {
                                    final bytes = base64.decode(tagsB64);
                                    final compTagsJsonData =
                                        jsonDecode(utf8.decode(bytes));
                                    List<String> interestList =
                                        List<String>.from(
                                            compTagsJsonData["Interest"]);
                                    interestList.sort();
                                    selectedInterest.sort();
                                    for (var tagData in interestList) {
                                      if (selectedInterest.contains(tagData)) {
                                        favouritesList.add(item);
                                      }
                                    }
                                  }
                                }

                                promotionList.addAll(filteredDataSource);

                                promotionList.removeWhere(
                                    (item) => favouritesList.contains(item));
                                favouritesList =
                                    Set.of(favouritesList).toList();
                                promotionList =
                                    Set.of(promotionList).toList();
                              } else {
                                promotionList.addAll(filteredDataSource);
                                promotionList =
                                    Set.of(promotionList).toList();
                              }
                            }

                            if (itemType != ITEM_PROMOTION) {
                              favouritesList = Set.of(favouritesList).toList();
                              promotionList = Set.of(promotionList).toList();
                            }
                            // debugPrint(promotionList);
                          }
                        },
                        child: Column(
                          children: <Widget>[
                            Expanded(
                              child: RefreshIndicator(
                                onRefresh: _onRefresh,
                                color: AppColors.primary,
                                backgroundColor: AppColors.surface,
                                child: ListView.builder(
                                  padding: EdgeInsets.only(
                                    left: 16,
                                    right: 16,
                                    bottom: widget.withNavBar
                                        ? (ThemeService.isInitialized
                                                ? ThemeService.current
                                                        .navBarIconRowHeight +
                                                    ThemeService.current
                                                        .navBarVisiblePadding
                                                : 70.0) +
                                            60
                                        : 16,
                                  ),
                                  shrinkWrap: true,
                                  key: const Key('Item data'),
                                  itemCount: itemType == ITEM_PROMOTION
                                      ? widget.isShowTags == 1
                                          ? favouritesList.length
                                          : promotionList.length
                                      : filteredDataSource.length,
                                  itemBuilder: (context, index) {
                                    if (itemType == ITEM_MOREMENU) {
                                      if (filteredDataSource[index]
                                              .isEnableActionHeader ==
                                          '1') {
                                        var str = state
                                            .posts["responseData"][index]
                                            .additionalInfo;
                                        decodedAppdata =
                                            utf8.decode(base64.decode(str));
                                        var actionDecode =
                                            Common.decodeBase64String(str);
                                        debugPrint(
                                            "item data is uuu $actionDecode");
                                        List<dynamic> decodedList =
                                            jsonDecode(actionDecode);
                                        String actionBtnTitle = '';
                                        String actionImageUrl = '';

                                        // Assuming the first element in the list contains the required data
                                        if (decodedList.isNotEmpty &&
                                            decodedList.first
                                                is Map<String, dynamic>) {
                                          Map<String, dynamic> headerInfo =
                                              decodedList.first['HeaderInfo'];

                                          if (headerInfo['Title'] != null) {
                                            actionBtnTitle =
                                                headerInfo['Title'];
                                            if (kDebugMode) {
                                              debugPrint(
                                                  "Title is: $actionBtnTitle");
                                            }
                                          }
                                          if (headerInfo['Img'] != null) {
                                            actionImageUrl = headerInfo['Img'];
                                            if (kDebugMode) {
                                              debugPrint(
                                                  "Url is: $actionImageUrl");
                                            }
                                          }
                                          if (headerInfo['Action'] != null) {
                                            pressAction = headerInfo['Action'];
                                            if (kDebugMode) {
                                              debugPrint(
                                                  "Action is: $pressAction");
                                            }
                                          }
                                        }

                                        // Display the action button container

                                        {
                                          return GestureDetector(
                                            onTap: () {
                                              // Your onTap action here
                                              if (kDebugMode) {
                                                debugPrint('Container tapped!');
                                                debugPrint(
                                                    "press actiom is=========$pressAction");
                                              }

                                              redirectionData(
                                                  context, pressAction);
                                            },
                                            child: Center(
                                                child: actionButton(
                                                    actionImageUrl:
                                                        actionImageUrl,
                                                    actionBtnTitle:
                                                        actionBtnTitle)),
                                          );
                                        }
                                      } else {
                                        return ItemMore(
                                          title: state
                                              .posts["responseData"][index]
                                              .title!,
                                          previewImagePath: state
                                              .posts["responseData"][index]
                                              .imageURL!,
                                          actionDescription: state
                                              .posts["responseData"][index]
                                              .itemActionDescription!,
                                          itemType: state
                                              .posts["responseData"][index]
                                              .itemType!,
                                          sysId: state
                                              .posts["responseData"][index]
                                              .venueSystemID!,
                                          transId: state
                                              .posts["responseData"][index]
                                              .transactionID!,
                                          extUrl: state
                                              .posts["responseData"][index]
                                              .extURL!,
                                        );
                                      }
                                    } else {
                                      if (itemType == ITEM_PROMOTION) {
                                        // NEW UI: Using WhatsOnCard for What's On listing
                                        final itemData = widget.isShowTags == 1
                                            ? favouritesList[index]
                                            : promotionList[index];

                                        return WhatsOnCard(
                                          // imageHeight:
                                          //     Constant.imageHeightWhatsOn,
                                          item: WhatsOnItem(
                                            title: itemData.title?.toString() ??
                                                '',
                                            description:
                                                itemData.description ?? '',
                                            imageUrl: itemData.imageURL ?? '',
                                            startDate: itemData.startDate,
                                            endDate: itemData.endDate,
                                            transactionId:
                                                itemData.transactionID,
                                            itemType: itemData.itemType,
                                            venueSystemId:
                                                itemData.venueSystemID,
                                            extUrl: itemData.extURL,
                                            actionDescription:
                                                itemData.itemActionDescription,
                                            compTags: itemData.compTags,
                                          ),
                                          onTap: () async {
                                            await handleClickItem(
                                              context,
                                              itemData.title?.toString() ?? '',
                                              itemData.imageURL ?? '',
                                              itemData.itemActionDescription ??
                                                  '',
                                              itemData.itemType ?? 'PROMOTION',
                                              itemData.venueSystemID ??
                                                  Constant.systemID,
                                              itemData.transactionID ?? '',
                                              itemData.extURL ?? '',
                                              '',
                                              '',
                                              '',
                                              '',
                                              '',
                                            );
                                          },
                                        );
                                      } else {
                                        if (filteredDataSource[index]
                                                .isEnableActionHeader ==
                                            '1') {
                                          var str = state
                                              .posts["responseData"][index]
                                              .additionalInfo;
                                          decodedAppdata =
                                              utf8.decode(base64.decode(str));
                                          var actionDecode =
                                              Common.decodeBase64String(str);
                                          debugPrint(
                                              "item data is uuu $actionDecode");
                                          List<dynamic> decodedList =
                                              jsonDecode(actionDecode);
                                          String actionBtnTitle = '';
                                          String actionImageUrl = '';

// Assuming the first element in the list contains the required data
                                          if (decodedList.isNotEmpty &&
                                              decodedList.first
                                                  is Map<String, dynamic>) {
                                            Map<String, dynamic> headerInfo =
                                                decodedList.first['HeaderInfo'];

                                            if (headerInfo['Title'] != null) {
                                              actionBtnTitle =
                                                  headerInfo['Title'];
                                              if (kDebugMode) {
                                                debugPrint(
                                                    "Title is: $actionBtnTitle");
                                              }
                                            }
                                            if (headerInfo['Img'] != null) {
                                              actionImageUrl =
                                                  headerInfo['Img'];
                                              if (kDebugMode) {
                                                debugPrint(
                                                    "Url is: $actionImageUrl");
                                              }
                                            }
                                            if (headerInfo['Action'] != null) {
                                              pressAction =
                                                  headerInfo['Action'];
                                              if (kDebugMode) {
                                                debugPrint(
                                                    "Action is: $pressAction");
                                              }
                                            }
                                          }

                                          // Display the action button container

                                          {
                                            return GestureDetector(
                                                onTap: () {
                                                  // Your onTap action here
                                                  if (kDebugMode) {
                                                    debugPrint(
                                                        'Container tapped!');
                                                  }
                                                  if (kDebugMode) {
                                                    debugPrint(
                                                        "press actiom is=========$pressAction");
                                                  }
                                                  redirectionData(
                                                      context, pressAction);
                                                },
                                                child: actionButton(
                                                    actionImageUrl:
                                                        actionImageUrl,
                                                    actionBtnTitle:
                                                        actionBtnTitle));
                                          }
                                        } else {
                                          // Use RewardCard for consistent vertical card style
                                          final itemData = state
                                              .posts["responseData"][index];
                                          // Note: ListView already has left/right padding of 16px
                                          return RewardCard.simple(
                                            title: itemData.title?.toString() ??
                                                '',
                                            imageUrl:
                                                itemData.imageURL?.toString() ??
                                                    '',
                                            description: itemData.description
                                                    ?.toString() ??
                                                '',
                                            onTap: () async {
                                              await handleClickItem(
                                                context,
                                                itemData.title?.toString() ??
                                                    '',
                                                itemData.imageURL?.toString() ??
                                                    '',
                                                itemData.itemActionDescription ??
                                                    '',
                                                itemData.itemType ?? '',
                                                itemData.venueSystemID ?? '',
                                                itemData.transactionID ?? '',
                                                itemData.extURL ?? '',
                                                '',
                                                '',
                                                '',
                                                '',
                                                '',
                                              );
                                            },
                                          );
                                        }
                                      }
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return emptyMessage(assetName);
                    }
                  }
                },
              );
            }));
  }

  Widget placeholderCard() {
    // Bottom padding only when footer is visible
    final bottomPadding = widget.withNavBar
        ? (ThemeService.isInitialized
                ? ThemeService.current.navBarIconRowHeight +
                    ThemeService.current.navBarVisiblePadding
                : 70.0) +
            60
        : 16.0;

    return ListView.builder(
      shrinkWrap: true,
      key: const Key('Item data'),
      itemCount: 4,
      padding:
          EdgeInsets.only(top: 8, bottom: bottomPadding, left: 16, right: 16),
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Shimmer.fromColors(
            baseColor: AppColors.surfaceVariant,
            highlightColor: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image placeholder with badge
                Stack(
                  children: [
                    Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                      ),
                    ),
                    // Badge placeholder
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        height: 28,
                        width: 110,
                        decoration: BoxDecoration(
                          color:
                              AppColors.surfaceVariant.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
                // Content placeholder
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title placeholder
                      Container(
                        height: 16,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Subtitle placeholder
                      Container(
                        height: 12,
                        width: MediaQuery.of(context).size.width * 0.6,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget placeholderList() {
    return SingleChildScrollView(
      child: Column(
        children: [
          ListView.builder(
              shrinkWrap: true,
              key: const Key('Item data'),
              itemCount: 16,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return Padding(
                    padding: const EdgeInsets.only(
                        left: Constant.padding05, right: Constant.padding05),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const IconButton(
                              onPressed: null,
                              icon: Icon(Icons.arrow_forward_ios_outlined,
                                  color: Colors.transparent),
                            ),
                            Row(children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 5,
                                ),
                                child: SizedBox(
                                  height: Constant.imageHeight35,
                                  width: Constant.imageHeight35,
                                  child: Container(
                                    height: Constant.cardHeight119,
                                    width: Constant.cardWidth10,
                                    decoration: const BoxDecoration(
                                      color: Color.fromARGB(109, 255, 255, 255),
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(50),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Padding(
                                      padding: const EdgeInsets.only(
                                          left: Constant.padding20,
                                          top: Constant
                                              .padding05), //apply padding to all four sides
                                      child: Container(
                                        margin: EdgeInsets.only(right: 10.w),
                                        decoration: const BoxDecoration(
                                          color: Color.fromARGB(
                                              109, 255, 255, 255),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(
                                                Constant.cornerRadius08),
                                          ),
                                        ),
                                        height: 10.w,
                                        width: 260.w,
                                      )),
                                ),
                              ),
                              // const IconButton(
                              //   onPressed: null,
                              //   icon: Icon(Icons.arrow_forward_ios_outlined,
                              //       color: Colors.transparent),
                              // ),
                            ]),
                            Shimmer.fromColors(
                                //     SliverGridDelegateWithFixedCrossAxisCount(
                                //   crossAxisCount: 2,
                                //   crossAxisSpacing: 10,
                                //   childAspectRatio: 1 / 1.7,
                                // ),
                                baseColor:
                                    const Color.fromARGB(51, 255, 255, 255),
                                highlightColor: ThemeColors.primaryColor,
                                child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Padding(
                                        padding: const EdgeInsets.only(left: 5),
                                        child: SizedBox(
                                          height: Constant.imageHeight35,
                                          width: Constant.imageHeight35,
                                          child: Container(
                                            height: Constant.cardHeight119,
                                            width: Constant.cardWidth10,
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .primaryColor,
                                              borderRadius:
                                                  const BorderRadius.all(
                                                Radius.circular(50),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: Constant.padding20,
                                                  top: Constant
                                                      .padding05), //apply padding to all four sides
                                              child: Container(
                                                margin: EdgeInsets.only(
                                                    right: 10.w),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .primaryColor,
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                    Radius.circular(Constant
                                                        .cornerRadius08),
                                                  ),
                                                ),
                                                height: 10.w,
                                                width: 260.w,
                                              )),
                                        ),
                                      ),
                                    ])),
                            const IconButton(
                              onPressed: null,
                              icon: Icon(Icons.arrow_forward_ios_outlined,
                                  color: Colors.transparent),
                            ),
                          ],
                        ),
                        const Divider(
                            thickness: Constant.thickness04,
                            color: Colors.white),
                      ],
                    ));
              }),
        ],
      ),
    );
  }

  /// Empty / error caption for What's On: use standard offline message when applicable.
  String _emptyStateCaption() {
    if (itemType == ITEM_PROMOTION &&
        !isInternetConnected &&
        errorMessage.isNotEmpty) {
      return errorMessage;
    }
    return errorText ?? "Check back soon for more content";
  }

  Widget emptyMessage(String assetName) {
    // Calculate the offset to center the content vertically in the visible area
    // (excluding safe area/status bar)
    // AppHeader inner page content height = 72px
    // Plus 16px top padding from homeBaseScaffold
    const headerContentHeight = 72.0; // Inner page header content only
    const topPadding = 16.0; // Padding from homeBaseScaffold
    const totalTopOffset = headerContentHeight + topPadding;
    const centerOffset = -(totalTopOffset / 2); // -44px

    return Center(
      child: Transform.translate(
        offset: const Offset(0, centerOffset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.w),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Image.asset(
                      AppColors.logoPath ??
                          AppColors.splashLogoPath ??
                          AppColors.defaultLogoPath,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.list_alt_outlined,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 15.w),
              child: SizedBox(
                width: 260.w,
                child: Text(
                  _emptyStateCaption(),
                  textScaler: const TextScaler.linear(1.0),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    height: 1.5,
                    fontSize: 14.sp,
                    color: AppColors.textPrimary,
                    fontVariations: const [FontVariation('wght', 600)],
                  ),
                  softWrap: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
