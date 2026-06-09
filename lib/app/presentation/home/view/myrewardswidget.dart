import 'package:kbbc/app/constant/deviceappfeatures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/command_call.dart';
import 'package:kbbc/new_ui/widgets/widgets.dart';
import 'package:kbbc/new_ui/theme/theme.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../common/rxp2appspecific.dart';
import '../../../constant/constant.dart';
import '../../common/pages/item_click.dart';
import '../../../../popup/popup.dart';

class MyRewardsWidget extends StatefulWidget {
  final int itemType;
  final String compType;
  final VoidCallback? onViewAll;
  const MyRewardsWidget(
    this.itemType,
    this.compType, {
    super.key,
    this.onViewAll,
  });

  @override
  State<MyRewardsWidget> createState() => _MyRewardsWidgetState(itemType);
}

class _MyRewardsWidgetState extends State<MyRewardsWidget> {
  final int itemType;
  List rewardData = [];
  bool isViewSmartCodeEnabled = false;
  bool isInternetConnected = false;
  List responseData = [];
  bool isLoading = true;
  _MyRewardsWidgetState(this.itemType);
  CommandCall cmd = CommandCall();

  @override
  void initState() {
    super.initState();
    getSharedItems();
    getValue();
  }

  Future<void> getValue() async {
    final data = await Common.ticketCompTable.getTicketCompData();
    if (!mounted) return;
    setState(() {
      rewardData = data;
    });
  }

  Stream<void> getSharedItems() async* {
    // Initial load uses [getValue] from [initState]; do not call here to avoid
    // duplicate ticketComp reads on every [StreamBuilder] subscription.
    isInternetConnected = await RXCommon.isInternetConnected();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('gameRefresh');
    int? sharedItemMyRewards = prefs.getInt('refreshItemtype');

    isViewSmartCodeEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXSMARTCODE);

    if (sharedItem == itemType) {
      if (prefs.containsKey("updateRecordInitialSetup") == false) {
        await getValue();

        await prefs.remove('gameRefresh');
        if (sharedItemMyRewards == itemType) {
          await prefs.remove('refreshItemtype');
        }
      }
      // });
    }
    // await getValue();
  }

  Future<void> getMyRewards(int itemType) async {
    isInternetConnected = await RXCommon.isInternetConnected();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey("updateRecordInitialSetup") == false) {
      if (isInternetConnected) {
        if (!mounted) return;
        context
            .read<ItemBloc>()
            .add(ItemFetched(itemType, await cmd.getItemRequestData()));
        await Future.delayed(Duration.zero);
      }
    }
  }

  Widget placeholder() {
    // Match exact layout/height of loaded My Rewards section to prevent scroll jump
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title row - same padding as loaded content (top: 16.w, bottom: 8.w)
          Padding(
            padding: EdgeInsets.only(top: 16.w, bottom: 8.w),
            child: Shimmer.fromColors(
              baseColor: AppColors.surfaceVariant,
              highlightColor: AppColors.surface,
              child: Container(
                height: 16.w,
                width: 100.w,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          // Cards placeholder - same height as _buildHorizontalRewardsList
          SizedBox(
            height: Constant.homepageMyRewardsCardHeight.w,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  width: Constant.homepageCardImageWidth.w,
                  height: Constant.homepageMyRewardsCardHeight.w,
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
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 12,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                height: 10,
                                width: 80.w,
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

  Widget gamePlaceholder() {
    // Match exact layout/height of loaded Games section to prevent scroll jump
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title row - same padding as loaded content (top: 16.w, bottom: 8.w)
          Padding(
            padding: EdgeInsets.only(top: 16.w, bottom: 8.w),
            child: Shimmer.fromColors(
              baseColor: AppColors.surfaceVariant,
              highlightColor: AppColors.surface,
              child: Container(
                height: 16.w,
                width: 120.w,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          // Game cards placeholder - same height as _buildHorizontalGamesList (230.w)
          SizedBox(
            height: 230.w,
            child: ListView.builder(
              key: const PageStorageKey('play_to_win_horizontal'),
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  width: Constant.giftwidth,
                  margin: EdgeInsets.only(right: 12.w),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Shimmer.fromColors(
                    baseColor: AppColors.surfaceVariant,
                    highlightColor: AppColors.surface,
                    child: Row(
                      children: [
                        // Left content placeholder
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(10.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 10.w,
                                  width: 80.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                SizedBox(height: 8.w),
                                Container(
                                  height: 10.w,
                                  width: 60.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                                SizedBox(height: 8.w),
                                Container(
                                  height: 10.w,
                                  width: 70.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Right image placeholder
                        Container(
                          width: 80.w,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(12),
                            ),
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

  @override
  void dispose() {
    // Clean up resources here
    super.dispose();
  }

  /// Build horizontal scrollable list for rewards
  Widget _buildHorizontalRewardsList(List rewards) {
    return ClipRect(
      child: SizedBox(
        height: Constant.homepageMyRewardsCardHeight.w,
        child: ListView.builder(
          key: const PageStorageKey('my_rewards_horizontal'),
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount: rewards.length,
          itemBuilder: (context, index) {
            final item = rewards[index];

            // Parse ticket count
            int? ticketCount;
            try {
              final count = item.availableTicketsCount;
              if (count != null && count.toString().isNotEmpty) {
                ticketCount = int.tryParse(count.toString());
              }
            } catch (_) {}

            // Determine badge
            String? badgeText;
            Color? badgeColor;
            final status = item.status?.toString() ?? '';
            if (status.toLowerCase() == 'today') {
              badgeText = 'Today';
              badgeColor = const Color(0xFF4CAF50);
            }

            // Get QR code data for popup
            String smartCodeData = item.smartCode ?? '';
            String tpiReferenceID = item.tPReferenceID ?? '';
            String voucherData = item.voucherData ?? '';
            String isPrintable = item.isPrintable ?? '';

            bool isPrintableItem = isPrintable.isNotEmpty && isPrintable == '1';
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

            // Determine ticket label
            String ticketLabel = "TICKET'S";
            if (isPrintable == '1') {
              ticketLabel = "TICKET'S";
            } else if (isPrintable == '0') {
              ticketLabel = "eTICKET'S";
            }

            final ticketCountStr = item.availableTicketsCount?.isEmpty ?? true
                ? '1'
                : item.availableTicketsCount ?? '1';

            return RewardCardHorizontal.simple(
              title: item.contestName ?? '',
              imageUrl: item.previewImagePath ?? '',
              description: item.description ?? '',
              ticketCount: ticketCount,
              ticketLabel: ticketLabel,
              badgeText: badgeText,
              badgeColor: badgeColor,
              onTap: () {
                final smartCode =
                    isViewSmartCodeEnabled ? (item.smartCode ?? '') : '';
                if (qrCodeData.isNotEmpty) {
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => TicketRewardPopup(
                      title: item.contestName ?? '',
                      qrData: qrCodeData,
                      imageUrl: item.previewImagePath ?? '',
                      ticketCount: ticketCountStr,
                      ticketLabel: ticketLabel,
                    ),
                  );
                } else {
                  // Show popup without QR code
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => TicketRewardPopupNoQr(
                      title: item.contestName ?? '',
                      imageUrl: item.previewImagePath ?? '',
                      ticketCount: ticketCountStr,
                      ticketLabel: ticketLabel,
                      content: item.description ?? '',
                      smartCode: smartCode,
                    ),
                  );
                }
              },
            );
          },
        ),
      ),
    );
  }

  /// Build vertical list for rewards
  List<Widget> _buildVerticalRewardsList(List rewards) {
    return rewards.map((item) {
      // Parse ticket count
      int? ticketCount;
      try {
        final count = item.availableTicketsCount;
        if (count != null && count.toString().isNotEmpty) {
          ticketCount = int.tryParse(count.toString());
        }
      } catch (_) {}

      // Determine badge
      String? badgeText;
      Color? badgeColor;
      final status = item.status?.toString() ?? '';
      if (status.toLowerCase() == 'today') {
        badgeText = 'Today';
        badgeColor = const Color(0xFF4CAF50);
      }

      // Get QR code data for popup
      String smartCodeData = item.smartCode ?? '';
      String tpiReferenceID = item.tPReferenceID ?? '';
      String voucherData = item.voucherData ?? '';
      String isPrintable = item.isPrintable ?? '';

      bool isPrintableItem = isPrintable.isNotEmpty && isPrintable == '1';
      bool smartCodeDataAvailable = smartCodeData.isNotEmpty;
      bool tpiReferenceIDAvailable =
          tpiReferenceID.isNotEmpty && isPrintableItem;
      bool isVoucherDataAvailable = voucherData.isNotEmpty && isPrintableItem;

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

      // Determine ticket label
      String ticketLabel = "TICKET'S";
      if (isPrintable == '1') {
        ticketLabel = "TICKET'S";
      } else if (isPrintable == '0') {
        ticketLabel = "eTICKET'S";
      }

      final ticketCountStr = item.availableTicketsCount?.isEmpty ?? true
          ? '1'
          : item.availableTicketsCount ?? '1';

      return RewardCard.simple(
        title: item.contestName ?? '',
        imageUrl: item.previewImagePath ?? '',
        description: item.description ?? '',
        ticketCount: ticketCount,
        ticketLabel: ticketLabel,
        badgeText: badgeText,
        badgeColor: badgeColor,
        onTap: () {
          final smartCode =
              isViewSmartCodeEnabled ? (item.smartCode ?? '') : '';
          if (qrCodeData.isNotEmpty) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => TicketRewardPopup(
                title: item.contestName ?? '',
                qrData: qrCodeData,
                imageUrl: item.previewImagePath ?? '',
                ticketCount: ticketCountStr,
                ticketLabel: ticketLabel,
              ),
            );
          } else {
            // Show popup without QR code
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => TicketRewardPopupNoQr(
                title: item.contestName ?? '',
                imageUrl: item.previewImagePath ?? '',
                ticketCount: ticketCountStr,
                ticketLabel: ticketLabel,
                content: item.description ?? '',
                smartCode: smartCode,
              ),
            );
          }
        },
      );
    }).toList();
  }

  /// Build horizontal scrollable list for games
  Widget _buildHorizontalGamesList(List gameItems, String itemTexttype) {
    return ClipRect(
      child: SizedBox(
        height: 230.w, // Fixed height for horizontal scroll
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          key: const PageStorageKey('play_to_win_horizontal'),
          padding: EdgeInsets.zero,
          itemCount: gameItems.length,
          itemBuilder: (context, index) {
            final item = gameItems[index];

            try {
              final gameDataString = item.gameData ?? '';

              if (gameDataString.isEmpty) {
                return const SizedBox.shrink();
              }

              final decodedBytes = base64.decode(gameDataString);
              final decodedString = utf8.decode(decodedBytes);

              if (decodedString.trim().isEmpty) {
                return const SizedBox.shrink();
              }

              final Map<String, dynamic> gameData = jsonDecode(decodedString);
              final gameInfo = gameData['PatronAdditionData']?['GameData']?[0];

              if (gameInfo == null) {
                return const SizedBox.shrink();
              }

              return RewardCardHorizontal.simple(
                title: item.contestName ?? '',
                imageUrl: item.previewImagePath ?? '',
                description: item.description ?? '',
                ticketCount: null,
                ticketLabel: '',
                onTap: () async {
                  // Navigate to game using handleClickItem
                  String errorMessage =
                      await Common.messageTable.getMessagesByCode('100');
                  if (await RXCommon.isInternetConnected() == false) {
                    if (!context.mounted) return;
                    await PopUpWidgets.iosStylePopup(context,
                        await RXP2AppSpecific.getSystemName(), errorMessage);
                  } else {
                    if (!context.mounted) return;
                    await handleClickItem(
                      context,
                      item.contestName ?? '',
                      item.previewImagePath ?? '',
                      widget.compType,
                      itemTexttype,
                      '',
                      gameInfo['TxID'] ?? '',
                      gameInfo['URL'] ?? '',
                      gameInfo['GameTxID'] ?? '',
                      item.description ?? '',
                      '',
                      '',
                      gameInfo['TxDID'] ?? '',
                      item.gameData ?? '',
                    );
                  }
                },
              );
            } catch (e) {
              debugPrint('❌ Error parsing gameData: $e');
              return const SizedBox.shrink();
            }
          },
        ),
      ),
    );
  }

  /// Build vertical list for games
  List<Widget> _buildVerticalGamesList(List gameItems, String itemTexttype) {
    return gameItems.map((item) {
      try {
        final gameDataString = item.gameData ?? '';

        if (gameDataString.isEmpty) {
          return const SizedBox.shrink();
        }

        final decodedBytes = base64.decode(gameDataString);
        final decodedString = utf8.decode(decodedBytes);

        if (decodedString.trim().isEmpty) {
          return const SizedBox.shrink();
        }

        final Map<String, dynamic> gameData = jsonDecode(decodedString);
        final gameInfo = gameData['PatronAdditionData']?['GameData']?[0];

        if (gameInfo == null) {
          return const SizedBox.shrink();
        }

        return RewardCard.simple(
          title: item.contestName ?? '',
          imageUrl: item.previewImagePath ?? '',
          description: item.description ?? '',
          ticketCount: null,
          ticketLabel: '',
          onTap: () async {
            // Navigate to game using handleClickItem
            String errorMessage =
                await Common.messageTable.getMessagesByCode('100');
            if (await RXCommon.isInternetConnected() == false) {
              if (!context.mounted) return;
              await PopUpWidgets.iosStylePopup(
                  context, await RXP2AppSpecific.getSystemName(), errorMessage);
            } else {
              if (!context.mounted) return;
              await handleClickItem(
                context,
                item.contestName ?? '',
                item.previewImagePath ?? '',
                widget.compType,
                itemTexttype,
                '',
                gameInfo['TxID'] ?? '',
                gameInfo['URL'] ?? '',
                gameInfo['GameTxID'] ?? '',
                item.description ?? '',
                '',
                '',
                gameInfo['TxDID'] ?? '',
                item.gameData ?? '',
              );
            }
          },
        );
      } catch (e) {
        debugPrint('❌ Error parsing gameData: $e');
        return const SizedBox.shrink();
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
        stream: getSharedItems(),
        builder: (context, snapshot) {
          if (rewardData.isNotEmpty) {
            bool shouldShowHeader =
                rewardData.any((item) => item.compType == "GAME");
            // Games section can be titled "Play to Win" or "Games" (Strings.titlePlayToWin)
            final String compUpper = widget.compType.toUpperCase().trim();
            final bool isPlayToWinSection =
                compUpper == "PLAY TO WIN" || compUpper == "GAMES";
            if (isPlayToWinSection && shouldShowHeader) {
              var myInt = int.parse(itemType.toString());
              String itemTexttype = Item.getItemText(myInt);

              // Filter only GAME items
              final gameItems =
                  rewardData.where((item) => item.compType == "GAME").toList();

              if (gameItems.isEmpty) {
                return const SizedBox.shrink();
              }

              // Check if games should use horizontal layout
              final bool isHorizontal = ThemeService.current.isGamesHorizontal;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section title - more space above, less below
                    Padding(
                      padding: EdgeInsets.only(top: 16.w, bottom: 8.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.compType,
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
                    // Games list - horizontal or vertical based on config
                    if (isHorizontal)
                      _buildHorizontalGamesList(gameItems, itemTexttype)
                    else
                      ..._buildVerticalGamesList(gameItems, itemTexttype),
                  ],
                ),
              );
            } else if (!isPlayToWinSection) {
              // Filter out GAME items for this section (My Rewards)
              final filteredRewards =
                  rewardData.where((item) => item.compType != "GAME").toList();

              if (filteredRewards.isEmpty) {
                return const SizedBox.shrink();
              }

              // Check if rewards should use horizontal layout
              final bool isHorizontal =
                  ThemeService.current.isRewardsHorizontal;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section title - more space above, less below
                    Padding(
                      padding: EdgeInsets.only(top: 16.w, bottom: 8.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.compType,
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
                    // Rewards list - horizontal or vertical based on config
                    if (isHorizontal)
                      _buildHorizontalRewardsList(filteredRewards)
                    else
                      ..._buildVerticalRewardsList(filteredRewards),
                  ],
                ),
              );
            } else {
              return const SizedBox.shrink(); // Hide non-"GAME" items
            }
          } else {
            // Reserve fixed height while loading to prevent scroll jump when content loads
            final String compUpper = widget.compType.toUpperCase().trim();
            final bool isPlayToWinSection =
                compUpper == "PLAY TO WIN" || compUpper == "GAMES";
            return isPlayToWinSection ? gamePlaceholder() : placeholder();
          }
        });
  }
}
