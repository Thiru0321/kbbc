import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:wtlc/app/constant/custom_text_style.dart';
import 'package:wtlc/common/webview_error_helper.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';
import '../../../../app_imports.dart';

class MyWebView extends StatefulWidget {
  final String locationUrl;
  final String title;

  const MyWebView({
    super.key,
    required this.locationUrl,
    required this.title,
  });

  @override
  _MyWebViewState createState() => _MyWebViewState();
}

class _MyWebViewState extends State<MyWebView> {
  InAppWebViewController? webViewController;
  bool isLoading = true;

  @override
  void dispose() {
    // Reset isBubblePage when webview is disposed to prevent incorrect navigation
    GlobalController.isBubblePage = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColors.primary, // Use primary color for status bar
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: PopScope(
        canPop: false, // prevents auto pop
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            // Reset flag before popping to ensure correct navigation back
            GlobalController.isBubblePage = false;
            safePop(context);
          }
        },
        child: Stack(alignment: Alignment.center, children: [
          Container(
              color: AppColors.background, // Use background color for content
              child: Stack(
                children: [
                  // Watermark logo at 10% opacity
                  Center(
                    child: Opacity(
                      opacity: 0.1,
                      child: Image.asset(
                        AppColors.logoPath ?? AppColors.defaultLogoPath,
                        width: 150,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  BaseScaffold(
                    backgroundColor: AppColors
                        .background, // Light blue background for content
                    appBar: AppBar(
                      surfaceTintColor: Colors.transparent,
                      centerTitle: true,
                      automaticallyImplyLeading: false,
                      title: Text(
                        widget.title,
                        textScaler: const TextScaler.linear(1.0),
                        style: CustomTextStyle.getAppBarTitleStyle(
                            AppColors.textPrimary),
                      ),
                      leading: InkWell(
                        overlayColor:
                            const WidgetStatePropertyAll(Colors.transparent),
                        onTap: () {
                          safePop(context);
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Icon(
                            Icons.close_rounded,
                            color: Colors.white, // White icon
                            size: 28,
                          ),
                        ),
                      ),
                      actions: const <Widget>[],
                      backgroundColor:
                          AppColors.primary, // Use primary color for header
                      shadowColor: Colors.transparent,
                    ),
                    body:
                        Stack(alignment: Alignment.topRight, children: <Widget>[
                      InAppWebView(
                          initialUrlRequest:
                              URLRequest(url: WebUri(widget.locationUrl)),
                          initialSettings: InAppWebViewSettings(
                            useShouldOverrideUrlLoading: true,
                            javaScriptEnabled: true,
                          ),
                          onJsAlert: (controller, jsAlertRequest) async {
                            // Handle JavaScript alerts - show popup (like iOS reference)
                            if (!mounted) {
                              return JsAlertResponse(handledByClient: true);
                            }

                            String systemname =
                                await RXP2AppSpecific.getSystemName();

                            if (!mounted) {
                              return JsAlertResponse(handledByClient: true);
                            }

                            await PopUpWidgets.iosStylePopup(
                              context,
                              systemname,
                              jsAlertRequest.message ?? '',
                              ok: () {
                                // Dismiss the alert
                              },
                            );

                            return JsAlertResponse(handledByClient: true);
                          },
                          onReceivedError: (controller, request, error) async {
                            setState(() {
                              isLoading = false;
                            });

                            if (!mounted || webViewController == null) {
                              return;
                            }

                            bool isConnected =
                                await RXCommon.isInternetConnected();
                            String errorMessage;

                            if (!isConnected) {
                              errorMessage = await Common.messageTable
                                  .getMessagesByCode('100');
                            } else {
                              errorMessage =
                                  'Unable to load the page. Please try again later.';
                            }

                            // Load error message as HTML instead of showing popup (like iOS reference)
                            String errorHtmlContent =
                                WebViewErrorHelper.generateErrorHtml(
                                    errorMessage);

                            try {
                              await webViewController!.loadData(
                                data: errorHtmlContent,
                                mimeType: 'text/html',
                                encoding: 'utf-8',
                              );
                            } catch (e) {
                              debugPrint('Error loading error HTML: $e');
                            }
                          },
                          onWebContentProcessDidTerminate: (controller) async {
                            // Handle web content process termination (crash)
                            debugPrint(
                                '=== MapWebView WebContent Process Terminated ===');

                            if (!mounted || webViewController == null) {
                              return;
                            }

                            String errorCode1204 = await Common.messageTable
                                .getMessagesByCode('1204');

                            String errorHtmlContent =
                                WebViewErrorHelper.generateErrorHtml(
                              errorCode1204,
                              url: widget.locationUrl.isNotEmpty
                                  ? widget.locationUrl
                                  : null,
                            );

                            try {
                              await webViewController!.loadData(
                                data: errorHtmlContent,
                                mimeType: 'text/html',
                                encoding: 'utf-8',
                              );
                            } catch (e) {
                              debugPrint(
                                  'Error loading termination error HTML: $e');
                            }
                          },
                          onReceivedHttpError:
                              (controller, request, errorResponse) async {
                            setState(() {
                              isLoading = false;
                            });
                          },
                          onLoadStart: (controller, url) {
                            setState(() {
                              isLoading = true;
                            });
                          },
                          onLoadStop: (controller, url) async {
                            setState(() {
                              isLoading = false;
                            });
                          },
                          onWebViewCreated: (controller) {
                            webViewController = controller;
                          },
                          shouldOverrideUrlLoading:
                              (controller, navigationAction) async {
                            final uri = navigationAction.request.url!;
                            if (kDebugMode) {
                              debugPrint("$uri");
                            }
                            if (uri.scheme.toLowerCase() == "maps.app.goo.gl") {
                              setState(() {
                                isLoading =
                                    false; // Set loading to false after the function completes
                              });
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri);
                              }
                              return NavigationActionPolicy.CANCEL;
                            }
                            return null;
                          }),
                      if (isLoading)
                        Center(
                          child: CupertinoActivityIndicator(
                            radius: 14,
                            color: AppColors.primary,
                          ),
                        ),
                    ]),
                  ),
                ],
              ))
        ]),
      ),
    );
  }
}
