import 'package:kbbc/app_imports.dart';
import 'dart:async';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';

import '../../../constant/custom_text_style.dart';

class PdfViewer extends StatelessWidget {
  const PdfViewer({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'flutter_cached_pdfview Demo',
          textScaler: TextScaler.linear(1.0),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<dynamic>(
                builder: (_) => const PDFViewerFromUrl(
                  url:
                      'https://irp.cdn-website.com/cad37d84/files/uploaded/2022_23%20ANNUAL%20REPORT%20Final.pdf',
                ),
              ),
            ),
            child: const Text(
              'PDF From Url',
              textScaler: TextScaler.linear(1.0),
            ),
          ),
          // TextButton(
          //   onPressed: () => Navigator.push(
          //     context,
          //     MaterialPageRoute<dynamic>(
          //       builder: (_) =>  PDFViewerCachedFromUrl(
          //         url:
          //             'https://irp.cdn-website.com/cad37d84/files/uploaded/2022_23%20ANNUAL%20REPORT%20Final.pdf',
          //       ),
          //     ),
          //   ),
          //   child: const Text(textScaler: const TextScaler.linear(1.0),'Cashed PDF From Url'),
          // ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<dynamic>(
                builder: (_) => PDFViewerFromAsset(
                  pdfAssetPath: 'assets/pdf/file-example.pdf',
                ),
              ),
            ),
            child: const Text(
              'PDF From Asset',
              textScaler: TextScaler.linear(1.0),
            ),
          ),
        ],
      ),
    );
  }
}

class PDFViewerFromUrl extends StatelessWidget {
  const PDFViewerFromUrl({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'PDF From Url',
          textScaler: TextScaler.linear(1.0),
        ),
      ),
      body: const PDF().fromUrl(
        url,
        placeholder: (double progress) => Center(
            child: Text(
          '$progress %',
          textScaler: const TextScaler.linear(1.0),
        )),
        errorWidget: (dynamic error) => Center(
            child: Text(
          error.toString(),
          textScaler: const TextScaler.linear(1.0),
        )),
      ),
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
    RXP2AppSpecific.browserViewInnerContext = context;
    RXP2AppSpecific.updateStopthisContext = 'updateStopthisContext';
    return Container(
        decoration: BoxDecoration(
            color: AppColors.background,
            image: DecorationImage(
                image: AssetImage(
                    AppColors.loadingBgPath ?? AppColors.defaultLoadingBgPath),
                fit: BoxFit.cover)),
        child: BaseScaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            surfaceTintColor: Colors.transparent,
            centerTitle: true,
            automaticallyImplyLeading: false,
            title: Text(
              title,
              textScaler: const TextScaler.linear(1.0),
              style: CustomTextStyle.getAppBarTitleStyle(AppColors.textPrimary),
            ),
            leading: InkWell(
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              onTap: () {
                safePop(context);
              },
              child: const Padding(
                padding: EdgeInsets.all(12.0),
                child: Icon(
                  Icons.close_rounded,
                  color: Color(0xFF1A1A1A), // Always dark
                  size: 28,
                ),
              ),
            ),
            actions: <Widget>[
              Visibility(
                visible: false,
                child: IconButton(
                  icon: Icon(
                    Icons.share_rounded,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () async {
                    // if (await Common.userInfoTable.isRegistered()) {
                    //   if (!context.mounted) return;
                    //   PopUpWidgets.shareLink(
                    //       context, widget.itemType, widget.transId, widget.title);
                    // } else {

                    // if (!context.mounted) return;
                    // PersistentNavBarNavigator.pushNewScreen(
                    //   context,
                    //   screen: CustomWidgetExample(
                    //     menuScreenContext: context,
                    //     // dirPath: widget.dirPath,
                    //     initIndex: 4,
                    //   ),
                    //   withNavBar: false, // OPTIONAL VALUE. True by default.
                    //   pageTransitionAnimation: PageTransitionAnimation.cupertino,
                    // );
                    // }
                    /*    onPressed: () async {
                          
                           const url = "https://pub.dev/packages/share_plus/example";
                          await Share.share(url);  */
                    //  PopUpWidgets.shareLink(context,widget.itemType,widget.transId);
                    // do something
                  },
                ),
              )
            ],
            backgroundColor: AppColors.background,
            shadowColor: Colors.transparent,
          ),
          body: const PDF(preventLinkNavigation: true).cachedFromUrl(
            url,
            placeholder: (double progress) => Center(
              child: Platform.isAndroid
                  ? CircularProgressIndicator(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primary),
                    )
                  : CupertinoActivityIndicator(
                      radius: 14,
                      color: AppColors.primary,
                    ),
            ),
          ),
        ));
  }
}

class PDFViewerFromAsset extends StatelessWidget {
  PDFViewerFromAsset({super.key, required this.pdfAssetPath});
  final String pdfAssetPath;
  final Completer<PDFViewController> _pdfViewController =
      Completer<PDFViewController>();
  final StreamController<String> _pageCountController =
      StreamController<String>();

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'PDF From Asset',
          textScaler: TextScaler.linear(1.0),
        ),
        actions: <Widget>[
          StreamBuilder<String>(
              stream: _pageCountController.stream,
              builder: (_, AsyncSnapshot<String> snapshot) {
                if (snapshot.hasData) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue[900],
                      ),
                      child: Text(
                        snapshot.data!,
                        textScaler: const TextScaler.linear(1.0),
                      ),
                    ),
                  );
                }
                return const SizedBox();
              }),
        ],
      ),
      body: PDF(
        enableSwipe: true,
        swipeHorizontal: true,
        autoSpacing: false,
        pageFling: false,
        onPageChanged: (int? current, int? total) =>
            _pageCountController.add('${current! + 1} - $total'),
        onViewCreated: (PDFViewController pdfViewController) async {
          _pdfViewController.complete(pdfViewController);
          final int currentPage = await pdfViewController.getCurrentPage() ?? 0;
          final int? pageCount = await pdfViewController.getPageCount();
          _pageCountController.add('${currentPage + 1} - $pageCount');
        },
      ).fromAsset(
        pdfAssetPath,
        errorWidget: (dynamic error) => Center(
            child: Text(
          error.toString(),
          textScaler: const TextScaler.linear(1.0),
        )),
      ),
      floatingActionButton: FutureBuilder<PDFViewController>(
        future: _pdfViewController.future,
        builder: (_, AsyncSnapshot<PDFViewController> snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            return Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                FloatingActionButton(
                  heroTag: '-',
                  child: const Text(
                    '-',
                    textScaler: TextScaler.linear(1.0),
                  ),
                  onPressed: () async {
                    final PDFViewController pdfController = snapshot.data!;
                    final int currentPage =
                        (await pdfController.getCurrentPage())! - 1;
                    if (currentPage >= 0) {
                      await pdfController.setPage(currentPage);
                    }
                  },
                ),
                FloatingActionButton(
                  heroTag: '+',
                  child: const Text(
                    '+',
                    textScaler: TextScaler.linear(1.0),
                  ),
                  onPressed: () async {
                    final PDFViewController pdfController = snapshot.data!;
                    final int currentPage =
                        (await pdfController.getCurrentPage())! + 1;
                    final int numberOfPages =
                        await pdfController.getPageCount() ?? 0;
                    if (numberOfPages > currentPage) {
                      await pdfController.setPage(currentPage);
                    }
                  },
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
