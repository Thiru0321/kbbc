import 'package:wtlc/app/constant/asset_images.dart';
import 'package:wtlc/app_imports.dart';
import 'package:wtlc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:wtlc/profilescreen/model.dart';
import '../bubble/selet_bubble.dart';
import '../common/widget/svg_image.dart';
import '../custom-widget-tabs.widget.dart';

class Interest extends StatefulWidget {
  final String textvalue;
  final String label;

  const Interest({
    super.key,
    required this.textvalue,
    required this.label,
  });

  @override
  State<Interest> createState() => _InterestState();
}

class _InterestState extends State<Interest> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InterestWidget(
        title: widget.label,
        title1: SizedBox(
          // color: Color.fromARGB(255, 142, 142, 142),
          height: 44.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 8.w, right: 6.w),
                child: svgPicture(
                  assetPath: BrandingAssets.favouritesCheck,
                  color: ThemeColors.black,
                  height: 20.w,
                ),
              ),
              SizedBox(
                width: 5.w,
              ),
              Padding(
                padding: EdgeInsets.only(left: 0.w),
                child: Text(
                  widget.textvalue,
                  textScaler: const TextScaler.linear(1.0),
                  style: TextStyle(
                    fontFamily: Constant.fontFamily,
                    fontSize: item.fontsizes,
                    color: ThemeColors.textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        // onTapPadding: 20.h,
        closedHeight: 44.w,
        scrollable: false,
        borderRadius: 10.w,
      ),
    );
  }
}

class InterestWidget extends StatefulWidget {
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
  final String title;

  /// A constructor.
  const InterestWidget({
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
  _InterestWidgetState createState() => _InterestWidgetState();
}

class _InterestWidgetState extends State<InterestWidget>
    with SingleTickerProviderStateMixin {
  ProfileItems item = const ProfileItems();
  late AnimationController controller;
  late Animation<double> rotateAnimation;

  String value = '';
  List<int> selectedIndexes = [];
  List<BubbleModel> bubbles = [];
  bool isNavigating = false;
  bool isLoading = false;
  String? storagePath = '';
  double conHeight = 0;

  @override
  void initState() {
    super.initState();
    setState(() {
      value = widget.title;
    });

    controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    rotateAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(controller);
  }

  Future<void> _getRecords() async {
    var res = await Common.deviceConfigTable.getDeviceConfigData();
    String storagePath = await Common.deviceConfigTable.getStoragePath();
    if (storagePath.isEmpty) {
      storagePath = Constant.storageRootPath;
    } else {
      storagePath = '$storagePath${Constant.systemID}';
    }
    if (res.isNotEmpty) {
      setState(() {
        var tagsJsonB64 = jsonDecode(
            Common.decodeBase64String(res[0].tagsJsonB64.toString()));

        if (tagsJsonB64[0]['Type'] == 'Interest') {
          for (var item in tagsJsonB64) {
            if (item['Type'] == 'Interest' &&
                item['Tags'] != null &&
                item['Tags'] is List) {
              for (var tag in item['Tags']) {
                if (tag['Cap'] != null &&
                    tag['ImgURL'] != null &&
                    tag['TagID'] != null) {
                  BubbleModel bubble = BubbleModel(
                    imgURL: tag['ImgURL'],
                    cap: tag['Cap'],
                    tagID: tag['TagID'],
                  );
                  bubbles.add(bubble);
                }
              }
            }
          }
        } else {
          if (kDebugMode) {
            debugPrint('none');
          }
        }
        var h = bubbles.length / 3;
        var val = h.ceil();
        var space = val == 2
            ? 3
            : val > 6
                ? 14
                : 12;
        conHeight = (val * 65) - (space * h).h;
      });
    } else {
      setState(() {});
    }
  }

  Future<void> retrieveSelectedIndexes() async {
    if (await Common.userInfoTable.isRegistered()) {
      var res = await Common.userInfoTable.getUserInfoData();
      var tagsJsonB64 = jsonDecode(
          Common.decodeBase64String(res[0].patronTagsB64.toString()));

      List? interests = tagsJsonB64['Interest'];
      if (kDebugMode) {
        debugPrint(interests.toString());
      }
      if (kDebugMode) {
        debugPrint(bubbles.toString());
      }

      for (int i = 0; i < bubbles.length; i++) {
        String tagIDD = bubbles[i].tagID;

        // Check if 'TagID' exists in the JSON data
        bool tagIDExists = interests!.any((data) {
          String tagID = data["TagID"].toString();
          if (kDebugMode) {
            debugPrint(tagID);
          }
          return tagIDD == tagID;
        });

        // Set 'isSelected' to true if 'TagID' exists, otherwise set it to false
        bubbles[i].isSelected = tagIDExists;

        // If the item is selected, add its index to the selectedIndexes list
        if (tagIDExists) {
          selectedIndexes.add(i);
        }
      }
    } else {
      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        List<String>? storedIndexes = prefs.getStringList('selectedIndexes');
        if (storedIndexes != null) {
          setState(() {
            selectedIndexes = storedIndexes.map(int.parse).toList();
            for (int index in selectedIndexes) {
              if (index >= 0 && index < bubbles.length) {
                bubbles[index].isSelected = true;
              }
            }
          });
        }
      } catch (error) {
        if (kDebugMode) {
          debugPrint('Error retrieving selected indexes: $error');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () async {
        if (isExpandInterest) {
          _getRecords().then((_) {
            retrieveSelectedIndexes();
          });
          setState(() {
            isExpandInterest = !isExpandInterest;
            bubbles.clear();
          });
        } else {
          GlobalController.isBubblePage = true;
          PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: const BubblePage(profile: false, interest: true),
            withNavBar: false,
          ).then((value) {
            GlobalController.isBubblePage = true;
            bubbles.clear();
            _getRecords().then((_) {
              retrieveSelectedIndexes();
            });
          });
        }
      },
      child: AnimatedContainer(
          /* margin: EdgeInsets.symmetric(
          /// Used to set the padding of the widget when it is closed.
          horizontal: isExpandInterest ? 25 : widget.onTapPadding ?? 10,
          vertical: 10,
        ),*/

          height: isExpandInterest ? widget.closedHeight ?? 70 : conHeight.w,
          curve: Curves.fastLinearToSlowEaseIn,
          duration: widget.duration ?? const Duration(milliseconds: 1200),
          decoration: BoxDecoration(
            boxShadow: [
              isExpandInterest
                  ? const BoxShadow(
                      color: Color.fromARGB(64, 0, 0, 0),
                      blurRadius: 10.0,
                    )
                  : const BoxShadow(
                      color: Color.fromARGB(0, 0, 0, 0),
                      blurRadius: 0.0,
                    ),
            ],
            color: isExpandInterest
                ? ThemeColors.secondaryColor
                : ThemeColors.white,
            borderRadius: BorderRadius.all(
              Radius.circular(
                  isExpandInterest ? widget.borderRadius ?? 15.w : 15.w),
            ),
          ),
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              /// Creating a row with two widgets. The first widget is the title widget and the
              /// second widget is the trailing widget. If the trailing widget is null, then it will
              /// show an arrow icon.
              !isExpandInterest
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          overlayColor:
                              const WidgetStatePropertyAll(Colors.transparent),
                          onTap: () {
                            if (!isExpandInterest) {
                              setState(() {
                                isExpandInterest = !isExpandInterest;
                              });
                            }
                          },
                          child: Container(
                            width: width / 2,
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
                                      assetPath: BrandingAssets.favouritesCheck,
                                      color: ThemeColors.textColor,
                                      height: 20.w,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 10.w,
                                  ),
                                  Center(
                                    child: Text(
                                      widget.title.toString(),
                                      textScaler: const TextScaler.linear(1.0),
                                      style: TextStyle(
                                        fontFamily: Constant.fontFamily,
                                        fontSize: item.fontsizes,
                                        color: ThemeColors.textColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  // SizedBox(
                                  //   width: 28.w,
                                  // ),
                                ],
                              ),
                            ),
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
              isExpandInterest ? const SizedBox() : SizedBox(height: 5.w),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                      height: conHeight.w,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: GridView.builder(
                            itemCount: bubbles.length,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 0,
                              mainAxisSpacing: 0.0,
                              childAspectRatio: MediaQuery.of(context)
                                      .size
                                      .width /
                                  (MediaQuery.of(context).size.height / 4.2.w),
                            ),
                            itemBuilder: (BuildContext context, int index) {
                              return Center(
                                child: Container(
                                  height: 28.w,
                                  width: 90.w,
                                  decoration: BoxDecoration(
                                      // border: Border.all(
                                      //     width: 2,
                                      //     color: ThemeColors.primaryColor),
                                      color: ThemeColors.secondaryColor,
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(40))),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                            left: 5.w, right: 3.w),
                                        child: Container(
                                          height: 20.w,
                                          width: 20.w,
                                          decoration: BoxDecoration(
                                              color: bubbles[index].isSelected
                                                  ? ThemeColors.white
                                                  : ThemeColors.secondaryColor,
                                              border: Border.all(
                                                  width: 1.5,
                                                  color: ThemeColors.white),
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(40))),
                                          child: bubbles[index].isSelected
                                              ? Icon(
                                                  Icons.check,
                                                  size: 15.w,
                                                  color:
                                                      ThemeColors.primaryColor,
                                                )
                                              : null,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 55.w,
                                        child: Text(
                                          textScaler:
                                              const TextScaler.linear(1.0),
                                          bubbles[index].cap,
                                          style: TextStyle(
                                              overflow: TextOverflow.ellipsis,
                                              fontFamily: Constant.fontFamily,
                                              color: ThemeColors.textColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 11.sp),
                                          maxLines: 1,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ))
                ],
              )
            ],
          )),
    );
  }
}
