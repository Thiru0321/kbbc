import 'dart:async';
import 'package:wtlc/app_imports.dart';
import 'package:wtlc/command_call.dart';
import 'package:wtlc/common/widget/custom_text.dart';
import 'package:wtlc/custom-widget-tabs.widget.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../app/constant/asset_images.dart';
// import 'package:rxp2_comms/commonheader.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../app/constant/deviceappfeatures.dart';

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _InitialScreenState createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  int _currentIndex = 0;
  late String dirPath;

  bool isSuccess = false;
  CommandCall cmd = CommandCall();

  Future<void> getValues() async {
    bool isInternetConnected = await RXCommon.isInternetConnected();
    if (!mounted) return;
    bool isGiftshopEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXGIFTSHOP);
    bool isInterestEnabled = await RXP2AppSpecific.isAppFeatureEnabled(
        DeviceAppFeatures.DAF_RXINTEREST);
    if (isInternetConnected) {
      bool isRegistered = await Common.userInfoTable.isRegistered();
      if (isRegistered) {
        if (!mounted) return;
        context.read<ItemBloc>().add(ItemFetched(
            ITEM_MYOFFERS, await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString()));
        await Future.delayed(Duration.zero);
      }
      if ((await Common.itemCompTable.getItemCompDataforItemType(
              Constant.systemID, Item.getItemText(ITEM_MASTER)))
          .isEmpty) {
        if (!mounted) return;
        context.read<ItemBloc>().add(ItemFetched(
            ITEM_MASTER, await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString()));
        await Future.delayed(Duration.zero);
      }
      if ((await Common.itemCompTable.getItemCompDataforItemType(
              Constant.systemID, Item.getItemText(ITEM_QUICKVIEWS)))
          .isEmpty) {
        if (!mounted) return;
        context.read<ItemBloc>().add(ItemFetched(
            ITEM_QUICKVIEWS, await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString()));
        await Future.delayed(Duration.zero);
      }

      if ((await Common.itemCompTable.getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_GIFTSHOP)))
              .isEmpty &&
          isGiftshopEnabled) {
        if (!mounted) return;
        context.read<ItemBloc>().add(ItemFetched(
            ITEM_GIFTSHOP, await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString()));
        await Future.delayed(Duration.zero);
      }
      if ((await Common.itemCompTable.getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_INTERESTS)))
              .isEmpty &&
          isInterestEnabled) {
        if (!mounted) return;
        context.read<ItemBloc>().add(ItemFetched(
            ITEM_INTERESTS, await cmd.getItemRequestData(),
            status: ItemStatus.initial.toString()));
        await Future.delayed(Duration.zero);
      }

      if ((await Common.itemCompTable.getItemCompDataforItemType(
              Constant.systemID, Item.getItemText(ITEM_MOREMENU)))
          .isEmpty) {
        if (!mounted) return;
        context
            .read<ItemBloc>()
            .add(ItemFetched(ITEM_MOREMENU, await cmd.getItemRequestData()));
        await Future.delayed(Duration.zero);
      }
      if ((await Common.itemCompTable.getItemCompDataforItemType(
              Constant.systemID, Item.getItemText(ITEM_PROMOTION)))
          .isEmpty) {
        if (!mounted) return;
        context
            .read<ItemBloc>()
            .add(ItemFetched(ITEM_PROMOTION, await cmd.getItemRequestData()));
        await Future.delayed(Duration.zero);
      }
      if ((await Common.itemCompTable.getItemCompDataforItemType(
              Constant.systemID, Item.getItemText(ITEM_FACILITIES12)))
          .isEmpty) {
        if (!mounted) return;
        context.read<ItemBloc>().add(
            ItemFetched(ITEM_FACILITIES12, await cmd.getItemRequestData()));
        await Future.delayed(Duration.zero);
      }

      await Common.setPreferenceBool('updateRecordfinal', true);
    }
    /*  if ((await Common.itemCompTable.getItemCompDataforItemType(
            Constant.systemID, Item.getItemText(ITEM_MASTER)))
        .isEmpty) {
      context.read<ItemBloc>().add(ItemFetched(ITEM_MASTER, await item()));
      await Future.delayed(Duration.zero);
       
    }
    if ((await Common.itemCompTable.getItemCompDataforItemType(
            Constant.systemID, Item.getItemText(ITEM_QUICKVIEWS)))
        .isEmpty) {
      context.read<ItemBloc>().add(ItemFetched(ITEM_QUICKVIEWS, await item()));
      await Future.delayed(Duration.zero);
    }

    if ((await Common.itemCompTable.getItemCompDataforItemType(
            Constant.systemID, Item.getItemText(ITEM_MOREMENU)))
        .isEmpty) {
      context.read<ItemBloc>().add(ItemFetched(ITEM_MOREMENU, await item()));
      await Future.delayed(Duration.zero);
    }
    if ((await Common.itemCompTable.getItemCompDataforItemType(
            Constant.systemID, Item.getItemText(ITEM_PROMOTION)))
        .isEmpty) {
      context.read<ItemBloc>().add(ItemFetched(ITEM_PROMOTION, await item()));
      await Future.delayed(Duration.zero);
    }
  */
    await Common.removePreference('initialCalls');
  }

  @override
  void initState() {
    super.initState();
    RXP2AppSpecific.isMessageData();
    getDeviceConfig();
    initialization();
  }

  @override
  void dispose() {
    // Clean up resources here
    super.dispose();
  }

  void initialization() async {
    await Future.delayed(const Duration(seconds: 2));
    FlutterNativeSplash.remove();
  }

  Future<bool> getDeviceConfig() async {
    bool launch802 = await Common.getPreferenceBool('Launch802');
    String errorMessage = await Common.messageTable.getMessagesByCode('100');

    if (launch802 == false) {
      await Common.setPreferenceBool('Launch802', true);

      isSuccess = await RXP2AppSpecific.invokeDeviceConfig();
      await Future.delayed(Duration.zero);
      if (kDebugMode) {
        debugPrint('getDeviceConfig $isSuccess');
      }
    }
    if (isSuccess) {
      await Common.setPreferenceBool('initialCalls', true);
      CommandCall a = CommandCall();
      await a.getDeviceAppFeature();
      await Future.delayed(Duration.zero);
      await getValues();
      await Future.delayed(Duration.zero);
      checkAndFetchAttendance();

      // }
    } else {
      if (!await RXCommon.isInternetConnected()) {
        await PopUpWidgets.iosStylePopup(
            context, await RXP2AppSpecific.getSystemName(), errorMessage);
      }
    }

    return isSuccess;
  }

  static List<Widget> getLearningPagesList(BuildContext context) {
    List<Widget> cardList = [];
    for (int i = 1; i < 6; i++) {
      if (RXCommon.isInternetConnected() == true) {
        cardList.add(
          FutureBuilder(
              future: precacheImage(
                NetworkImage(
                    "${Constant.storageRootPath}/AppImages/LearningPages/$i.png"),
                context,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return Image.network(
                    "${Constant.storageRootPath}/AppImages/LearningPages/$i.png",
                    fit: BoxFit.cover,
                  );
                } else {
                  return Image.asset(
                    "$learningpagesAssetImage$i.png",
                    fit: BoxFit.cover,
                  );
                }
              }),
        );
      } else {
        cardList.add(
          FadeInImage(
            imageErrorBuilder: (context, error, stackTrace) {
              return Image.asset("$learningpagesAssetImage$i.png",
                  fit: BoxFit.cover);
            },
            placeholder: AssetImage("$learningpagesAssetImage$i.png"),
            image: NetworkImage(
                "${Constant.storageRootPath}/AppImages/LearningPages/$i.png"), //setImage(widget.previewImagePath),
            fit: BoxFit.cover,
          ),
        );
      }
    }

    return cardList;
  }

  List<T> map<T>(List list, Function(int, dynamic) handler) {
    final result = <T>[];
    for (var i = 0; i < list.length; i++) {
      result.add(handler(i, list[i]));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> cardList = getLearningPagesList(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        image: DecorationImage(
          image: AssetImage(
              AppColors.loadingBgPath ?? AppColors.defaultLoadingBgPath),
          fit: BoxFit.fitHeight,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.1, 0.2, 0.7, 0.9],
          colors: [
            ThemeColors.primaryColor,
            ThemeColors.primaryColor,
            Color.fromARGB(255, 0, 85, 118),
            Color.fromARGB(255, 0, 72, 100),
          ],
        ),
      ),
      child: BaseScaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
            automaticallyImplyLeading: false,
            surfaceTintColor: ThemeColors.secondaryColor,

            // elevation: null,
            backgroundColor: Colors.transparent,
            shadowColor: const Color.fromARGB(0, 255, 255, 255),
            actions: <Widget>[
              Visibility(
                visible: (isSuccess),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 8.w, horizontal: 15.w),
                  child: SizedBox(
                    width: 80,
                    child: ElevatedButton(
                      style: ButtonStyle(
                        shadowColor:
                            WidgetStatePropertyAll(ThemeColors.primaryColor),
                        backgroundColor:
                            WidgetStatePropertyAll(ThemeColors.secondaryColor),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(40.0),
                          ),
                        ),
                        // side: WidgetStateProperty.all<BorderSide>(
                        //   const BorderSide(
                        //     color: Colors
                        //         .white, // Specify the border color you want
                        //     width: 2.0, // Specify the border width
                        //   ),
                        // ),
                      ),
                      onPressed: () async {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CustomWidgetExample(
                              menuScreenContext: context,
                              //  dirPath: dirPath,
                              initIndex: 0,
                            ),
                          ),
                        );
                      },
                      child: const CustomText(
                        text: "SKIP",
                        style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            color: ThemeColors.textColor,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
        body: Stack(
          children: <Widget>[
            // Clip so previous slide's outline/border doesn't overlap during swipe (Issue 2)
            ClipRect(
              child: CarouselSlider(
                options: CarouselOptions(
                  height: MediaQuery.of(context).size.height - 130.w,
                  viewportFraction: 1,
                  autoPlay: true,
                  autoPlayAnimationDuration: const Duration(seconds: 1),
                  pauseAutoPlayOnTouch: true,
                  onPageChanged: (index, reason) {
                    if (mounted) {
                      setState(() {
                        _currentIndex = index;
                        if (index == cardList.length - 1) {
                          if (isSuccess) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CustomWidgetExample(
                                  menuScreenContext: context,
                                  // dirPath: dirPath,
                                  initIndex: 0,
                                ),
                              ),
                            );
                          }
                        }
                      });
                    }
                  },
                ),
                items: cardList.map((card) {
                  return Builder(builder: (BuildContext context) {
                    return ClipRect(child: card);
                  });
                }).toList(),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: MediaQuery.of(context).size.height / 6.5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: cardList.asMap().entries.map((entry) {
                    final index = entry.key;
                    return Container(
                      width: 30.0,
                      height: 10.0,
                      margin: const EdgeInsets.symmetric(
                        vertical: 10.0,
                        horizontal: 2.0,
                      ),
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        borderRadius:
                            const BorderRadius.all(Radius.circular(5)),
                        color: _currentIndex == index
                            ? ThemeColors.secondaryColor
                            : ThemeColors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
