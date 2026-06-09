import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../common/rxp2appspecific.dart';
import '../../../app/services/refresh_service.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:kbbc/new_ui/theme/theme_service.dart';
import '../../constant/constant.dart';
import '../../constant/deviceappfeatures.dart';
import '../common/widgets/textfield.dart';
import '../common/pages/item_click.dart';
import '../../../popup/popup.dart';
import '../../../new_ui/widgets/cards/reward_card.dart';

class MyGameWidget extends StatefulWidget {
  final int itemType;
  final String compType;
  final bool withNavBar;
  const MyGameWidget(this.itemType, this.compType,
      {super.key, this.withNavBar = true});

  @override
  State<MyGameWidget> createState() => _MyGameWidgetState(itemType);
}

class _MyGameWidgetState extends State<MyGameWidget> {
  final int itemType;
  List rewardData = [];
  bool isViewSmartCodeEnabled = false;
  bool isInternetConnected = false;
  List responseData = [];
  bool isLoading = true;
  StreamSubscription<RefreshEvent>? _refreshSubscription;
  DateTime? _last502At;

  /// Min time between 502 calls when reacting to refresh events (avoids loop from our own 502 write).
  static const Duration _502Cooldown = Duration(seconds: 15);

  _MyGameWidgetState(this.itemType);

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
    getSharedItems();
    setState(() {
      getValue();
    });

    // Listen for refresh events from silent push
    _setupRefreshListener();
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      // Check if this is a relevant item type for games
      // Games are part of ITEM_MYOFFERS with compType == "GAME"
      if (event.itemType == ITEM_MYOFFERS || event.itemType == -1) {
        debugPrint(
            '🔄 Games Page: Received refresh event - ${event.toString()}');
        _maybeRefreshFromEvent();
      }
    });
  }

  void _maybeRefreshFromEvent() {
    if (!mounted) return;
    final now = DateTime.now();
    if (_last502At != null && now.difference(_last502At!) < _502Cooldown) {
      debugPrint('⏸️ Games Page: Skipping refresh (cooldown active)');
      return; // Skip: our own 502 just ran; avoid loop
    }
    _handleSilentPushRefresh();
  }

  Future<void> _handleSilentPushRefresh() async {
    debugPrint('🔄 Games Page: Handling refresh for games');
    try {
      await getValue();
      if (mounted && isInternetConnected) {
        _last502At = DateTime.now();
        context.read<ItemBloc>().add(ItemFetched(
              itemType,
              await item(),
              status: ItemStatus.refresh.toString(),
            ));
      }
      debugPrint('✅ Games Page: Refresh completed');
    } catch (e) {
      debugPrint('❌ Games Page: Error refreshing: $e');
    }
  }

  Future<void> getValue() async {
    var data = await Common.ticketCompTable.getTicketCompData();
    setState(() {
      rewardData = data;
    });
  }

  Future<void> getSharedItems() async {
    getValue();
    isInternetConnected = await RXCommon.isInternetConnected();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = await Common.getPreferenceInt('gameRefresh');
    int? sharedItemMyRewards = await Common.getPreferenceInt('refreshItemtype');

    isViewSmartCodeEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXSMARTCODE);

    if (sharedItem == itemType) {
      if (prefs.containsKey("updateRecordInitialSetup") == false) {
        setState(() {
          getValue();
        });

        await Common.removePreference('gameRefresh');
        if (sharedItemMyRewards == itemType) {
          await Common.removePreference('refreshItemtype');
        }
      }
    }
  }

  Future<void> getMyRewards(int itemType) async {
    isInternetConnected = await RXCommon.isInternetConnected();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey("updateRecordInitialSetup") == false) {
      if (isInternetConnected) {
        if (!mounted) return;
        _last502At = DateTime.now();
        context.read<ItemBloc>().add(ItemFetched(itemType, await item()));
        await Future.delayed(Duration.zero);
      }
    }
  }

  @override
  void dispose() {
    // Clean up resources here
    _refreshSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return homeBaseScaffold(
      context,
      widget.compType,
      "",
      _buildGamesList(),
      1, // Footer page type
      showBackButton: true,
    );
  }

  Widget _buildGamesList() {
    return FutureBuilder<void>(
      future: getSharedItems(),
      builder: (context, snapshot) {
        if (rewardData.isNotEmpty) {
          bool shouldShowHeader =
              rewardData.any((item) => item.compType == "GAME");
          if ((widget.compType.toUpperCase() == "PLAY TO WIN".toUpperCase() ||
                  widget.compType.toUpperCase() == "GAMES".toUpperCase()) &&
              shouldShowHeader) {
            var myInt = int.parse(itemType.toString());
            String itemTexttype = Item.getItemText(myInt);

            // Filter only GAME items
            final gameItems = rewardData
                .where((item) =>
                    item.compType.toUpperCase() == "GAME".toUpperCase())
                .toList();

            // Bottom padding only when footer/nav bar is visible
            final bottomPadding = widget.withNavBar
                ? (ThemeService.isInitialized
                        ? ThemeService.current.navBarIconRowHeight +
                            ThemeService.current.navBarVisiblePadding
                        : 70.0) +
                    60
                : 16.0;

            return ListView.builder(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                top: 16.w,
                bottom: bottomPadding,
              ),
              itemCount: gameItems.length,
              itemBuilder: (BuildContext ctx, index) {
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

                  final Map<String, dynamic> gameData =
                      jsonDecode(decodedString);
                  final gameInfo =
                      gameData['PatronAdditionData']?['GameData']?[0];

                  if (gameInfo == null) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.w),
                    child: RewardCard.simple(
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
                              context,
                              await RXP2AppSpecific.getSystemName(),
                              errorMessage);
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
                    ),
                  );
                } catch (e) {
                  return const SizedBox.shrink();
                }
              },
            );
          } else {
            return const SizedBox.shrink();
          }
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}
