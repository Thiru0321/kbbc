import 'package:wtlc/app_imports.dart';
import 'package:wtlc/command_call.dart';
import 'package:wtlc/profilescreen/wallet.dart';

import '../app/constant/asset_images.dart';
import '../app/constant/colors.dart';
import '../common/widget/svg_image.dart';
import '../custom-widget-tabs.widget.dart';
import 'model.dart';

// ignore: must_be_immutable
class PatronWallet extends StatefulWidget {
  final Widget title1;
  final Widget? trailing;
  final List<BoxShadow>? boxShadow;
  final bool? scrollable;
  final double? closedHeight;
  final double? openedHeight;
  final Duration? duration;
  final double? onTapPadding;
  final double? borderRadius;
  final ScrollPhysics? scrollPhysics;
  String title;

  /// A constructor.
  PatronWallet({
    super.key,
    required this.title,
    required this.title1,
    this.trailing,
    this.boxShadow,
    this.scrollable,
    this.closedHeight,
    this.openedHeight,
    this.duration,
    this.onTapPadding,
    this.borderRadius,
    this.scrollPhysics,
  });
  @override
  // ignore: library_private_types_in_public_api
  _PatronWalletState createState() => _PatronWalletState();
}

class _PatronWalletState extends State<PatronWallet>
    with SingleTickerProviderStateMixin {
  ProfileItems item = const ProfileItems();
  late AnimationController controller;
  late Animation<double> rotateAnimation;
  // ignore: prefer_typing_uninitialized_variables
  // ignore: prefer_typing_uninitialized_variables
  String value = '';
  var walletB64 = '';
  List<dynamic> _quickdata = [];
  bool isLoading = false;

  Future<void> readJson() async {
    setState(() {
      walletB64 = '';
    });
    if (await RXCommon.isInternetConnected()) {
      var responseData = await CommandCall.get725requestdata();
      if (responseData["errorCode"] == '0') {
        walletB64 = responseData['responseData'];
        var walletJson = utf8.decode(base64.decode(walletB64));

        Map<String, dynamic> walletData = jsonDecode(walletJson.toString());

        String patronWalletTypeB64 =
            walletData['PatronAdditionData']['PatronWalletTypesB64'];
        var decoded = utf8.decode(base64.decode(patronWalletTypeB64));
        final data = await json.decode(decoded);

        setState(() {
          if (patronWalletTypeB64.isNotEmpty) {
            _quickdata = data;
          } else {
            _quickdata = [];
          }
        });
      } else {
        var message = await RXCommon.isInternetConnected()
            ? responseData['errorCode']
            : '100';

        var errorMessage = await Common.messageTable.getMessagesByCode(message);

        PopUpWidgets.iosStylePopup(
          context,
          await RXP2AppSpecific.getSystemName(),
          errorMessage,
        );
        setState(() {
          isExpandPatronWallet = true;
        });
      }
    } else {
      var message = '100';

      var errorMessage = await Common.messageTable.getMessagesByCode(message);
      String systemName = await RXP2AppSpecific.getSystemName();

      setState(() {
        isExpandPatronWallet = true;

        PopUpWidgets.iosStylePopup(
          context,
          systemName,
          errorMessage,
        );
      });
    }
  }

  Future<void> simulateLoading() async {
    setState(() {
      walletB64 = '';
    });
    var responseData = await CommandCall.get725requestdata();
    walletB64 = responseData['responseData'];
    var walletJson = utf8.decode(base64.decode(walletB64));

    Map<String, dynamic> walletData = jsonDecode(walletJson.toString());

    String patronWalletTypesB64 =
        walletData['PatronAdditionData']['PatronWalletTypesB64'];
    var decoded = utf8.decode(base64.decode(patronWalletTypesB64));
    final data = await json.decode(decoded);

    setState(() {
      if (patronWalletTypesB64.isNotEmpty) {
        _quickdata = data;
      } else {
        _quickdata = [];
      }
    });
  }

  @override
  void initState() {
    super.initState();
    value = widget.title;
    controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    rotateAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(controller);
  }

  Future<bool> syncDatabaseFull() async {
    // await Future.delayed(const Duration(microseconds: 300));
    await simulateLoading();
    return true;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool scrollable = widget.scrollable ?? false;
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () async {
        setState(() {
          isExpandPatronWallet = !isExpandPatronWallet;
        });

        // var response = await CommandCall.get720requestdata();

        if (!isExpandPatronWallet) {
          await readJson();
          // pointBalance = await RXP2AppSpecific.getPointBalanceData(
          //     response['responseData']);
          // setState(() {
          //   pointData = response;
          // });
        }
      },
      child: AnimatedContainer(
        /* margin: EdgeInsets.symmetric(
          /// Used to set the padding of the widget when it is closed.
          horizontal: isExpandPatronWallet ? 25 : widget.onTapPadding ?? 10,
          vertical: 10,
        ),*/

        height:

            /// Used to set the height of the widget when it is closed and opened depends on the isExpandPatronWallet parameter.
            isExpandPatronWallet
                ? widget.closedHeight ?? 70
                : widget.openedHeight ?? 240,
        curve: Curves.fastLinearToSlowEaseIn,
        duration: widget.duration ?? const Duration(milliseconds: 1200),
        decoration: BoxDecoration(
          color: isExpandPatronWallet
              ? ThemeColors.secondaryColor
              : ThemeColors.white,
          borderRadius: BorderRadius.all(
            Radius.circular(
                isExpandPatronWallet ? widget.borderRadius ?? 15.w : 15.w),
          ),
        ),
        child: scrollable
            ? ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  /// Creating a row with two widgets. The first widget is the title widget and the
                  /// second widget is the trailing widget. If the trailing widget is null, then it will
                  /// show an arrow icon.
                  !isExpandPatronWallet
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              height: 34.w,
                              decoration: BoxDecoration(
                                color: ThemeColors.secondaryColor,
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(0),
                                  topLeft: Radius.circular(15.0),
                                  bottomRight: Radius.circular(15.0),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(5.w),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      child: svgPicture(
                                        assetPath: ProfileImage.walletIcon,
                                        color: Colors.white,
                                        height: 21.w,
                                        width: 21.w,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 10.w,
                                    ),
                                    Center(
                                      child: Text(
                                        textScaler:
                                            const TextScaler.linear(1.0),
                                        value.toString(),
                                        style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontSize: item.fontsizes,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 8.w,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(right: 15.w),
                              child: AnimatedSync(
                                animation: rotateAnimation,
                                callback: () async {
                                  if (!await RXCommon.isInternetConnected()) {
                                    var message = '100';

                                    var errorMessage = await Common.messageTable
                                        .getMessagesByCode(message);
                                    String systemName =
                                        await RXP2AppSpecific.getSystemName();

                                    setState(() {
                                      isExpandPatronWallet = true;

                                      if (!context.mounted) return;
                                      PopUpWidgets.iosStylePopup(
                                          context, systemName, errorMessage);
                                    });
                                  } else {
                                    controller.repeat();
                                    await syncDatabaseFull();
                                    controller.stop();
                                    controller.reset();
                                  }
                                },
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            widget.title1,
                          ],
                        ),

                  /// Used to add some space between the title and the content.
                  isExpandPatronWallet
                      ? const SizedBox()
                      : SizedBox(height: 12.h),

                  AnimatedCrossFade(
                    firstChild: const Text(
                      '',
                      textScaler: TextScaler.linear(1.0),
                      style: TextStyle(
                        fontFamily: Constant.fontFamily,
                        fontSize: 0,
                      ),
                    ),

                    /// Showing the content of the widget.
                    secondChild: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: walletB64 != ''
                            ? GestureDetector(
                                onTap: () {
                                  debugPrint("itemclick");
                                },
                                child: Wallet(
                                  data: _quickdata,
                                ))
                            : SizedBox(
                                height: 70.w,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      backgroundColor:
                                          Color.fromARGB(42, 0, 0, 0),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.black),
                                    ),
                                  ],
                                ),
                              )),
                    crossFadeState: isExpandPatronWallet
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    duration:
                        widget.duration ?? const Duration(milliseconds: 1200),
                    reverseDuration: Duration.zero,
                    sizeCurve: Curves.fastLinearToSlowEaseIn,
                  )
                ],
              )
            : Column(
                children: [
                  /// Creating a row with two widgets. The first widget is the title widget and the
                  /// second widget is the trailing widget. If the trailing widget is null, then it will
                  /// show an arrow icon.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      widget.title1,
                    ],
                  ),

                  /// Used to add some space between the title and the content.
                  isExpandPatronWallet
                      ? const SizedBox()
                      : const SizedBox(height: 20),

                  /// Used to show the content of the widget.
                  AnimatedCrossFade(
                    firstChild: const Text(
                      textScaler: TextScaler.linear(1.0),
                      '',
                      style: TextStyle(
                        fontFamily: Constant.fontFamily,
                        fontSize: 0,
                      ),
                    ),
                    secondChild: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: walletB64 != ''
                            ? Wallet(
                                data: _quickdata,
                              )
                            : SizedBox(
                                height: 70.w,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      backgroundColor:
                                          Color.fromARGB(42, 0, 0, 0),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.black),
                                    ),
                                  ],
                                ),
                              )),
                    crossFadeState: isExpandPatronWallet
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,

                    /// Used to set the duration of the animation.
                    duration:
                        widget.duration ?? const Duration(milliseconds: 1200),
                    reverseDuration: Duration.zero,

                    /// Used to set the curve of the animation.
                    sizeCurve: Curves.fastLinearToSlowEaseIn,
                  ),
                ],
              ),
      ),
    );
  }
}

class AnimatedSync extends AnimatedWidget {
  final VoidCallback callback;

  const AnimatedSync({
    super.key,
    required Animation<double> animation,
    required this.callback,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final Animation<double> animation = listenable as Animation<double>;
    return RotationTransition(
      turns: animation,
      child: GestureDetector(
        onTap: callback,
        child: svgPicture(
          assetPath: InboxImages.notificationRefresh,
          height: 27,
          width: 27,
          color: ThemeColors.primaryColor,
        ),
      ),
    );
  }
}
