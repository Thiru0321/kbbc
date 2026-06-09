import 'package:wtlc/app_imports.dart';
import 'package:wtlc/popup/popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wtlc/app/constant/colors.dart';
import 'package:rxp2_common/rxcommon.dart';

import '../../../../common/common_function/global_controller.dart';
import '../../../constant/asset_images.dart';
import '../../../constant/constant.dart';
import '../pages/item_click.dart';
import 'package:wtlc/new_ui/theme/app_colors.dart';
// import 'package:rxp2_comms/commonheader.dart';

class ItemGame extends StatefulWidget {
  final String title;
  final String previewImagePath;
  final String actionDescription;
  final String itemType;
  final String sysId;
  final String transId;
  final String extUrl;
  final String gameTxID;
  final String gameDataB64;
  final String gamePurpose;

  final String transactionDetailID;

  const ItemGame({
    super.key,
    required this.title,
    required this.previewImagePath,
    required this.actionDescription,
    required this.itemType,
    required this.sysId,
    required this.transId,
    required this.extUrl,
    required this.gameTxID,
    required this.transactionDetailID,
    required this.gameDataB64,
    required this.gamePurpose,
  });

  @override
  State<ItemGame> createState() => _ItemGameState();
}

class _ItemGameState extends State<ItemGame> {
  Future<void> onTap() async {
    String errorMessage = await Common.messageTable.getMessagesByCode('100');
    // ConnectivityResult result = await Connectivity().checkConnectivity();

    if (await RXCommon.isInternetConnected() == false) {
      if (!mounted) return;
      await PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
    } else {
      /*  String gamePurpose = '';

      String regGameB64 =
          await Common.getPreferenceString('RegistrationGameData');
      String attenGameB64 =
          await Common.getPreferenceString('AttendanceGameData');
      if (widget.index == 0 && regGameB64.isNotEmpty) {
        gamePurpose = 'GAME_APPREG';
      } else if ((widget.index == 1 || regGameB64.isEmpty) &&
          attenGameB64.isNotEmpty) {
        gamePurpose = 'ATTENDANCEHTMLGAME';
      } */

      if (!mounted) return;
      await handleClickItem(
          context,
          widget.title,
          widget.previewImagePath,
          widget.actionDescription,
          widget.itemType,
          widget.sysId,
          widget.transId,
          widget.extUrl,
          widget.gameTxID,
          widget.gamePurpose,
          "",
          "",
          widget.transactionDetailID,
          widget.gameDataB64);
    }
  }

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
                  width: Constant.giftwidth,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius:
                        BorderRadius.circular(Constant.cornerRadius12),
                    border: Border.all(
                      width: Constant.borderWidth02,
                      color: ThemeColors.secondaryColor,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 8.w),
                        child: SizedBox(
                          width: 65.w,
                          child: Text(
                            widget.title.toUpperCase(),
                            textScaler: const TextScaler.linear(1.0),
                            textAlign: TextAlign.left,
                            // 'WEEKLY DRAW ENTRIES',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: Constant.fontFamily,
                              fontSize: 12.sp,
                              color: ThemeColors.white,
                              fontWeight: FontWeight.w400,
                            ),
                            softWrap: false,
                          ),
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsets.only(top: 5.w, bottom: 5.w, right: 5.w),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: FadeInImage(
                            imageErrorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.3),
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
                              );
                            },
                            placeholder: AssetImage(AppColors.logoPath ??
                                AppColors.splashLogoPath ??
                                AppColors.defaultLogoPath),
                            image: NetworkImage(widget.previewImagePath),
                            fit: BoxFit.fitHeight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Align(
                //   alignment: Alignment.centerRight,
                //   child: Container(
                //     width: Constant.imageHeight,
                //     color: Colors.transparent,
                //     child: Padding(
                //       padding: const EdgeInsets.only(
                //           top: Constant
                //               .padding05), //apply padding to all four sides
                //       child: Text(textScaler: const TextScaler.linear(1.0),
                //         widget.title,
                //         textAlign: TextAlign.center,
                //         style: CustomTextStyle.getDescStyle(Colors.white),
                //         maxLines: Constant.maxLines02,
                //         overflow: TextOverflow.ellipsis,
                //       ),
                //     ),
                //   ),
                // ),
              ]),
            )));
  }
}
