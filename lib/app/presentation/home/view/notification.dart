import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kbbc/app/constant/asset_images.dart';
import 'package:kbbc/app/constant/colors.dart';
import 'package:kbbc/popup/popup.dart';
import 'package:rxp2_common/rxcommon.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../command_call.dart';
import '../../../../common/rxp2appspecific.dart';
import '../../../../common/widget/svg_image.dart';
import '../../../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../../constant/constant.dart';
import '../../../constant/deviceappfeatures.dart';
import '../../common/common_function.dart';
import '../../common/pages/inboxwebview.dart';
import '../../common/widgets/textfield.dart';
import 'inbox.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';

/// CREATED BY: SIVAKUMAR CHIDAMBARAM
/// DATE: 30-MAY-2023 02.45 AM IST
/// PURPOSE: MY VENUE
/// REMARKS: LOCATION
/// VERSION: 1.0.0+6
class NoficationWidget extends StatefulWidget {
  const NoficationWidget({super.key});

  @override
  State<NoficationWidget> createState() => _NoficationWidgetState();
}

class _NoficationWidgetState extends State<NoficationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> rotateAnimation;
  List notificationList = [];
  bool isShowInboxData = true;
  Timer? _timer;
  Future<void>? _future;
  String _pageTitle = 'Notifications';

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
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
      fetchInboxData();
    });
    fetchInboxData();
    controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    rotateAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(controller);
    _future = getSharedItems();
  }

  Future getInputData(int index) async {
    Map<String, dynamic> inboxData = {
      "InboxID": notificationList[index].notificationID,
      "MessageType": notificationList[index].notificationType,
      "SystemID": notificationList[index].niSystemID,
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

  Future<void> syncDatabaseFull() async {
    setState(() {
      isShowInboxData = false;
    });
    await CommandCall.getNotificationInbox();
    setState(() {
      isShowInboxData = true;
    });
  }

  Future<void> getSharedItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('refreshNotification');
    if (sharedItem == 1) {
      await CommandCall.getNotificationInbox();
      await fetchInboxData();
      await prefs.remove('refreshNotification');
    } else {
      await fetchInboxData();
    }
  }

  Future<void> fetchInboxData() async {
    if (isShowInboxData) {
      var inboxData = await Common.notificationInboxTable
          .getNotificationInboxData(Constant.systemID);

      if (inboxData.isNotEmpty) {
        notificationList = inboxData;
      } else {
        setState(() {
          notificationList = [];
        });
      }
    } else {
      setState(() {
        notificationList = [];
      });
    }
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

  void removeNotification(int index) {
    // setState(() {
    //   Common.notificationInboxTable.deleteSelectedInboxData(
    //       notificationList[index].notificationID, Constant.systemID);
    //   notificationList.removeAt(index);
    // });
  }

  @override
  void dispose() {
    _timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
        future: getSharedItems(),
        builder: (context, snapshot) {
          return Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: Constant.padding10,
                    bottom: Constant.padding05,
                    // right: Constant.padding10,
                    top: Constant.padding15,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      homeWidgettitle(context, _pageTitle),
                      notificationList.length > 2
                          ? GestureDetector(
                              // ignore: avoid_unnecessary_containers
                              child: Container(
                                child: Row(
                                  children: [
                                    Text(
                                      'VIEW MORE',
                                      textScaler: const TextScaler.linear(1.0),
                                      style: TextStyle(
                                        fontFamily: Constant.fontFamily,
                                        fontSize: 9.sp,
                                        color: ThemeColors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_right_rounded,
                                      // Icons.arrow_right_alt_sharp,
                                      color: ThemeColors.white,
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () async {
                                String errorMessage = await Common.messageTable
                                    .getMessagesByCode('100');

                                if (await RXCommon.isInternetConnected() ==
                                    false) {
                                  if (!context.mounted) return;
                                  await PopUpWidgets.iosStylePopup(
                                      context,
                                      await RXP2AppSpecific.getSystemName(),
                                      errorMessage);
                                } else {
                                  if (!context.mounted) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => InboxPage(
                                        dataList: notificationList,
                                        onDataDeleted: removeNotification,
                                      ),
                                    ),
                                  ).then((value) => fetchInboxData());
                                }
                              },
                            )
                          : Padding(
                              padding: EdgeInsets.only(right: 15.w),
                              child: AnimatedSync(
                                animation: rotateAnimation,
                                callback: () async {
                                  await getInternet();
                                  controller.repeat();
                                  await syncDatabaseFull();
                                  controller.stop();
                                  controller.reset();
                                },
                              ),
                            ),
                    ],
                  ),
                ),
              ),
              FutureBuilder<void>(
                future: _future,
                builder: (context, snapshot) {
                  if (!isShowInboxData) {
                    return buildShimmerEffect();
                  }
                  return snapshot.connectionState == ConnectionState.done &&
                          notificationList.isEmpty
                      ? const SizedBox.shrink()
                      : ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: notificationList.length > 2
                              ? 2
                              : notificationList.length,
                          itemBuilder: (context, index) {
                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              child: InkWell(
                                overlayColor: const WidgetStatePropertyAll(
                                    Colors.transparent),
                                borderRadius: BorderRadius.circular(10),
                                splashFactory: InkRipple.splashFactory,
                                splashColor:
                                    const Color.fromARGB(56, 255, 255, 255),
                                onTap: () async {
                                  // var inboxData = await getInputData(index);
                                  bool isInternetConnected =
                                      await RXCommon.isInternetConnected();
                                  if (isInternetConnected) {
                                    if (!context.mounted) return;
                                    var inboxData = await getInputData(index);
                                    CommandCall.readNotificationInbox(
                                        messageID: notificationList[index]
                                            .notificationID,
                                        type: notificationList[index]
                                            .notificationType);
                                    if (!context.mounted) return;
                                    PersistentNavBarNavigator.pushNewScreen(
                                      context,
                                      screen: InboxWebView(
                                        clickevent:
                                            // "https://venuemetro.redeemx.net/RX/index.php/loadcontent",
                                            'https://${Constant.systemID}.redeemx.net/RX/index.php/loadcontent',
                                        title: notificationList[index]
                                            .notificationTitle,
                                        input: inboxData,
                                      ),
                                      withNavBar:
                                          false, // OPTIONAL VALUE. True by default.
                                      pageTransitionAnimation:
                                          PageTransitionAnimation.cupertino,
                                    );
                                  } else {
                                    final systemName =
                                        await RXP2AppSpecific.getSystemName();
                                    if (!context.mounted) return;
                                    await PopUpWidgets.iosStylePopup(
                                      context,
                                      systemName,
                                      "A network connection cannot be established. You will be re-connected automatically when possible",
                                      ok: () {
                                        if (Navigator.canPop(context)) {
                                          Navigator.pop(context);
                                        }
                                      },
                                    );
                                  }
                                },
                                child: Container(
                                  height: 44.w,
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                      color: ThemeColors.white,
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(10))),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        height: 45.w,
                                        width: 45.w,
                                        decoration: BoxDecoration(
                                            color: notificationList[index]
                                                        .notificationStatus ==
                                                    'UNREAD'
                                                ? ThemeColors.secondaryColor
                                                : ThemeColors.secondaryColor
                                                    .withValues(alpha: 0.5),
                                            borderRadius: const BorderRadius
                                                .only(
                                                topRight: Radius.circular(0),
                                                topLeft: Radius.circular(10),
                                                bottomRight: Radius.circular(0),
                                                bottomLeft:
                                                    Radius.circular(10))),
                                        child: svgPicture(
                                          assetPath: getIconAsset(
                                              notificationList[index]
                                                  .notificationType),
                                          color: ThemeColors.primaryColor,
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(left: 10.w),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              width: 210.w,
                                              child: Text(
                                                notificationList[index]
                                                    .notificationTitle,
                                                textScaler:
                                                    const TextScaler.linear(
                                                        1.0),
                                                textAlign: TextAlign.start,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily:
                                                      Constant.fontFamily,
                                                  fontSize: 11.sp,
                                                  color: ThemeColors.textColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                softWrap: false,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 210.w,
                                              child: Text(
                                                convertDateFormat(
                                                    notificationList[index]
                                                        .notificationDateTime),
                                                textScaler:
                                                    const TextScaler.linear(
                                                        1.0),
                                                textAlign: TextAlign.start,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontFamily:
                                                      Constant.fontFamily,
                                                  fontSize: 9.sp,
                                                  color: ThemeColors.textColor,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                softWrap: false,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width /
                                                15,
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                            color: notificationList[index]
                                                        .notificationStatus ==
                                                    'UNREAD'
                                                ? ThemeColors.secondaryColor
                                                : null,
                                            shape: BoxShape.circle),
                                        height: 10,
                                        width: 10,
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                },
              )
            ],
          );
        });
  }

  Widget buildShimmerEffect() {
    // Light shimmer style matching My Wallet
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Shimmer.fromColors(
            baseColor: AppColors.surfaceVariant,
            highlightColor: AppColors.surface,
            child: Row(
              children: [
                // Icon placeholder
                Container(
                  height: 50.w,
                  width: 50.w,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                ),
                // Content placeholder
                Expanded(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 12.h,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Container(
                          width: 150.w,
                          height: 10.h,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ],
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
