import 'dart:async';
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/popup/popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wtlc/app/services/refresh_service.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shimmer/shimmer.dart';
import '../../../common/rxp2appspecific.dart';
import '../../../new_ui/widgets/cards/offer_card.dart';
import '../../../new_ui/widgets/popups/ticket_reward_popup.dart';
import '../../../new_ui/widgets/popups/ticket_reward_popup_no_qr.dart';
import '../../../new_ui/theme/theme.dart';
import '../../constant/constant.dart';
import '../../injection.dart';
import '../common/widgets/textfield.dart';
import '../../../profilescreen/pointcard.dart';
import '../../../profilescreen/Nextier.dart';
import '../../../custom-widget-tabs.widget.dart';

class MyRewardsListPage extends StatefulWidget {
  final int itemType;
  final String title;
  final bool? isFooterPage;
  final bool showBackButton;

  /// When true, list bottom padding accounts for nav bar (footer visible). Use same as pushNewScreen(..., withNavBar: ...).
  final bool withNavBar;
  const MyRewardsListPage(this.itemType, this.title,
      {super.key,
      this.isFooterPage,
      this.showBackButton = true,
      this.withNavBar = true});

  @override
  State<MyRewardsListPage> createState() =>
      _MyRewardsListPageState(itemType, title);
}

class _MyRewardsListPageState extends State<MyRewardsListPage> {
  final int itemType;
  final String title;

  _MyRewardsListPageState(this.itemType, this.title);
  @override
  Widget build(BuildContext context) {
    final BaseScaffoldType = widget.isFooterPage ?? true ? 0 : 1;
    return homeBaseScaffold(context, title, "",
        blocProvider(itemType, title, widget.withNavBar), BaseScaffoldType,
        showBackButton: widget.showBackButton);
  }
}

Widget blocProvider(itemType, title, [bool isFooterVisible = true]) {
  return BlocProvider(
      create: (_) => ItemBloc(locator()),
      child: MyRewardsList(itemType, title, isFooterVisible: isFooterVisible));
}

class MyRewardsList extends StatefulWidget {
  final int itemType;
  final String title;
  final bool isFooterVisible;
  const MyRewardsList(this.itemType, this.title,
      {super.key, this.isFooterVisible = true});
  @override
  State<MyRewardsList> createState() => _MyRewardsListState(itemType, title);
}

class _MyRewardsListState extends State<MyRewardsList>
    with WidgetsBindingObserver {
  List<dynamic> dynList = [];
  final int itemType;
  final String title;

  bool isInternetConnected = false;
  bool isCalled = false;
  bool isViewSmartCodeEnabled = false;
  StreamSubscription<RefreshEvent>? _refreshSubscription;
  StreamSubscription? _ticketCompWatchSubscription;
  StreamSubscription? _deviceConfigWatchSubscription;
  Timer? _watchDebounceTimer;
  bool _isFirstWatchEmission = true;
  DateTime? _last502At;

  static const Duration _502Cooldown = Duration(seconds: 15);

  // Feature flags for wallet sections
  bool isEnablePoints = false;
  bool isEnablePatronWallet = false;
  bool isPatronTier = false;
  bool isMemberRegistered = false;
  String pointBalanceTitle = 'MY POINTS BALANCE';
  String pointWalletTitle = 'MY WALLET BALANCE';
  String patronTierTitle = 'HOW FAR TO NEXT TIER?';
  String totalPointsText = '';
  bool showTotalPoints = false;
  bool _featuresLoaded = false;
  bool _isRefreshing = false;

  String? errorText = '';
  String? errormessagetext = '';
  _MyRewardsListState(this.itemType, this.title);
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

  @override
  void initState() {
    super.initState();
    debugPrint('Init state called');

    // Add lifecycle observer for background/foreground refresh
    WidgetsBinding.instance.addObserver(this);

    // PERFORMANCE: Run all independent data loads in parallel for faster page load
    Future.wait([
      getMyRewardsCall(itemType),
      getMyRewards(itemType),
      getErrorText('245'),
      _loadFeatureFlags(),
    ]).catchError((error) {
      debugPrint('Error in parallel init: $error');
      return <void>[]; // Return empty list to satisfy Future.wait return type
    });
    RXP2AppSpecific.browserViewContext = null;

    // When tab 2 is selected (View All or footer tap), run getSharedItem() to load/502 if refreshItemtype set
    CustomWidgetExample.onTab2Selected = () {
      if (mounted) getSharedItem();
    };

    // Listen for refresh events from silent push
    _setupRefreshListener();

    // Watch TicketComp table (MyOffers data); when DB updated, refresh list
    // Cooldown prevents our own 502 write from triggering another 502 (same as giftshop)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ticketCompWatchSubscription =
          Common.ticketCompTable.watchTicketComp().listen((_) {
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

      // Watch DeviceConfig table for feature flag updates from DB
      // This ensures feature flags are refreshed when updated on server side
      _deviceConfigWatchSubscription =
          Common.deviceConfigTable.watchDeviceConfig().listen((_) {
        if (!mounted) return;
        debugPrint(
            '🔄 My Rewards: DeviceConfig changed, reloading feature flags');
        _loadFeatureFlags();
      });
    });
  }

  void _maybeRefreshFromWatch() {
    if (!mounted) return;
    final now = DateTime.now();
    // For database watch events, we respect the cooldown to prevent loops
    if (_last502At != null && now.difference(_last502At!) < _502Cooldown) {
      return;
    }
    _handleSilentPushRefresh();
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      // Check if this is a relevant item type for rewards
      if (event.itemType == ITEM_MYOFFERS || event.itemType == -1) {
        debugPrint(
            '🔄 My Rewards Page: Received refresh event - ${event.toString()}');
        _handleSilentPushRefresh();
      }
    });
  }

  Future<void> _handleSilentPushRefresh() async {
    if (_isRefreshing) {
      debugPrint('🔄 My Rewards Page: Already refreshing, skipping');
      return;
    }
    _isRefreshing = true;
    debugPrint('🔄 My Rewards Page: Handling refresh');
    try {
      if (mounted) {
        _last502At = DateTime.now();
        context.read<ItemBloc>().add(ItemFetched(
              itemType,
              await item(),
              status: ItemStatus.refresh.toString(),
            ));
      }
      await _loadFeatureFlags();
      debugPrint('✅ My Rewards Page: Refresh completed');
    } catch (e) {
      debugPrint('❌ My Rewards Page: Error refreshing: $e');
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        _isRefreshing = false;
      });
    }
  }

  /// Load feature flags for wallet sections
  /// PERFORMANCE: All feature checks run in parallel for faster load
  Future<void> _loadFeatureFlags() async {
    try {
      // Run all independent feature checks in parallel (8 async calls -> 1 batch)
      final results = await Future.wait([
        Common.userInfoTable.isRegistered(),
        RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_ENABLEPOINTS),
        RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_ENABLEPATRONWALLET),
        RXP2AppSpecific.isTierDistanceOptionEnabled(),
        RXP2AppSpecific.isAppFeatureValue(DeviceAppFeatures.DAF_ENABLEPOINTS),
        RXP2AppSpecific.isAppFeatureValue(
            DeviceAppFeatures.DAF_ENABLEPATRONWALLET),
        RXP2AppSpecific.isAppFeatureValue(DeviceAppFeatures.DAF_PATRONTIER),
        RXP2AppSpecific.isAppFeatureValue(
            DeviceAppFeatures.DAF_SHOWTOTALPOINTS),
        RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_SHOWTOTALPOINTS),
        RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_RXSMARTCODE),
      ]);

      // Unpack results from parallel execution
      final registered = results[0] as bool;
      final enablePoints = results[1] as bool;
      final enablePatronWallet = results[2] as bool;
      final patronTier = results[3] as bool;
      String ptBalanceTitle = results[4] as String;
      String ptWalletTitle = results[5] as String;
      String ptTierTitle = results[6] as String;
      String totalPtsText = results[7] as String;
      bool showTotalPts = results[8] as bool;
      final smartCodeEnabled = results[9] as bool;

      // Use defaults if empty
      if (ptBalanceTitle.isEmpty) ptBalanceTitle = 'MY WALLET BALANCE';
      if (ptWalletTitle.isEmpty) ptWalletTitle = 'MY WALLET BALANCE';
      if (ptTierTitle.isEmpty) ptTierTitle = 'HOW FAR TO NEXT TIER?';

      if (mounted) {
        setState(() {
          isMemberRegistered = registered;
          isEnablePoints = enablePoints;
          isEnablePatronWallet = enablePatronWallet;
          isPatronTier = patronTier;
          pointBalanceTitle = ptBalanceTitle;
          pointWalletTitle = ptWalletTitle;
          patronTierTitle = ptTierTitle;
          totalPointsText = totalPtsText;
          showTotalPoints = showTotalPts;
          isViewSmartCodeEnabled = smartCodeEnabled;
          _featuresLoaded = true;
        });
      }
    } catch (e) {
      debugPrint('Error loading feature flags: $e');
      if (mounted) {
        setState(() {
          _featuresLoaded = true;
        });
      }
    }
  }

  Future<void> getErrorText(String errorCode) async {
    var errorMessage = await Common.messageTable.getMessagesByCode(errorCode);

    setState(() {
      errorText = errorMessage;
    });
  }

  Future<void> getSharedItem() async {
    int? sharedItem = await Common.getPreferenceInt('refreshItemtype');
    int? sharedItemMyRewards = await Common.getPreferenceInt('gameRefresh');

    if (sharedItem == itemType) {
      if (sharedItemMyRewards == itemType) {
        await Common.removePreference('gameRefresh');
      }

      //   setState(() {
      await getMyRewardsCall(ITEM_MYOFFERS);
      await Common.removePreference('refreshItemtype');
      //  });
    }
  }

  Future<void> getMyRewards(int itemType) async {
    errormessagetext = await Common.messageTable.getMessagesByCode('100');
    isInternetConnected = await RXCommon.isInternetConnected();
    isViewSmartCodeEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXSMARTCODE);
  }

  Future<void> getMyRewardsCall(int itemType) async {
    if (!mounted) return;
    _last502At = DateTime.now();
    context.read<ItemBloc>().add(ItemFetched(itemType, await item(),
        status: ItemStatus.initial.toString()));
    Common.setPreferenceBool('isNotFirstCall', true);
  }

  @override
  void dispose() {
    CustomWidgetExample.onTab2Selected = null;
    _watchDebounceTimer?.cancel();
    _ticketCompWatchSubscription?.cancel();
    _deviceConfigWatchSubscription?.cancel();
    _refreshSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      // App came back to foreground - refresh rewards data
      debugPrint("📱 My Rewards resumed - refreshing data");
      await _handleSilentPushRefresh();
    }
  }

  Widget placeholderCard() {
    // Bottom padding only when footer is visible
    final bottomPadding = widget.isFooterVisible
        ? (ThemeService.isInitialized
                ? ThemeService.current.navBarIconRowHeight +
                    ThemeService.current.navBarVisiblePadding
                : 70.0) +
            60
        : 16.0;

    // Wallet sections at top - same logic as getMyRewardss
    final hasWalletSections = isMemberRegistered;

    return Column(
      children: [
        // Wallet sections at top - display statically (no shimmer)
        if (hasWalletSections)
          RepaintBoundary(
            key: const ValueKey('wallet_sections_static'),
            child: _buildWalletSections(hasRewardsData: false),
          ),

        // Rewards list shimmer only
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(
              top: hasWalletSections ? 8 : 16,
              bottom: bottomPadding,
            ),
            key: const Key('Item data'),
            itemCount: 4,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Shimmer.fromColors(
                  baseColor: AppColors.surfaceVariant,
                  highlightColor: AppColors.surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image placeholder
                      Container(
                        height: 250,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                      ),
                      // Content placeholder
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 16,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 12,
                              width: 200,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              height: 10,
                              width: 120,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(5),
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
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // if (isCalled) {
    RXP2AppSpecific.rewardsViewContext = context;
    //  RXP2AppSpecific.browserViewItemtype = Item.getItemText(widget.itemType);
    // }
    return FutureBuilder<void>(
        future: getSharedItem(),
        builder: (context, snapshot) {
          return BlocConsumer<ItemBloc, ItemState>(listener: (context, state) {
            // getMyRewards(widget.itemType);
          }, builder: (context, snapshot) {
            return BlocConsumer<ItemBloc, ItemState>(
                listener: (context, state) {
              // getMyRewards(widget.itemType);
            }, builder: (context, state) {
              if (state.status == ItemStatus.initial) {
                final data = state.posts['ticketresponseData'] ?? [];
                if (data.any((item) => item.compType != "GAME")) {
                  return getMyRewardss(state);
                } else {
                  return emptyMessage();
                }
              } else if (state.status == ItemStatus.loading ||
                  state.status == ItemStatus.refresh) {
                // Show shimmer only if we don't have cached data
                return placeholderCard();
              } else if (state.status == ItemStatus.error) {
                // Show cached data if available, otherwise empty message
                return emptyMessage();
              } else if (state.posts['ticketresponseData'] != null &&
                  state.posts['ticketresponseData']!.isNotEmpty) {
                final data = state.posts['ticketresponseData']!;
                if (data.any((item) => item.compType != "GAME")) {
                  return getMyRewardss(state);
                } else {
                  return emptyMessage();
                }
              } else {
                return emptyMessage();
              }
            });
          });
        });
  }

  /// Build the wallet sections (My Wallet Balance & How Far to Next Tier)
  /// These buttons always show for registered users (when feature flags enabled)
  /// Pass hasRewardsData to conditionally show "My Rewards" title only when there's data
  Widget _buildWalletSections({bool hasRewardsData = false}) {
    if (!_featuresLoaded) return const SizedBox.shrink();

    return Column(
      children: [
        // My Wallet Balance section - Always visible for registered users
        if (isMemberRegistered && (isEnablePoints || isEnablePatronWallet))
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 4),
            child: PointData(
              totalPointsText: totalPointsText,
              showTotalPoints: showTotalPoints,
              enablePoints: isEnablePoints,
              enableWallet: isEnablePatronWallet,
              textvalue: isEnablePoints && isEnablePatronWallet
                  ? pointWalletTitle.toUpperCase()
                  : isEnablePoints
                      ? pointBalanceTitle.toUpperCase()
                      : pointWalletTitle.toUpperCase(),
              label: isEnablePoints && isEnablePatronWallet
                  ? pointWalletTitle.toUpperCase()
                  : isEnablePoints
                      ? pointBalanceTitle.toUpperCase()
                      : pointWalletTitle.toUpperCase(),
            ),
          ),

        // How Far to Next Tier section - Always visible for registered users
        if (isMemberRegistered && isPatronTier)
          Padding(
            // Add top 16px padding only if this is the first button (points section not shown)
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: (isEnablePoints || isEnablePatronWallet) ? 4 : 16,
              bottom: 4,
            ),
            child: Nexttier(
              textvalue: patronTierTitle.toUpperCase(),
            ),
          ),

        // "My Rewards" title - Only show when there's actual rewards data
        // if (hasRewardsData && isMemberRegistered)
        //   Padding(
        //     padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 8),
        //     child: Align(
        //       alignment: Alignment.centerLeft,
        //       child: Text(
        //         'My Rewards',
        //         style: AppTypography.titleLarge.copyWith(
        //           color: AppColors.textPrimary,
        //           fontWeight: FontWeight.bold,
        //         ),
        //       ),
        //     ),
        //   ),
      ],
    );
  }

  Widget getMyRewardss(state) {
    // Bottom padding only when footer is visible
    final bottomPadding = widget.isFooterVisible
        ? (ThemeService.isInitialized
                ? ThemeService.current.navBarIconRowHeight +
                    ThemeService.current.navBarVisiblePadding
                : 70.0) +
            60
        : 16.0;

    final rewardsData = state.posts['ticketresponseData'] ?? [];
    final hasWalletSections = isMemberRegistered; //isMemberRegistered &&
    (isEnablePoints || isEnablePatronWallet || isPatronTier);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        String errorMessage =
            await Common.messageTable.getMessagesByCode('100');

        if (await RXCommon.isInternetConnected() == false) {
          if (!mounted) return;
          PopUpWidgets.iosStylePopup(
              context, await RXP2AppSpecific.getSystemName(), errorMessage);
        } else {
          if (!mounted) return;
          _last502At = DateTime.now();
          context.read<ItemBloc>().add(
                ItemFetched(
                  itemType,
                  await item(),
                  status: ItemStatus.initial.toString(),
                ),
              );
        }
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          /// 🔹 Wallet (static section)
          if (hasWalletSections)
            SliverToBoxAdapter(
              child: RepaintBoundary(
                key: const ValueKey('wallet_sections_static'),
                child: _buildWalletSections(
                  hasRewardsData: rewardsData.isNotEmpty,
                ),
              ),
            ),

          /// 🔹 Spacing
          SliverToBoxAdapter(
            child: SizedBox(height: hasWalletSections ? 8 : 16),
          ),

          /// 🔹 No Rewards Case
          if (rewardsData.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: Text('No rewards available'),
                ),
              ),
            )
          else

            /// 🔹 Rewards List
            SliverPadding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                bottom: bottomPadding,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final reward = rewardsData[index];

                    if (reward.compType == "GAME") {
                      return const SizedBox.shrink();
                    }

                    String smartCodeData = reward.smartCode ?? '';
                    String tpiReferenceID = reward.tPReferenceID ?? '';
                    String voucherData = reward.voucherData ?? '';
                    String isPrintable = reward.isPrintable ?? '';

                    bool isPrintableItem =
                        isPrintable.isNotEmpty && isPrintable == '1';
                    bool smartCodeDataAvailable = smartCodeData.isNotEmpty;
                    bool tpiReferenceIDAvailable =
                        tpiReferenceID.isNotEmpty && isPrintableItem;
                    bool isVoucherDataAvailable =
                        voucherData.isNotEmpty && isPrintableItem;

                    String qrCodeData = '';
                    if (isViewSmartCodeEnabled &&
                        (smartCodeDataAvailable ||
                            tpiReferenceIDAvailable ||
                            isVoucherDataAvailable)) {
                      if (tpiReferenceIDAvailable) {
                        qrCodeData = tpiReferenceID;
                      } else if (isVoucherDataAvailable) {
                        qrCodeData = voucherData;
                      } else if (smartCodeData.isNotEmpty) {
                        qrCodeData = smartCodeData;
                      }
                    }

                    DateTime? expiryDate;
                    if (reward.validTo != null && reward.validTo.isNotEmpty) {
                      try {
                        expiryDate =
                            DateTime.tryParse(reward.validTo.toString());
                      } catch (e) {
                        debugPrint('Error parsing expiry date: $e');
                      }
                    }

                    String ticketLabel = "TICKET'S";
                    if (isPrintable == '1') {
                      ticketLabel = "TICKET'S";
                    } else if (isPrintable == '0') {
                      ticketLabel = "eTICKET'S";
                    }

                    final offerData = OfferCardData(
                      title: reward.contestName ?? '',
                      description: reward.description ?? '',
                      imageUrl: reward.previewImagePath ?? '',
                      expiryDate: expiryDate,
                      ticketCount: reward.availableTicketsCount?.isEmpty ?? true
                          ? '1'
                          : reward.availableTicketsCount,
                      ticketLabel: ticketLabel,
                    );

                    return OfferCard(
                      data: offerData,
                      onTap: () {
                        _navigateToRewardDetail(reward, qrCodeData);
                      },
                    );
                  },
                  childCount: rewardsData.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _navigateToRewardDetail(dynamic reward, String qrCodeData) {
    // Get isPrintable value
    final isPrintable =
        reward.actionType != 'POINTS' ? (reward.isPrintable ?? '') : '';
    final ticketCountStr = reward.availableTicketsCount?.isEmpty ?? true
        ? '1'
        : reward.availableTicketsCount;

    // Determine ticket label
    String ticketLabel = "Ticket's";
    if (isPrintable == '1') {
      ticketLabel = "Ticket's";
    } else if (isPrintable == '0') {
      ticketLabel = "eTicket's";
    }

    final smartCode = isViewSmartCodeEnabled ? (reward.smartCode ?? '') : '';

    if (qrCodeData.isNotEmpty) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => TicketRewardPopup(
          title: reward.contestName ?? '',
          qrData: qrCodeData,
          imageUrl: reward.previewImagePath ?? '',
          ticketCount: ticketCountStr ?? '1',
          ticketLabel: ticketLabel,
        ),
      );
    } else {
      // Show new redesigned popup without QR code (image at center instead)
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => TicketRewardPopupNoQr(
          title: reward.contestName ?? '',
          imageUrl: reward.previewImagePath ?? '',
          ticketCount: ticketCountStr ?? '1',
          ticketLabel: ticketLabel,
          content: reward.description ?? '',
          smartCode: smartCode,
        ),
      );
    }
  }

  Widget nonInternetmsg() {
    RXP2AppSpecific.getSystemName().then((systemName) {
      if (mounted) {
        PopUpWidgets.iosStylePopup(context, systemName, errormessagetext!);
      }
    });
    return emptyMessage();
  }

  Widget emptyMessage() {
    // Bottom padding only when footer is visible
    final bottomPadding = widget.isFooterVisible
        ? (ThemeService.isInitialized
                ? ThemeService.current.navBarIconRowHeight +
                    ThemeService.current.navBarVisiblePadding
                : 70.0) +
            60
        : 16.0;

    return CustomScrollView(
      slivers: [
        // Wallet sections at top - Always visible for registered users
        SliverToBoxAdapter(
          child: _buildWalletSections(hasRewardsData: false),
        ),

        // Empty state message
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.only(
              left: 32,
              right: 32,
              bottom: bottomPadding,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.card_giftcard_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'No Rewards Yet',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorText ??
                      "It looks like you don't have any available offers yet",
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
