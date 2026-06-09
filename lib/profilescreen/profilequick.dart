import 'package:kbbc/app_imports.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';
import 'package:rxp2_common/data/datasources/deviceappfeature_datasource.dart';
import 'package:kbbc/app/constant/asset_images.dart';
import 'package:kbbc/app/constant/colors.dart';
import 'package:kbbc/command_call.dart';
import 'package:kbbc/profilescreen/model.dart';
import '../app/constant/deviceappfeatures.dart';
import '../app/presentation/common/pages/item_click.dart';
import '../app/presentation/common/pages/webview.dart';
import '../app/presentation/home/view/inbox.dart';
import '../registerpage/browserviewwidget.dart';
import 'Nextier.dart';
import 'package:cached_network_image/cached_network_image.dart';

class Profilequick extends StatefulWidget {
  const Profilequick({
    super.key,
    required this.userInfo,
    required this.isGuest,
    required this.quickData,
  });

  final Map<String, dynamic> userInfo;
  final List<dynamic> quickData;
  final bool isGuest;

  @override
  State<Profilequick> createState() => _ProfilequickState();
}

class _ProfilequickState extends State<Profilequick> {
  List notificationList = [];
  Future<void> fetchInboxData() async {
    var inboxData = await Common.notificationInboxTable
        .getNotificationInboxData(Constant.systemID);

    if (inboxData.isNotEmpty) {
      setState(() {
        notificationList = inboxData;
      });
    } else {
      setState(() {
        notificationList = [];
      });
    }
  }

  void removeNotification(int index) {
    // setState(() {
    //   Common.notificationInboxTable.deleteSelectedInboxData(
    //       notificationList[index].notificationID, Constant.systemID);
    //   notificationList.removeAt(index);
    // });
  }
  // Future<void> getProfileQuickviewData() async {
  //   Map<String, dynamic> itemRequestData = {
  //     'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
  //     'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
  //     'appSystemID': Constant.systemID,
  //     'deviceType': 'RXMEMBER',
  //     'skinType': await RXP2AppSpecific.getSkinType(),
  //   };
  //   final ItemDataSourceImpl a = ItemDataSourceImpl(client: locator());
  //   var jsonData = await a.getItem(ITEM_FACILITIES12, itemRequestData);
  //   if (jsonData.isNotEmpty) {
  //     var decoded = base64.decode(jsonData['responseData']);
  //     if (decoded.isNotEmpty) {
  //       final String response = utf8.decode(decoded);
  //       if (response.isNotEmpty) {
  //         final data = await json.decode(response);

  //         var _data = data["PatronItems"];
  //         debugPrint("is member is ${widget.isGuest}");
  //         _data.removeWhere((element) =>
  //             element["AD"].toString().toUpperCase().replaceAll(' ', '') ==
  //             "TIERINFO");
  //             if(!widget.isGuest){
  //                _data.removeWhere((element) =>
  //             element["AD"].toString().replaceAll(' ', '') ==
  //             "PINChange");
  //             }

  //         // Now you can use the filtered _data to update the state, for example:
  //         setState(() {
  //           widget.quickData = _data;

  //         });
  //       }
  //     }
  //   }
  // }

  var memberid = '';

  @override
  void initState() {
    super.initState();
    setState(() {
      // getProfileQuickviewData();
    });
    fetchInboxData();

    // Map<String, dynamic> requestData = {
    //   'memberID': widget.userInfo['memberid'].toString(),
    //   'currPIN': '1234',
    //   'newPIN': '0000',
    // };
    // var a = CommandCall.get205requestdata(requestData);
    // debugPrint(a);
    // Map<String, dynamic> pinData = {
    //   'pin': '',
    // };
    // CommandCall.get206requestdata(pinData);
  }

  // Future<bool> registerDeviceToken() async {
  //   var response = await CommandCall.get720requestdata();
  //   var result =
  //       await RXP2AppSpecific.getPointBalanceData(response['responseData']);

  //   String errorCode = result['errorCode'];

  //   if (errorCode == '0' && result['serverResult'] == true) {
  //     isSuccess = true;
  //   }

  //   return isSuccess;
  // }

  Future<bool> syncDatabaseFull() async {
    return true;
  }

  String getUrl(String url) {
    List<String> splitUrls = url.split('^');
    if (splitUrls.length == 2) {
      // If there is a '^' symbol, use the first part as the image URL
      return splitUrls[0];
    } else {
      // If there is no '^' symbol, use the full URL
      return url;
    }
  }

  @override
  Widget build(BuildContext context) {
    ProfileItems item = const ProfileItems();
    if (widget.isGuest) {
      widget.quickData.removeWhere((element) =>
          element["AD"].toString().replaceAll(' ', '') == "PINChange");
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.quickData.length,
      itemBuilder: (context, index) {
        String imageUrl = getUrl(widget.quickData[index]["PIU"] ?? "");

        return GestureDetector(
          onTap: () async {
            // Debug logging to track what action is being triggered
            final title = widget.quickData[index]["T"] ?? '';
            final action = widget.quickData[index]["AD"]
                    ?.toString()
                    .toUpperCase()
                    .replaceAll(' ', '') ??
                '';
            final url = widget.quickData[index]["U"] ?? '';
            debugPrint('=== Profilequick Item Tapped ===');
            debugPrint('Title: $title');
            debugPrint('Action: $action');
            debugPrint('URL: $url');

            String errorMessage =
                await Common.messageTable.getMessagesByCode('100');
            final systemName = await RXP2AppSpecific.getSystemName();
            if (await RXCommon.isInternetConnected() == false) {
              if (!context.mounted) return;
              PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
            } else {
              if (widget.quickData[index]["AD"].toString().toUpperCase().replaceAll(' ', '') ==
                  'GSL') {
                var dafMessage = await RXP2AppSpecific.getDafMessage(
                    DeviceAppFeatures.DAF_GSL);
                // String inputString =
                //     'AppImages/RXMEMBER0/ProfileQuickviews/GSL1.png^10^10^API^^^^AppImages/RXMEMBER/ProfileQuickviews/GSLHeader1.png^Point Balance^0^EFTPOS Card Balance';
                List<String> messages = dafMessage.split('^');

                if (messages.length >= 8) {
                  String imageURL = messages[0];
                  int min = int.tryParse(messages[1]) ?? 0;
                  int max = int.tryParse(messages[2]) ?? 0;
                  String GSLType = messages[3];
                  String GSLHeaderURL = messages[7];
                  String gslAvailableBalanceText = messages[8];
                  int gslMaxValue = int.tryParse(messages[9]) ?? 0;
                  String gslUltimateCardBalanceText = messages[10];

                  // Now you can use these variables as needed
                  if (kDebugMode) {
                    debugPrint('ImageURL: $imageURL');

                    debugPrint('min: $min');
                    debugPrint('max: $max');
                    debugPrint('GSLType: $GSLType');
                    debugPrint('GSLHeaderURL: $GSLHeaderURL');
                    debugPrint(
                        'gslAvailableBalanceText: $gslAvailableBalanceText');
                    debugPrint('gslMaxValue: $gslMaxValue');
                    debugPrint(
                        'gslUltimateCardBalanceText: $gslUltimateCardBalanceText');
                  }
                  if (GSLType.toUpperCase().isEmpty) {
                    GSLType = "API";
                  }
                  if (GSLType.contains('URL-REDIRECT')) {
                    Map<String, dynamic> inputData = {
                      "amount": "",
                      "purpose": "GSL"
                    };
                    PopUpWidgets.showonlyLoadingDialog(context);
                    var data = await CommandCall.get407requestdata(inputData);
                    safePop(context, rootNavigator: true);
                    if (data["errorCode"] == '0' &&
                        data["responseData"] != '') {
                      var dafValue = await RXP2AppSpecific.isAppFeatureValue(
                          DeviceAppFeatures.DAF_GSL);
                      String urlString = data["responseData"];
                      Uri uri = Uri.parse(urlString);
                      PersistentNavBarNavigator.pushNewScreen(
                        context,
                        screen: WebView(
                            gameB64: '',
                            gamePurpose: '',
                            clickevent: uri.toString(),
                            input: '',
                            title: dafValue,
                            itemType: '',
                            transId: ''),
                        withNavBar: false,
                      );
                    }
                  } else {
                    Map response = {};
                    List res = await Common.userInfoTable.getUserInfoData();
                    String userName =
                        '${res.first.firstName} ${res.first.lastName}';
                    String memberID = res.first.memberID!.toString();

                    PopUpWidgets.showonlyLoadingDialog(context);
                    var data = await CommandCall.get720requestdata();
                    setState(() {
                      response = data;
                    });

                    if (response.isNotEmpty) {
                      safePop(context, rootNavigator: true);
                    }

                    if (response["errorCode"] == '0') {
                      var pointBalance =
                          await RXP2AppSpecific.getPointBalanceData(
                              response['responseData']);

                      PopUpWidgets.pointsTransfer(context,
                          pointBalance: pointBalance,
                          minValue: min,
                          maxValue: max,
                          pointBalanceText: gslAvailableBalanceText,
                          cardBalanceText: gslUltimateCardBalanceText,
                          name: userName,
                          memberID: memberID,
                          imgUrl: '${Constant.storageRootPath}/$GSLHeaderURL',
                          title: widget.quickData[index]["T"].toUpperCase());
                    } else {
                      var errorMessage = await Common.messageTable
                          .getMessagesByCode(response["errorCode"]);
                      if (response["errorCode"] != '0') {
                        await PopUpWidgets.iosStylePopup(
                            context,
                            await RXP2AppSpecific.getSystemName(),
                            errorMessage);
                      }
                    }
                  }
                } else {
                  if (kDebugMode) {
                    debugPrint('Invalid input string');
                  }
                }
              } else if (widget.quickData[index]["AD"]
                      .toString()
                      .toUpperCase()
                      .replaceAll(' ', '') ==
                  'SENDAPPLINK') {
                if (context.mounted) {
                  PopUpWidgets.sendAppLink(context);
                }
              } else if (widget.quickData[index]["AD"]
                      .toString()
                      .toUpperCase()
                      .replaceAll(' ', '') ==
                  'PINCHANGE') {
                if (context.mounted) {
                  TapToExpandNextier.resetPin(context);
                }
              } else if (widget.quickData[index]["AD"]
                      .toString()
                      .toUpperCase()
                      .replaceAll(' ', '') ==
                  "EXTERNALURLS") {
                if (context.mounted) {
                  PersistentNavBarNavigator.pushNewScreen(
                    context,
                    screen: WebView(
                      clickevent: widget.quickData[index]["U"],
                      input: '',
                      title: widget.quickData[index]["T"],
                      itemType: '',
                      transId: '',
                    ),
                    withNavBar: false, // OPTIONAL VALUE. True by default.
                  );
                }
              } else if (widget.quickData[index]["AD"]
                      .toString()
                      .toUpperCase()
                      .replaceAll(' ', '') ==
                  "CONTENTREDIRECT") {
                commonAppData(widget.quickData[index]["U"],
                    title: widget.quickData[index]["T"].toString());
              } else if (widget.quickData[index]["AD"]
                      .toString()
                      .toUpperCase()
                      .replaceAll(' ', '') ==
                  "EXTERNAL") {
                debugPrint(
                    'Opening EXTERNAL URL: ${widget.quickData[index]["U"]}');
                if (widget.quickData[index]["U"].isNotEmpty &&
                    await canLaunchUrl(
                        Uri.parse(widget.quickData[index]["U"]))) {
                  try {
                    await launchUrl(Uri.parse(widget.quickData[index]["U"]),
                        mode: LaunchMode.externalApplication);
                    debugPrint('EXTERNAL URL launched successfully');
                  } catch (e) {
                    debugPrint('EXTERNAL URL launch error: $e');
                  }
                } else {
                  debugPrint('Cannot launch EXTERNAL URL');
                  if (!context.mounted) return;
                  PopUpWidgets.iosStylePopup(
                      context, systemName, 'Unable to open the link.');
                }
              } else if (widget.quickData[index]["AD"]
                      .toString()
                      .toUpperCase()
                      .replaceAll(' ', '') ==
                  "APPBROWSER") {
                debugPrint(
                    'Opening APPBROWSER URL: ${widget.quickData[index]["U"]}');
                if (widget.quickData[index]["U"].isNotEmpty &&
                    await canLaunchUrl(
                        Uri.parse(widget.quickData[index]["U"]))) {
                  try {
                    await launchUrl(Uri.parse(widget.quickData[index]["U"]),
                        mode: LaunchMode.inAppBrowserView);
                    debugPrint('APPBROWSER URL launched successfully');
                  } catch (e) {
                    debugPrint('APPBROWSER URL launch error: $e');
                  }
                } else {
                  debugPrint('Cannot launch APPBROWSER URL');
                  if (!context.mounted) return;
                  PopUpWidgets.iosStylePopup(
                      context, systemName, 'Unable to open the link.');
                }
              } else if (widget.quickData[index]["AD"]
                      .toString()
                      .toUpperCase()
                      .replaceAll(' ', '') ==
                  "RXINBOX") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InboxPage(
                      dataList: notificationList,
                      onDataDeleted: removeNotification,
                      // OPTIONAL VALUE. True by default.
                    ),
                  ),
                );
              } else if (widget.quickData[index]["AD"].toString().toUpperCase().replaceAll(' ', '') == 'JOIN') {
                RXCommon rxCommon = RXCommon();
                DeviceAppFeaturesMessageRecord renew = await rxCommon
                    .renewURL(DeviceAppFeatures.DAF_NEWMEMBERCREATION);

                // if (!context.mounted) {
                //   return NavigationActionPolicy.CANCEL;
                // }
                if (!context.mounted) return;
                await handleClickItem(
                    context,
                    widget.quickData[index]["T"].toString().toUpperCase(),
                    "",
                    renew.actionDesc,
                    "",
                    "",
                    "",
                    widget.quickData[index]["U"].toString(),
                    "",
                    renew.message2,
                    renew.message3,
                    renew.message4,
                    "",
                    "");
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Container(
              width: double.infinity,
              height: 44.w,
              decoration: BoxDecoration(
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromARGB(64, 0, 0, 0),
                    blurRadius: 20.0,
                  ),
                ],
                borderRadius: BorderRadius.circular(8.r),
                color: ThemeColors.secondaryColor,
              ),
              // child: Card(
              //   color: ThemeColors.primaryColor,
              // semanticContainer: true,
              // clipBehavior: Clip.antiAliasWithSaveLayer,
              // shape: RoundedRectangleBorder(
              //   borderRadius: BorderRadius.circular(10.0),
              // ),
              //   elevation: 5,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 6.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // widget.quickData[index]["PIU"]
                    Center(
                      child: SizedBox(
                        height: 24.w,
                        width: 24.w,
                        child: ClipRRect(
                          // ignore: sort_child_properties_last

                          // FadeInImage(
                          //   // color: ThemeColors.primaryColor,
                          //   placeholder:
                          //       const AssetImage(AppImages.placholderImagepath),
                          //   image: NetworkImage(
                          //     imageUrl == ""
                          //         ? AppImages.placholderImagepath
                          //         : imageUrl.toString(),
                          //   ),
                          //   imageErrorBuilder: (context, error, stackTrace) {
                          //     return Image.asset(AppImages.placholderImagepath);
                          //   },
                          //   fit: BoxFit.cover,
                          // ),
                          borderRadius: BorderRadius.circular(6.w),
                          // ignore: sort_child_properties_last

                          // FadeInImage(
                          //   // color: ThemeColors.primaryColor,
                          //   placeholder:
                          //       const AssetImage(AppImages.placholderImagepath),
                          //   image: NetworkImage(
                          //     imageUrl == ""
                          //         ? AppImages.placholderImagepath
                          //         : imageUrl.toString(),
                          //   ),
                          //   imageErrorBuilder: (context, error, stackTrace) {
                          //     return Image.asset(AppImages.placholderImagepath);
                          //   },
                          //   fit: BoxFit.cover,
                          // ),
                          child: CachedNetworkImage(
                            color: ThemeColors.black,
                            fit: BoxFit.cover,
                            height: 15.w,
                            width: 15.w,
                            progressIndicatorBuilder: (context, url, progress) {
                              return const Image(
                                image:
                                    AssetImage(AppImages.placholderImagepath),
                              );
                            },
                            imageUrl: imageUrl,
                            errorWidget: (context, url, error) =>
                                Image.asset(AppImages.placholderImagepath),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 9.w,
                    ),
                    Center(
                      child: Text(
                        widget.quickData[index]["T"].toUpperCase(),
                        textScaler: const TextScaler.linear(1.0),
                        textAlign: TextAlign.start,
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
          ),
        );
      },
    );
  }

  void commonAppData(String decodedAppdata, {required String title}) async {
    List<String> parts = decodedAppdata.split('^');

    if (parts.length <= 1) {
      String query = parts[0];

      // Split the query parameters by the '&' character
      List<String> queryParams = query.split('&');

      // Create a Map to store the key-value pairs of the query parameters
      Map<String, String> queryParamsMap = {};

      for (String param in queryParams) {
        // Split each query parameter by the '=' character to get the key-value pair
        List<String> keyValue = param.split('=');

        if (keyValue.length == 2) {
          String key = keyValue[0];
          String value = keyValue[1];

          // Store the key-value pair in the map
          queryParamsMap[key] = value;
        }
      }

      // Access the values of ITEMTYPE, TXID, and ITEMTITLE from the map
      String linkitemType = queryParamsMap['ITEMTYPE'] ?? '';
      String linktxid = queryParamsMap['TXID'] ?? '';

      bool isExists = await Common.itemInfoTable
          .isItemInfoDataExists(linktxid, linkitemType);
      if (isExists) {
        if (!mounted) return;
        PopUpWidgets.showonlyLoadingDialog(context);
        CommandCall cmd = CommandCall();

        final result = await cmd.getClickItem(linkitemType, linktxid);
        if (!mounted) return;
        safePop(context, rootNavigator: true);
        if (!mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: BrowserViewWidget(
            title: title,
            /*   title: title,
                  clickevent: result.toString(), */
            htmlData: result.toString(),
            hideStatus: false,
            itemType: linkitemType,
            // previewImagePath:previewImagePath
          ),
          withNavBar: false, // OPTIONAL VALUE. True by default.
        );
      } else {
        PopUpWidgets.showonlyLoadingDialog(context);
        final RXCommon command502 = RXCommon();

        Map<String, dynamic> itemRequestData = {
          'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
          'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
          'appSystemID': Constant.systemID,
          'deviceType': 'RXMEMBER',
          'skinType': await RXP2AppSpecific.getSkinType(),
        };

        Map<String, dynamic> result = await command502.get502CmdForItemComp(
            Item.getItemInt(linkitemType), itemRequestData);
        if (!mounted) return;
        safePop(context, rootNavigator: true);
        if (result['serverResult'] == true) {
          bool isExists = await Common.itemInfoTable
              .isItemInfoDataExists(linktxid, linkitemType);
          if (isExists) {
            if (!mounted) return;
            PopUpWidgets.showonlyLoadingDialog(context);
            CommandCall cmd = CommandCall();

            final result = await cmd.getClickItem(linkitemType, linktxid);
            if (!mounted) return;
            safePop(context, rootNavigator: true);

            PersistentNavBarNavigator.pushNewScreen(
              context,
              screen: BrowserViewWidget(
                title: title,
                /*   title: title,
                  clickevent: result.toString(), */
                htmlData: result.toString(),
                hideStatus: false,
                itemType: linkitemType,
                // previewImagePath:previewImagePath
              ),
              withNavBar: false,
            );
          } else {
            if (!mounted) return;
            PopUpWidgets.iosStylePopup(
              context,
              await RXP2AppSpecific.getSystemName(),
              'No data available',
              ok: () {
                safePop(context, rootNavigator: true);
              },
            );
          }
        }
      }
    }
  }
}
