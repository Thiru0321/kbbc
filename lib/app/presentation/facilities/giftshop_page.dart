import 'dart:async';
import 'package:wtlc/command_call.dart';
import 'package:wtlc/popup/popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wtlc/new_ui/widgets/cards/reward_card.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';
import 'package:wtlc/new_ui/theme/theme_service.dart';
import 'package:wtlc/app/services/refresh_service.dart';
import 'package:rxp2_common/rxcommon.dart';

// import 'package:rxp2_comms/commonheader.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../../../common/rxp2appspecific.dart';
import '../../constant/asset_images.dart';
import '../../constant/colors.dart';
import '../../constant/constant.dart';
import '../../injection.dart';
import '../../utils/tap_debouncer.dart';
import '../common/pages/item_click.dart';
import '../common/widgets/textfield.dart';

class GiftshopListPage extends StatefulWidget {
  final int itemType;
  final String title;
  final bool withNavBar;
  const GiftshopListPage(this.itemType, this.title,
      {super.key, this.withNavBar = true});

  @override
  State<GiftshopListPage> createState() =>
      _GiftshopListPageState(itemType, title);
}

class _GiftshopListPageState extends State<GiftshopListPage> {
  final int itemType;
  final String title;
  _GiftshopListPageState(this.itemType, this.title);
  @override
  Widget build(BuildContext context) {
    return homeBaseScaffold(context, title, "",
        blocProvider(itemType, title, widget.withNavBar), 1);
  }
}

Widget blocProvider(itemType, title, [bool withNavBar = true]) {
  return BlocProvider(
      create: (_) => ItemBloc(locator()),
      child: GiftshopList(itemType, title, withNavBar: withNavBar));
}

class GiftshopList extends StatefulWidget {
  final int itemType;
  final String title;
  final bool withNavBar;
  const GiftshopList(this.itemType, this.title,
      {super.key, this.withNavBar = true});
  @override
  State<GiftshopList> createState() => _GiftshopListState(itemType, title);
}

class _GiftshopListState extends State<GiftshopList> {
  List<dynamic> dynList = [];
  final int itemType;
  final String title;
  List itemData = [];
  String? errorText = '';
  bool isInternetConnected = false;
  List responseData = [];
  bool isLoading = true;
  StreamSubscription<RefreshEvent>? _refreshSubscription;
  StreamSubscription? _giftShopWatchSubscription;
  Timer? _watchDebounceTimer;
  bool _isFirstWatchEmission = true;
  DateTime? _last502At;

  _GiftshopListState(this.itemType, this.title);
  CommandCall cmd = CommandCall();

  /// Min time between 502 calls when reacting to DB watch (avoids loop from our own 502 write).
  static const Duration _502Cooldown = Duration(seconds: 15);
  final TapDebouncer _tapDebouncer = TapDebouncer();

  @override
  void initState() {
    super.initState();

    // Giftshop special case: always invoke 502 once to load the page
    getGiftshop(itemType);
    getErrorText('1229');

    _setupRefreshListener();

    // Watch GiftShopComp so content can update while user is on page (e.g. after silent push).
    // Cooldown prevents our own 502 write from triggering another 502 (loop).
    _giftShopWatchSubscription =
        Common.giftShopCompTable.watchGiftShopComp().listen((_) {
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
      return; // Skip: our own 502 just wrote; avoid loop
    }
    _handleSilentPushRefresh();
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      // Check if this is a relevant item type for giftshop
      if (event.itemType == ITEM_GIFTSHOP || event.itemType == -1) {
        debugPrint(
            '🔄 Giftshop Page: Received refresh event - ${event.toString()}');
        _handleSilentPushRefresh();
      }
    });
  }

  Future<void> _handleSilentPushRefresh() async {
    debugPrint('🔄 Giftshop Page: Handling refresh');
    try {
      if (mounted && await RXCommon.isInternetConnected()) {
        _last502At = DateTime.now();
        context.read<ItemBloc>().add(ItemFetched(
              ITEM_GIFTSHOP,
              await cmd.getItemRequestData(),
              status: ItemStatus.refresh.toString(),
            ));
      }
      debugPrint('✅ Giftshop Page: Refresh completed');
    } catch (e) {
      debugPrint('❌ Giftshop Page: Error refreshing: $e');
    }
  }

  Future<void> getErrorText(String errorCode) async {
    var errorMessage = await Common.messageTable.getMessagesByCode(errorCode);

    setState(() {
      errorText = errorMessage;
    });
  }

  /// Giftshop: always call BLoC to load data (API or cache on failure).
  /// Connectivity check is unreliable (e.g. returns false in simulator with connection),
  /// so we never block the BLoC call or show "no connection" popup on load.
  /// Pull-to-refresh still shows error when offline. Also clears refreshItemtype pref.
  Future<void> getGiftshop(int itemType) async {
    if (!mounted) return;
    isInternetConnected = await RXCommon.isInternetConnected();
    _last502At = DateTime.now();
    context.read<ItemBloc>().add(ItemFetched(
        ITEM_GIFTSHOP, await cmd.getItemRequestData(),
        status: ItemStatus.initial.toString()));
    final prefs = await SharedPreferences.getInstance();
    if (await prefs.getInt('refreshItemtype') == itemType) {
      await prefs.remove('refreshItemtype');
    }
  }

  /// Pull-to-refresh: set cooldown so watch (from our 502 write) does not invoke 502 again.
  Future<void> _onPullToRefresh() async {
    if (!mounted) return;
    final errorMessage = await Common.messageTable.getMessagesByCode('100');
    if (await RXCommon.isInternetConnected() == false) {
      if (!context.mounted) return;
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        errorMessage,
      );
      return;
    }
    if (!context.mounted) return;
    _last502At = DateTime.now();
    context.read<ItemBloc>().add(ItemFetched(
        itemType, await cmd.getItemRequestData(),
        status: ItemStatus.initial.toString()));
  }

  @override
  void dispose() {
    _watchDebounceTimer?.cancel();
    _giftShopWatchSubscription?.cancel();
    _refreshSubscription?.cancel();
    super.dispose();
  }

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
    RXP2AppSpecific.moreMenuViewContext = context;
    //String assetName =  ListEmptyImages.defaultImage;

    return PopScope(
        canPop: Platform.isIOS,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && Platform.isIOS) {
            Navigator.of(context).pop(result);
          }
        },
        child: FutureBuilder<void>(
            future:
                Future.value(), // No refetch on rebuild (like features_page)
            builder: (context, snapshot) {
              return BlocConsumer<ItemBloc, ItemState>(
                  listener: (context, state) {},
                  builder: (context, state) {
                    final giftData = state.posts["giftresponseData"] ?? [];
                    final hasData = giftData.isNotEmpty;

                    // Show shimmer only if loading AND no cached data available
                    if ((state.status == ItemStatus.initial ||
                            state.status == ItemStatus.loading ||
                            state.status == ItemStatus.refresh) &&
                        !hasData) {
                      return placeholderCard();
                    } else if (state.status == ItemStatus.error && !hasData) {
                      return emptyMessage(ListEmptyImages.defaultImage);
                    } else {
                      final dataSource = giftData;
                      final filteredDataSource =
                          _filterExpiredItems(dataSource);
                      // Bottom padding only when footer/nav bar is visible (match myrewards/item pages)
                      final bottomPadding = widget.withNavBar
                          ? (ThemeService.isInitialized
                                  ? ThemeService.current.navBarIconRowHeight +
                                      ThemeService.current.navBarVisiblePadding
                                  : 70.0) +
                              60
                          : 16.0;

                      return RefreshIndicator(
                        color: ThemeColors.primaryColor,
                        onRefresh: _onPullToRefresh,
                        child: filteredDataSource.isEmpty
                            ? emptyMessage(ListEmptyImages.defaultImage)
                            : ListView.builder(
                                padding: EdgeInsets.only(
                                  left: 16.w,
                                  right: 16.w,
                                  top: 8,
                                  bottom: bottomPadding,
                                ),
                                shrinkWrap: true,
                                key: const Key('Item data'),
                                itemCount: filteredDataSource.length,
                                itemBuilder: (context, index) {
                                  final item = filteredDataSource[index];
                                  return RewardCard.simple(
                                    title: item.title ?? '',
                                    imageUrl: item.previewImagePath ?? '',
                                    description: item.description ?? '',
                                    onTap: () {
                                      _tapDebouncer.run(() => handleClickItem(
                                            context,
                                            item.title ?? '',
                                            item.previewImagePath ?? '',
                                            '',
                                            Item.getItemText(itemType),
                                            '',
                                            item.transactionID ?? '',
                                            '',
                                            '',
                                            '',
                                            '',
                                            '',
                                            '',
                                          ));
                                    },
                                  );
                                },
                              ),
                      );
                    }
                  });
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
      padding: EdgeInsets.only(
        top: 8,
        bottom: bottomPadding,
        left: 16,
        right: 16,
      ),
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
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
                  height: 180,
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
    );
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
                        Icons.card_giftcard_outlined,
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
                  errorText ?? "Check back soon for more content",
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
