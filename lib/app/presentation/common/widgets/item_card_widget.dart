import 'package:kbbc/app_imports.dart';
import 'dart:isolate';
// import 'package:flutter/foundation.dart';
import 'package:kbbc/registerpage/browserviewwidget.dart';
import 'package:kbbc/app/constant/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../../popup_reward.dart';
import '../../../../screens/loadingscreen.dart';
import '../../../constant/asset_images.dart';
import '../../../constant/custom_text_style.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';
import 'package:kbbc/new_ui/theme/app_typography.dart';

import '../pages/item_click.dart';

/// Card layout direction for ItemCard
enum ItemCardLayout {
  /// Vertical layout - image on top, text below
  vertical,

  /// Horizontal layout - image on left, text on right
  horizontal,
}

/// Card text style for ItemCard
enum ItemCardTextStyle {
  /// Plain text without panel background
  simple,

  /// White panel background for text (default)
  panel,
}

class ItemCard extends StatefulWidget {
  final String title;
  final String previewImagePath;
  final String actionDescription;
  final String itemType;
  final String sysId;
  final String transId;
  final String extUrl;
  final String description;
  final String startDate;
  final String endDate;
  final String compTag;
  final String ticket;
  final String status;
  final String smartCode;
  final String actionType;
  final String ticketCount;
  final String isPrintable;
  final String rewardActivationMessage;
  final String isStampCollected;
  final String maxStamp;
  final String stampExpDate;
  final String extCss;
  final ItemCardLayout layout;
  final ItemCardTextStyle textStyle;
  final double borderRadius;
  final double horizontalImageWidth;

  const ItemCard({
    super.key,
    required this.title,
    required this.previewImagePath,
    required this.actionDescription,
    required this.itemType,
    required this.sysId,
    required this.transId,
    required this.extUrl,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.compTag,
    required this.ticket,
    required this.status,
    required this.smartCode,
    required this.actionType,
    required this.ticketCount,
    required this.isPrintable,
    required this.rewardActivationMessage,
    required this.isStampCollected,
    required this.maxStamp,
    required this.stampExpDate,
    required this.extCss,
    this.layout = ItemCardLayout.vertical,
    this.textStyle = ItemCardTextStyle.panel, // Panel style is default
    this.borderRadius = 12.0,
    this.horizontalImageWidth = 120.0,
  });

  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  BuildContext? showHtmlPagePopUp;
  bool isInternetConnected = false;
  List<String> tempInterest = [];

  @override
  void initState() {
    super.initState();
    getInternet();
    parseCompTagInIsolate(widget.compTag).then((result) {
      if (mounted) {
        setState(() {
          tempInterest = result;
        });
      }
    });
  }

//   Future<void> _parseCompTag() async {
//   List<String> interests = await parseCompTagInIsolate(widget.compTag);
//   if (mounted) {
//     setState(() {
//       tempInterest = interests;
//     });
//   }
// }

  Future<void> getInternet() async {
    var data = await RXCommon.isInternetConnected();
    if (mounted) {
      setState(() {
        isInternetConnected = data;
      });
    }
  }

  /// ✅ File download moved to isolate
  Future<File> _downloadFile({
    required String url,
    required String filename,
    required String systemID,
  }) async {
    return await downloadFileDirectIsolate(
      url: url,
      filename: filename,
      systemID: systemID,
      itemType: widget.itemType,
    );
  }

  /// ✅ HTML and CSS reading moved to isolate
  Future showHtmlPage(String extractedHtml, String extractedCss) async {
    String dirPath = await RXP2AppSpecific.getdirPath();
    String htmlFilePath =
        '$dirPath/${Constant.systemID.toUpperCase()}_${widget.itemType.toUpperCase()}/$extractedHtml';
    String cssFilePath =
        '$dirPath/${Constant.systemID.toUpperCase()}_${widget.itemType.toUpperCase()}/$extractedCss';

    String patronAuthData = await readHtmlCssDirectIsolate(
      htmlPath: htmlFilePath,
      cssPath: cssFilePath,
    );
    if (!mounted) return;
    safePop(context, rootNavigator: true);
    PopUpWidgets.HtmlPagePopUp(context,
        title: widget.title,
        patronAuthData: patronAuthData,
        transId: widget.transId,
        previewImagePath: widget.previewImagePath,
        itemType: widget.itemType);
  }

  // ==================== VERTICAL LAYOUT ====================

  /// Vertical Panel style: Image on top with white panel below
  Widget _buildVerticalPanelStyle(Future<void> Function() onTap) {
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      onTap: () async {
        if (!GlobalController.isClickDisabled) {
          GlobalController.isClickDisabled = true;
          await onTap();
          GlobalController.isClickDisabled = false;
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
            vertical: 6, horizontal: Constant.padding05),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadow.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image with rounded corners at top only
              _buildNewImageSection(roundBottomCorners: false),

              // White panel below image
              _buildVerticalTextPanel(),
            ],
          ),
        ),
      ),
    );
  }

  /// Vertical Simple style: Image with text below (no panel)
  Widget _buildVerticalSimpleStyle(Future<void> Function() onTap) {
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      onTap: () async {
        if (!GlobalController.isClickDisabled) {
          GlobalController.isClickDisabled = true;
          await onTap();
          GlobalController.isClickDisabled = false;
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
            vertical: 6, horizontal: Constant.padding05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with all corners rounded
            _buildNewImageSection(roundBottomCorners: true),

            const SizedBox(height: 10),

            // Title
            Text(
              widget.title,
              style: AppTypography.cardTitle.copyWith(fontSize: 16),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            if (widget.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                _buildSubtitleText(),
                style: AppTypography.cardSubtitle.copyWith(
                  fontSize: 14,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==================== HORIZONTAL CAROUSEL LAYOUT ====================
  // Flexible height - image uses aspect ratio, panel is compact

  /// Horizontal Panel style: Image with aspect ratio, compact panel below
  Widget _buildHorizontalPanelStyle(Future<void> Function() onTap) {
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      onTap: () async {
        if (!GlobalController.isClickDisabled) {
          GlobalController.isClickDisabled = true;
          await onTap();
          GlobalController.isClickDisabled = false;
        }
      },
      child: Container(
        width: widget.horizontalImageWidth,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image with 2:1 aspect ratio
            _buildHorizontalImageSection(roundBottomCorners: false),

            // Compact panel at bottom
            _buildHorizontalTextPanel(),
          ],
        ),
      ),
    );
  }

  /// Horizontal Simple style: Image on top, text below (no panel)
  Widget _buildHorizontalSimpleStyle(Future<void> Function() onTap) {
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      onTap: () async {
        if (!GlobalController.isClickDisabled) {
          GlobalController.isClickDisabled = true;
          await onTap();
          GlobalController.isClickDisabled = false;
        }
      },
      child: Container(
        width: widget.horizontalImageWidth,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image on top - all corners rounded
            _buildHorizontalImageSection(roundBottomCorners: true),

            const SizedBox(height: 6),

            // Plain text below
            Text(
              widget.title,
              style: AppTypography.cardTitle.copyWith(fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (widget.description.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                _buildSubtitleText(),
                style: AppTypography.cardSubtitle.copyWith(
                  fontSize: 12,
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalImageSection({bool roundBottomCorners = true}) {
    final radius = roundBottomCorners
        ? BorderRadius.circular(widget.borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(widget.borderRadius),
            topRight: Radius.circular(widget.borderRadius),
          );

    return Stack(
      children: [
        ClipRRect(
          borderRadius: radius,
          child: AspectRatio(
            aspectRatio: 2.0, // 2:1 ratio
            child: _buildHorizontalImage(),
          ),
        ),

        // Badge on image
        if (widget.endDate.isNotEmpty || widget.status.isNotEmpty)
          Positioned(
            top: 8,
            left: 8,
            child: _buildSmallBadge(),
          ),
      ],
    );
  }

  Widget _buildHorizontalImage() {
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: AppColors.background,
          padding: const EdgeInsets.all(12),
          child: Center(
            child: Image.asset(
              fallbackLogo,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.card_giftcard,
                    size: 32, color: AppColors.textTertiary);
              },
            ),
          ),
        ),
        if (widget.previewImagePath.isNotEmpty)
          CachedNetworkImage(
            imageUrl: widget.previewImagePath,
            fit: BoxFit.cover,
            placeholder: (_, __) => const SizedBox.shrink(),
            errorWidget: (_, __, ___) => const SizedBox.shrink(),
          ),
      ],
    );
  }

  Widget _buildSmallBadge() {
    String badgeLabel =
        widget.endDate.isNotEmpty ? widget.endDate : widget.status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.navBar,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        badgeLabel,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }

  /// Text panel for horizontal carousel - compact
  Widget _buildHorizontalTextPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(widget.borderRadius),
          bottomRight: Radius.circular(widget.borderRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            style: AppTypography.cardTitle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (widget.description.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              _buildSubtitleText(),
              style: AppTypography.cardSubtitle.copyWith(
                fontSize: 12,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  /// Image section with badge
  Widget _buildNewImageSection({bool roundBottomCorners = true}) {
    final radius = roundBottomCorners
        ? BorderRadius.circular(widget.borderRadius)
        : BorderRadius.only(
            topLeft: Radius.circular(widget.borderRadius),
            topRight: Radius.circular(widget.borderRadius),
          );

    return Stack(
      children: [
        ClipRRect(
          borderRadius: radius,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: _buildNewImage(),
          ),
        ),

        // Badge on image (expiry or status)
        if (widget.endDate.isNotEmpty || widget.status.isNotEmpty)
          Positioned(
            top: 12,
            left: 12,
            child: _buildNewBadge(),
          ),

        // Ticket count badge
        if (widget.ticketCount.isNotEmpty && widget.ticketCount != '1')
          Positioned(
            top: 12,
            right: 12,
            child: _buildTicketCountBadge(),
          ),
      ],
    );
  }

  Widget _buildNewImage() {
    final fallbackLogo = AppColors.logoPath ??
        AppColors.splashLogoPath ??
        AppColors.defaultLogoPath;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Logo as background
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Image.asset(
              fallbackLogo,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.card_giftcard,
                  size: 48,
                  color: AppColors.textTertiary,
                );
              },
            ),
          ),
        ),
        // Network image on top
        if (widget.previewImagePath.isNotEmpty)
          CachedNetworkImage(
            imageUrl: widget.previewImagePath,
            fit: BoxFit.cover,
            placeholder: (_, __) => const SizedBox.shrink(),
            errorWidget: (_, __, ___) => const SizedBox.shrink(),
          ),
      ],
    );
  }

  Widget _buildNewBadge() {
    String badgeLabel =
        widget.endDate.isNotEmpty ? widget.endDate : widget.status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.navBar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        badgeLabel,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textOnDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTicketCountBadge() {
    final label = (widget.isPrintable == '1')
        ? 'TICKET(S) ${widget.ticketCount}'
        : (widget.isPrintable == '0')
            ? 'eTICKET(S) ${widget.ticketCount}'
            : 'x${widget.ticketCount}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalTextPanel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(widget.borderRadius),
          bottomRight: Radius.circular(widget.borderRadius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title
          Text(
            widget.title,
            style: AppTypography.cardTitle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (widget.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              _buildSubtitleText(),
              style: AppTypography.cardSubtitle.copyWith(
                fontSize: 14,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  String _buildSubtitleText() {
    final List<String> parts = [];
    if (widget.description.isNotEmpty) {
      parts.add(widget.description.length > 50
          ? '${widget.description.substring(0, 50)}...'
          : widget.description);
    }
    if (widget.endDate.isNotEmpty) {
      parts.add(widget.endDate);
    }
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    double widthInterest = 100, tempwidthInterest = -1;

    int childrenCount = 3;
    //  List<Widget> children = []..length = 3;
    Widget dividerWidget = const Divider(
      height: 119.0,
      thickness: 2,
      color: Colors.white,
    );
    List<Widget> children =
        List<Widget>.filled(childrenCount, dividerWidget, growable: true);
    MediaQueryData mediaQueryData = MediaQuery.of(context);
    int physicalWidth =
        (mediaQueryData.size.width * mediaQueryData.devicePixelRatio).floor();
    physicalWidth = physicalWidth - 50;
    for (int i = 0, pixelsLeft = physicalWidth; i < childrenCount; i++) {
      int columnWidth = (pixelsLeft / (childrenCount - i)).floor();
      if (i == 0) {
        columnWidth = 10;
      } else if (i == 2) {
        columnWidth = 119;
      }
      if (i == 1) {
        // ignore: unused_local_variable
        double devicewidth = mediaQueryData.devicePixelRatio;
        widthInterest = columnWidth / mediaQueryData.devicePixelRatio;
        children[i] = Container(
          width: columnWidth / mediaQueryData.devicePixelRatio,
          color: Theme.of(context).colorScheme.surface,
        );
      }

      pixelsLeft -= columnWidth;
    }
    List<dynamic> tempInterest = List<dynamic>.empty(growable: true);
    //interest.add(compTag);
    // interest.sort();
    // List<int> bytes = base64.decode(widget.compTag);

    // Convert bytes to a string
    // String interestt = utf8.decode(bytes);
    // Map<String, dynamic> jsonData = jsonDecode(interestt);

    // if (interestt.isNotEmpty) {
    //   Map<String, dynamic> jsonData = jsonDecode(interestt);
    //   // List<dynamic> interestList = jsonData['Interest'];

    //   tempInterest.clear();
    //   for (int i = 0; i < interestList.length; i++) {
    //     int length = interestList[i].toString().length;
    //     tempwidthInterest = length.toDouble() + 35;
    //     if (widthInterest - 20 > 0 && tempwidthInterest < widthInterest) {
    //       widthInterest = widthInterest - tempwidthInterest;
    //       tempInterest.add(interestList[i]);
    //     }
    //   }
    // }
    Future<void> onTap() async {
      try {
        String extractedHtml = '';
        String extractedCss = '';
        if (widget.status != "PENDING") {
          if (widget.itemType.toUpperCase() == 'MYOFFERS') {
            if (widget.extUrl.isNotEmpty && widget.extUrl.endsWith(".pdf")) {
              PdfViewerPopup.showPdfViewerPopup(
                  context, widget.extUrl, widget.title);
            } else if ((widget.extUrl.isNotEmpty &&
                widget.extUrl.endsWith(".html"))) {
              Uri uri = Uri.parse(widget.extUrl);
              List<String> pathSegments = uri.pathSegments;

              if (pathSegments.length >= 2) {
                extractedHtml = pathSegments.last;
                if (kDebugMode) {
                  debugPrint(
                      "Extracted part as string: $extractedHtml and ${Constant.systemID.toUpperCase()}");
                }
                if (kDebugMode) {
                  debugPrint("Invalid URL format");
                }
              }
              if (kDebugMode) {
                debugPrint("external html file is $extractedHtml.");
              }

              if (widget.extCss.isNotEmpty) {
                if (kDebugMode) {
                  debugPrint("css file is ${widget.extCss}");
                }

                RegExp regex = RegExp(r'/([^/]+\.css)$');

                // Extract the filename using the regular expression
                Match? match = regex.firstMatch(widget.extCss);

                extractedCss = match?.group(1) ?? "";
                if (kDebugMode) {
                  debugPrint("external CSS file is: $extractedCss");
                }
                openLoadingDialog(context);
                //for html
                await _downloadFile(
                    url: widget.extUrl,
                    filename: extractedHtml,
                    systemID: Constant.systemID.toUpperCase());

                ///for css
                await _downloadFile(
                    url: widget.extCss,
                    filename: extractedCss,
                    systemID: Constant.systemID.toUpperCase());

                await showHtmlPage(extractedHtml, extractedCss);
              }
            } else {
              String ticketCount = (widget.isPrintable == '1')
                  ? 'TICKET(S)  ${widget.ticketCount}'
                  : (widget.isPrintable == '0')
                      ? 'eTICKET(S)  ${widget.ticketCount}'
                      : '';
              widget.smartCode.isEmpty
                  ? PopUpWidgets.ticketWithOutQr(context,
                      title: widget.title,
                      content: widget.description,
                      imgUrl: widget.previewImagePath,
                      ticketCount: ticketCount)
                  : PopUpWidgets.ticketWithQr(context,
                      content: widget.title,
                      imgUrl: widget.previewImagePath,
                      qrData: widget.smartCode,
                      ticketCount: ticketCount);
            }
          } else {
            List itemInfoData = await Common.itemInfoTable
                .getItemInfoDataforItemType(
                    Constant.systemID, widget.itemType, widget.transId);

            bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
                widget.itemType, widget.transId);

            if (isExists) {
              if (itemInfoData.isNotEmpty) {
                String cssFileName =
                    itemInfoData.map((e) => e.cssFileName).join();
                String jsFileName =
                    itemInfoData.map((e) => e.jsFileName).join();
                final htmlPageContent = await RXP2AppSpecific.getItemContent(
                    widget.itemType, widget.transId, cssFileName, jsFileName);
                String updateInfoString =
                    await RXP2AppSpecific.frameUpdateInfoJSCode(
                        "", widget.itemType, "", "", "", widget.transId, "");
                if (!context.mounted) return;
                PersistentNavBarNavigator.pushNewScreen(
                  context,

                  screen: BrowserViewWidget(
                    title: widget.title,
                    htmlData: htmlPageContent.toString(),
                    hideStatus: false,
                    previewImagePath: widget.previewImagePath,
                    transId: widget.transId,
                    itemType: widget.itemType,
                    updateInfoString: updateInfoString,
                  ),
                  withNavBar: false, // OPTIONAL VALUE. True by default.
                );
              }
            } else {
              String errorMessage =
                  await Common.messageTable.getMessagesByCode('100');

              if (await RXCommon.isInternetConnected() == false) {
                if (!context.mounted) return;
                PopUpWidgets.iosStylePopup(context,
                    await RXP2AppSpecific.getSystemName(), errorMessage);
              } else {
                if (!context.mounted) return;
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
          }
        } else if (widget.status == "PENDING" && widget.smartCode.isEmpty) {
          if (widget.itemType.toUpperCase() == 'MYOFFERS') {
            String ticketCount = (widget.isPrintable == '1')
                ? 'TICKET(S)  ${widget.ticketCount}'
                : (widget.isPrintable == '0')
                    ? 'eTICKET(S)  ${widget.ticketCount}'
                    : '';
            widget.smartCode.isEmpty
                ? PopUpWidgets.ticketWithOutQr(context,
                    title: widget.title,
                    content: widget.description,
                    imgUrl: widget.previewImagePath,
                    ticketCount: ticketCount)
                : PopUpWidgets.ticketWithQr(context,
                    content: widget.title,
                    imgUrl: widget.previewImagePath,
                    qrData: widget.smartCode,
                    ticketCount: ticketCount);
          } else {
            List itemInfoData = await Common.itemInfoTable
                .getItemInfoDataforItemType(
                    Constant.systemID, widget.itemType, widget.transId);

            bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
                widget.itemType, widget.transId);

            if (isExists) {
              if (itemInfoData.isNotEmpty) {
                String cssFileName =
                    itemInfoData.map((e) => e.cssFileName).join();
                String jsFileName =
                    itemInfoData.map((e) => e.jsFileName).join();
                final htmlPageContent = await RXP2AppSpecific.getItemContent(
                    widget.itemType, widget.transId, cssFileName, jsFileName);
                String updateInfoString =
                    await RXP2AppSpecific.frameUpdateInfoJSCode(
                        "", widget.itemType, "", "", "", widget.transId, "");
                if (!context.mounted) return;
                PersistentNavBarNavigator.pushNewScreen(
                  context,

                  screen: BrowserViewWidget(
                    title: widget.title,
                    htmlData: htmlPageContent.toString(),
                    hideStatus: false,
                    previewImagePath: widget.previewImagePath,
                    transId: widget.transId,
                    itemType: widget.itemType,
                    updateInfoString: updateInfoString,
                  ),
                  withNavBar: false, // OPTIONAL VALUE. True by default.
                );
              }
            } else {
              String errorMessage =
                  await Common.messageTable.getMessagesByCode('100');

              if (await RXCommon.isInternetConnected() == false) {
                if (!context.mounted) return;
                PopUpWidgets.iosStylePopup(context,
                    await RXP2AppSpecific.getSystemName(), errorMessage);
              } else {
                if (!context.mounted) return;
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
          }
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    }

    // Handle layout and text style combinations
    if (widget.layout == ItemCardLayout.vertical) {
      if (widget.textStyle == ItemCardTextStyle.panel) {
        return _buildVerticalPanelStyle(onTap);
      } else {
        return _buildVerticalSimpleStyle(onTap);
      }
    } else {
      // Horizontal layout
      if (widget.textStyle == ItemCardTextStyle.panel) {
        return _buildHorizontalPanelStyle(onTap);
      } else {
        return _buildHorizontalSimpleStyle(onTap);
      }
    }

    // Note: Original legacy layout code below is kept for reference but not used
    // ignore: dead_code
    return FutureBuilder<void>(
        future: getInternet(),
        builder: (context, snapshot) {
          return InkWell(
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              onTap: () async {
                if (!GlobalController.isClickDisabled) {
                  GlobalController.isClickDisabled = true;
                  await onTap();
                  GlobalController.isClickDisabled = false;
                }
              },
              child: Column(
                children: [
                  const SizedBox(
                    height: 5,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: Constant.padding05, right: Constant.padding05),
                    child: Card(
                        color: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Constant.cornerRadius10),
                        ),
                        child: Row(children: <Widget>[
                          Container(
                            height: (widget.status == "PENDING")
                                ? 132
                                : Constant.cardHeight119,
                            width: Constant.cardWidth10,
                            decoration: BoxDecoration(
                              color: ThemeColors.secondaryColor,
                              // border: Border.all(width: .5, color: Colors.white),
                              borderRadius: const BorderRadius.only(
                                topLeft:
                                    Radius.circular(Constant.cornerRadius10),
                                bottomLeft:
                                    Radius.circular(Constant.cornerRadius10),
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.center,
                              child: RotatedBox(
                                quarterTurns: -1,
                                child: Text(
                                  (widget.isPrintable == '1')
                                      ? 'TICKET(S) - ${widget.ticketCount}'
                                      : (widget.isPrintable == '0')
                                          ? 'eTICKET(S) - ${widget.ticketCount}'
                                          : '',
                                  textScaler: const TextScaler.linear(1.0),

                                  // : 'POINTS(S)-${ticketCount}',
                                  style: CustomTextStyle.getsubTitleStyle(
                                    Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              color: Colors.white,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    left: Constant.padding10,
                                    bottom: Constant.padding05,
                                    right: Constant.padding10,
                                    top: Constant.padding05),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    SizedBox(
                                        height: Constant.cardHeight19,
                                        child: ListView.builder(
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          scrollDirection: Axis.horizontal,
                                          itemCount: tempInterest.length,
                                          itemBuilder:
                                              (BuildContext ctx, index) {
                                            return Column(children: <Widget>[
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    right: Constant.padding05),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: ThemeColors
                                                        .primaryColor,
                                                    borderRadius: BorderRadius
                                                        .circular(Constant
                                                            .cornerRadius10),
                                                  ),
                                                  height: Constant.cardHeight14,
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        left:
                                                            Constant.padding05,
                                                        right: Constant
                                                            .padding05), //apply padding to all four sides
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                        textScaler:
                                                            const TextScaler
                                                                .linear(1.0),
                                                        tempInterest[index]
                                                            .toString(),
                                                        // compTag.toUpperCase(),
                                                        textAlign:
                                                            TextAlign.center,

                                                        style: CustomTextStyle
                                                            .getInterestTagStyle(
                                                                Colors.white),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              )
                                            ]);
                                          },
                                        )),
                                    SizedBox(
                                      height: Constant.cardHeight20,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: Constant.borderWidth02),
                                        child: Align(
                                          alignment: Alignment.topLeft,
                                          child: Text(
                                            widget.title.toUpperCase(),
                                            textScaler:
                                                const TextScaler.linear(1.0),
                                            style: CustomTextStyle
                                                .getCompTitleStyle(
                                                    Colors.black),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: Constant.cardHeight48,
                                      child: Align(
                                        alignment: Alignment.topLeft,
                                        child: Text(
                                          widget.description,
                                          textScaler:
                                              const TextScaler.linear(1.0),
                                          style: CustomTextStyle.getDescStyle(
                                              Colors.black),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: (widget.status == "PENDING")
                                          ? 35
                                          : Constant.cardHeight22,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                            top: Constant.borderWidth02,
                                            bottom: Constant.borderWidth02),
                                        child: (widget.status == "PENDING")
                                            ? Align(
                                                alignment: Alignment.bottomLeft,
                                                child: Text(
                                                  textScaler:
                                                      const TextScaler.linear(
                                                          1.0),
                                                  widget
                                                      .rewardActivationMessage,
                                                  style: CustomTextStyle
                                                      .getDescStyle(
                                                          const Color.fromARGB(
                                                              255, 0, 0, 0)),
                                                ))
                                            : Align(
                                                alignment: Alignment.bottomLeft,
                                                child: Text(
                                                  textScaler:
                                                      const TextScaler.linear(
                                                          1.0),
                                                  widget.endDate,
                                                  style: CustomTextStyle
                                                      .getDescStyle(
                                                          Colors.black),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                )),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            height: (widget.status == "PENDING")
                                ? 132
                                : Constant.cardHeight119,
                            width: Constant.cardHeight119,
                            color: Colors.transparent,
                            child: Stack(children: <Widget>[
                              Container(
                                height: (widget.status == "PENDING")
                                    ? 132
                                    : Constant.cardHeight119,
                                width: Constant.cardWidth120,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  border: Border.all(
                                      color: Colors.white,
                                      width: Constant.borderWidth13),
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(
                                        Constant.cornerRadius10),
                                    bottomRight: Radius.circular(
                                        Constant.cornerRadius10),
                                  ),
                                ),
                              ),
                              Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Center(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        // color: Colors.yellow,
                                        border: Border.all(
                                            color: const Color.fromARGB(
                                                255, 255, 255, 255),
                                            width: Constant.borderWidth02),
                                        borderRadius: BorderRadius.circular(
                                            Constant.cornerRadius18),
                                      ),
                                      height: (widget.status == "PENDING")
                                          ? 132
                                          : Constant.cardHeight98,
                                      width: Constant.cardHeight98,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                            Constant.cornerRadius12),
                                        child: isInternetConnected
                                            ? FadeInImage(
                                                placeholder: AssetImage(
                                                    AppColors.logoPath ??
                                                        AppColors
                                                            .splashLogoPath ??
                                                        AppColors
                                                            .defaultLogoPath),
                                                image: NetworkImage(
                                                    widget.previewImagePath),
                                                imageErrorBuilder: (context,
                                                    error, stackTrace) {
                                                  return Container(
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppColors.background,
                                                      border: Border.all(
                                                        color: AppColors.primary
                                                            .withValues(
                                                                alpha: 0.3),
                                                        width: 1,
                                                      ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    child: Image.asset(
                                                      AppColors.logoPath ??
                                                          AppColors
                                                              .splashLogoPath ??
                                                          AppColors
                                                              .defaultLogoPath,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  );
                                                },
                                              )
                                            : Image.asset(
                                                AppImages.placholderImagepath),
                                      ),
                                    ),
                                  ),

                                  if (widget.status == "PENDING")
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12.0),
                                      child: Container(
                                        height: 30,
                                        width: 100,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFe77800),
                                          borderRadius: const BorderRadius.only(
                                              bottomLeft: Radius.circular(9),
                                              bottomRight: Radius.circular(9)),
                                          border: Border.all(
                                            width: Constant.borderWidth02,
                                            color: const Color(0xFFe77800),
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            widget.status,
                                            textScaler:
                                                const TextScaler.linear(1.0),
                                            textAlign: TextAlign.center,
                                            style: CustomTextStyle.getDescStyle(
                                                Colors.white),
                                            maxLines: Constant.maxLines02,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ),

                                  // if (status.isNotEmpty)
                                  //   Align(
                                  //     alignment: Alignment.bottomCenter,
                                  //     child: Padding(
                                  //       padding: EdgeInsets.symmetric(vertical: 10),
                                  //       child: Container(
                                  //         constraints: const BoxConstraints(
                                  //           maxHeight: Constant
                                  //               .cardWidth10, // Set the maximum width for the container
                                  //           maxWidth: Constant
                                  //               .cardHeight98, // Set the maximum width for the container
                                  //         ),
                                  //         decoration: const BoxDecoration(
                                  //           color: ThemeColors.primaryColor,
                                  //           borderRadius: BorderRadius.only(
                                  //             bottomRight: Radius.circular(
                                  //                 Constant.cornerRadius08),
                                  //             bottomLeft: Radius.circular(
                                  //                 Constant.cornerRadius08),
                                  //           ),
                                  //         ),
                                  //         child: Center(
                                  //           child: Padding(
                                  //             padding: const EdgeInsets.symmetric(
                                  //                 horizontal:
                                  //                     8.0), // Add padding if needed
                                  //             child: Text(textScaler: const TextScaler.linear(1.0),
                                  //               status,
                                  //               style:
                                  //                   CustomTextStyle.getCompTitleStyle(
                                  //                       Colors.black),
                                  //             ),
                                  //           ),
                                  //         ),
                                  //       ),
                                  //     ),
                                  //   ),
                                ],
                              ),
                              Center(
                                child: Container(
                                  // height: Constant.cardHeight104,
                                  // width: Constant.cardHeight104,
                                  decoration: BoxDecoration(
                                    // color: Colors.yellow,
                                    border: Border.all(
                                        color: Colors.white,
                                        width: Constant.borderWidth13),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                              ),
                            ]),
                          ),
                        ])),
                  )
                ],
              ));
        });
  }

//   Future<List<String>> parseCompTagInIsolate(String compTag) async {
//   final p = ReceivePort();
//   await Isolate.spawn(_decodeCompTagIsolate, [p.sendPort, compTag]);
//   final result = await p.first as List<String>;
//   return result;
// }

// void _decodeCompTagIsolate(List<dynamic> params) {
//   SendPort sendPort = params[0];
//   String compTag = params[1];
//   List<String> output = [];

//   try {
//     List<int> bytes = base64.decode(compTag);
//     String decodedStr = utf8.decode(bytes);
//     if (decodedStr.isNotEmpty) {
//       Map<String, dynamic> jsonData = jsonDecode(decodedStr);
//       List<dynamic> interestList = jsonData['Interest'];
//       double widthInterest = 100, tempwidthInterest = -1;

//       for (int i = 0; i < interestList.length; i++) {
//         int length = interestList[i].toString().length;
//         tempwidthInterest = length.toDouble() + 35;
//         if (widthInterest - 20 > 0 && tempwidthInterest < widthInterest) {
//           widthInterest -= tempwidthInterest;
//           output.add(interestList[i].toString());
//         }
//       }
//     }
//   } catch (_) {
//     // safely ignore errors
//   }

//   sendPort.send(output);
}

Future<File> downloadFileDirectIsolate({
  required String url,
  required String filename,
  required String systemID,
  required String itemType,
}) async {
  final p = ReceivePort();
  await Isolate.spawn(downloadFileIsolate, [
    p.sendPort,
    {
      'url': url,
      'filename': filename,
      'systemID': systemID,
      'itemType': itemType,
    }
  ]);
  final path = await p.first as String;
  return File(path);
}

void downloadFileIsolate(List<dynamic> params) async {
  SendPort sendPort = params[0];
  Map<String, dynamic> args = params[1];
  final httpClient = HttpClient();
  final request = await httpClient.getUrl(Uri.parse(args['url']));
  final response = await request.close();
  final bytes = await consolidateHttpClientResponseBytes(response);

  String tempDocumentsDirectoryPath = await RedeemxDB.getAppDataRootDirectory();
  final directoryName = '${args['systemID']}_${args['itemType']}';
  final directory = Directory('$tempDocumentsDirectoryPath/$directoryName');
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  final file = File('${directory.path}/${args['filename']}');
  await file.writeAsBytes(bytes);
  sendPort.send(file.path);
}

Future<String> readHtmlCssDirectIsolate({
  required String htmlPath,
  required String cssPath,
}) async {
  final p = ReceivePort();
  await Isolate.spawn(readHtmlCssIsolate, [
    p.sendPort,
    {
      'htmlPath': htmlPath,
      'cssPath': cssPath,
    }
  ]);
  final result = await p.first as String;
  return result;
}

void readHtmlCssIsolate(List<dynamic> params) async {
  SendPort sendPort = params[0];
  Map<String, String> args = params[1];
  File pageHtmlFile = File(args['htmlPath']!);
  File cssHtmlFile = File(args['cssPath']!);

  String htmlContent = await pageHtmlFile.readAsString();
  String cssContent = await cssHtmlFile.readAsString();
  sendPort.send(htmlContent + cssContent);
}

Future<List<String>> parseCompTagInIsolate(String compTag) async {
  final p = ReceivePort();
  await Isolate.spawn(_decodeCompTagIsolate, [p.sendPort, compTag]);
  final result = await p.first as List<String>;
  return result;
}

void _decodeCompTagIsolate(List<dynamic> params) {
  final SendPort sendPort = params[0] as SendPort;
  final String compTag = params[1] as String;
  final List<String> output = [];

  try {
    final bytes = base64.decode(compTag);
    final decodedStr = utf8.decode(bytes);
    if (decodedStr.isNotEmpty) {
      final jsonData = jsonDecode(decodedStr) as Map<String, dynamic>;
      final interestList = (jsonData['Interest'] ?? []) as List<dynamic>;
      double widthInterest = 100;

      for (final item in interestList) {
        final length = item.toString().length;
        final tempWidth = length.toDouble() + 35;
        if (widthInterest - 20 > 0 && tempWidth < widthInterest) {
          widthInterest -= tempWidth;
          output.add(item.toString());
        }
      }
    }
  } catch (_) {}
  sendPort.send(output);
}

// /// ✅ Helper function for downloading file in isolate
// Future<File> computeDownloadFile(Map<String, dynamic> args) async {
//   final httpClient = HttpClient();
//   final request = await httpClient.getUrl(Uri.parse(args['url']));
//   final response = await request.close();
//   final bytes = await consolidateHttpClientResponseBytes(response);

//   String tempDocumentsDirectoryPath = await RedeemxDB.getAppDataRootDirectory();
//   final directoryName = '${args['systemID']}_${args['itemType']}';
//   final directory = Directory('$tempDocumentsDirectoryPath/$directoryName');
//   if (!await directory.exists()) {
//     await directory.create(recursive: true);
//   }

//   final file = File('${directory.path}/${args['filename']}');
//   await file.writeAsBytes(bytes);
//   return file;
// }

// /// ✅ Helper function for reading and concatenating HTML and CSS in isolate
// Future<String> computeReadHtmlAndCss(Map<String, String> args) async {
//   File pageHtmlFile = File(args['htmlPath']!);
//   File cssHtmlFile = File(args['cssPath']!);

//   String htmlContent = await pageHtmlFile.readAsString();
//   String cssContent = await cssHtmlFile.readAsString();
//   return htmlContent + cssContent;
// }
