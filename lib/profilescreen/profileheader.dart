import 'package:kbbc/app_imports.dart';
import 'package:drift/drift.dart' as d;
import 'package:kbbc/common/widget/custom_text.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:kbbc/profilescreen/model.dart';
import '../app/constant/asset_images.dart';
import '../common/widget/svg_image.dart';
import '../custom-widget-tabs.widget.dart';
import 'constants.dart';

class ProfileHeader extends StatefulWidget {
  final bool isPRofileLock;

  const ProfileHeader({
    super.key,
    // required this.dirPath,
    required this.isPRofileLock,
  });

  // late String dirPath;

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  // ignore: unused_field
  bool _isSigningOut = false;
  ProfileItems item = const ProfileItems();

  @override
  void initState() {
    super.initState();
    item = item.copyWith(
      profileHeader: "MY PROFILE",
    );
  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    item = item.copyWith(
      membertxtsiz: width / 16,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: svgPicture(
                assetPath: ProfileImage.profileIcon,
                color: ThemeColors.white,
                height: 18.w,
                width: 18.w,
              ),
            ),
            SizedBox(
              width: 5.w,
            ),
            Text(
              item.profileHeader.toString(),
              textScaler: const TextScaler.linear(1.0),
              style: TextStyle(
                fontFamily: Constant.fontFamily,
                fontSize: 17.sp,
                color: Constants.primarycolors,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 30.w,
          width: 105.w,
          // Show logout only when RXPatronProfileLock DAF is ON (profile lock enabled).
          child: widget.isPRofileLock
              ? ElevatedButton(
                  style: ButtonStyle(
                    padding: const WidgetStatePropertyAll(EdgeInsets.all(0)),
                    shadowColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                    overlayColor: WidgetStatePropertyAll(
                        ThemeColors.primaryColor.withValues(alpha: 0.1)),
                    backgroundColor:
                        WidgetStatePropertyAll(ThemeColors.secondaryColor),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40.0),
                      ),
                    ),
                    // side: MaterialStateProperty.all<BorderSide>(
                    //   BorderSide(
                    //     color:
                    //         Colors.white, // Specify the border color you want
                    //     width: 1.5.w, // Specify the border width
                    //   ),
                    // ),
                  ),
                  onPressed: () async {
                    setState(() {
                      _isSigningOut = true;
                    });
                    await Common.userInfoTable.insertOrUpdateUserInfoData(
                        await Common.userInfoTable.getUserAccountID(),
                        const UserInfoCompanion(isLoggedIn: d.Value("0")));
                    // await FacebookAuth.instance.logOut();
                    // await FirebaseAuth.instance.signOut();
                    // await Authentication.signOut(context: context);

                    setState(() {
                      _isSigningOut = false;
                    });

                    if (!context.mounted) return;
                    PersistentNavBarNavigator.pushNewScreen(
                      context,
                      screen: CustomWidgetExample(
                        menuScreenContext: context,
                        //  dirPath: widget.dirPath,
                        initIndex: 0,
                      ),
                      withNavBar: false, // OPTIONAL VALUE. True by default.
                    );
                    CustomWidgetExample.updateIndex(0);
                    GlobalController.isClickDisabled = false;
                  },
                  child: SizedBox(
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        svgPicture(
                          assetPath: ProfileImage.logout,
                          color: ThemeColors.textColor,
                          height: 16.w,
                          width: 16.w,
                        ),
                        SizedBox(
                          width: 3.w,
                        ),
                        CustomText(
                          text: Constants.logout,
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize: 12.sp,
                            color: ThemeColors.textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
