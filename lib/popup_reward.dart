import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';
import 'package:wtlc/app_imports.dart';

import '../app/constant/asset_images.dart';
import 'common/widget/svg_image.dart';

class PdfViewerPopup {
  static BuildContext? showPdfViewerPopupContext;

  static void showPdfViewerPopup(
      BuildContext context, String url, String title) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        showPdfViewerPopupContext = context;
        return Dialog(
          // shape: RoundedRectangleBorder(
          //   borderRadius: BorderRadius.circular(16.0),
          // ),
          insetPadding: const EdgeInsets.only(
              top: 56.0, left: 20, right: 20, bottom: 100),
          // shape: RoundedRectangleBorder(
          //   borderRadius: BorderRadius.circular(16.0),
          // ),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: ThemeColors.borderColor, // Set the border color
                width: 8.0, // Set the border width
              ),
            ),
            child: Stack(
              children: [
                // PDFViewer content
                PDFViewerCachedFromUrl(
                  url: url,
                  title: title,
                ),
                // Close button in the top-right corner
                Positioned(
                  top: 8.0,
                  right: 8.0,
                  child: GestureDetector(
                    onTap: () {
                      safePop(context);
                    },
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PDFViewerCachedFromUrl extends StatelessWidget {
  const PDFViewerCachedFromUrl(
      {super.key, required this.url, required this.title});

  final String title;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: BaseScaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: const PDF().cachedFromUrl(
              url,
              placeholder: (double progress) => Center(
                child: Platform.isAndroid
                    ? CircularProgressIndicator(
                        backgroundColor:
                            const Color.fromARGB(42, 255, 255, 255),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                        value: progress,
                      )
                    : const CupertinoActivityIndicator(
                        radius: 14,
                        color: Colors.white,
                      ),
              ),
              errorWidget: (dynamic error) => Center(
                child: Text(error.toString()),
              ),
            ),
          )),
    );
  }
}
