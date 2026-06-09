import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:kbbc/app/injection.dart';
import 'package:kbbc/app/presentation/facilities/giftshop_page.dart';
import 'package:kbbc/app_imports.dart';
import 'package:kbbc/command_call.dart';
import 'package:kbbc/new_ui/widgets/header/app_header.dart';
import 'package:kbbc/new_ui/theme/theme.dart';
import 'package:kbbc/new_ui/pages/popup_showcase_page.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'dart:async';
import '../../../app/presentation/common/pages/item_click.dart';
import '../../app/utils/tap_debouncer.dart';
import '../../registerpage/browserviewwidget.dart';

/// More page displaying ITEM_MOREMENU items in a simple list layout
class FeaturesPage extends StatefulWidget {
  final BuildContext menuScreenContext;

  const FeaturesPage({
    super.key,
    required this.menuScreenContext,
  });

  @override
  State<FeaturesPage> createState() => _FeaturesPageState();
}

class _FeaturesPageState extends State<FeaturesPage> {
  final CommandCall cmd = CommandCall();
  late final ItemBloc _itemBloc;
  final StreamController<void> _dataStreamController =
      StreamController<void>.broadcast();
  Timer? _dataTimer;
  final TapDebouncer _tapDebouncer = TapDebouncer();
  StreamSubscription? _itemCompWatchSubscription;
  Timer? _watchDebounceTimer;
  bool _isFirstWatchEmission = true;
  DateTime? _last502At;

  static const Duration _502Cooldown = Duration(seconds: 15);

  @override
  void initState() {
    super.initState();
    _itemBloc = ItemBloc(locator());
    _loadData();

    // Watch ItemComp table for MOREMENU; reload list when DB changes.
    // Cooldown prevents our own 502 write from triggering another 502 (same as giftshop).
    _itemCompWatchSubscription = Common.itemCompTable
        .watchItemCompByType(Constant.systemID, 'MOREMENU')
        .listen((_) {
      if (!mounted) return;
      if (_isFirstWatchEmission) {
        _isFirstWatchEmission = false;
        return;
      }
      _watchDebounceTimer?.cancel();
      _watchDebounceTimer = Timer(const Duration(milliseconds: 400), () {
        if (mounted) _maybeRefreshFromWatch();
      });
    });

    // Setup periodic refresh every 10 seconds
    _dataTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      try {
        if (!_dataStreamController.isClosed) {
          _dataStreamController.add(null);
        }
      } catch (_) {}
    });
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
    _itemBloc.close();
    super.dispose();
  }

  void _maybeRefreshFromWatch() {
    final now = DateTime.now();
    if (_last502At != null && now.difference(_last502At!) < _502Cooldown) {
      return;
    }
    _loadData();
  }

  Future<void> _loadData() async {
    _last502At = DateTime.now();
    _itemBloc.add(ItemFetched(ITEM_MOREMENU, await cmd.getItemRequestData()));
  }

  Future<void> _onRefresh() async {
    if (await RXCommon.isInternetConnected() == false) {
      if (!context.mounted) return;
      String errorMessage = await Common.messageTable.getMessagesByCode('100');
      PopUpWidgets.iosStylePopup(
        context,
        await RXP2AppSpecific.getSystemName(),
        errorMessage,
      );
      return;
    }
    _last502At = DateTime.now();
    _itemBloc.add(ItemFetched(ITEM_MOREMENU, await cmd.getItemRequestData(),
        status: ItemStatus.initial.toString()));
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _handleItemTap(dynamic item) async {
    try {
      final title = item.title ?? item.compTitle ?? 'Gift Shop';
      final previewImagePath = item.imageURL ?? item.previewImagePath ?? '';
      final actionDescription =
          item.itemActionDescription ?? item.actionDescription ?? '';
      final itemType = item.itemType ?? '';
      final sysId = item.venueSystemID ?? item.systemID ?? '';
      final transId = item.transactionID ?? item.transID ?? '';
      final extUrl = item.extURL ?? '';
      final itemtype = item.itemType ?? '';
      final transactionID = item.transactionID ?? '';
      RXP2AppSpecific.checkItemContentAvailable(itemtype, transactionID);
      if (!mounted) return;
      final List itemInfoData = await Common.itemInfoTable
          .getItemInfoDataforItemType(
              Constant.systemID, itemtype, transactionID);
      final bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
          itemtype, transactionID);
      if (isExists) {
        if (itemInfoData.isNotEmpty) {
          String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
          String jsFileName = itemInfoData.map((e) => e.jsFileName).join();
          final htmlPageContent = await RXP2AppSpecific.getItemContent(
              itemType, transactionID, cssFileName, jsFileName);
          if (htmlPageContent.isNotEmpty) {
            if (!context.mounted) return;
            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: BrowserViewWidget(
                  title: title,
                  htmlData: htmlPageContent.toString(),
                  hideStatus: false,
                  previewImagePath: previewImagePath,
                  transId: transactionID,
                  itemType: itemtype),
              withNavBar: false,
            );
          } else {
            if (!context.mounted) return;
            PopUpWidgets.iosStylePopup(context,
                await RXP2AppSpecific.getSystemName(), "No Data Available");
          }
        }
      } else {
        bool handleMoreAction = true;

        bool isListItemExists = true;
        List listItemResponseData = [];

        if (actionDescription.isEmpty) {
          isListItemExists = await RXP2AppSpecific.checkItemContentAvailable(
              itemtype, transactionID);
        } else {
          int itemType =
              Common.getListItemTypeWithActionDescription(actionDescription);
          String itemTypeActionDescription = Item.getItemText(itemType);

          if (itemType != ITEM_MYOFFERS && itemType != ITEM_GIFTSHOP) {
            listItemResponseData = await Common.itemCompTable
                .getItemCompDataforItemType(
                    Constant.systemID, itemTypeActionDescription);
          }
        }

        if (await RXCommon.isInternetConnected() == false) {
          if (listItemResponseData.isEmpty || isListItemExists == false) {
            handleMoreAction = false;
            String errorMessage =
                await Common.messageTable.getMessagesByCode('100');
            if (!mounted) return;
            PopUpWidgets.iosStylePopup(
                context, await RXP2AppSpecific.getSystemName(), errorMessage);
          }
        }

        if (handleMoreAction) {
          if (!mounted) return;
          await handleClickItem(
              context,
              title,
              previewImagePath,
              actionDescription,
              itemType,
              sysId,
              transId,
              extUrl,
              "",
              "",
              "",
              "",
              "");
        }
      }
    } catch (e) {
      debugPrint('Error handling item tap: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Set the moreMenuViewContext (same as old ItemPage did for ITEM_MOREMENU)
    RXP2AppSpecific.notificationViewContext = null;
    RXP2AppSpecific.moreMenuViewContext = context;

    return BlocProvider<ItemBloc>.value(
      value: _itemBloc,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: BaseScaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              // Header with back button
              AppHeader(
                isInnerPage: true,
                title: 'More',
                onBackTap: () => safePop(context),
                skipSafeArea: true,
              ),

              // Content with pull-to-refresh and StreamBuilder
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: StreamBuilder<void>(
                    stream: _dataStreamController.stream,
                    builder: (context, snapshot) {
                      return RefreshIndicator(
                          onRefresh: _onRefresh,
                          color: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          child: BlocBuilder<ItemBloc, ItemState>(
                            buildWhen: (previous, current) {
                              return previous.status != current.status ||
                                  previous.posts["responseData"] !=
                                      current.posts["responseData"];
                            },
                            builder: (context, state) {
                              if (state.status == ItemStatus.initial ||
                                  state.status == ItemStatus.loading) {
                                return _buildLoadingList();
                              } else if (state.status == ItemStatus.error) {
                                return _buildEmptyState();
                              } else {
                                final rawDataSource =
                                    state.posts["responseData"] ?? [];

                                if (rawDataSource.isEmpty) {
                                  return _buildEmptyState();
                                }

                                // Filter: Only show items that are NOT action headers
                                final filtered = rawDataSource.where((item) {
                                  try {
                                    return item.isEnableActionHeader != '1';
                                  } catch (e) {
                                    return true;
                                  }
                                }).toList();

                                // Filter out expired items
                                final nonExpired = filtered.where((item) {
                                  try {
                                    final endDate = item.endDate != null
                                        ? DateTime.tryParse(
                                            item.endDate.toString())
                                        : null;
                                    final isExpired = endDate != null &&
                                        endDate.isBefore(DateTime.now());
                                    return !isExpired;
                                  } catch (e) {
                                    return true;
                                  }
                                }).toList();

                                // Remove duplicates
                                final seenIds = <String>{};
                                final seenTitles = <String>{};
                                final dataSource = <dynamic>[];

                                for (final item in nonExpired) {
                                  try {
                                    final transId =
                                        item.transactionID?.toString() ?? '';
                                    final title =
                                        (item.title ?? item.compTitle ?? '')
                                            .toString()
                                            .toLowerCase()
                                            .trim();

                                    final uniqueKey =
                                        transId.isNotEmpty ? transId : title;

                                    if (uniqueKey.isNotEmpty &&
                                        !seenIds.contains(uniqueKey) &&
                                        !seenTitles.contains(title)) {
                                      seenIds.add(uniqueKey);
                                      if (title.isNotEmpty)
                                        seenTitles.add(title);
                                      dataSource.add(item);
                                    }
                                  } catch (e) {
                                    // Skip on error
                                  }
                                }

                                if (dataSource.isEmpty) {
                                  return _buildEmptyState();
                                }
                                return _buildItemsList(dataSource);
                              }
                            },
                          ));
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemsList(List dataSource) {
    // Add debug items at the top in debug mode
    final int debugItemCount = kDebugMode ? 1 : 0;
    final int totalCount = dataSource.length + debugItemCount;

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.w),
      itemCount: totalCount,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        thickness: 1,
        color: AppColors.divider,
      ),
      itemBuilder: (context, index) {
        // Debug items at the top
        if (kDebugMode && index < debugItemCount) {
          if (index == 0) {
            return _MoreListItem(
                title: '🎨 Popup Showcase (Debug)',
                imageUrl: null,
                onTap: () {
                  _tapDebouncer
                      .run(() => PersistentNavBarNavigator.pushNewScreen(
                            context,
                            screen: const PopupShowcasePage(),
                            withNavBar: false,
                          ));
                });
          }
        }

        // Regular items
        final dataIndex = index - debugItemCount;
        final item = dataSource[dataIndex];
        final title = item.title ?? item.compTitle ?? 'Item';
        final imageUrl = item.imageURL ?? item.previewImagePath ?? '';

        // Debug: Print the image URL to see what's being received
        if (kDebugMode) {
          debugPrint('More item: $title, imageURL: $imageUrl');
        }

        return _MoreListItem(
          title: title,
          imageUrl: imageUrl,
          onTap: () => _handleItemTap(item),
        );
      },
    );
  }

  Widget _buildLoadingList() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.w),
      itemCount: 8,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        thickness: 1,
        color: AppColors.divider,
      ),
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 12.w),
          child: Row(
            children: [
              // Image placeholder
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              SizedBox(width: 16.w),
              // Title placeholder
              Expanded(
                child: Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 50),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.list_alt, size: 64.sp, color: AppColors.primary),
              SizedBox(height: 16.h),
              Text(
                'No items available',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Pull down to refresh',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple list item with image, title and chevron
class _MoreListItem extends StatelessWidget {
  const _MoreListItem({
    required this.title,
    required this.onTap,
    this.imageUrl,
  });

  final String title;
  final String? imageUrl;
  final VoidCallback onTap;

  /// Check if the image URL is valid
  bool _hasValidImageUrl() {
    final url = imageUrl;
    return url != null &&
        url.isNotEmpty &&
        url != 'null' &&
        (url.startsWith('http://') || url.startsWith('https://'));
  }

  /// Build the theme logo fallback widget
  Widget _buildThemeLogoFallback() {
    return Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(8),
      child: Image.asset(
        AppColors.logoPath ??
            AppColors.splashLogoPath ??
            AppColors.defaultLogoPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.link,
          color: AppColors.primary,
          size: 24,
        ),
      ),
    );
  }

  /// Build the image widget
  Widget _buildImageWidget() {
    if (!_hasValidImageUrl()) {
      return _buildThemeLogoFallback();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 50,
        width: 50,
        child: CachedNetworkImage(
          imageUrl: imageUrl!,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: AppColors.surfaceVariant,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),
          ),
          errorWidget: (context, url, error) => _buildThemeLogoFallback(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.w),
        child: Row(
          children: [
            // Image on the left
            _buildImageWidget(),
            SizedBox(width: 16.w),
            // Title
            Expanded(
              child: Text(
                title,
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 8.w),
            // Chevron
            Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
