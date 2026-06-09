import 'package:wtlc/app_imports.dart';
import 'package:wtlc/app/constant/deviceappfeatures.dart';
import 'package:wtlc/app/presentation/common/pages/item_click.dart';
import 'package:wtlc/common/widget/custom_text.dart';
import 'package:wtlc/profilescreen/model.dart';
import 'package:wtlc/profilescreen/editprofile.dart';
import 'package:rxp2_common/data/datasources/deviceappfeature_datasource.dart';
import '../app/constant/asset_images.dart';
import '../common/widget/svg_image.dart';

bool isShowEditProfilePopup = false;

class Membership extends StatefulWidget {
  final double height;
  final double width;
  final Map<String, dynamic> userInfo;
  final bool renew;
  final bool isEnableProfileUpdate;
  const Membership(
      {super.key,
      required this.height,
      required this.width,
      required this.userInfo,
      required this.renew,
      required this.isEnableProfileUpdate});

  @override
  State<Membership> createState() => _MembershipState();
}

class _MembershipState extends State<Membership> {
  ProfileItems item = const ProfileItems();

  Future<void> _getRecords() async {
    var res = await Common.userInfoTable.getUserInfoData();
    if (res.isNotEmpty) {
      setState(() {
        String mobileNo = res.first.mobilePhone ?? '';
        item = item.copyWith(
          phno: RXP2AppSpecific.handleMobileNoFormat(mobileNo),
          mailid: res.first.email,
          membertier: widget.userInfo['membertier'],
          smsOptIn: res.first.sMSOptInOutStatus,
          emailOptIn: res.first.emailOptInOutStatus,
          gamingSMS: res.first.gamingSMSOptInOutStatus,
          gamingEmail: res.first.gamingEmailOptInOutStatus,
          marketingOptIn: res.first.marketingOptInOutStatus,
          membershiprenew: "RENEW NOW",
        );
      });
    } else {
      setState(() {
        item = item.copyWith(
          phno: '',
          mailid: '',
          smsOptIn: '',
          emailOptIn: '',
          marketingOptIn: '',
          gamingSMS: '',
          gamingEmail: '',
          membershiprenew: "RENEW NOW",
        );
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _getRecords();
    item = item.copyWith(membershipheader: 'MEMBERSHIP');
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width - 60;
    // ignore: unused_local_variable
    final tempwidth = (width / 2);
    // ignore: no_leading_underscores_for_local_identifiers
    _size(var value) {
      var setheight = MediaQuery.of(context).size.height * value;
      return setheight;
    }

    String mail = RXP2AppSpecific.checkInput(item.mailid.toString());
    String emailId = Uri.decodeComponent(mail);
    return FutureBuilder<void>(
        future: _getRecords(),
        builder: (context, snapshot) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Container(
              decoration: BoxDecoration(
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromARGB(64, 0, 0, 0),
                    blurRadius: 20.0,
                  ),
                ],
                borderRadius: BorderRadius.circular(12.r),
                color: ThemeColors.white,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        // width: MediaQuery.of(context).size.width / (1.8),
                        height: 34.w,
                        decoration: BoxDecoration(
                          color: ThemeColors.secondaryColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12.r),
                            topRight: const Radius.circular(0),
                            bottomRight: Radius.circular(10.r),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    child: svgPicture(
                                      assetPath: ProfileImage.profileIcon,
                                      color: ThemeColors.black,
                                      height: 19.w,
                                      width: 19.w,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 10.w,
                                  ),
                                  Center(
                                    child: CustomText(
                                      text: item.membertier
                                                  .toString()
                                                  .toUpperCase() ==
                                              'GUEST'
                                          ? 'GUEST'
                                          : item.membershipheader.toString(),
                                      style: TextStyle(
                                        fontFamily: Constant.fontFamily,
                                        fontSize: item.fontsizes,
                                        color: ThemeColors.textColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 4.w,
                                  ),
                                  // Padding(
                                  //padding: const EdgeInsets.all(5),
                                  // child:
                                  Visibility(
                                    visible: widget.isEnableProfileUpdate,
                                    child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Center(
                                            child: svgPicture(
                                              assetPath: ProfileImage.editIcon,
                                              // color: ThemeColors.secondaryColor,
                                              height: 22.w,
                                              width: 22.w,
                                            ),
                                          ),
                                          IconButton(
                                            iconSize: 20.w,
                                            onPressed: () {
                                              showDialog(
                                                barrierColor:
                                                    const Color.fromARGB(
                                                        144, 0, 0, 0),
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return CustomDialogBox(
                                                      gamingSMSOptIn:
                                                          item.gamingSMS ?? "",
                                                      gamingEmailOptIn:
                                                          item.gamingEmail ??
                                                              "",
                                                      phno: item.phno ?? "",
                                                      mailid: item.mailid ?? "",
                                                      emailOptIn:
                                                          item.emailOptIn ?? '',
                                                      smsOptIn:
                                                          item.smsOptIn ?? '',
                                                      marketingOptIn:
                                                          item.marketingOptIn ??
                                                              '');
                                                },
                                              );
                                            },
                                            icon: Container(
                                              color: const Color.fromARGB(
                                                  0, 0, 0, 0),
                                            ),
                                          )
                                        ]),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Visibility(
                        visible: widget.renew,
                        child: GestureDetector(
                          onTap: () async {
                            RXCommon rxCommon = RXCommon();
                            DeviceAppFeaturesMessageRecord renew =
                                await rxCommon.renewURL(
                                    DeviceAppFeatures.DAF_MEMBERSHIPRENEWAL);
                            debugPrint(renew.toString());

                            if (!context.mounted) return;
                            await handleClickItem(
                                context,
                                "RENEW NOW",
                                "",
                                renew.actionDesc,
                                "",
                                Constant.systemID,
                                "",
                                renew.actionURL,
                                "",
                                renew.message2,
                                renew.message3,
                                renew.message4,
                                "",
                                "");
                          },
                          child: Padding(
                            padding: EdgeInsets.all(3.h),
                            child: Row(
                              children: [
                                Container(
                                  height: 22.h,
                                  width: 60.w,
                                  decoration: BoxDecoration(
                                    color: ThemeColors.primaryColor,
                                    borderRadius: const BorderRadius.only(
                                      topRight: Radius.circular(10.0),
                                      bottomRight: Radius.circular(10.0),
                                      topLeft: Radius.circular(10.0),
                                      bottomLeft: Radius.circular(10.0),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(5.0),
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.fitWidth,
                                        child: Text(
                                          textScaler:
                                              const TextScaler.linear(1.0),
                                          item.membershiprenew.toString(),
                                          style: TextStyle(
                                            // fontSize: item.membertxtsiz,
                                            fontFamily: Constant.fontFamily,
                                            fontSize: item.fontsizes,
                                            color: ThemeColors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.only(left: 18.w, right: 10.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        svgPicture(
                          assetPath: ProfileImage.emailProfile,
                          color: ThemeColors.black,
                          height: 18.h,
                          width: 18.h,
                        ),
                        SizedBox(
                          width: 10.w,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 95.w,
                              child: const Text(
                                'EMAIL',
                                textScaler: TextScaler.linear(1.0),
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontFamily: Constant.fontFamily,
                                  fontSize: 11,
                                  color: ThemeColors.black,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Text(
                              emailId, textScaler: const TextScaler.linear(1.0),

                              //textAlign: TextAlign.start,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: Constant.fontFamily,
                                fontSize: item.fontsizes,
                                color: ThemeColors.black,
                                fontWeight: FontWeight.w700,
                              ),
                              softWrap: false,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                      height: height > 800
                          ? _size(0.022)
                          : height > 500
                              ? _size(0.026)
                              : _size(0.015)),
                  Padding(
                    padding: EdgeInsets.only(left: 18.w, right: 10.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        svgPicture(
                          assetPath: ProfileImage.mobileProfile,
                          color: ThemeColors.black,
                          height: 18.h,
                          width: 18.h,
                        ),
                        SizedBox(
                          width: 10.w,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 100.w,
                              child: const Text(
                                'MOBILE NUMBER',
                                textScaler: TextScaler.linear(1.0),
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontFamily: Constant.fontFamily,
                                  fontSize: 11,
                                  color: ThemeColors.black,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Text(
                              RXP2AppSpecific.checkInput(item.phno.toString()),
                              textScaler: const TextScaler.linear(1.0),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: Constant.fontFamily,
                                fontSize: item.fontsizes,
                                color: ThemeColors.black,
                                fontWeight: FontWeight.w700,
                              ),
                              softWrap: false,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
          );
        });
  }
}

class Submember extends StatelessWidget {
  final String name;
  final IconData icondata;
  final String nametitle;
  final double width1;

  const Submember({
    super.key,
    required this.name,
    required this.nametitle,
    required this.icondata,
    required this.width1,
  });

  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();

    // debugPrint(header);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icondata,
          size: 25.h,
          color: ThemeColors.secondaryColor,
        ),
        SizedBox(
          width: 8.w,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 95.w,
              child: Text(
                nametitle,
                textScaler: const TextScaler.linear(1.0),
                textAlign: TextAlign.start,
                style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontSize: 12,
                    color: ThemeColors.secondaryColor),
              ),
            ),
            SizedBox(
              height: 3.h,
            ),
            SizedBox(
              width: 95.w,
              child: Text(
                name, textScaler: const TextScaler.linear(1.0),

                //textAlign: TextAlign.start,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: Constant.fontFamily,
                  fontSize: item.fontsizes,
                  color: ThemeColors.secondaryColor,
                  fontWeight: FontWeight.w700,
                ),
                softWrap: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
