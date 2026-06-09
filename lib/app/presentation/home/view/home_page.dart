import 'package:flutter_svg/svg.dart';
import 'package:wtlc/app_imports.dart';
import 'dart:async';
import 'package:wtlc/new_ui/theme/theme.dart';

// import 'package:firebase_dynamic_links/firebase_dynamic_links.dart'; // REMOVED - discontinue
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wtlc/app/constant/asset_images.dart';
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/app/constant/strings.dart';
import 'package:wtlc/app/services/refresh_service.dart';
import 'package:wtlc/new_ui/pages/favourites_page.dart';
import 'package:wtlc/new_ui/pages/features_page.dart';
import 'package:wtlc/new_ui/pages/notifications_page.dart';
import 'package:wtlc/new_ui/widgets/header/app_header.dart';
import 'package:wtlc/new_ui/widgets/cards/member_services_panel.dart';
import 'package:wtlc/app/presentation/common/pages/webview.dart';
import 'package:wtlc/app/presentation/home/view/giftshopwidget.dart';
import 'package:wtlc/app/presentation/facilities/mygame.dart';
import 'package:wtlc/app/presentation/facilities/giftshop_page.dart';
import 'package:wtlc/command_call.dart';
import '../../../../bubble/loginbyData.dart';
import '../../../../bubble/selet_bubble.dart';
import '../../../../custom-widget-tabs.widget.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../injection.dart';
import '../../common/pages/item_click.dart';
import 'myrewardswidget.dart';
// notification.dart import removed - notifications now accessed via NotificationsPage
import 'quickviewwidget.dart';
import 'registerpage.dart';

// ignore: must_be_immutable
class HomePage extends StatefulWidget {
  static const String routeName = '/home';

  const HomePage({
    super.key,
    required this.logout,
    required this.menuScreenContext,
    required this.onScreenHideButtonPressed,
    // required this.dirPath,
    this.hideStatus = false,
    /*   required this.logout */
  });

  final String logout;
  final BuildContext menuScreenContext;
  final VoidCallback onScreenHideButtonPressed;
  final bool hideStatus;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late final ItemBloc itemBloc;
  // StreamSubscription<PendingDynamicLinkData>? linkStreamSubscription; // REMOVED - discontinued
  // final BeaconScanner beaconScanner = BeaconScanner.instance;
  bool isTrue = true;

  // ignore: unused_field
  late bool _hideNavBar;
  bool isShareLinkEnabled = false;

  String? smartLink = "";
  bool isEmptyGiftshop = false;
  bool isAvoidDuplicateCall = false;
  bool _lastKnownRegistrationStatus =
      false; // Track registration status to detect changes

  String? patronAuthHTMLData = '';
  String? patronGuestHTMLData = '';
  String? errorMessage212 = '';
  PersistentTabController? _controller;

  List<Widget> containers = [];
  List<MemberServiceItem> memberServices = []; // New member services data
  String email = '';
  String errorMessage = '';
  bool isLoading = false;
  List<HeaderCategory> headerCategories =
      []; // Dynamic categories based on favorites
  int _unreadNotificationCount = 0; // Unread notification count

  // Dynamic section titles loaded from MASTER data
  String _myRewardsTitle = Strings.titleMyRewards;
  String _playToWinTitle = Strings.titlePlayToWin;

  Future<Map<String, dynamic>> item() async {
    Map<String, dynamic> itemRequestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };

    return itemRequestData;
  }

  Future<void> set1229ErrorText() async {
    var eText = await Common.messageTable.getMessagesByCode('1229');
    await Common.setPreferenceString('1229', eText);
    var error212 = await Common.messageTable.getMessagesByCode('212');
    setState(() {
      errorMessage212 = error212;
    });
  }

  Future<Map<String, dynamic>> fetchData() async {
    //  await getGiftshop(ITEM_GIFTSHOP);
    Map<String, dynamic> dafData = {
      'isGiftshopEnabled': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXGIFTSHOP),
      'isShareLinkEnabled': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_SHARELINKS),
      'isLogOut': await Common.userInfoTable.getLoggedInStatus(),
      'isGiftshopnonempty':
          await Common.giftShopCompTable.isGiftShopDataAvailable(),
      'isInterestEnabled': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXINTEREST),
      'isRegistered': await Common.userInfoTable.isRegistered(),
      'isHeader': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_HOME_HEADER),
      'isGameAvailable': await Common.ticketCompTable.isGameAvailable(),
      'isTicketDataAvailable':
          await Common.ticketCompTable.isTicketDataAvailable(false),
      'isNotificationInboxEnabled': await RXP2AppSpecific.isAppFeatureEnabled(
          DeviceAppFeatures.DAF_RXINBOX),
      'booking': await RXP2AppSpecific.isAppFeatureValue(
          DeviceAppFeatures.DAF_BOOKINGWIDGET),
    };
    await AuthService.checkAuth();
    return dafData;
  }

  // Future<void> getLoggedIn() async {
  //   var res = await Common.userInfoTable.getUserInfoData();

  //   if (res.isNotEmpty) {
  //     setState(() {
  //       isLoggedIn = res.last.isLoggedIn.toString();
  //     });
  //   } else {
  //     setState(() {
  //       isLoggedIn = '';
  //     });
  //   }
  // }

  /// Get all available categories from device config (same source as favorites page)
  Future<List<Map<String, dynamic>>> _getAllAvailableCategories() async {
    final categories = <Map<String, dynamic>>[];

    try {
      var deviceRes = await Common.deviceConfigTable.getDeviceConfigData();
      if (deviceRes.isNotEmpty) {
        var tagsJsonB64 = jsonDecode(
            Common.decodeBase64String(deviceRes[0].tagsJsonB64.toString()));
        if (tagsJsonB64[0]['Type'] == 'Interest') {
          for (var item in tagsJsonB64) {
            if (item['Type'] == 'Interest' &&
                item['Tags'] != null &&
                item['Tags'] is List) {
              for (var tag in item['Tags']) {
                if (tag['Cap'] != null && tag['TagID'] != null) {
                  categories.add({
                    'cap': tag['Cap'].toString(),
                    'tagID': tag['TagID'].toString(),
                    'imgURL': tag['ImgURL']?.toString(),
                  });
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching available categories: $e');
    }

    if (kDebugMode) {
      debugPrint(
          'Found ${categories.length} available categories from device config');
    }

    return categories;
  }

  /// Get list of selected favorite TagIDs
  Future<Set<String>> _getSelectedFavoriteTagIDs() async {
    final selectedTagIDs = <String>{};

    try {
      if (await Common.userInfoTable.isRegistered()) {
        var res = await Common.userInfoTable.getUserInfoData();
        if (res.isNotEmpty) {
          var tagsJsonB64 = jsonDecode(
              Common.decodeBase64String(res[0].patronTagsB64.toString()));
          List? interests = tagsJsonB64['Interest'];
          if (interests != null) {
            if (kDebugMode) {
              debugPrint('Found ${interests.length} selected interests');
            }
            for (var interest in interests) {
              if (interest['TagID'] != null) {
                final tagID = interest['TagID'].toString();
                selectedTagIDs.add(tagID);
                if (kDebugMode) {
                  debugPrint(
                      'Selected favorite TagID: $tagID (Cap: ${interest['Cap']})');
                }
              }
            }
          }
        }
      } else {
        // For non-registered users, check SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        List<String>? storedIndexes = prefs.getStringList('selectedIndexes');
        if (storedIndexes != null && storedIndexes.isNotEmpty) {
          if (kDebugMode) {
            debugPrint(
                'Found ${storedIndexes.length} stored indexes: $storedIndexes');
          }
          // Get device config to map indexes to TagIDs
          var deviceRes = await Common.deviceConfigTable.getDeviceConfigData();
          if (deviceRes.isNotEmpty) {
            var tagsJsonB64 = jsonDecode(
                Common.decodeBase64String(deviceRes[0].tagsJsonB64.toString()));
            if (tagsJsonB64[0]['Type'] == 'Interest') {
              for (var item in tagsJsonB64) {
                if (item['Type'] == 'Interest' &&
                    item['Tags'] != null &&
                    item['Tags'] is List) {
                  for (int i = 0; i < item['Tags'].length; i++) {
                    if (storedIndexes.contains(i.toString())) {
                      var tag = item['Tags'][i];
                      if (tag['TagID'] != null) {
                        final tagID = tag['TagID'].toString();
                        selectedTagIDs.add(tagID);
                        if (kDebugMode) {
                          debugPrint(
                              'Selected favorite TagID from index $i: $tagID (Cap: ${tag['Cap']})');
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching selected favorites: $e');
    }

    if (kDebugMode) {
      debugPrint('Total selected favorites: ${selectedTagIDs.length}');
      debugPrint('Selected TagIDs: $selectedTagIDs');
    }

    return selectedTagIDs;
  }

  /// Maps category name (cap) to local icon asset path (same logic as BubblePage)
  String? _getCategoryIconAsset(String categoryName) {
    final normalized = categoryName.toLowerCase().trim();

    final iconMap = {
      'sports': 'assets/new_ui/icons/categories/Sports.svg',
      'dining': 'assets/new_ui/icons/categories/Dining.svg',
      'bar': 'assets/new_ui/icons/categories/Bar.svg',
      'bars': 'assets/new_ui/icons/categories/Bar.svg',
      'event': 'assets/new_ui/icons/categories/Events.svg',
      'events': 'assets/new_ui/icons/categories/Events.svg',
      'poker': 'assets/new_ui/icons/categories/Poker.svg',
      'food': 'assets/new_ui/icons/categories/Dining.svg',
      'drink': 'assets/new_ui/icons/categories/Bar.svg',
      'game': 'assets/new_ui/icons/categories/Poker.svg',
      'play': 'assets/new_ui/icons/categories/Sports.svg',
    };

    return iconMap[normalized];
  }

  /// Build categories list based on selected favorites
  /// Uses the same data source as favorites page (device config)
  /// Shows category icons for selected favorites, "+" icons for others
  Future<List<HeaderCategory>> _buildCategoriesFromFavorites() async {
    final allCategories = await _getAllAvailableCategories();
    final selectedTagIDs = await _getSelectedFavoriteTagIDs();
    final categories = <HeaderCategory>[];

    // Get storage path for network images (same as BubblePage)
    String storagePath = await Common.deviceConfigTable.getStoragePath();
    storagePath = storagePath.isEmpty
        ? Constant.storageRootPath
        : storagePath + Constant.systemID;

    // Add selected favorites as category icons
    for (var category in allCategories) {
      final tagID = category['tagID'] as String;

      if (selectedTagIDs.contains(tagID)) {
        final cap = category['cap'] as String;
        final imgURL = category['imgURL'] as String?;
        final iconAsset = _getCategoryIconAsset(cap);

        if (iconAsset != null) {
          // Create HeaderCategory with the mapped local icon
          categories.add(HeaderCategory(
            label: cap,
            svgPath: iconAsset,
            onTap: () {
              if (mounted) {
                // Navigate to FavouritesPage with this category pre-selected
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: FavouritesPage(initialCategory: cap),
                  withNavBar:
                      false, // Show bottom navigation bar for consistency
                ).then((_) {
                  // Reload categories when returning from favourites page
                  _loadCategories();
                });
              }
            },
          ));

          if (kDebugMode) {
            debugPrint('Added category icon for: $cap (TagID: $tagID)');
          }
        } else if (imgURL != null && imgURL.isNotEmpty && imgURL != 'null') {
          // Use network image from backend when no local asset found
          final networkUrl = '$storagePath/$imgURL';
          categories.add(HeaderCategory(
            label: cap,
            networkSvgUrl: networkUrl,
            onTap: () {
              if (mounted) {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: FavouritesPage(initialCategory: cap),
                  withNavBar: false,
                ).then((_) => _loadCategories());
              }
            },
          ));

          if (kDebugMode) {
            debugPrint(
                'Added network icon for: $cap (TagID: $tagID, URL: $networkUrl)');
          }
        } else {
          // If no local icon and no network image, try to map to CommonCategories
          final normalizedCap = cap.toLowerCase().trim();
          HeaderCategory? mappedCategory;

          if (normalizedCap == 'sports') {
            mappedCategory = CommonCategories.sports(onTap: () {
              if (mounted) {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: FavouritesPage(initialCategory: cap),
                  withNavBar:
                      false, // Show bottom navigation bar for consistency
                ).then((_) => _loadCategories());
              }
            });
          } else if (normalizedCap == 'dining' || normalizedCap == 'food') {
            mappedCategory = CommonCategories.dining(onTap: () {
              if (mounted) {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: FavouritesPage(initialCategory: cap),
                  withNavBar:
                      false, // Show bottom navigation bar for consistency
                ).then((_) => _loadCategories());
              }
            });
          } else if (normalizedCap == 'bars' ||
              normalizedCap == 'bar' ||
              normalizedCap == 'drink') {
            mappedCategory = CommonCategories.bars(onTap: () {
              if (mounted) {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: FavouritesPage(initialCategory: cap),
                  withNavBar:
                      false, // Show bottom navigation bar for consistency
                ).then((_) => _loadCategories());
              }
            });
          } else if (normalizedCap == 'event' || normalizedCap == 'events') {
            mappedCategory = CommonCategories.events(onTap: () {
              if (mounted) {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: FavouritesPage(initialCategory: cap),
                  withNavBar:
                      false, // Show bottom navigation bar for consistency
                ).then((_) => _loadCategories());
              }
            });
          } else if (normalizedCap == 'poker' || normalizedCap == 'game') {
            mappedCategory = CommonCategories.poker(onTap: () {
              if (mounted) {
                PersistentNavBarNavigator.pushNewScreen(
                  context,
                  screen: FavouritesPage(initialCategory: cap),
                  withNavBar:
                      false, // Show bottom navigation bar for consistency
                ).then((_) => _loadCategories());
              }
            });
          }

          if (mappedCategory != null) {
            categories.add(mappedCategory);
            if (kDebugMode) {
              debugPrint('Added mapped category icon for: $cap');
            }
          } else {
            // Fallback: Create a category with a generic star icon for unmapped categories
            categories.add(HeaderCategory(
              label: cap,
              icon: Icons.star_outline,
              onTap: () {
                if (mounted) {
                  PersistentNavBarNavigator.pushNewScreen(
                    context,
                    screen: FavouritesPage(initialCategory: cap),
                    withNavBar: false,
                  ).then((_) => _loadCategories());
                }
              },
            ));
            if (kDebugMode) {
              debugPrint('Added generic icon for unmapped category: $cap');
            }
          }
        }
      }
    }

    // Limit to maximum of 5 categories
    final maxCategories = 5;
    final limitedCategories = categories.take(maxCategories).toList();

    if (kDebugMode) {
      debugPrint(
          'Built ${limitedCategories.length} category icons from ${selectedTagIDs.length} selected favorites (max: $maxCategories)');
    }

    // Fill remaining slots with "+" icons to always show 5 boxes
    while (limitedCategories.length < maxCategories) {
      limitedCategories.add(CommonCategories.add(
        onTap: () {
          if (mounted) {
            // Navigate to BubblePage to select/update favourites
            GlobalController.isBubblePage = true;
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: const BubblePage(profile: false),
              withNavBar: false,
            ).then((_) {
              // Reload categories when returning from bubble page
              _loadCategories();
            });
          }
        },
      ));
    }

    return limitedCategories;
  }

  // @override
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      // App came back to foreground - refresh all data
      debugPrint("📱 App resumed - refreshing all home page data");
      await _refreshAllData();

      // Reset click disabled flag when app resumes (in case user came back from registration page)
      GlobalController.isClickDisabled = false;
    }
  }

  Timer? _dataTimer;
  late final StreamController<Map<String, dynamic>> _dataStreamController;
  Timer? permissionTimer;
  Timer? _preferenceTimer; // Track preference listener timer
  final ScrollController _scrollController =
      ScrollController(); // Preserve scroll position

  StreamSubscription<RefreshEvent>? _refreshSubscription;

  bool _isFetchingMyOffers = false;
  DateTime? _lastMyOffersFetchAt;
  bool _postFrameScheduled = false;

  @override
  void initState() {
    super.initState();

    _dataStreamController = StreamController<Map<String, dynamic>>.broadcast();
    // push an initial value immediately
    fetchData().then((data) {
      if (!_dataStreamController.isClosed) _dataStreamController.add(data);
    }).catchError((_) {});
    // Removed 10-second auto-refresh timer - use pull-to-refresh instead
    // This was causing scroll position to reset every 10 seconds
    // checkPermissions();
    permissionTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      // checkPermissions();
    });
    getMyOffer(ITEM_MYOFFERS);
    _controller = PersistentTabController(initialIndex: 0);
    _controller!.index = 0;

    if (!GlobalController.dynamicLinkStreamListener1) {
      GlobalController.dynamicLinkStreamListener1 = true;
      if (Platform.isAndroid) {
        startDynamicLink();
      }
    }

    WidgetsBinding.instance.addObserver(this);
    AuthService.checkAuth();

    _hideNavBar = false;
    getBubblePage();
    set1229ErrorText();
    fetchContainerData();
    RXP2AppSpecific.browserViewContext = null;

    // Load categories based on favorites
    _loadCategories();
    // Load unread notification count
    _loadUnreadNotificationCount();
    // Load section titles from MASTER data
    _loadSectionTitles();

    // Listen for refresh events from silent push
    _setupRefreshListener();
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      debugPrint('🔄 Home Page: Received refresh event - ${event.toString()}');

      // Check if this is a relevant item type for home page
      final relevantItemTypes = [
        ITEM_MYOFFERS, // Rewards/Offers (includes games)
        ITEM_FACILITIES1, // Banners
        ITEM_FACILITIES12, // Member Services
        ITEM_INTERESTS, // Favourites
        -1, // Refresh all
        ITEM_GIFTSHOP, // Gift Shop
      ];

      if (relevantItemTypes.contains(event.itemType)) {
        // Trigger refresh based on item type
        _handleSilentPushRefresh(event.itemType);
      }
    });
  }

  Future<void> _handleSilentPushRefresh(int itemType) async {
    debugPrint('🔄 Home Page: Handling refresh for itemType: $itemType');

    try {
      if (itemType == -1 || itemType == ITEM_MYOFFERS) {
        // Refresh rewards section (includes games with compType "GAME")
        if (mounted) {
          context.read<ItemBloc>().add(ItemFetched(
                ITEM_MYOFFERS,
                await item(),
                status: ItemStatus.refresh.toString(),
              ));
        }
      }

      if (itemType == -1 ||
          itemType == ITEM_FACILITIES1 ||
          itemType == ITEM_FACILITIES12) {
        // Refresh banners and member services
        await fetchContainerData();
      }

      if (itemType == -1 || itemType == ITEM_INTERESTS) {
        // Refresh categories from favorites
        await _loadCategories();
      }

      // Refresh main data stream
      final refreshedData = await _refreshAllData();
      if (!_dataStreamController.isClosed) {
        _dataStreamController.add(refreshedData);
      }

      debugPrint('✅ Home Page: Refresh completed for itemType: $itemType');
    } catch (e) {
      debugPrint('❌ Home Page: Error refreshing for itemType $itemType: $e');
    }
  }

  /// Load categories based on selected favorites
  Future<void> _loadCategories() async {
    final categories = await _buildCategoriesFromFavorites();
    if (mounted) {
      setState(() {
        headerCategories = categories;
      });
    }
  }

  /// Load unread notification count from database
  Future<void> _loadUnreadNotificationCount() async {
    try {
      debugPrint(
          '🔔 Loading notification count for systemID: ${Constant.systemID}');

      final count = await Common.notificationInboxTable
          .getUnreadNotificationCount(Constant.systemID);

      debugPrint('📬 Unread notification count loaded: $count');

      if (mounted) {
        setState(() {
          _unreadNotificationCount = count;
        });
      }
    } catch (e) {
      debugPrint('❌ Error loading unread notification count: $e');
      // Ensure count is 0 on error
      if (mounted) {
        setState(() {
          _unreadNotificationCount = 0;
        });
      }
    }
  }

  /// Load section titles from MASTER data (same mechanism as footer navbar)
  Future<void> _loadSectionTitles() async {
    try {
      String myOffersItemText = Item.getItemText(ITEM_MYOFFERS);

      // Load My Rewards title from MASTER data (uses MYOFFERS key)
      String myRewardsTitle = await Common.itemCompTable
          .getItemTypeTitlefromMaster(
              Constant.systemID, myOffersItemText, Strings.titleMyRewards);

      // Play to Win uses static string (not from MASTER data)
      // It's for games specifically, so we keep it consistent
      String playToWinTitle = Strings.titlePlayToWin;

      if (mounted) {
        setState(() {
          _myRewardsTitle = myRewardsTitle;
          _playToWinTitle = playToWinTitle;
        });
      }

      debugPrint(
          '✅ Section titles loaded: My Rewards="$myRewardsTitle" (from MASTER), Play to Win="$playToWinTitle" (static)');
    } catch (e) {
      debugPrint('❌ Error loading section titles: $e');
    }
  }

  /// Capitalize each word in a string (e.g., "my rewards" -> "My Rewards")
  String _capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  /// Refresh all home page data and update stream
  Future<Map<String, dynamic>> _refreshAllData() async {
    try {
      await AuthService.checkAuth();
      // Refresh container data (member services, etc.)
      await fetchContainerData();

      // Refresh categories
      await _loadCategories();

      // Refresh unread notification count
      await _loadUnreadNotificationCount();

      // Refresh section titles
      await _loadSectionTitles();

      // Refresh offers/rewards
      getMyOffer(ITEM_MYOFFERS);

      // Build and return the main data map
      final data = await fetchData();
      return data;
    } catch (e) {
      debugPrint('Error refreshing home page: $e');
      return {};
    }
  }

  /// Pull-to-refresh handler - refreshes all home page data
  Future<void> _onRefresh() async {
    try {
      final data = await _refreshAllData();
      if (!_dataStreamController.isClosed) {
        _dataStreamController.add(data);
      }

      // Small delay to ensure UI updates smoothly
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('Error refreshing home page: $e');
    }
  }

  Future<void> _insertDemoNotification() async {
    _showAttendanceTicket(context);
    // try {
    //   final now = DateTime.now();
    //   final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    //   final notificationID = 'DEMO_${now.millisecondsSinceEpoch}';

    //   await Common.notificationInboxTable.insertOrUpdateNotificationInboxData(
    //     notificationID,
    //     Constant.systemID,
    //     NotificationInboxCompanion(
    //       notificationID: d.Value(notificationID),
    //       notificationTitle: d.Value('Demo Notification'),
    //       notificationDescription: d.Value(
    //           'This is a test notification generated at $formattedDate'),
    //       notificationType: d.Value('PUSH'),
    //       notificationStatus: d.Value('UNREAD'),
    //       notificationDateTime: d.Value(formattedDate),
    //       niSystemID: d.Value(Constant.systemID),
    //     ),
    //   );

    //   // Notify UI to refresh
    //   RefreshService().notifyRefresh(-1, source: 'notification');

    //   if (mounted) {
    //     ScaffoldMessenger.of(context).showSnackBar(
    //       const SnackBar(content: Text('Demo notification generated!')),
    //     );
    //     _loadUnreadNotificationCount();
    //   }
    // } catch (e) {
    //   debugPrint('Error inserting demo notification: $e');
    // }
  }

  Future<void> getBubblePage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool? interest = prefs.getBool("interestPage");

    interest ?? false;
    bool check = interest ?? false;
    debugPrint("intreset is $interest");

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
      ).then((_) {
        // Reload categories when returning from favorites page
        _loadCategories();
      });
    }
  }

  Future<void> fetchContainerData() async {
    try {
      var res = await Common.deviceConfigTable.getDeviceConfigData();

      String subSys = res.map((e) => e.subSystemsJsonB64).join();
      var actionDecode = Common.decodeBase64String(subSys);
      debugPrint("item data is uuu $actionDecode");

      Map<String, dynamic> parsedJson = jsonDecode(actionDecode);
      List<dynamic> subsystems = parsedJson['SubSystems'] ?? [];

      String? fnbOrdering,
          eventBooking,
          resortBooking,
          tableBooking,
          transportBooking;

      for (var subsystem in subsystems) {
        if (subsystem['SID'] == Constant.systemID.toUpperCase()) {
          fnbOrdering = subsystem['FnBOrdering'];
          eventBooking = subsystem['EventBooking'];
          resortBooking = subsystem['ResortBooking'];
          tableBooking = subsystem['TableBooking'];
          transportBooking = subsystem['TransportBooking'];
          break;
        }
      }

      // Clear existing containers and member services
      memberServices.clear();

      if (fnbOrdering != null && fnbOrdering.isNotEmpty) {
        Map<String, dynamic>? fnbOrderingMap;

        fnbOrderingMap = jsonDecode(fnbOrdering);

        String t = fnbOrderingMap!['T'];
        String img = fnbOrderingMap['IMG'];
        String url = fnbOrderingMap['URL'];
        String pimg = fnbOrderingMap['PIMG'];

        // Add to new member services
        memberServices.add(MemberServiceItem(
          title: t,
          subtitle: 'Order Food & Drinks',
          actionText: 'Order Now →',
          imageUrl:
              img.isNotEmpty ? img : null, // Use dynamic image from backend
          emoji: img.isEmpty ? '🍽️' : null, // Fallback emoji if no image
          onTap: () => _handleFnbOrderingTap(url, t),
        ));

        containers.add(_createButtonContainer(
          text: t,
          onTap: () async {
            if (await Common.userInfoTable.isRegistered() == false) {
              if (!mounted) return;
              redirectToRegisterPage(context);
            } else {
              debugPrint('FnB Ordering tapped');
              debugPrint('T: $t');
              debugPrint('IMG: $img');
              debugPrint('URL: $url');
              debugPrint('PIMG: $pimg');
              if (await Common.userInfoTable.isRegistered() == false) {
                if (!mounted) return;
                redirectToRegisterPage(context);
              } else {
                String updateInfoString =
                    await RXP2AppSpecific.frameUpdateInfoJSCode(
                        '', '', '', '', '', '', '');
                debugPrint(updateInfoString);
                var res = await Common.userInfoTable.getUserInfoData();

                String email = res.first.email ?? '';
                // debugPrint("test---->$email");

                if (email.isEmpty) {
                  if (!mounted) return;
                  showEmailOrderPopup(context, url, t, updateInfoString,
                      onUpdate: handleEmailUpdate, onClose: () {
                    if (!mounted) return;
                    Navigator.of(context, rootNavigator: true).pop();
                  });
                } else {
                  if (!mounted) return;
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
              }
            }
          },
          imageUrl: '',
        ));
      }
      if (eventBooking != null && eventBooking.isNotEmpty) {
        Map<String, dynamic>? eventBookingMap;

        eventBookingMap = jsonDecode(eventBooking);

        String t = eventBookingMap!['T'];
        String img = eventBookingMap['IMG'];
        String url = eventBookingMap['URL'];
        String pimg = eventBookingMap['PIMG'];

        // Add to new member services
        memberServices.add(MemberServiceItem(
          title: t,
          subtitle: 'Book Events',
          actionText: 'Explore Now →',
          imageUrl:
              img.isNotEmpty ? img : null, // Use dynamic image from backend
          emoji: img.isEmpty ? '📅' : null, // Fallback emoji if no image
          onTap: () => _handleServiceTap(url, t),
        ));

        containers.add(_createButtonContainer(
          text: t,
          onTap: () async {
            debugPrint('Event Booking tapped');
            debugPrint('T: $t');
            debugPrint('IMG: $img');
            debugPrint('URL: $url');
            debugPrint('PIMG: $pimg');
            if (await Common.userInfoTable.isRegistered() == false) {
              if (!mounted) return;
              redirectToRegisterPage(context);
            } else {
              String updateInfoString =
                  await RXP2AppSpecific.frameUpdateInfoJSCode(
                      '', '', '', '', '', '', '');
              debugPrint(updateInfoString);
              if (!mounted) return;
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
          },
          imageUrl: '',
        ));
      }
      if (resortBooking != null && resortBooking.isNotEmpty) {
        Map<String, dynamic>? resortBookingMap;
        resortBookingMap = jsonDecode(resortBooking);
        String t = resortBookingMap!['T'];
        String img = resortBookingMap['IMG'];
        String url = resortBookingMap['URL'];
        String pimg = resortBookingMap['PIMG'];

        // Add to new member services
        memberServices.add(MemberServiceItem(
          title: t,
          subtitle: 'Book Resort Stay',
          actionText: 'Explore Now →',
          imageUrl:
              img.isNotEmpty ? img : null, // Use dynamic image from backend
          emoji: img.isEmpty ? '🏨' : null, // Fallback emoji if no image
          onTap: () => _handleServiceTap(url, t),
        ));

        containers.add(_createButtonContainer(
          text: t,
          onTap: () async {
            debugPrint('Resort Booking tapped');
            // Add your action here
            debugPrint('T: $t');
            debugPrint('IMG: $img');
            debugPrint('URL: $url');
            debugPrint('PIMG: $pimg');
            if (await Common.userInfoTable.isRegistered() == false) {
              if (!mounted) return;
              redirectToRegisterPage(context);
            } else {
              String updateInfoString =
                  await RXP2AppSpecific.frameUpdateInfoJSCode(
                      '', '', '', '', '', '', '');
              debugPrint(updateInfoString);
              if (!mounted) return;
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
          },
          imageUrl: '',
        ));
      }
      if (tableBooking != null && tableBooking.isNotEmpty) {
        Map<String, dynamic>? tableBookingMap;

        tableBookingMap = jsonDecode(tableBooking);

        String t = tableBookingMap!['T'];
        String img = tableBookingMap['IMG'];
        String url = tableBookingMap['URL'];
        String pimg = tableBookingMap['PIMG'];

        // Add to new member services
        memberServices.add(MemberServiceItem(
          title: t,
          subtitle: 'Book a Table',
          actionText: 'Explore Now →',
          imageUrl:
              img.isNotEmpty ? img : null, // Use dynamic image from backend
          emoji: img.isEmpty ? '🪑' : null, // Fallback emoji if no image
          onTap: () => _handleServiceTap(url, t),
        ));

        containers.add(_createButtonContainer(
          text: t,
          onTap: () async {
            debugPrint('Table Booking tapped');

            debugPrint('Transport Booking tapped');
            // Add your action here
            debugPrint('T: $t');
            debugPrint('IMG: $img');
            debugPrint('URL: $url');
            debugPrint('PIMG: $pimg');
            if (await Common.userInfoTable.isRegistered() == false) {
              if (!mounted) return;
              redirectToRegisterPage(context);
            } else {
              String updateInfoString =
                  await RXP2AppSpecific.frameUpdateInfoJSCode(
                      '', '', '', '', '', '', '');
              debugPrint(updateInfoString);
              if (!mounted) return;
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

            // Add your action here
          },
          imageUrl: '',
        ));
      }
      if (transportBooking != null && transportBooking.isNotEmpty) {
        Map<String, dynamic>? transportBookingMap;

        transportBookingMap = jsonDecode(transportBooking);

        String t = transportBookingMap!['T'];
        String img = transportBookingMap['IMG'];
        String url = transportBookingMap['URL'];
        String pimg = transportBookingMap['PIMG'];

        // Add to new member services (Club Cab / Transport)
        memberServices.add(MemberServiceItem(
          title: t,
          subtitle: 'Door to Door Transport',
          actionText: 'Book a Trip →',
          imageUrl:
              img.isNotEmpty ? img : null, // Use dynamic image from backend
          emoji: img.isEmpty ? '🚕' : null, // Fallback emoji if no image
          onTap: () => _handleServiceTap(url, t),
        ));

        containers.add(_createButtonContainer(
          text: t,
          onTap: () async {
            debugPrint('Transport Booking tapped');
            debugPrint('T: $t');
            debugPrint('IMG: $img');
            debugPrint('URL: $url');
            debugPrint('PIMG: $pimg');
            if (await Common.userInfoTable.isRegistered() == false) {
              if (!mounted) return;
              redirectToRegisterPage(context);
            } else {
              String updateInfoString =
                  await RXP2AppSpecific.frameUpdateInfoJSCode(
                      '', '', '', '', '', '', '');
              debugPrint(updateInfoString);
              if (!mounted) return;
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
          },
          imageUrl: img,
        ));
      }

      // Giftshop is now a separate horizontal section (not in member services)

      setState(() {}); // Refresh the UI
    } catch (e) {
      setState(() {
        errorMessage = 'Error loading data: $e';
      });
    }
  }

  Widget _createButtonContainer({
    required String text,
    required VoidCallback onTap,
    required String imageUrl, // URL for the image
  }) {
    return SizedBox(
      height: 35.w,
      child: ElevatedButton(
        onPressed: onTap,
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.all(0)),
          backgroundColor: WidgetStateProperty.all(ThemeColors.secondaryColor),
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(
                height: 30.w,
                width: 30.w,
                child: FadeInImage(
                  placeholder: const AssetImage(AppImages.placholderImagepath),
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                  imageErrorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      AppImages.placholderImagepath,
                      fit: BoxFit.cover,
                      // color: ThemeColors.white,
                    );
                  },
                ),
              ),
              // Ensuring the text container is constrained and aligned properly
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: ThemeColors.textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Handle FnB ordering tap with email check
  Future<void> _handleFnbOrderingTap(String url, String title) async {
    if (await Common.userInfoTable.isRegistered() == false) {
      if (!mounted) return;
      redirectToRegisterPage(context);
      return;
    }

    String updateInfoString =
        await RXP2AppSpecific.frameUpdateInfoJSCode('', '', '', '', '', '', '');
    var res = await Common.userInfoTable.getUserInfoData();
    String email = res.first.email ?? '';

    if (email.isEmpty) {
      if (!mounted) return;
      showEmailOrderPopup(context, url, title, updateInfoString,
          onUpdate: handleEmailUpdate, onClose: () {
        if (!mounted) return;
        Navigator.of(context, rootNavigator: true).pop();
      });
    } else {
      if (!mounted) return;
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: WebView(
            clickevent: url,
            input: updateInfoString,
            title: title,
            itemType: '',
            transId: ''),
        withNavBar: false,
      );
    }
  }

  /// Handle generic service tap
  Future<void> _handleServiceTap(String url, String title) async {
    if (await Common.userInfoTable.isRegistered() == false) {
      if (!mounted) return;
      redirectToRegisterPage(context);
      return;
    }

    String updateInfoString =
        await RXP2AppSpecific.frameUpdateInfoJSCode('', '', '', '', '', '', '');
    if (!mounted) return;
    PersistentNavBarNavigator.pushNewScreen(
      context,
      screen: WebView(
          clickevent: url,
          input: updateInfoString,
          title: title,
          itemType: '',
          transId: ''),
      withNavBar: false,
    );
  }

  Future<void> listenToPreference(String key) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String previousValue = prefs.getString(key) ?? "";

    // Cancel existing timer before creating new one
    _preferenceTimer?.cancel();
    _preferenceTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      String currentValue = prefs.getString(key) ?? "";

      if (currentValue != previousValue) {
        previousValue = currentValue;
        debugPrint("Preference '$key' changed: $currentValue");
      }
    });
  }

  void _showAttendanceTicket(BuildContext context) async {
    await PopUpWidgets.gameSuccessTicket(context,
        ticket: '100', gameName: 'Attendance Ticket', close: () async {
      Navigator.of(PopUpWidgets.gameSuccessTicketPopupContext!).pop();
      // CustomWidgetExample.updateIndex(1);
    }, ok: () async {
      Navigator.of(PopUpWidgets.gameSuccessTicketPopupContext!).pop();
      lastUIMsgStackID = 0;

      await Common.uiMsgstackTable.deleteItem(1);
      CustomWidgetExample.isDialogOpen = false;

      await Common.handleSilentPush(Common.getUpdateRecordPack(ITEM_MYOFFERS));
      if (!mounted) return;
      final rootNav = Navigator.of(context, rootNavigator: true);
      if (rootNav.canPop()) {
        rootNav.popUntil((route) => route.isFirst);
      }

      if (GlobalController.isLogIn == '0') {
        if (!mounted) return;
        userLogin(context);
      } else {
        bool user = await Common.userInfoTable.isRegistered();
        if (user) {
          CustomWidgetExample.updateIndex(2);
        } else {
          if (!mounted) return;
          redirectToRegisterPage(context);
        }
      }
    });
  }

  Future<void> getMyOffer(int itemType) async {
    if (itemType == ITEM_MYOFFERS) {
      final now = DateTime.now();
      final last = _lastMyOffersFetchAt;

      if (_isFetchingMyOffers) {
        debugPrint(
            '🔁 getMyOffer: MYOFFERS fetch already in progress, skipping duplicate call');
        return;
      }

      if (last != null && now.difference(last) < const Duration(seconds: 15)) {
        debugPrint(
            '⏱️ getMyOffer: MYOFFERS fetched recently, skipping duplicate call');
        return;
      }

      _isFetchingMyOffers = true;
      _lastMyOffersFetchAt = now;
    }

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool hasUpdateKey = prefs.containsKey("updateRecordInitialSetup");
      final bool isReg = await Common.userInfoTable.isRegistered();

      debugPrint('🔍 getMyOffer called:');
      debugPrint('  - itemType: $itemType');
      debugPrint('  - hasUpdateKey: $hasUpdateKey');
      debugPrint('  - isRegistered: $isReg');

      if (!hasUpdateKey) {
        if (isReg) {
          debugPrint('✅ Calling ItemBloc to fetch rewards...');
          if (!mounted) return;
          context.read<ItemBloc>().add(ItemFetched(itemType, await item()));
          await Future.delayed(Duration.zero);
        } else {
          debugPrint('❌ User not registered, skipping rewards fetch');
        }
      } else {
        debugPrint(
            '❌ updateRecordInitialSetup key exists, skipping rewards fetch');
      }
    } finally {
      if (itemType == ITEM_MYOFFERS) {
        _isFetchingMyOffers = false;
      }
    }
  }

  // REMOVED - Firebase Dynamic Links discontinued
  // This function is no longer used - deep links are handled via RBASE in custom-widget-tabs.widget.dart
  Future<void> startDynamicLink() async {
    // Firebase Dynamic Links discontinued - this method is deprecated
    debugPrint(
        '[DynamicLinks] startDynamicLink deprecated - using RBASE instead');
    return;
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
    permissionTimer?.cancel();
    _preferenceTimer?.cancel(); // Clean up preference timer
    _refreshSubscription?.cancel(); // Clean up refresh subscription
    _scrollController.dispose(); // Clean up scroll controller
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void updateValue(bool newValue) {
    debugPrint("Updated value == $newValue");
    setState(() {
      isLoading = newValue;
    });
  }

  /// Handle location icon tap - opens venue location in map
  Future<void> _handleLocationTap() async {
    String errorMessage = await Common.messageTable.getMessagesByCode('100');

    if (await RXCommon.isInternetConnected() == false) {
      if (!mounted) return;
      PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
      return;
    }

    try {
      // Fetch location URL from database
      final userInfoData =
          await Common.subsystemTable.getSubSystemData(Constant.systemID);
      String locationURL =
          'https://maps.app.goo.gl/HJgBWRnUi82QARBQ6'; // Default fallback

      if (userInfoData.isNotEmpty && userInfoData.first.locationURL != null) {
        final url = userInfoData.first.locationURL!.toString();
        if (url.isNotEmpty) {
          locationURL = url;
        }
      }

      // Launch URL in app browser
      if (await canLaunchUrl(Uri.parse(locationURL))) {
        await launchUrl(
          Uri.parse(locationURL),
          mode: LaunchMode.inAppBrowserView,
        );
      }
    } catch (e) {
      debugPrint('Error launching location URL: $e');
      // Fallback to default URL
      if (await canLaunchUrl(
          Uri.parse('https://maps.app.goo.gl/HJgBWRnUi82QARBQ6'))) {
        await launchUrl(
          Uri.parse('https://maps.app.goo.gl/HJgBWRnUi82QARBQ6'),
          mode: LaunchMode.inAppBrowserView,
        );
      }
    }
  }

  // final RequirementStateController controller = RequirementStateController();

  @override
  Widget build(BuildContext context) {
    // final List<String> items = List.generate(50, (index) => 'Item $index');
    return StreamBuilder<Map<String, dynamic>>(
      stream: _dataStreamController.stream,

      /// CREATED BY: DEIVANAI P
      /// DATE: 5-FEB-2024 10.50 AM IST
      /// PURPOSE: TO USE IMAGES & ICONS
      /// REMARKS: CREATED THIS BUILDER FOR NON REPEATING 502 COMMAND CALL WHILE UPDATE RECEIVED WHILE UPGRADE CASE AND NORMAL CASE WITH UPDATE CHANNEL IN IT.
      /// VERSION: 1.1.0+23
      builder: (context, snapshot) => Builder(
        builder: (BuildContext context) {
          // Coalesce post-frame callback to one per build cycle to avoid scroll jumps from repeated stream emissions
          if (!_postFrameScheduled) {
            _postFrameScheduled = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              _postFrameScheduled = false;
              SharedPreferences prefs = await SharedPreferences.getInstance();
              if (await Common.getPreferenceBool('updateRecordfinal') &&
                  (await Common.getPreferenceString(
                          'updateRecordInitialSetup') ==
                      'learning') &&
                  !isAvoidDuplicateCall) {
                isAvoidDuplicateCall = true;
                await prefs.remove('updateRecordInitialSetup');
                await prefs.remove('updateRecordfinal');
                if (!GlobalController.isBubblePage) {
                  if (!context.mounted) return;
                  await permissions(context);
                }
                CommandCall.getWallet();
                await Future.delayed(Duration.zero);
              }

              // Check if user just completed registration (force register)
              if (!mounted) return;
              bool isCurrentlyRegistered =
                  await Common.userInfoTable.isRegistered();
              if (isCurrentlyRegistered != _lastKnownRegistrationStatus) {
                _lastKnownRegistrationStatus = isCurrentlyRegistered;
                debugPrint(
                    '🔄 Registration status changed to: $isCurrentlyRegistered - Refreshing data');
                final refreshedData = await _refreshAllData();
                if (!_dataStreamController.isClosed) {
                  _dataStreamController.add(refreshedData);
                }
              }
            });
          }
          bool isGiftshopEnabled = false;
          bool isRegistered = false;
          bool isGameAvailable = false;
          bool isTicketDataAvailable = false;
          bool isGiftshopnonempty = false;
          bool isNotificationInboxEnabled = false;
          String bookingTitle = '';

          // Store snapshot.data in a local variable to avoid null check issues
          final data = snapshot.data;
          if (data != null) {
            isShareLinkEnabled = data['isShareLinkEnabled'] ?? false;
            isGiftshopEnabled = data['isGiftshopEnabled'] ?? false;
            isNotificationInboxEnabled =
                data['isNotificationInboxEnabled'] ?? false;
            isRegistered = data['isRegistered'] ?? false;
            isTicketDataAvailable = data['isTicketDataAvailable'] ?? false;
            isGameAvailable = data['isGameAvailable'] ?? false;
            isGiftshopnonempty = data['isGiftshopnonempty'] ?? false;

            // Moved preference update to post-frame callback to avoid expensive operation in build
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Common.setPreferenceBool(
                  'isShareLinkEnabled', isShareLinkEnabled);
            });
            bookingTitle = data['booking'] ?? '';
          }
          // Use theme background color
          final bgColor = ThemeService.isInitialized
              ? ThemeService.current.background
              : const Color(0xFFF7F2E8);
          return PopScope(
              canPop: false,
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                // Transparent status bar with light/white icons
                value: const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent, // Transparent status bar
                  statusBarIconBrightness:
                      Brightness.light, // Light/white icons and text
                  statusBarBrightness:
                      Brightness.dark, // iOS: dark status bar for light icons
                ),
                child: BaseScaffold(
                  backgroundColor:
                      bgColor, // Dynamic theme background fills entire screen including status bar
                  body: SafeArea(
                    bottom: false,
                    top: false, // Let content draw behind the status bar
                    child: Stack(
                      children: [
                        // Paint the status bar area with the same background as the page
                        Container(
                          height: MediaQuery.of(context).padding.top,
                          color: bgColor,
                        ),
                        Column(
                          children: [
                            // New PNG-based header
                            AppHeader(
                              homePage: true,
                              skipSafeArea:
                                  true, // Header manages its own padding
                              onMenuTap: () {
                                if (kDebugMode) {
                                  debugPrint('Menu is clicked');
                                }
                                // Push the More page as a slide-in panel
                                PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: FeaturesPage(
                                    menuScreenContext: widget.menuScreenContext,
                                  ),
                                  withNavBar: false,
                                  pageTransitionAnimation:
                                      PageTransitionAnimation.slideRight,
                                );
                              },
                              onLocationTap: _handleLocationTap,
                              onNotificationTap: () {
                                debugPrint('Notification tapped');
                                PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: const NotificationsPage(),
                                  withNavBar: false,
                                ).then((_) {
                                  // Reload unread count when returning from notifications page
                                  _loadUnreadNotificationCount().then((_) {
                                    // Force rebuild to update badge
                                    if (mounted) {
                                      setState(() {});
                                    }
                                  });
                                });
                              },
                              notificationCount: isNotificationInboxEnabled
                                  ? _unreadNotificationCount
                                  : 0,
                              // showCategories: true,
                              // categories: headerCategories.isEmpty
                              //     ? [
                              //         // Default categories while loading
                              //         CommonCategories.add(
                              //           onTap: () {
                              //             if (mounted) {
                              //               GlobalController.isBubblePage =
                              //                   true;
                              //               PersistentNavBarNavigator
                              //                   .pushNewScreen(
                              //                 context,
                              //                 screen: const BubblePage(
                              //                     profile: false),
                              //                 withNavBar: false,
                              //               ).then((_) => _loadCategories());
                              //             }
                              //           },
                              //         ),
                              //         CommonCategories.add(
                              //           onTap: () {
                              //             if (mounted) {
                              //               GlobalController.isBubblePage =
                              //                   true;
                              //               PersistentNavBarNavigator
                              //                   .pushNewScreen(
                              //                 context,
                              //                 screen: const BubblePage(
                              //                     profile: false),
                              //                 withNavBar: false,
                              //               ).then((_) => _loadCategories());
                              //             }
                              //           },
                              //         ),
                              //         CommonCategories.add(
                              //           onTap: () {
                              //             if (mounted) {
                              //               GlobalController.isBubblePage =
                              //                   true;
                              //               PersistentNavBarNavigator
                              //                   .pushNewScreen(
                              //                 context,
                              //                 screen: const BubblePage(
                              //                     profile: false),
                              //                 withNavBar: false,
                              //               ).then((_) => _loadCategories());
                              //             }
                              //           },
                              //         ),
                              //         CommonCategories.add(
                              //           onTap: () {
                              //             if (mounted) {
                              //               GlobalController.isBubblePage =
                              //                   true;
                              //               PersistentNavBarNavigator
                              //                   .pushNewScreen(
                              //                 context,
                              //                 screen: const BubblePage(
                              //                     profile: false),
                              //                 withNavBar: false,
                              //               ).then((_) => _loadCategories());
                              //             }
                              //           },
                              //         ),
                              //         CommonCategories.add(
                              //           onTap: () {
                              //             if (mounted) {
                              //               GlobalController.isBubblePage =
                              //                   true;
                              //               PersistentNavBarNavigator
                              //                   .pushNewScreen(
                              //                 context,
                              //                 screen: const BubblePage(
                              //                     profile: false),
                              //                 withNavBar: false,
                              //               ).then((_) => _loadCategories());
                              //             }
                              //           },
                              //         ),
                              //       ]
                              //     : headerCategories,
                            ),
                            Expanded(
                              child: RefreshIndicator(
                                onRefresh: _onRefresh,
                                color: AppColors.primary,
                                backgroundColor: AppColors.surface,
                                child: ListView(
                                  key: const PageStorageKey(
                                      'home_list'), // Preserve scroll position
                                  controller: _scrollController,
                                  scrollDirection: Axis.vertical,
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: ClampingScrollPhysics(),
                                  ), // Prevent bounce-back behavior while allowing refresh
                                  padding: EdgeInsets
                                      .zero, // Remove default ListView padding
                                  children: <Widget>[
                                    CategoryNav(
                                      categories: headerCategories,
                                      onCategoryTap: (category) {
                                        if (mounted) {
                                          GlobalController.isBubblePage = true;
                                          PersistentNavBarNavigator
                                              .pushNewScreen(
                                            context,
                                            screen: const BubblePage(
                                                profile: false),
                                            withNavBar: false,
                                          ).then((_) => _loadCategories());
                                        }
                                      },
                                    ),
                                    // 1. Banner carousel (QuickView)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 16,
                                          right: 16,
                                          top: 8), // Reduced top
                                      child: SizedBox(
                                        height: 200.w,
                                        child: BlocProvider(
                                            create: (_) => ItemBloc(locator()),
                                            child: QuickViewItem(
                                              onValueChanged: updateValue,
                                              itemType: ITEM_QUICKVIEWS,
                                              title: '',
                                            )),
                                      ),
                                    ),
                                    // Test Notification Button
                                    if (kDebugMode)
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 16.w, vertical: 8.w),
                                        child: ElevatedButton(
                                          onPressed: _insertDemoNotification,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          child: Text(
                                            'Generate Demo Notification',
                                            style: AppTypography.labelLarge
                                                .copyWith(color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    // 2. Register section (for non-registered users) - RIGHT AFTER BANNER
                                    Visibility(
                                      visible: !isRegistered,
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 8.w),
                                        child: RegisterPage(
                                            title: Strings.titleRegisterhere),
                                      ),
                                    ),
                                    // 7. Login section (for logged-out users) - at the bottom
                                    Visibility(
                                      visible: GlobalController.isLogIn == '0'
                                          ? true
                                          : false,
                                      child: Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 8.w),
                                        child:
                                            RegisterPage(title: Strings.login),
                                      ),
                                    ),
                                    // 3. My Rewards section - shown only when there's rewards data (for registered users)
                                    Visibility(
                                      visible: isTicketDataAvailable &&
                                          (isRegistered &&
                                              GlobalController.isLogIn != '0'),
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 4.w),
                                        child: BlocProvider(
                                            create: (_) => ItemBloc(locator()),
                                            child: MyRewardsWidget(
                                              ITEM_MYOFFERS,
                                              _capitalizeWords(_myRewardsTitle),
                                              onViewAll: () async {
                                                // Same as footer MyOffers: set refresh so tab 2 loads/invokes 502
                                                final prefs =
                                                    await SharedPreferences
                                                        .getInstance();
                                                await prefs.setInt(
                                                    'refreshItemtype',
                                                    ITEM_MYOFFERS);
                                                CustomWidgetExample.updateIndex(
                                                    2);
                                              },
                                            )),
                                      ),
                                    ),
                                    // 4. Games section (Play to Win) - horizontal scroll
                                    Visibility(
                                      visible: isRegistered &&
                                          GlobalController.isLogIn != '0',
                                      child: Visibility(
                                        visible: isGameAvailable,
                                        child: Padding(
                                          padding: EdgeInsets.only(top: 4.w),
                                          child: BlocProvider(
                                              create: (_) =>
                                                  ItemBloc(locator()),
                                              child: MyRewardsWidget(
                                                ITEM_MYOFFERS,
                                                _capitalizeWords(
                                                    _playToWinTitle),
                                                key: const ValueKey(
                                                    'play_to_win'),
                                                onViewAll: () {
                                                  // Navigate to Games/Play to Win page
                                                  PersistentNavBarNavigator
                                                      .pushNewScreen(
                                                    context,
                                                    screen: MyGameWidget(
                                                      ITEM_MYOFFERS,
                                                      _capitalizeWords(
                                                          _playToWinTitle),
                                                    ),
                                                    withNavBar: true,
                                                  );
                                                },
                                              )),
                                        ),
                                      ),
                                    ),
                                    // 5. Giftshop section - horizontal scroll
                                    Visibility(
                                      visible: isGiftshopEnabled &&
                                          isGiftshopnonempty,
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 4.w),
                                        child: BlocProvider(
                                            create: (_) => ItemBloc(locator()),
                                            child: GiftshopHomeWidget(
                                              ITEM_GIFTSHOP,
                                              onViewAll: () {
                                                // Navigate to Giftshop page
                                                PersistentNavBarNavigator
                                                    .pushNewScreen(
                                                  context,
                                                  screen: GiftshopListPage(
                                                    ITEM_GIFTSHOP,
                                                    _capitalizeWords(
                                                        Strings.titlegiftshop),
                                                  ),
                                                  withNavBar: true,
                                                );
                                              },
                                            )),
                                      ),
                                    ),
                                    // 6. Member Services Panel
                                    Visibility(
                                      visible: memberServices.isNotEmpty,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                            top: 8.w, bottom: 8.w),
                                        child: MemberServicesPanel(
                                          title: _capitalizeWords(bookingTitle
                                                  .isNotEmpty
                                              ? bookingTitle
                                              : Strings.titleMemberServices),
                                          services: memberServices,
                                        ),
                                      ),
                                    ),

                                    // 8. "Good Times Good Mates" footer text with heart (Issue 3: reduced spacing to QR icon)
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 12.w,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          // Heart icon in nav active color
                                          // Icon(
                                          //   Icons.favorite,
                                          //   color: AppColors.navBarIconActive,
                                          //   size: 43,
                                          // ),;
                                          SvgPicture.asset(
                                            AppAssets.wtlcFillHeart,
                                            colorFilter: ColorFilter.mode(
                                                AppColors.navBarIconActive,
                                                BlendMode.srcIn),
                                            // height: 20,
                                            // width: 20,
                                          ),
                                          SizedBox(height: 12.h),
                                          Text(
                                            'Good Times',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: Constant.fontFamily,
                                              fontSize: 28.sp,
                                              fontVariations: const [
                                                FontVariation('wght', 600)
                                              ],
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            'Good Mates',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: Constant.fontFamily,
                                              fontSize: 25
                                                  .sp, // 3px smaller than line above
                                              fontVariations: const [
                                                FontVariation('wght', 600)
                                              ],
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Extra bottom padding to clear the QR button and navbar
                                    SizedBox(height: 110.h),
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                        // if (kDebugMode)
                        //   Positioned(
                        //     top: 16,
                        //     child: FloatingActionButton.extended(
                        //       heroTag: 'popupTestFab',
                        //       onPressed: () {
                        //         PersistentNavBarNavigator.pushNewScreen(
                        //           context,
                        //           screen: const PopupTestPage(),
                        //           withNavBar: false,
                        //         );
                        //       },
                        //       label: const Text('Popups'),
                        //       icon: const Icon(Icons.bug_report),
                        //     ),
                        //   ),
                        if (isLoading)
                          PopScope(
                            canPop: false,
                            child: Platform.isAndroid
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      backgroundColor:
                                          Color.fromARGB(42, 255, 255, 255),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Container(
                                    height: MediaQuery.of(context).size.height,
                                    width: MediaQuery.of(context).size.width,
                                    color: Colors.black.withValues(alpha: 0.3),
                                    child: const Center(
                                      child: CupertinoActivityIndicator(
                                        radius: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                          )
                      ],
                    ),
                  ),
                ),
              ));
        },
      ),
    );
  }
}

/*   Visibility(
                                  visible:
                                      isInterestEnabled && isLoggedIn != '0',
                                  child: Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.w),
                                    child: BlocProvider(
                                        create: (_) => ItemBloc(locator()),
                                        child: InterestList(
                                          itemType: ITEM_INTERESTS,
                                          title: '',
                                        )),
                                  ),
                                ),

                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.w),
                                  child: const MyVenue(),
                                ),

                                Visibility(
                                  visible: isNotificationInboxEnabled,
                                  child: NoficationWidget(),
                                ),

                                const SizedBox(height: 20),

                                //  WebView(),
                              ],
                            ))
                          ]))));
            }));
  }
}*/
