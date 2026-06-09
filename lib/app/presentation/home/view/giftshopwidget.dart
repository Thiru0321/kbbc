import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:kbbc/app/constant/constant.dart';
import 'package:kbbc/new_ui/widgets/widgets.dart';
import 'package:kbbc/new_ui/theme/theme.dart';
import '../../../../command_call.dart';
import '../../../constant/strings.dart';
import '../../../utils/tap_debouncer.dart';
import '../../common/pages/item_click.dart';

class GiftshopHomeWidget extends StatefulWidget {
  final int itemType;
  final VoidCallback? onViewAll;
  const GiftshopHomeWidget(
    this.itemType, {
    super.key,
    this.onViewAll,
  });

  @override
  State<GiftshopHomeWidget> createState() => _GiftshopHomeWidgetState(itemType);
}

class _GiftshopHomeWidgetState extends State<GiftshopHomeWidget> {
  final int itemType;
  bool isLoading = true;
  List giftShopData = [];
  bool isInternetConnected = false;
  _GiftshopHomeWidgetState(this.itemType);
  late CommandCall cmd;
  final TapDebouncer _tapDebouncer = TapDebouncer();

  @override
  void initState() {
    super.initState();
    getValue();
  }

  Future<void> getSharedItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('refreshItemtype');

    if (sharedItem == ITEM_GIFTSHOP) {
      setState(() {
        getValue();
      });
    }
  }

  Future<void> getValue() async {
    setState(() {
      isLoading = true;
    });
    isInternetConnected = await RXCommon.isInternetConnected();
    var data = await Common.giftShopCompTable.getGiftShopCompData();
    if (mounted) {
      setState(() {
        giftShopData = data;
        isLoading = false;
      });
    }
  }

  Future<void> getGiftshop(int itemType) async {
    isInternetConnected = await RXCommon.isInternetConnected();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey("updateRecordInitialSetup") == false) {
      if (isInternetConnected && giftShopData.isEmpty) {
        if (!mounted) return;
        context.read<ItemBloc>().add(ItemFetched(
            itemType, await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString()));
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// Handle tap on gift shop item
  Future<void> _handleItemTap(dynamic item, String title,
      String previewImagePath, String transactionId) async {
    if (!mounted) return;

    await handleClickItem(
      context,
      title,
      previewImagePath,
      "", // actionDescription
      Item.getItemText(itemType),
      item.systemID ?? '',
      transactionId,
      "", // extUrl
      "", // gameTxId
      item.description ?? '',
      "", // actionType
      "", // ticketCount
      "", // transactionDetailID
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isInternetConnected && giftShopData.isEmpty) {
      return FutureBuilder<void>(
          future: getSharedItems(),
          builder: (context, snapshot) {
            return BlocConsumer<ItemBloc, ItemState>(
                listener: (context, state) {},
                builder: (context, state) {
                  if (state.status == ItemStatus.initial) {
                    return const SizedBox.shrink();
                  }
                  if (state.status == ItemStatus.loading) {
                    return _buildPlaceholder();
                  }

                  if (state.status == ItemStatus.error) {
                    return const SizedBox.shrink();
                  }

                  if (state.posts['giftresponseData'] != null &&
                      state.posts['giftresponseData'].isNotEmpty) {
                    return _buildGiftshopSection(
                        state.posts['giftresponseData']);
                  } else {
                    return const SizedBox.shrink();
                  }
                });
          });
    } else {
      if (giftShopData.isEmpty && !isInternetConnected) {
        return const SizedBox.shrink();
      } else {
        return FutureBuilder<void>(
            future: getSharedItems(),
            builder: (context, snapshot) {
              if (giftShopData.isEmpty) {
                return const SizedBox.shrink();
              }
              return _buildGiftshopSection(giftShopData);
            });
      }
    }
  }

  /// Build the gift shop section with title and horizontal list
  Widget _buildGiftshopSection(List data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title - use same as list page for consistency ("Gift Shop")
          Padding(
            padding: EdgeInsets.only(top: 16.w, bottom: 8.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Strings.titlegiftshop,
                  style: AppTypography.sectionTitle,
                ),
                if (widget.onViewAll != null)
                  GestureDetector(
                    onTap: widget.onViewAll,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View All',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          // Horizontal scrolling cards
          _buildHorizontalList(data),
        ],
      ),
    );
  }

  /// Build horizontal scrolling list with RewardCardHorizontal
  Widget _buildHorizontalList(List data) {
    return ClipRect(
      child: SizedBox(
        height: Constant.homepageGiftShopCardHeight.w,
        child: ListView.builder(
          key: const PageStorageKey('giftshop_horizontal'),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];

            // Parse data from item
            String title = '';
            String previewImagePath = '';
            String transactionId = '';
            String description = '';

            // Try to get properties directly first
            try {
              title = item.title ?? '';
              previewImagePath = item.previewImagePath ?? '';
              transactionId = item.transactionID ?? '';
              description = item.description ?? '';
            } catch (e) {
              // Fall back to regex parsing if direct access fails
              RegExp titleRegExp = RegExp(r'title: ([^,]+)');
              RegExp imageRegExp = RegExp(r'previewImagePath: ([^,]+)');
              RegExp transIdRegExp = RegExp(r'transactionID: ([^,]+)');

              title = titleRegExp.firstMatch(item.toString())?.group(1) ?? '';
              previewImagePath =
                  imageRegExp.firstMatch(item.toString())?.group(1) ?? '';
              transactionId =
                  transIdRegExp.firstMatch(item.toString())?.group(1) ?? '';
            }

            return RewardCardHorizontal.simple(
              title: title,
              imageUrl: previewImagePath,
              description: description,
              ticketCount: null, // Gift shop items don't have tickets
              ticketLabel: '',
              onTap: () => _tapDebouncer.run(
                () => _handleItemTap(
                    item, title, previewImagePath, transactionId),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Build loading placeholder - Light shimmer style matching My Wallet
  Widget _buildPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title placeholder
          Shimmer.fromColors(
            baseColor: AppColors.surfaceVariant,
            highlightColor: AppColors.surface,
            child: Container(
              height: 16.w,
              width: 100.w,
              margin: EdgeInsets.only(bottom: 12.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          // Cards placeholder
          SizedBox(
            height: Constant.homepageGiftShopCardHeight.w,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  width: Constant.homepageCardImageWidth.w,
                  height: Constant.homepageGiftShopCardHeight.w,
                  margin: EdgeInsets.only(right: 12.w),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Shimmer.fromColors(
                    baseColor: AppColors.surfaceVariant,
                    highlightColor: AppColors.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image placeholder
                        Container(
                          height: Constant.homepageCardImageHeight.w,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                          ),
                        ),
                        // Text placeholder
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 14,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 10,
                                width: 150.w,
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
      ),
    );
  }
}
