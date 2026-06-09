import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wtlc/app/constant/colors.dart';
import 'package:wtlc/app/constant/constant.dart';
import 'package:wtlc/command_call.dart';
import 'package:wtlc/popup/popup.dart';
import 'package:wtlc/profilescreen/model.dart';
import 'package:secure_content/secure_content.dart';
import 'package:wtlc/common/common_function/global_controller.dart';
import 'package:wtlc/common/zxing_qr_code.dart';
import 'package:rxp2_common/rxcommon.dart';
// import 'package:rxp2_comms/commonheader.dart';

import '../app/constant/asset_images.dart';
import '../common/rxp2appspecific.dart';

/// WTLC bottom bar: 0=Home, 1=Profile, 2=My offers, 3=What's on, 4=More.
/// FRSL used index 2 for profile; WTLC profile is tab 1.
const int _kWtlcProfileTabIndex = 1;

class MemberCard extends StatefulWidget {
  const MemberCard({
    super.key,
    required this.userInfo,
  });

  final Map<String, dynamic> userInfo;

  @override
  State<MemberCard> createState() => _MemberCardState();
}

class _MemberCardState extends State<MemberCard>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> rotateAnimation;
  ProfileItems profileItem = const ProfileItems.empty();
  bool isInternetConnected = false;
  bool guest = false;
  var userType = true;
  String? storagePath = '';
  var cardId = '';

  String convertDateFormat(String originalDate) {
    final outputFormat = DateFormat("dd MMM yyyy");

    if (originalDate.isEmpty) {
      return "Invalid Date";
    }

    try {
      // Try parsing with format including time separator 'T'
      final formatWithTime = DateFormat("yyyy-MM-dd'T'HH:mm:ss");
      final parsedDate = formatWithTime.parse(originalDate);
      final formattedDate = outputFormat.format(parsedDate);
      return formattedDate;
    } catch (e) {
      // If parsing with time fails, try parsing only the date part
      try {
        final formatWithoutTime = DateFormat("yyyy-MM-dd");
        final parsedDate = formatWithoutTime.parse(originalDate);
        final formattedDate = outputFormat.format(parsedDate);
        return formattedDate;
      } catch (e) {
        debugPrint("Error parsing date: $e");
        return "Invalid Date";
      }
    }
  }

  Future<ProfileItems> _getRecords() async {
    var res = await Common.userInfoTable.getUserInfoData();
    String qrcodeData = await Common.userInfoTable.getQRCodeData();
    String getStoragepath = await Common.deviceConfigTable.getStoragePath();
    bool isTierLevelOptionEnabled =
        await RXP2AppSpecific.isTierLevelOptionEnabled();

    if (res.isNotEmpty) {
      // setState(() {
      getInternet();
      String? memberID = res.first.memberID ?? '';
      String formattedDate = convertDateFormat('${res.first.expiryDate}');

      profileItem = profileItem.copyWith(
        membershipname:
            '${res.first.firstName} ${res.first.lastName}'.toUpperCase(),
        memberid: memberID,
        membervalid: formattedDate,
        membertier: isTierLevelOptionEnabled ? res.first.tierLevel : '',
        membershipheader: "MemberCard",
        membershiprenew: "RENEW NOW",
        qrData: qrcodeData,
        memberPhoto:
            '${await Common.deviceConfigTable.getStoragePath()}${Constant.systemID}/${res.first.memberPhotoPath}',
      );
      // });
    } else {
      // setState(() {
      profileItem = profileItem.copyWith(
        membershipname: ' ',
        memberid: '',
        membervalid: '',
        membertier: '',
        membershipheader: '',
        membershiprenew: '',
        qrData: '',
        memberPhoto: '',
      );

      storagePath =
          getStoragepath == '' ? Constant.storageRootPath : getStoragepath;
      // });
    }

    return profileItem;
  }

  Timer? _dataTimer;
  late final StreamController<ProfileItems> _dataStreamController;
  @override
  void initState() {
    super.initState();
    _dataStreamController = StreamController<ProfileItems>.broadcast();
    // push an initial value immediately
    _getRecords().then((data) {
      if (!_dataStreamController.isClosed) _dataStreamController.add(data);
    }).catchError((_) {});
    _dataTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      try {
        final data = await _getRecords();
        if (!_dataStreamController.isClosed) _dataStreamController.add(data);
      } catch (_) {}
    });
    controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    rotateAnimation = Tween<double>(begin: 0.0, end: 2.0).animate(controller);
  }

  @override
  void dispose() {
    // cancel periodic timer and close the stream controller
    try {
      _dataTimer?.cancel();
    } catch (_) {}
    try {
      if (!_dataStreamController.isClosed) _dataStreamController.close();
    } catch (_) {}

    controller.dispose();
    super.dispose();
  }

  Future<void> getInternet() async {
    var data = await RXCommon.isInternetConnected();
    setState(() {
      isInternetConnected = data;
    });
  }

  Future<bool> syncDatabaseFull() async {
    String errorMessage = await Common.messageTable.getMessagesByCode('100');

    if (await RXCommon.isInternetConnected() == false) {
      PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
    } else {
      await CommandCall.get720requestdata();
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ProfileItems>(
        stream: _dataStreamController.stream,
        builder: (context, snapshot) {
          ProfileItems profile = snapshot.data ?? const ProfileItems.empty();
          return Container(
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(
                  padding: EdgeInsets.only(top: 40.w),
                  margin: EdgeInsets.only(top: 50.w, bottom: 5.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30.r),
                    color: ThemeColors.white,
                  ),
                  width: 240.w,
                  child: Column(children: [
                    // SizedBox(
                    //   height: height == 736 ? 20.w : 8.w,
                    // ),
                    Padding(
                      padding: EdgeInsets.only(top: 3.w),
                      child: SizedBox(
                        width: 180.w,
                        child: Text(
                          profile.membershipname.toString() == 'null'
                              ? ' '
                              : profile.membershipname.toString(),
                          textScaler: const TextScaler.linear(1.0),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize: 15.sp,
                            color: ThemeColors.black,
                            fontWeight: FontWeight.w600,
                          ),
                          softWrap: false,
                        ),
                      ),
                    ),
                    Visibility(
                      visible:
                          RXP2AppSpecific.hide(profile.memberid.toString()),
                      child: Padding(
                        padding: EdgeInsets.only(top: 0.h),
                        child: SizedBox(
                          width: 180.w,
                          child: Text(
                            profile.memberid.toString(),
                            textScaler: const TextScaler.linear(1.0),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: Constant.fontFamily,
                              fontSize: 24.sp,
                              color: ThemeColors.black,
                              fontWeight: FontWeight.w800,
                            ),
                            softWrap: false,
                          ),
                        ),
                      ),
                    ),
                    (profile.qrData != null && profile.qrData!.isNotEmpty)
                        ? ValueListenableBuilder<bool>(
                            valueListenable: GlobalController.isQRVisible,
                            builder: (context, showPopup, child) {
                              return Visibility(
                                visible: !showPopup,
                                maintainSize: true,
                                maintainAnimation: true,
                                maintainState: true,
                                child: ValueListenableBuilder<int>(
                                  valueListenable:
                                      GlobalController.activeTabIndex,
                                  builder: (context, activeIndex, child) {
                                    final bool isProfileActive = activeIndex ==
                                        _kWtlcProfileTabIndex;
                                    final double box = 175.h;
                                    final String qrString =
                                        profile.qrData.toString();

                                    final Widget whiteBox = Container(
                                      margin: EdgeInsets.only(
                                          top: 1.h, bottom: 3.h),
                                      width: box,
                                      height: box,
                                      color: const Color.fromARGB(
                                          255, 255, 255, 255),
                                      alignment: Alignment.center,
                                      child: zxingProfileQrOrFallback(
                                        qrString,
                                        box,
                                      ),
                                    );

                                    final bool useAndroidSecure = !kIsWeb &&
                                        Platform.isAndroid &&
                                        isProfileActive;

                                    if (useAndroidSecure) {
                                      return AndroidSecureWidget(
                                        isSecure: true,
                                        builder:
                                            (context, onInit, onDispose) =>
                                                whiteBox,
                                        overlayWidgetBuilder: (context) =>
                                            BackdropFilter(
                                          filter: ui.ImageFilter.blur(
                                            sigmaX: 10,
                                            sigmaY: 10,
                                          ),
                                          child: Container(
                                            color: Colors.white
                                                .withValues(alpha: 0.1),
                                            width: box,
                                            height: box,
                                          ),
                                        ),
                                      );
                                    }
                                    return whiteBox;
                                  },
                                ),
                              );
                            },
                          )
                        : AnimatedSync(
                            animation: rotateAnimation,
                            callback: () async {
                              controller.repeat();
                              await syncDatabaseFull();
                              controller.stop();
                              controller.reset();
                            },
                          ),

                    Visibility(
                      visible:
                          profile.membertier.toString().toUpperCase() == 'GUEST'
                              ? false
                              : RXP2AppSpecific.hide(
                                  profile.membervalid.toString()),
                      child: Text(
                        'VALID UNTIL',
                        textScaler: const TextScaler.linear(1.0),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 15.sp,
                          color: ThemeColors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    Visibility(
                      visible:
                          profile.membertier.toString().toUpperCase() == 'GUEST'
                              ? false
                              : RXP2AppSpecific.hide(
                                  profile.membervalid.toString()),
                      child: SizedBox(
                        width: 200.w,
                        child: Text(
                          profile.membervalid.toString().toUpperCase(),
                          textScaler: const TextScaler.linear(1.0),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize: 24.sp,
                            color: ThemeColors.black,
                            fontWeight: FontWeight.w800,
                          ),
                          softWrap: false,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 6.h,
                    ),
                    Visibility(
                      visible: profile.membertier.toString().toUpperCase() ==
                              'GUEST'
                          ? false
                          : RXP2AppSpecific.hide(profile.membertier.toString()),
                      child: Container(
                        alignment: Alignment.center,
                        height: 40.h,
                        width: 250.w,
                        // ignore: prefer_const_constructors
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5CCDB),
                          borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(30.r),
                              bottomRight: Radius.circular(30.r)),
                        ),
                        child: Text(
                          profile.membertier.toString().toUpperCase(),
                          textScaler: const TextScaler.linear(1.0),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize: 18.sp,
                            color: const Color(0xFF68222C),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                  ]),
                ),
                Container(
                  margin: EdgeInsets.only(top: 10.w),
                  // padding:
                  //     EdgeInsets.symmetric(horizontal: 4.5.w, vertical: 4.5.w),
                  decoration: BoxDecoration(
                    // boxShadow: const [
                    //   BoxShadow(
                    //     // offset: Offset(0, -0),
                    //     color: Color.fromARGB(32, 0, 0, 0),
                    //     blurRadius: 1.0,
                    //   ),
                    // ],
                    borderRadius: BorderRadius.circular(17.r),
                    border: Border.all(
                      color: ThemeColors.white,
                      width: 2.3.r,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15.r),
                    child: SizedBox.fromSize(
                        size: Size.fromRadius(35.r), // Image radius
                        child: CachedNetworkImage(
                          key: UniqueKey(),
                          imageUrl: "${profile.memberPhoto}",
                          width: MediaQuery.of(context).size.width,
                          height: 170.w,
                          progressIndicatorBuilder: (context, url, progress) {
                            return const Image(
                                image: AssetImage(DefaulImage.defaultProfile));
                          },
                          fit: BoxFit.fitWidth,
                          errorWidget: (context, url, error) => Image.asset(
                            DefaulImage.defaultProfile,
                            width: Constant.cardHeight100,
                            fit: BoxFit.fitWidth,
                          ),
                        )

                        //  FadeInImage(
                        //   imageErrorBuilder: (context, error, stackTrace) {
                        //     return Image.asset(
                        //       DefaulImage.defaultProfile,
                        //       fit: BoxFit.cover,
                        //     );
                        //   },
                        //   placeholder:
                        //       const AssetImage(DefaulImage.defaultProfile),
                        //   image: NetworkImage('${profile.memberPhoto}'),
                        //   fit: BoxFit.cover,
                        // ),
                        ),
                  ),
                ),
              ],
            ),
          );
        });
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
        child: const Icon(
          Icons.refresh,
          color: Colors.black,
          size: 110,
        ),
      ),
    );
  }
}
