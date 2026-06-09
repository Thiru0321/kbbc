import 'package:kbbc/app/utils/safe_pop.dart';
import 'package:kbbc/popup/popup.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/constant/colors.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../app_imports.dart';
import '../../../../command_call.dart';
import '../../../../common/rxp2appspecific.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../../screens/loadingscreen.dart';
import '../../../constant/asset_images.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../constant/constant.dart';
import '../../../constant/custom_text_style.dart';
import '../../../constant/deviceappfeatures.dart';
import '../../common/pages/inboxwebview.dart';

bool showPlaceholder = false;

class InboxPage extends StatefulWidget {
  final List<dynamic> dataList;
  final Function(int) onDataDeleted;
  const InboxPage(
      {super.key, required this.dataList, required this.onDataDeleted});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> rotateAnimation;
  String icon = '';
  List data = [];
  bool isShowInboxData = true;
  bool isLoad = false;
  String _pageTitle = 'Notifications';
  void deleteItem(int index) {
    widget.onDataDeleted(index);
  }

  Future<void> fetchInboxData() async {
    if (isShowInboxData) {
      var result = await Common.notificationInboxTable
          .getNotificationInboxData(Constant.systemID);
      if (result.isNotEmpty) {
        setState(() {
          data = result;
        });
      } else {
        setState(() {
          data = [];
        });
      }
    } else {
      setState(() {
        data = [];
      });
    }
  }

  Future<void> getSharedItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('refreshInbox');
    if (sharedItem == 1) {
      showPlaceholder = true;
      await CommandCall.getNotificationInbox();
      await prefs.setInt('refreshNotification', 1);
      await Future.delayed(const Duration(seconds: 1));
      await fetchInboxData();
      await prefs.remove('refreshInbox');
      showPlaceholder = false;
    }
  }

  Future<String> concatenatedNotificationIDs() async {
    var result = await Common.notificationInboxTable
        .getNotificationInboxData(Constant.systemID);
    String concatenatedID = '';
    if (result.isNotEmpty) {
      // Extract notification IDs into a list
      var notificationIDs =
          result.map((notification) => notification.notificationID).toList();
      concatenatedID = notificationIDs.join('|');
    } else {
      concatenatedID = '';
    }
    return concatenatedID;
  }

  String convertDateFormat(String originalDate) {
    final parsedDate = DateTime.parse(originalDate);
    final now = DateTime.now();

    final difference = now.difference(parsedDate);

    final convertedDate = timeago.format(now.subtract(difference));

    return convertedDate;
  }

  Future<void> removeAllNotifications() async {
    PopUpWidgets.showonlyLoadingDialog(context);
    var messageID = await concatenatedNotificationIDs();
    if (messageID.contains('|')) {
      var cmd = await CommandCall.deleteNotificationInbox(
          messageID: messageID, type: '');
      if (cmd["errorCode"] == '0') {
        setState(() {
          data.clear();
        });
      } else {
        String errorMessage =
            await Common.messageTable.getMessagesByCode('1218');
        if (!mounted) return;
        PopUpWidgets.iosStylePopup(
            context, await RXP2AppSpecific.getSystemName(), errorMessage);
      }
    } else {
      await removeNotification(0);
    }
    if (!mounted) return;
    safePop(context, rootNavigator: true);
  }

  Future<void> removeNotification(int index) async {
    try {
      PopUpWidgets.showonlyLoadingDialog(context);
      var cmd = await CommandCall.deleteNotificationInbox(
          messageID: data[index].notificationID,
          type: data[index].notificationType);
      if (cmd["errorCode"] == '0') {
        setState(() {
          data.removeAt(index);
        });
      } else {
        String errorMessage =
            await Common.messageTable.getMessagesByCode('1218');
        if (!mounted) return;
        PopUpWidgets.iosStylePopup(
            context, await RXP2AppSpecific.getSystemName(), errorMessage);
      }
      if (!mounted) return;
      safePop(context, rootNavigator: true);
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint('Error removing notification: $e');

        debugPrint('Stack trace: $stackTrace');
      }
    }
  }

  Future<void> syncDatabaseFull() async {
    setState(() {
      isShowInboxData = false;
    });
    await CommandCall.getNotificationInbox();
    setState(() {
      isShowInboxData = true;
    });
  }

  Future getInputData(int index) async {
    Map<String, dynamic> inboxData = {
      "InboxID": data[index].notificationID,
      "MessageType": data[index].notificationType,
      "SystemID": data[index].niSystemID,
      "AccountID": await Common.userInfoTable.getUserAccountID(),
      "DeviceType": "RXMEMBER",
      "DeviceID": await Common.getDeviceID(),
      "PatronType": "PATRON",
      "DeviceSkin": await RXP2AppSpecific.getSkinType()
    };
    Map<String, dynamic> inputData = {"InputData": inboxData};
    String jsonString = jsonEncode(inputData);
    return jsonString;
  }

  Future<void> initialFetch() async {
    setState(() {
      showPlaceholder = true;
    });
    await CommandCall.getNotificationInbox();
    await fetchInboxData();

    setState(() {
      showPlaceholder = false;
    });
  }

  Future<void> _initTitle() async {
    try {
      final inboxDafTitle = await RXP2AppSpecific.isAppFeatureValue(
        DeviceAppFeatures.DAF_RXINBOX,
      );
      if (mounted) {
        setState(() {
          _pageTitle = inboxDafTitle.isEmpty ? 'Notifications' : inboxDafTitle;
        });
      }
    } catch (_) {
      debugPrint('Inbox name DAF was getting error');
    }
  }

  @override
  void initState() {
    super.initState();
    _initTitle();
    initialFetch();

    controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    rotateAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(controller);
  }

  @override
  void dispose() {
    controller.dispose();

    super.dispose();
  }

  String getIconAsset(String type) {
    if (type == 'PUSH') {
      return InboxImages.inboxPush;
    } else if (type == 'SMS') {
      return InboxImages.inboxSms;
    } else if (type == 'EMAIL') {
      return InboxImages.inboxEmail;
    } else {
      return '';
    }
  }

  Future<void> getInternet() async {
    String errorMessage = await Common.messageTable.getMessagesByCode('100');
    if (await RXCommon.isInternetConnected() == false) {
      if (!mounted) return;
      await PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    RXP2AppSpecific.notificationViewContext = context;
    return PopScope(
      canPop: Platform.isIOS,
      child: Stack(
        children: [
          Container(
              decoration: BoxDecoration(
                  color: AppColors.background,
                  image: DecorationImage(
                    image: AssetImage(AppColors.loadingBgPath ??
                        AppColors.defaultLoadingBgPath),
                    fit: BoxFit.cover,
                  )),
              child: BaseScaffold(
                  backgroundColor: Colors.transparent,
                  appBar: AppBar(
                    title: Center(
                      child: Text(_pageTitle,
                          textScaler: const TextScaler.linear(1.0),
                          style: CustomTextStyle.getAppBarTitleStyle(
                              Colors.white)),
                    ),
                    leading: InkWell(
                      overlayColor:
                          const WidgetStatePropertyAll(Colors.transparent),
                      onTap: () {
                        safePop(context);
                      },
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: ThemeColors.white, // add custom icons also
                      ),
                    ),
                    centerTitle: false,
                    actions: [
                      data.isEmpty
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: EdgeInsets.only(right: 10.w),
                              child: SizedBox(
                                height: 28.w,
                                width: 80.w,
                                child: ElevatedButton(
                                  style: ButtonStyle(
                                    padding: const WidgetStatePropertyAll(
                                        EdgeInsets.all(0)),
                                    shadowColor: const WidgetStatePropertyAll(
                                        Colors.transparent),
                                    backgroundColor:
                                        const WidgetStatePropertyAll(
                                            Colors.transparent),
                                    shape: WidgetStatePropertyAll<
                                        RoundedRectangleBorder>(
                                      RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(40.0),
                                      ),
                                    ),
                                    side: WidgetStateProperty.all<BorderSide>(
                                      BorderSide(
                                        color: Colors
                                            .white, // Specify the border color you want
                                        width:
                                            1.5.w, // Specify the border width
                                      ),
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (data.isNotEmpty) {
                                      String systemName =
                                          await RXP2AppSpecific.getSystemName();
                                      showDialog(
                                          barrierColor:
                                              const Color.fromARGB(66, 0, 0, 0),
                                          context: context,
                                          builder: (context) => PopScope(
                                                canPop: false,
                                                child: CupertinoAlertDialog(
                                                  title: Text(systemName),
                                                  content: const Text(
                                                      'Do you want to clear all notifications?'),
                                                  actions: <CupertinoDialogAction>[
                                                    CupertinoDialogAction(
                                                      child: const Text(
                                                        'No',
                                                        textScaler:
                                                            TextScaler.linear(
                                                                1.0),
                                                        style: TextStyle(
                                                            color:
                                                                Color.fromARGB(
                                                                    255,
                                                                    10,
                                                                    127,
                                                                    251),
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                    ),
                                                    CupertinoDialogAction(
                                                      isDestructiveAction: true,
                                                      onPressed: () async {
                                                        Navigator.of(context,
                                                                rootNavigator:
                                                                    true)
                                                            .pop();
                                                        await removeAllNotifications();
                                                      },
                                                      child: const Text(
                                                        'Yes',
                                                        textScaler:
                                                            TextScaler.linear(
                                                                1.0),
                                                        style: TextStyle(
                                                            color:
                                                                Color.fromARGB(
                                                                    255,
                                                                    10,
                                                                    127,
                                                                    251),
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ));
                                    } else {}
                                  },
                                  child: const Text(
                                    'Clear All',
                                    textScaler: TextScaler.linear(1.0),
                                    style: TextStyle(
                                        fontFamily: Constant.fontFamily,
                                        fontSize: 14,
                                        color: ThemeColors.white,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ),
                      Padding(
                        padding: const EdgeInsets.only(right: 15),
                        child: AnimatedSync(
                          animation: rotateAnimation,
                          callback: () async {
                            await getInternet();
                            controller.repeat();
                            await syncDatabaseFull();
                            await fetchInboxData();
                            controller.stop();
                            controller.reset();
                          },
                        ),
                      ),
                    ],
                    backgroundColor: ThemeColors.primaryColor,
                    surfaceTintColor: ThemeColors.primaryColor,
                    shadowColor: Colors.transparent,
                  ),
                  body: FutureBuilder<void>(
                      future: getSharedItems(),
                      builder: (context, snapshot) {
                        return Stack(
                          children: [
                            if (!isShowInboxData || showPlaceholder)
                              placeholder()
                            else
                              data.isEmpty
                                  ? emptyMessage()
                                  : ListView.builder(
                                      padding: EdgeInsets.only(
                                          top: 10.w, right: 5.w, left: 5.w),
                                      physics: const ScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: data.length,
                                      itemBuilder:
                                          (BuildContext context, index) {
                                        return Card(
                                          color: ThemeColors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10.0),
                                          ),
                                          child: InkWell(
                                            overlayColor:
                                                const WidgetStatePropertyAll(
                                                    Colors.transparent),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            splashFactory:
                                                InkRipple.splashFactory,
                                            splashColor: const Color.fromARGB(
                                                56, 255, 255, 255),
                                            onTap: () async {
                                              String errorMessage = await Common
                                                  .messageTable
                                                  .getMessagesByCode('100');
                                              if (await RXCommon
                                                      .isInternetConnected() ==
                                                  false) {
                                                if (!context.mounted) return;
                                                await PopUpWidgets
                                                    .iosStylePopup(
                                                        context,
                                                        await RXP2AppSpecific
                                                            .getSystemName(),
                                                        errorMessage);
                                              } else {
                                                var inboxData =
                                                    await getInputData(index);
                                                CommandCall
                                                    .readNotificationInbox(
                                                        messageID: data[index]
                                                            .notificationID,
                                                        type: data[index]
                                                            .notificationType);
                                                if (!context.mounted) return;
                                                PersistentNavBarNavigator
                                                    .pushNewScreen(
                                                  context,
                                                  screen: InboxWebView(
                                                    clickevent:
                                                        'https://${Constant.systemID}.redeemx.net/RX/index.php/loadcontent',
                                                    title: data[index]
                                                        .notificationTitle,
                                                    input: inboxData,
                                                  ),
                                                  withNavBar:
                                                      false, // OPTIONAL VALUE. True by default.
                                                  pageTransitionAnimation:
                                                      PageTransitionAnimation
                                                          .cupertino,
                                                ).then((value) =>
                                                    fetchInboxData());
                                              }
                                            },
                                            child: Container(
                                              height: 145,
                                              // width: double.infinity,
                                              decoration: const BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(10)),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    padding:
                                                        EdgeInsets.all(6.w),
                                                    height: 145,
                                                    width: 40.w,
                                                    decoration: BoxDecoration(
                                                      color: data[
                                                                      index]
                                                                  .notificationStatus ==
                                                              'UNREAD'
                                                          ? ThemeColors
                                                              .secondaryColor
                                                          : ThemeColors
                                                              .secondaryColor
                                                              .withValues(
                                                                  alpha: 0.5),
                                                      borderRadius:
                                                          const BorderRadius
                                                              .only(
                                                        topRight:
                                                            Radius.circular(0),
                                                        topLeft:
                                                            Radius.circular(10),
                                                        bottomRight:
                                                            Radius.circular(0),
                                                        bottomLeft:
                                                            Radius.circular(10),
                                                      ),
                                                    ),
                                                    child: svgPicture(
                                                      assetPath: getIconAsset(
                                                          data[index]
                                                              .notificationType),
                                                      color: ThemeColors.white,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                      left: 5.w,
                                                      top: 10.w,
                                                      bottom: 10.w,
                                                    ),
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            SizedBox(
                                                              width: 220.w,
                                                              child: Text(
                                                                data[index]
                                                                    .notificationTitle,
                                                                textScaler:
                                                                    const TextScaler
                                                                        .linear(
                                                                        1.0),
                                                                textAlign:
                                                                    TextAlign
                                                                        .start,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style:
                                                                    const TextStyle(
                                                                  fontFamily:
                                                                      Constant
                                                                          .fontFamily,
                                                                  fontSize: 15,
                                                                  color:
                                                                      ThemeColors
                                                                          .black,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                ),
                                                                softWrap: false,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              height: 10,
                                                            ),
                                                            SizedBox(
                                                              width: 220.w,
                                                              child: Text(
                                                                data[index]
                                                                    .notificationDescription,
                                                                textScaler:
                                                                    const TextScaler
                                                                        .linear(
                                                                        1.0),
                                                                textAlign:
                                                                    TextAlign
                                                                        .start,
                                                                maxLines: 3,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style:
                                                                    const TextStyle(
                                                                  fontFamily:
                                                                      Constant
                                                                          .fontFamily,
                                                                  fontSize: 12,
                                                                  color:
                                                                      ThemeColors
                                                                          .black,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                                softWrap: false,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        Text(
                                                          convertDateFormat(data[
                                                                  index]
                                                              .notificationDateTime),
                                                          textScaler:
                                                              const TextScaler
                                                                  .linear(1.0),
                                                          style:
                                                              const TextStyle(
                                                            fontFamily: Constant
                                                                .fontFamily,
                                                            fontSize: 12,
                                                            color: ThemeColors
                                                                .black,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: 30.w,
                                                    // color: Colors.blueGrey,
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        IconButton(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(0),
                                                          icon: svgPicture(
                                                            assetPath:
                                                                InboxImages
                                                                    .delete,
                                                            color: ThemeColors
                                                                .black,
                                                            height: 18.w,
                                                            width: 18.w,
                                                          ),
                                                          onPressed: () async {
                                                            await removeNotification(
                                                                index);
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                          ],
                        );
                      }))),
          if (isLoad) const NativeLoading(),
        ],
      ),
    );
  }

  Widget emptyMessage() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.w),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(16),
                child: Image.asset(
                  AppColors.logoPath ??
                      AppColors.splashLogoPath ??
                      AppColors.defaultLogoPath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.notifications_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 15.w),
          child: SizedBox(
            width: 260.w,
            child: Text(
              "YOU HAVE NO NOTIFICATIONS",
              textScaler: const TextScaler.linear(1.0),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: Constant.fontFamily,
                height: 1.5,
                fontSize: 14.sp,
                color: AppColors.textPrimary,
                fontVariations: const [FontVariation('wght', 600)],
              ),
              softWrap: false,
            ),
          ),
        ),
      ],
    );
  }
}

Widget placeholder() {
  // Light shimmer style matching My Wallet
  return ListView.builder(
    padding: const EdgeInsets.only(top: 8, bottom: 120, left: 16, right: 16),
    physics: const ScrollPhysics(),
    shrinkWrap: true,
    itemCount: 4,
    itemBuilder: (BuildContext context, index) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Shimmer.fromColors(
          baseColor: AppColors.surfaceVariant,
          highlightColor: AppColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image placeholder
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
              ),
              // Content placeholder
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 200,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 10,
                      width: 120,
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
  );
}

class AnimatedSync extends AnimatedWidget {
  final VoidCallback callback;

  const AnimatedSync(
      {super.key, required Animation<double> animation, required this.callback})
      : super(listenable: animation);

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
            color: ThemeColors.white,
          ),
        ));
  }
}

class InboxItem {
  final String iconData;
  final String title;
  final String content;
  final String date;

  InboxItem({
    required this.iconData,
    required this.title,
    required this.content,
    required this.date,
  });

  InboxItem.fromJson(Map<String, dynamic> json)
      : iconData = json['iconData'],
        title = json['title'],
        content = json['content'],
        date = json['date'];

  @override
  String toString() =>
      '''InboxItem { iconData: $iconData, title: $title, content: $content, date: $date }''';
}
