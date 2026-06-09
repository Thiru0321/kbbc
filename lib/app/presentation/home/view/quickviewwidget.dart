import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wtlc/app/presentation/common/pages/quickviewclick.dart';
import 'package:wtlc/popup/popup.dart';
import 'package:wtlc/registerpage/browserviewwidget.dart';
import 'package:wtlc/app/constant/asset_images.dart';
import 'package:wtlc/new_ui/theme/theme_service.dart';
import 'package:rxp2_common/rxcommon.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/services/refresh_service.dart';
import '../../../../common/rxp2appspecific.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../constant/constant.dart';
import '../../common/widgets/item_quickview_widget.dart';

class QuickViewItem extends StatefulWidget {
  const QuickViewItem({
    super.key,
    required this.itemType,
    required this.title,
    required this.onValueChanged,
  });

  final int itemType;
  final String title;
  final Function(bool) onValueChanged;

  @override
  State<QuickViewItem> createState() => _QuickViewItemState(itemType, title);
}

class _QuickViewItemState extends State<QuickViewItem> {
  final int itemType;
  final String title;
  bool isInternetConnected = false;
  List responseData = [];
  List itemData = [];
  bool isLoading = true;

  _QuickViewItemState(this.itemType, this.title);

  late CarouselSliderController _sliderController;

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

  double height = 0.0;
  StreamSubscription<RefreshEvent>? _refreshSubscription;
  StreamSubscription? _itemCompWatchSubscription;
  Timer? _watchDebounceTimer;
  bool _isFirstWatchEmission = true;

  @override
  void dispose() {
    _watchDebounceTimer?.cancel();
    _itemCompWatchSubscription?.cancel();
    _refreshSubscription?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _sliderController = CarouselSliderController();
    setState(() {
      getValue();
    });
    getQuickView(itemType);
    // Listen to RefreshService instead of polling SharedPreferences
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;
      if (event.appliesTo(itemType)) {
        setState(() {
          getValue();
        });
      }
    });
    // Watch ItemComp for QUICKVIEWS; reload list when DB changes
    _itemCompWatchSubscription = Common.itemCompTable
        .watchItemCompByType(
            Constant.systemID, Item.getItemText(ITEM_QUICKVIEWS))
        .listen((_) {
      if (!mounted) return;
      if (_isFirstWatchEmission) {
        _isFirstWatchEmission = false;
        return;
      }
      _watchDebounceTimer?.cancel();
      _watchDebounceTimer = Timer(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        getValue();
      });
    });
  }

  Future<void> getQuickView(int itemType) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    isInternetConnected = await RXCommon.isInternetConnected();
    if (prefs.containsKey("updateRecordInitialSetup") == false) {
      if (isInternetConnected && itemData.isEmpty) {
        if (!mounted) return;
        context.read<ItemBloc>().add(ItemFetched(itemType, await item()));
        await Future.delayed(const Duration(seconds: 5));
      }
    }
  }

  Stream<List<dynamic>> getQuickviewData() async* {
    while (true) {
      var data = await Common.itemCompTable.getItemCompDataforItemType(
          Constant.systemID, Item.getItemText(ITEM_QUICKVIEWS));
      yield data;
      await Future.delayed(const Duration(seconds: 1)); // Polling delay
    }
  }

  Future<void> getSharedItems() async {
    // isInternetConnected = await RXCommon.isInternetConnected();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('refreshItemtype');
    if (sharedItem == itemType) {
      if (mounted) {
        setState(() {
          getValue();
        });
      }
      await prefs.remove('refreshItemtype');
    }
  }

  Future<void> getValue() async {
    setState(() {
      isLoading = true;
    });
    var data = await Common.itemCompTable.getItemCompDataforItemType(
        Constant.systemID, Item.getItemText(itemType));
    setState(() {
      itemData = data;
    });

    setState(() {
      isLoading = false;
    });
  }

  Future<void> onTapItemData(int index) async {
    try {
      // Validate index bounds
      if (index < 0 || index >= itemData.length) {
        throw Exception('Index out of bounds');
      }
      widget.onValueChanged(true);

      // Fetch item info data
      List itemInfoData = await Common.itemInfoTable.getItemInfoDataforItemType(
          Constant.systemID,
          itemData[index].itemType,
          itemData[index].transactionID);

      // Check if item content is available
      bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
          itemData[index].itemType, itemData[index].transactionID);
      final title = itemData[index].title.toString();
      if (isExists) {
        if (itemInfoData.isNotEmpty) {
          String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
          String jsFileName = itemInfoData.map((e) => e.jsFileName).join();

          // Fetch HTML page content
          final htmlPageContent = await RXP2AppSpecific.getItemContent(
              itemData[index].itemType,
              itemData[index].transactionID,
              cssFileName,
              jsFileName);

          // Frame update info string
          String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
              "",
              itemData[index].itemType,
              "",
              "",
              "",
              itemData[index].transactionID,
              "");
          Future.delayed(const Duration(seconds: 2), () {
            widget.onValueChanged(false);
          });

          if (!mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: BrowserViewWidget(
              title: title,
              htmlData: htmlPageContent.toString(),
              hideStatus: false,
              previewImagePath: itemData[index].quickViewImagePath.toString(),
              transId: itemData[index].transactionID,
              itemType: itemData[index].itemType,
              updateInfoString: updateInfoString,
            ),
            withNavBar: false,
          );
        }
      } else {
        bool handleMoreAction = true;
        bool isListItemExists = true;
        List listItemResponseData = [];
        String actionDescription =
            itemData[index].itemActionDescription.toString();
        int? actionTargetItemType;

        if (actionDescription.isEmpty) {
          isListItemExists = await RXP2AppSpecific.checkItemContentAvailable(
              itemData[index].itemType,
              itemData[index].transactionID.toString());
        } else {
          actionTargetItemType =
              Common.getListItemTypeWithActionDescription(actionDescription);
          final String itemTypeActionDescription =
              Item.getItemText(actionTargetItemType);

          if (actionTargetItemType != ITEM_MYOFFERS &&
              actionTargetItemType != ITEM_GIFTSHOP) {
            listItemResponseData = await Common.itemCompTable
                .getItemCompDataforItemType(
                    Constant.systemID, itemTypeActionDescription);
          }
        }

        if (await RXCommon.isInternetConnected() == false) {
          // MYOFFERS / GIFTSHOP intentionally skip ItemComp prefetch above;
          // do not treat an empty list as "no data" for the offline gate.
          final bool skipsRelatedItemCompPrefetch =
              actionTargetItemType == ITEM_MYOFFERS ||
                  actionTargetItemType == ITEM_GIFTSHOP;
          final bool relatedListBlocksOffline =
              !skipsRelatedItemCompPrefetch && listItemResponseData.isEmpty;
          if (relatedListBlocksOffline || isListItemExists == false) {
            handleMoreAction = false;
            String errorMessage =
                await Common.messageTable.getMessagesByCode('100');
            if (!mounted) return;
            PopUpWidgets.iosStylePopup(
                context, await RXP2AppSpecific.getSystemName(), errorMessage);
          }
        }
        Future.delayed(const Duration(seconds: 2), () {
          widget.onValueChanged(false);
        });
        if (handleMoreAction) {
          if (!mounted) return;
          await handleQuickClickItem(
              context,
              title,
              itemData[index].quickViewImagePath.toString(),
              itemData[index].itemActionDescription.toString(),
              itemData[index].itemType,
              itemData[index].venueSystemID.toString(),
              itemData[index].transactionID.toString(),
              itemData[index].extURL.toString(),
              "",
              "",
              "",
              "",
              "");
        }
      }
    } catch (e) {
      // Exception handling - silent in production
    }
  }

  Future<void> onTapResponseData(index) async {
    try {
      List itemInfoData = await Common.itemInfoTable.getItemInfoDataforItemType(
          Constant.systemID,
          responseData[index].itemType,
          responseData[index].transactionID.toString());

      bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
          responseData[index].itemType,
          responseData[index].transactionID.toString());

      if (isExists) {
        if (itemInfoData.isNotEmpty) {
          String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
          String jsFileName = itemInfoData.map((e) => e.jsFileName).join();
          final htmlPageContent = await RXP2AppSpecific.getItemContent(
              responseData[index].itemType,
              responseData[index].transactionID.toString(),
              cssFileName,
              jsFileName);
          if (!mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: BrowserViewWidget(
                title: responseData[index].title.toString(),
                htmlData: htmlPageContent.toString(),
                hideStatus: false,
                previewImagePath:
                    responseData[index].quickViewImagePath.toString(),
                transId: responseData[index].transactionID.toString(),
                itemType: responseData[index].itemType),
            withNavBar: false, // OPTIONAL VALUE. True by default.
          );
        }
      } else {
        String errorMessage =
            await Common.messageTable.getMessagesByCode('100');

        if (await RXCommon.isInternetConnected() == false) {
          final systemName = await RXP2AppSpecific.getSystemName();

          if (!mounted) return;
          PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
        } else {
          if (!mounted) return;
          await handleQuickClickItem(
              context,
              responseData[index].title.toString(),
              responseData[index].quickViewImagePath.toString(),
              responseData[index].itemActionDescription.toString(),
              responseData[index].itemType,
              responseData[index].venueSystemID.toString(),
              responseData[index].transactionID.toString(),
              responseData[index].extURL.toString(),
              "",
              "",
              "",
              "",
              "");
          //     .then((value) {
          //   setState(() {
          //     _isButtonDisabled = false;
          //   });
          // });
          // }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  Future<void> setUpdate(int value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('refreshItemtype', value);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<dynamic>>(
      stream: getQuickviewData(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          itemData = snapshot.data
              as List<dynamic>; // Update itemData with snapshot data
        }

        // Determine which data source to use and filter out expired items
        final shouldUseItemData = itemData.isNotEmpty;
        final dataSource = shouldUseItemData ? itemData : responseData;
        final filteredDataSource = _filterExpiredItems(dataSource);

        if (filteredDataSource.isEmpty) {
          return BlocConsumer<ItemBloc, ItemState>(
            listener: (context, state) {
              setState(() {
                getSharedItems();
              });
            },
            builder: (context, state) {
              if (!isInternetConnected) {
                return placeholder();
              }

              if (state.status == ItemStatus.initial ||
                  state.status == ItemStatus.loading ||
                  state.status == ItemStatus.refresh ||
                  state.status == ItemStatus.error) {
                return placeholder();
              }

              if (state.posts.isNotEmpty) {
                responseData = state.posts["responseData"] ?? [];
                responseData = _filterExpiredItems(responseData);
                if (responseData.isEmpty) {
                  return placeholder();
                }
              } else {
                return placeholder();
              }

              return _buildCarousel(
                  dataSource: responseData, useItemData: false);
            },
          );
        } else {
          return _buildCarousel(
              dataSource: filteredDataSource, useItemData: shouldUseItemData);
        }
      },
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

// Refactored method to build the carousel
  Widget _buildCarousel(
      {required List<dynamic> dataSource, required bool useItemData}) {
    final Set<int> shownExpiredItems = {};

    return CarouselSlider.builder(
      carouselController: _sliderController,
      itemBuilder: (BuildContext context, index, int pageViewIndex) {
        final item = dataSource[index];

        if (item.isShowInApp == "1") {
          DateTime? endDate;
          if (item.endDate != null && item.endDate.isNotEmpty) {
            endDate = DateTime.tryParse(item.endDate);
          }

          final isExpired =
              (endDate != null) && endDate.isBefore(DateTime.now());

          if (isExpired) {
            if (!shownExpiredItems.contains(index)) {
              shownExpiredItems.add(index);
            } else {
              setUpdate(ITEM_QUICKVIEWS);
            }
          }
          final rawImageUrl = item.quickViewImagePath;
          final imageUrl = rawImageUrl?.toString() ?? '';

          DateTime? lastTapTime;
          return GestureDetector(
            onTap: () async {
              final now = DateTime.now();
              if (lastTapTime == null ||
                  now.difference(lastTapTime!) > const Duration(seconds: 2)) {
                lastTapTime = now;
                useItemData
                    ? await onTapItemData(index)
                    : await onTapResponseData(index);
              }
            },
            child: ItemQuickView(
              title: item.title.toString(),
              previewImagePath:
                  imageUrl.isNotEmpty && imageUrl != 'null' ? imageUrl : '',
              actionDescription: item.itemActionDescription?.toString() ?? '',
              itemType: item.itemType,
              sysId: item.venueSystemID?.toString() ?? '',
              transId: item.transactionID?.toString() ?? '',
              extUrl: item.extURL?.toString() ?? '',
            ),
          );
        } else {
          return const SizedBox.shrink(); // Hide non-"GAME" items
        }
      },
      options: CarouselOptions(
        height: 220.w,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 5),
        autoPlayAnimationDuration: const Duration(milliseconds: 250),
        viewportFraction: 1.0, // Full width instead of 0.88
        enlargeCenterPage: false, // Disabled to maintain consistent sizing
        enableInfiniteScroll: true,
        padEnds: false, // Remove default padding
      ),
      itemCount: dataSource.length,
    );
  }

  Widget placeholder() {
    // Get theme logo path with fallback
    final theme = ThemeService.current;
    final logoPath = theme.logoPath;
    final logoTextPath = theme.logoTextPath;

    // Fallback to default logo if theme logo not available
    final effectiveLogoPath = (logoPath != null && logoPath.isNotEmpty)
        ? logoPath
        : BrandingAssets.wtlcLogo;

    return Container(
      height: 220.w,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        color: theme.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo icon - always try to show something
            _buildLogoImage(effectiveLogoPath, 80.w),
            SizedBox(height: 12.w),
            // Logo text
            if (logoTextPath != null && logoTextPath.isNotEmpty)
              _buildLogoImage(logoTextPath, 40.w, isText: true),
          ],
        ),
      ),
    );
  }

  /// Build logo image from path (supports SVG and PNG)
  Widget _buildLogoImage(String path, double size, {bool isText = false}) {
    final theme = ThemeService.current;

    if (path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        height: size,
        colorFilter: ColorFilter.mode(theme.primary, BlendMode.srcIn),
        placeholderBuilder: (context) {
          return Icon(
            Icons.image_outlined,
            size: size,
            color: theme.textTertiary,
          );
        },
      );
    } else {
      return Image.asset(
        path,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Try hardcoded fallback
          return Image.asset(
            BrandingAssets.wtlcLogo,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (context, error2, stackTrace2) {
              return Icon(
                Icons.image_outlined,
                size: size,
                color: theme.textTertiary,
              );
            },
          );
        },
      );
    }
  }
}

class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }
}
