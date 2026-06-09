import 'package:kbbc/app_imports.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:kbbc/popup_browser.dart';
import 'package:kbbc/popup_reward.dart';
import 'package:kbbc/registerpage/browserviewwidget.dart';
import 'package:kbbc/app/presentation/common/pages/quickViewClick.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../constant/asset_images.dart';
import '../../../constant/custom_text_style.dart';

class ItemInterest extends StatefulWidget {
  final String title;
  final String previewImagePath;
  final String actionDescription;
  final String itemType;
  final String sysId;
  final String transId;
  final String extUrl;
  final String description;
  final String ticketCount;
  final String actionType;
  final String smartCode;
  final String transactionDetailID;
  final String isPrintable;
  final String status;
  final String extCss;
  const ItemInterest(
      {super.key,
      required this.title,
      required this.previewImagePath,
      required this.actionDescription,
      required this.itemType,
      required this.sysId,
      required this.transId,
      required this.extUrl,
      required this.description,
      required this.ticketCount,
      required this.actionType,
      required this.smartCode,
      required this.transactionDetailID,
      required this.isPrintable,
      required this.status,
      required this.extCss});

  @override
  State<ItemInterest> createState() => _ItemInterestState();
}

class _ItemInterestState extends State<ItemInterest> {
  final bool _isButtonDisabled = false;

  Future<void> onTap() async {
    try {
      if (widget.status != "PENDING") {
        var open = false;
        List itemInfoData = await Common.itemInfoTable
            .getItemInfoDataforItemType(
                Constant.systemID, widget.itemType, widget.transId);
        bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
            widget.itemType, widget.transId);

        if (isExists) {
          if (itemInfoData.isNotEmpty && !open) {
            open = true;

            String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
            String jsFileName = itemInfoData.map((e) => e.jsFileName).join();
            final htmlPageContent = await RXP2AppSpecific.getItemContent(
                widget.itemType, widget.transId, cssFileName, jsFileName);
            String updateInfoString =
                await RXP2AppSpecific.frameUpdateInfoJSCode('', widget.itemType,
                    '', '', '', widget.transId, widget.transactionDetailID);
            debugPrint(updateInfoString);
            if (!mounted) return;
            await PersistentNavBarNavigator.pushNewScreen(
              context,

              screen: BrowserViewWidget(
                  title: widget.title,
                  htmlData: htmlPageContent.toString(),
                  hideStatus: false,
                  previewImagePath: widget.previewImagePath,
                  transId: widget.transId,
                  itemType: widget.itemType),
              withNavBar: false, // OPTIONAL VALUE. True by default.
            ).then((value) => open = false);
          }
        } else {
          String errorMessage =
              await Common.messageTable.getMessagesByCode('100');

          if (await RXCommon.isInternetConnected() == false &&
              widget.itemType != 'MYOFFERS') {
            if (!mounted) return; //RX_TESTING
            PopUpWidgets.iosStylePopup(
                context, await RXP2AppSpecific.getSystemName(), errorMessage);
          } else {
            String extractedHtml = '';
            String extractedCss = '';
            if (widget.itemType == 'MYOFFERS') {
              if (widget.extUrl.isNotEmpty && widget.extUrl.endsWith(".pdf")) {
                if (!mounted) return; //RX_TESTING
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
                  if (!mounted) return;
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
                if (!mounted) return;
                widget.smartCode == ''
                    ? PopUpWidgets.ticketWithOutQr(context,
                        title: widget.title,
                        content: widget.description,
                        imgUrl: widget.previewImagePath,
                        ticketCount: widget.isPrintable == '1'
                            ? 'TICKET(S)  ${widget.ticketCount}'
                            : widget.isPrintable == '0'
                                ? 'eTICKET(S)  ${widget.ticketCount}'
                                : '')
                    : PopUpWidgets.ticketWithQr(context,
                        content: widget.description,
                        imgUrl: widget.previewImagePath,
                        qrData: widget.smartCode,
                        ticketCount: widget.isPrintable == '1'
                            ? 'TICKET(S)  ${widget.ticketCount}'
                            : widget.isPrintable == '0'
                                ? 'eTICKET(S)  ${widget.ticketCount}'
                                : '');
              }
            } else {
              if (!mounted) return;
              if (!_isButtonDisabled && !open) {
                open = true;

                // setState(() {
                //   _isButtonDisabled = true;
                // });
                await handleQuickClickItem(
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
                        widget.transactionDetailID)
                    .then((value) => open = false);
                //       .then((value) {
                // setState(() {
                //   _isButtonDisabled = false;
                // });
                // });
              }
            }
          }

          // PopUpWidgets.ticketWithQr(context,
          //     qrData: '293804537584435345435',
          //     content: widget.description,
          //     imgUrl: widget.previewImagePath);
          // PopUpWidgets.ticketSuccess(context,
          //     content: widget.description,
          //     imgUrl: widget.previewImagePath,
          //     title: widget.title);
          // PopUpWidgets.gameFailure(context, name: 'Sivakumar Chidambaram');
          // PopUpWidgets.gameSuccessTicket(context, ticket: '1000000000');
          // PopUpWidgets.beaconPopUp(context,

          //     content:
          //         'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industrys standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged.',
          //     title: 'Lorem Ipsum is simply dummy');
          // PopUpWidgets.invalidPopUp(context,
          //     buttonName: 'Close',
          //     content:
          //         'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industrys standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.');
        }
      } else if (widget.status != "PENDING" && widget.smartCode.isEmpty) {
        var open = false;
        List itemInfoData = await Common.itemInfoTable
            .getItemInfoDataforItemType(
                Constant.systemID, widget.itemType, widget.transId);
        bool isExists = await RXP2AppSpecific.checkItemContentAvailable(
            widget.itemType, widget.transId);

        if (isExists) {
          if (itemInfoData.isNotEmpty && !open) {
            open = true;

            String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
            String jsFileName = itemInfoData.map((e) => e.jsFileName).join();
            final htmlPageContent = await RXP2AppSpecific.getItemContent(
                widget.itemType, widget.transId, cssFileName, jsFileName);
            if (!mounted) return;
            await PersistentNavBarNavigator.pushNewScreen(
              context,

              screen: BrowserViewWidget(
                  title: widget.title,
                  htmlData: htmlPageContent.toString(),
                  hideStatus: false,
                  previewImagePath: widget.previewImagePath,
                  transId: widget.transId,
                  itemType: widget.itemType),
              withNavBar: false, // OPTIONAL VALUE. True by default.
            ).then((value) => open = false);
          }
        } else {
          String errorMessage =
              await Common.messageTable.getMessagesByCode('100');

          if (await RXCommon.isInternetConnected() == false &&
              widget.itemType != 'MYOFFERS') {
            if (!mounted) return; //RX_TESTING
            PopUpWidgets.iosStylePopup(
                context, await RXP2AppSpecific.getSystemName(), errorMessage);
          } else {
            if (!mounted) return; //RX_TESTING
            if (widget.itemType == 'MYOFFERS') {
              widget.smartCode == ''
                  ? PopUpWidgets.ticketWithOutQr(context,
                      title: widget.title,
                      content: widget.description,
                      imgUrl: widget.previewImagePath,
                      ticketCount: widget.isPrintable == '1'
                          ? 'TICKET(S)  ${widget.ticketCount}'
                          : widget.isPrintable == '0'
                              ? 'eTICKET(S)  ${widget.ticketCount}'
                              : '')
                  : PopUpWidgets.ticketWithQr(context,
                      content: widget.description,
                      imgUrl: widget.previewImagePath,
                      qrData: widget.smartCode,
                      ticketCount: widget.isPrintable == '1'
                          ? 'TICKET(S)  ${widget.ticketCount}'
                          : widget.isPrintable == '0'
                              ? 'eTICKET(S)  ${widget.ticketCount}'
                              : '');
            } else {
              if (!_isButtonDisabled && !open) {
                open = true;

                // setState(() {
                //   _isButtonDisabled = true;
                // });
                await handleQuickClickItem(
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
                        widget.transactionDetailID)
                    .then((value) => open = false);
                //       .then((value) {
                // setState(() {
                //   _isButtonDisabled = false;
                // });
                // });
              }
            }
          }

          // PopUpWidgets.ticketWithQr(context,
          //     qrData: '293804537584435345435',
          //     content: widget.description,
          //     imgUrl: widget.previewImagePath);
          // PopUpWidgets.ticketSuccess(context,
          //     content: widget.description,
          //     imgUrl: widget.previewImagePath,
          //     title: widget.title);
          // PopUpWidgets.gameFailure(context, name: 'Sivakumar Chidambaram');
          // PopUpWidgets.gameSuccessTicket(context, ticket: '1000000000');
          // PopUpWidgets.beaconPopUp(context,

          //     content:
          //         'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industrys standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged.',
          //     title: 'Lorem Ipsum is simply dummy');
          // PopUpWidgets.invalidPopUp(context,
          //     buttonName: 'Close',
          //     content:
          //         'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industrys standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.');
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<File> _downloadFile({
    required String url,
    required String filename,
    required String systemID,
  }) async {
    final httpClient = HttpClient();
    final request = await httpClient.getUrl(Uri.parse(url));
    final response = await request.close();
    final bytes = await consolidateHttpClientResponseBytes(response);
    String tempDocumentsDirectoryPath =
        await RedeemxDB.getAppDataRootDirectory();
    final directoryName = '${systemID}_${widget.itemType}';
    final directory = Directory('$tempDocumentsDirectoryPath/$directoryName');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final file = File('${directory.path}/$filename');
    await file.writeAsBytes(bytes);

    if (kDebugMode) {
      debugPrint(
          '-----------------------------------------------------------------------------------------------------------------------------------------------');
    }
    if (kDebugMode) {
      // var r = widget.itemType;
      debugPrint("Downloaded file is ======$file ");
    }

    return file;
  }

  Future showHtmlPage(String extractedHtml, String extractedCss) async {
    String dirPath = await RXP2AppSpecific.getdirPath();
    String htmlFilePath =
        '$dirPath/${Constant.systemID.toUpperCase()}_${widget.itemType.toUpperCase()}/$extractedHtml';
    String cssFilePath =
        '$dirPath/${Constant.systemID.toUpperCase()}_${widget.itemType.toUpperCase()}/$extractedCss';

    File pageHtmlFile = File(htmlFilePath);
    File cssHtmlFile = File(cssFilePath);

    String htmlContent = await pageHtmlFile.readAsString();
    String cssContent = await cssHtmlFile.readAsString();
    String patronAuthData = htmlContent + cssContent;
    // Proceed with further actions using patronAuthData
    if (!mounted) return;
    safePop(context, rootNavigator: true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,

          insetPadding: const EdgeInsets.only(
              top: 56.0, left: 20, right: 20, bottom: 100),
          // shape: RoundedRectangleBorder(
          //   borderRadius: BorderRadius.circular(16.0),
          // ),

          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: ThemeColors.secondaryColor, // Set the border color
                width: 8.0, // Set the border width
              ),
            ),
            child: Stack(
              children: [
                // PDFViewer content
                // PDFViewerCachedFromUrl(url: url, title: title),
                PopUpBrowserViewWidget(
                  title: widget.title,
                  htmlData: patronAuthData,
                  hideStatus: false,
                  previewImagePath: widget.previewImagePath,
                  transId: widget.transId,
                  itemType: widget.itemType,
                  updateInfoString: "",
                ),

                // Close button in the top-right corner
                Positioned(
                  top: 8.0,
                  right: 8.0,
                  child: IconButton(
                    highlightColor: Colors.transparent,
                    splashColor: Colors.transparent,
                    icon: svgPicture(
                      assetPath: DefaulImage.gameClose,
                      color: ThemeColors.primaryColor,
                      height: 30.w,
                      fit: BoxFit.contain,
                    ),
                    onPressed: () async {
                      safePop(context, rootNavigator: true);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (kDebugMode) {
      debugPrint("irukura file is '$pageHtmlFile' and $cssHtmlFile");
    }
  }

  static final customCacheManager = CacheManager(Config('customCacheKey',
      stalePeriod: const Duration(days: 15), maxNrOfCacheObjects: 100));

  @override
  Widget build(BuildContext context) {
    return InkWell(
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashColor: const Color.fromARGB(0, 0, 0, 0),
        focusColor: const Color.fromARGB(0, 0, 0, 0),
        hoverColor: const Color.fromARGB(0, 0, 0, 0),
        highlightColor: const Color.fromARGB(0, 0, 0, 0),
        onTap: () async {
          if (!GlobalController.isClickDisabled) {
            GlobalController.isClickDisabled = true;
            await onTap();
            GlobalController.isClickDisabled = false;
          }
        },
        child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(
                  left: Constant.padding10, top: Constant.padding05),
              child: Column(children: <Widget>[
                Container(
                  height: Constant.imageHeight,
                  width: Constant.imageHeight,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius:
                        BorderRadius.circular(Constant.cornerRadius12),
                    border: Border.all(
                      width: Constant.borderWidth02,
                      color: ThemeColors.borderColor,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: CachedNetworkImage(
                          cacheManager: customCacheManager,
                          errorWidget: (context, url, error) => Container(
                            decoration: BoxDecoration(
                              color: AppColors.background,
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
                            ),
                          ),
                          placeholder: (context, url) => Container(
                            color: AppColors.background,
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          imageUrl: widget.previewImagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (widget.status == "PENDING")
                        Container(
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
                          child: Text(
                            widget.status,
                            textScaler: const TextScaler.linear(1.0),
                            textAlign: TextAlign.center,
                            style: CustomTextStyle.getDescStyle(Colors.white),
                            maxLines: Constant.maxLines02,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: Constant.imageHeight,
                    color: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.only(
                          top: Constant
                              .padding05), //apply padding to all four sides
                      child: Text(
                        widget.title,
                        textScaler: const TextScaler.linear(1.0),
                        textAlign: TextAlign.center,
                        style: CustomTextStyle.getDescStyle(Colors.white),
                        maxLines: Constant.maxLines02,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ]),
            )));
  }
}
