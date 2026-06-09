import 'package:kbbc/app_imports.dart';
import 'package:flutter/services.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:kbbc/profilescreen/model.dart';

import '../app/constant/asset_images.dart';
import '../common/widget/svg_image.dart';

class Pointvalidity extends StatefulWidget {
  final String textvalue;

  const Pointvalidity({super.key, required this.textvalue});

  @override
  State<Pointvalidity> createState() => _PointvalidityState();
}

class _PointvalidityState extends State<Pointvalidity> {
  List pointdata = [];
  List _title = [];

// Fetch content from the json file
  Future<void> loadData() async {
    final String response = await rootBundle.loadString('assets/sample.json');
    final data = await json.decode(response);

    setState(() {
      pointdata = data["PointsData"];
      _title = data["Title"];
      // ignore: unused_local_variable
      // int datanum = _Pointdata.length;
    });
  }

  @override
  void initState() {
    super.initState();
    loadData(); //.then((value) => catalogdata=value);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    ProfileItems item = const ProfileItems();

    String textvalue = widget.textvalue;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TapToExpandNextier(
        content: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              //Text(textScaler: const TextScaler.linear(1.0),_Pointdata.toString()),
              //_items.isNotEmpty
              SizedBox(
                height: 50,
                width: width,
                child: Card(
                  color: ThemeColors.secondaryColor,
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    scrollDirection: Axis.horizontal,
                    itemCount: _title.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _title[index],
                              textScaler: const TextScaler.linear(1.0),
                              style: TextStyle(
                                fontFamily: Constant.fontFamily,
                                fontSize: item.fontsizes,
                                color: ThemeColors.secondaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: width / 8)
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(
                height: height / 1.6,
                child: GroupedListView<dynamic, String>(
                  physics: const NeverScrollableScrollPhysics(),
                  elements: pointdata,
                  groupBy: (element) => element['PtsType'],
                  groupComparator: (value1, value2) => value2.compareTo(value1),
                  itemComparator: (item1, item2) =>
                      item1['Earned'].compareTo(item2['Earned']),
                  order: GroupedListOrder.DESC,
                  // useStickyGroupSeparators: true,
                  groupSeparatorBuilder: (String value) => SizedBox(
                    height: 50,
                    width: width,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              value /* ["PtsType"] */ .toString(),
                              textScaler: const TextScaler.linear(1.0),

                              // _Pointdata[index]["PtsType"],
                              style: TextStyle(
                                fontFamily: Constant.fontFamily,
                                fontSize: item.fontsizes,
                                color: ThemeColors.secondaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  itemBuilder: (c, element) {
                    return SizedBox(
                      width: width,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    element["Earned"],
                                    textScaler: const TextScaler.linear(1.0),
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: item.fontsizes,
                                      color: ThemeColors.secondaryColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    element["Points"],
                                    textScaler: const TextScaler.linear(1.0),
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: item.fontsizes,
                                      color: ThemeColors.secondaryColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    element["ValidUntil"],
                                    textScaler: const TextScaler.linear(1.0),
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: item.fontsizes,
                                      color: ThemeColors.secondaryColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        ),
        title1: SizedBox(
          height: 44.w,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  child: Align(
                    alignment: Alignment.center,
                    child: svgPicture(
                      assetPath: ProfileImage.pointsValidity,
                      // color: ThemeColors.secondaryColor,
                      height: 22.h,
                      width: 22.h,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: 8.w),
                  child: Text(
                    textvalue,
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
        ),
        // onTapPadding: 10,
        closedHeight: 44.w,
        scrollable: true,
        borderRadius: 10.w,
        openedHeight: 440.w,
      ),
    );
  }
}

class TapToExpandNextier extends StatefulWidget {
  final Widget content;

  final Widget title1;

  /// A parameter that is used to show the trailing widget.
  final Widget? trailing;

  /// A parameter that is used to set the color of the widget.
  final Color? color;

  /// Used to set the color of the shadow.
  final List<BoxShadow>? boxShadow;

  /// Used to make the widget scrollable.
  final bool? scrollable;

  /// Used to set the height of the widget when it is closed.
  final double? closedHeight;

  /// Used to set the height of the widget when it is opened.
  final double? openedHeight;

  /// Used to set the duration of the animation.
  final Duration? duration;

  /// Used to set the padding of the widget when it is closed.
  final double? onTapPadding;

  /// Used to set the border radius of the widget.
  final double? borderRadius;

  /// Used to set the physics of the scrollable widget.
  final ScrollPhysics? scrollPhysics;

  /// A constructor.
  const TapToExpandNextier({
    super.key,
    required this.content,
    required this.title1,
    this.color,
    this.scrollable,
    this.closedHeight,
    this.openedHeight,
    this.boxShadow,
    this.duration,
    this.onTapPadding,
    this.borderRadius,
    this.scrollPhysics,
    this.trailing,
  });
  @override
  State<TapToExpandNextier> createState() => _TapToExpandNextierState();
}

class _TapToExpandNextierState extends State<TapToExpandNextier> {
  ProfileItems item = const ProfileItems();
  bool isExpanded = true;
  @override
  Widget build(BuildContext context) {
    bool scrollable = widget.scrollable ?? false;

    /// Used to make the widget clickable.
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () {
        /// Changing the state of the widget.
        setState(() {
          isExpanded = !isExpanded;
        });
      },
      child: AnimatedContainer(
        height:

            /// Used to set the height of the widget when it is closed and opened depends on the isExpanded parameter.
            isExpanded ? widget.closedHeight ?? 70 : widget.openedHeight ?? 240,
        curve: Curves.fastLinearToSlowEaseIn,
        duration: widget.duration ?? const Duration(milliseconds: 1200),
        decoration: BoxDecoration(
          /// Used to set the default value of the boxShadow parameter.

          color: isExpanded ? ThemeColors.secondaryColor : ThemeColors.white,
          borderRadius: BorderRadius.all(
            Radius.circular(isExpanded ? widget.borderRadius ?? 15.w : 15.w),
          ),
        ),
        child: scrollable
            ? ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  !isExpanded
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              height: 34.w,
                              decoration: BoxDecoration(
                                color: ThemeColors.primaryColor,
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
                                    Align(
                                      alignment: Alignment.topCenter,
                                      child: svgPicture(
                                        assetPath: ProfileImage.pointsValidity,
                                        // color: ThemeColors.secondaryColor,
                                        height: 22.h,
                                        width: 22.h,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 4.w,
                                    ),
                                    Center(
                                      child: Text(
                                        textScaler:
                                            const TextScaler.linear(1.0),
                                        "POINTS EXPIRY",
                                        style: TextStyle(
                                          fontFamily: Constant.fontFamily,
                                          fontSize: item.fontsizes,
                                          color: ThemeColors.textColor,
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
                            const SizedBox(width: 20),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            widget.title1,
                          ],
                        ),

                  isExpanded ? const SizedBox() : SizedBox(height: 12.h),

                  /// Used to show the content of the widget.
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
                    secondChild: widget.content,
                    crossFadeState: isExpanded
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    duration:
                        widget.duration ?? const Duration(milliseconds: 1200),
                    reverseDuration: Duration.zero,
                    sizeCurve: Curves.fastLinearToSlowEaseIn,
                  ),
                ],
              )
            : ListView(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      widget.title1,
                    ],
                  ),

                  isExpanded ? const SizedBox() : const SizedBox(height: 20),

                  /// Used to show the content of the widget.
                  AnimatedCrossFade(
                    firstChild: const Text(
                      '',
                      textScaler: TextScaler.linear(1.0),
                      style: TextStyle(
                        fontFamily: Constant.fontFamily,
                        fontSize: 0,
                      ),
                    ),
                    secondChild: widget.content,
                    crossFadeState: isExpanded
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
