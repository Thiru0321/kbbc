import 'package:kbbc/app_imports.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:kbbc/registerpage/browserviewwidget.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import '../pages/item_click.dart';
// import 'package:rxp2_comms/commonheader.dart';

class ItemMore extends StatefulWidget {
  final String title;
  final String previewImagePath;
  final String actionDescription;
  final String itemType;
  final String sysId;
  final String transId;
  final String extUrl;

  const ItemMore({
    super.key,
    required this.title,
    required this.previewImagePath,
    required this.actionDescription,
    required this.itemType,
    required this.sysId,
    required this.transId,
    required this.extUrl,
  });

  @override
  State<ItemMore> createState() => _ItemMoreState();
}

class _ItemMoreState extends State<ItemMore> {
  bool isInternetConnected = false;
  @override
  void initState() {
    super.initState();
    // setState(() {
    getInternet();
    // });
  }

  Future<void> getInternet() async {
    isInternetConnected = await RXCommon.isInternetConnected();
  }

  Future<void> onTap() async {
    try {
      List itemInfoData = await Common.itemInfoTable.getItemInfoDataforItemType(
          Constant.systemID, widget.itemType, widget.transId);
      bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
          widget.itemType, widget.transId);

      if (isExists) {
        if (itemInfoData.isNotEmpty) {
          String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
          String jsFileName = itemInfoData.map((e) => e.jsFileName).join();
          final htmlPageContent = await RXP2AppSpecific.getItemContent(
              widget.itemType, widget.transId, cssFileName, jsFileName);
          if (kDebugMode) {
            debugPrint(htmlPageContent);
          }
          if (!mounted) return;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: BrowserViewWidget(
                title: widget.title,
                htmlData: htmlPageContent.toString(),
                hideStatus: false,
                previewImagePath: widget.previewImagePath,
                transId: widget.transId,
                itemType: widget.itemType),
            withNavBar: false, // OPTIONAL VALUE. True by default.
          );
        }
      } else {
        bool handleMoreAction = true;

        bool isListItemExists = true;
        List listItemResponseData = [];

        String actionDescription = widget.actionDescription;

        if (actionDescription.isEmpty) {
          isListItemExists = await RXP2AppSpecific.checkItemContentAvailable(
              widget.itemType, widget.transId);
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
              widget.title,
              widget.previewImagePath,
              widget.actionDescription,
              widget.itemType,
              widget.sysId,
              widget.transId,
              widget.extUrl,
              "",
              "",
              "",
              "",
              "");
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  static final customCacheManager = CacheManager(Config('customCacheKey',
      stalePeriod: const Duration(days: 15), maxNrOfCacheObjects: 100));
  DateTime? _lastTapTime;

  /// Check if the image URL is valid (not empty, not null, and has proper URL format)
  bool _hasValidImageUrl() {
    final url = widget.previewImagePath;
    return url.isNotEmpty &&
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
          Icons.image_outlined,
          color: AppColors.primary,
          size: 24,
        ),
      ),
    );
  }

  /// Build the image widget - either network image or theme logo fallback
  Widget _buildImageWidget() {
    if (!_hasValidImageUrl()) {
      // No valid image URL - show theme logo
      return _buildThemeLogoFallback();
    }

    // Valid image URL - show network image with fallback
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 50,
        width: 50,
        child: CachedNetworkImage(
          cacheManager: customCacheManager,
          key: UniqueKey(),
          imageUrl: widget.previewImagePath,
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
    return FutureBuilder<void>(
        future: getInternet(),
        builder: (context, snapshot) {
          return Column(
            children: [
              InkWell(
                  overlayColor:
                      const WidgetStatePropertyAll(Colors.transparent),
                  onTap: () async {
                    final now = DateTime.now();
                    if (_lastTapTime == null ||
                        now.difference(_lastTapTime!) >
                            const Duration(seconds: 1)) {
                      _lastTapTime = now;
                      await onTap();
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    child: Row(
                      children: [
                        // Image on the left
                        _buildImageWidget(),
                        const SizedBox(width: 16),
                        // Title
                        Expanded(
                          child: Text(
                            textScaler: const TextScaler.linear(1.0),
                            widget.title,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Arrow icon
                        Icon(
                          Icons.arrow_forward_ios,
                          color: AppColors.textSecondary,
                          size: 16,
                        ),
                      ],
                    ),
                  )),
              Divider(
                height: 1,
                thickness: 1,
                color: AppColors.divider,
                indent: 82, // Align with text start (16 + 50 + 16)
              ),
            ],
          );
        });
  }
}
