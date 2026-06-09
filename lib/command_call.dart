import 'package:kbbc/app_imports.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:rxp2_beacon/flutter_beacon.dart';
import 'package:rxp2_common/data/datasources/balancecheck.dart';
import 'package:rxp2_common/data/datasources/changeFavourites_datasource.dart';
import 'package:rxp2_common/data/datasources/clickevent.dart';
import 'package:rxp2_common/data/datasources/deviceappfeature_datasource.dart';
import 'package:rxp2_common/data/datasources/giftshopclaim.dart';
import 'package:rxp2_common/data/datasources/itemperformaction.dart';
import 'package:rxp2_common/data/datasources/onlineattendance.dart';
import 'package:rxp2_common/data/datasources/patronregister.dart';
import 'package:rxp2_common/data/datasources/patronwallet.dart';
import 'package:rxp2_common/data/datasources/pin.dart';
import 'package:rxp2_common/data/datasources/pointtransfer.dart';
import 'package:rxp2_common/data/datasources/profileupdate.dart';
import 'package:rxp2_common/data/datasources/sharelink.dart';
import 'package:rxp2_common/data/datasources/tierDistance.dart';
import 'package:kbbc/app/constant/strings.dart';
import 'package:kbbc/profilescreen/model.dart';
import 'app/constant/deviceappfeatures.dart';
import 'bubble/selet_bubble.dart';
import 'main.dart';
import 'persistentBottomNavigationBar/persistent_tab_view.dart';
// import 'package:rxp2_beacon/flutter_beacon.dart' as beacon;

class CommandCall {
  ProfileItems item = const ProfileItems();

  final DeviceConfigSourceImpl deviceConfig = DeviceConfigSourceImpl();
  // final DeviceConfigSourceImpl _getDeviceConfig = DeviceConfigSourceImpl();

  final DeviceAppFeatureImpl _getDeviceAppFeature = DeviceAppFeatureImpl();
  final ClickEventItemDataSourceImpl _getClickEventItem =
      ClickEventItemDataSourceImpl();

  Future<Map<String, dynamic>> getItemRequestData() async {
    return {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };
  }

  bool isSuccess = false;
  Future<bool> shouldExecuteFunctionOncePerDay() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime? lastExecutionDate =
        DateTime.tryParse(prefs.getString('lastExecutionDate') ?? '');

    // Check if the last execution date is not today
    if (lastExecutionDate == null ||
        !isSameDay(lastExecutionDate, DateTime.now())) {
      // Update the last execution date
      await prefs.setString(
          'lastExecutionDate', DateTime.now().toIso8601String());
      return true; // Function should be executed
    }

    return false; // Function should not be executed
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<Map<String, dynamic>> getClickItem(
      String itemType, String transId) async {
    if (kDebugMode) {
      debugPrint(itemType);
    }
    Map<String, dynamic> clickEventRequestData = {
      'itemType': itemType,
      'transactionID': transId,
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };

    final result =
        await _getClickEventItem.getClickEventItem(clickEventRequestData);

    if (result['serverResult'] == true) {
      String promotionPageContent = await gethandleclickFilesData(
          result['htmlb64Data'] ?? "",
          result['cssb64Data'] ?? "",
          result['jsb64Data'] ?? "");

      return {
        'errorCode': result['errorCode'],
        'responseData': promotionPageContent,
        'serverResult': result['serverResult'],
      };
    } else {
      return {
        'errorCode': result['errorCode'],
        'serverResult': result['serverResult'],
      };
    }
  }

  Future<void> get727cmd(Map<String, dynamic> inputData) async {
    Map<String, dynamic> favouritesRequestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'purpose': 'U',
      'patronTags': inputData,
    };
    final ChangeFavouritesSourceImpl favourites = ChangeFavouritesSourceImpl();

    // ignore: unused_local_variable
    final result = await favourites.get727Favourites(favouritesRequestData);
  }

  Future<Map<String, dynamic>> getClickItem202(String itemType, String transId,
      String transactionDetailID, String uri) async {
    Map<String, dynamic> clickEventRequestData = {
      'itemType': itemType,
      'transactionID': transId,
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'transactionDetailID': transactionDetailID,
      'getURI': uri,
    };

    final PerformActionDataSourceImpl a = PerformActionDataSourceImpl();

    final result = await a.getPerformAction(itemType, clickEventRequestData);
    return result;
  }

  Future<Map<String, dynamic>> getClickItem208(String itemType, String transId,
      String transactionDetailID, String uri) async {
    Map<String, dynamic> clickEventRequestData = {
      'itemType': itemType,
      'transactionID': transId,
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'transactionDetailID': transactionDetailID,
      'getURI': uri,
    };

    final GiftshopPerformActionDataSourceImpl a =
        GiftshopPerformActionDataSourceImpl();

    final result =
        await a.getgiftshopPerformAction(itemType, clickEventRequestData);
    return result;
  }

  Future<String> getOnlineAttendance160() async {
    Map<String, dynamic> clickEventRequestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };

    final OnlineAttendanceDataSourceImpl a = OnlineAttendanceDataSourceImpl();

    final result = await a.getOnlineAttendance(clickEventRequestData);

    return result['errorCode'];
  }

  Future<bool> getDeviceConfig() async {
    bool res = false;
    Map<String, dynamic> deviceConfigRequestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };

    await parseNativePatronApptoRXP2App();
    final result = await deviceConfig.getDeviceConfig(deviceConfigRequestData);

    result.forEach((key, value) async {
      if (kDebugMode) {
        debugPrint('Key = $key : Value = $value');
      }
      if (key == "errorCode") {
        if (value == "0") {
          res = true;
          //803
          //501 Master
          //501 GetPatronMasterData

          //    await Future.delayed(Duration.zero);
        }
      }
    });

    return res;
  }

  Future<bool> getDeviceAppFeature() async {
    bool res = false;
    Map<String, dynamic> deviceConfigRequestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };

    final result = await _getDeviceAppFeature
        .invokeDeviceAppFeature(deviceConfigRequestData);

    String errorCode = result['errorCode'];

    if (errorCode == '0' && result['serverResult'] == true) {
      // String dirPath = await RXP2AppSpecific.getdirPath();
      // String htmlLocalpath = '$dirPath/MEMBER/';
      // Directory directory = Directory(htmlLocalpath);
      // deleteFilesInsideDirectory(directory);

      RXCommon.registerurl(
          DeviceAppFeatures.DAF_REGISTRATION, Constant.systemID);

      res = true;
    }

    return res;
  }

  Future<bool> registerDeviceToken(String value) async {
    Map<String, dynamic> requestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'deviceToken': value,
    };

    final result = await deviceConfig.registerDeviceToken(requestData);

    String errorCode = result['errorCode'];

    if (errorCode == '0' && result['serverResult'] == true) {
      isSuccess = true;
    }

    return isSuccess;
  }

  Future<bool> getSystemData() async {
    Map<String, dynamic> deviceConfigRequestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };

    final result = await _getDeviceAppFeature
        .invokeDeviceAppFeature(deviceConfigRequestData);

    String errorCode = result['errorCode'];

    if (errorCode == '0' && result['serverResult'] == true) {
      String dirPath = await RXP2AppSpecific.getdirPath();
      File pageHtmlFile =
          File('$dirPath/${Strings.memberdirectory}/PatronAuth.html');

      if (!pageHtmlFile.existsSync()) {
        RXCommon.registerurl(
            DeviceAppFeatures.DAF_REGISTRATION, Constant.systemID);
      } else {
        if (kDebugMode) {
          debugPrint("already exists");
        }
      }
      isSuccess = true;
    }

    return isSuccess;
  }

  Future<Map<String, dynamic>> get871requestdata(
      Map<String, dynamic> registerReqData) async {
    final RegisterSourceImpl reg = RegisterSourceImpl();
    final result = await reg.getregisterauth(registerReqData);
    return result;
  }

  Future<Map<String, dynamic>> get723requestdata(
      Map<String, dynamic> updateReqData) async {
    final UpdateNewMemberDataSourceImpl update =
        UpdateNewMemberDataSourceImpl();
    final result = await update.getupdateNewMember(updateReqData);
    return result;
  }

  Future<Map<String, dynamic>> get401requestdata(
      Map<String, dynamic> registerReqData) async {
    final ShareLinkDataSourceImpl shareLink = ShareLinkDataSourceImpl();
    Map<String, dynamic> requestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'purpose': registerReqData['purpose'],
      'notifyType': 'SMS',
      'mobilePhone': registerReqData['mobilePhone'],
      'firstName': registerReqData['firstName'],
      'lastName': registerReqData['lastName'],
      'storageRoot': await Common.deviceConfigTable.getStoragePath(),
      'advertisementID': registerReqData['advertisementID'],
      'itemType': registerReqData['itemType'],
      'slType': 'COMPS',
      'slDAF': "",
      "slURL": "",
    };
    final result = await shareLink.getShareLink(requestData);

    return result;
  }

  static Future<Map<String, dynamic>> get720requestdata() async {
    Map<String, dynamic> requestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'purpose': 'BC',
    };
    final PatronBalanceCheckSourceImpl check = PatronBalanceCheckSourceImpl();

    final result = await check.getPatronBalanceCheck(requestData);

    return result;
  }

  static Future<void> getWallet() async {
    var res = await Common.deviceConfigTable.getDeviceConfigData();
    String? subSys = res.map((e) => e.patronWalletTypesData).join();

    // Ensure subSys is neither null nor "null"
    if (subSys.trim().isEmpty || subSys.trim().toLowerCase() == "null") {
      Map<String, dynamic> requestData = {
        'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
        'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
        'appSystemID': Constant.systemID,
        'deviceType': 'RXMEMBER',
        'skinType': await RXP2AppSpecific.getSkinType(),
        'purpose': '',
      };

      final PatronWalletSourceImpl wallet = PatronWalletSourceImpl();

      // Fetch wallet data and update subSys
      await wallet.getData(requestData);
    }
  }

  static Future<Map<String, dynamic>> get725requestdata() async {
    Map<String, dynamic> requestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
      'purpose': '',
    };
    final PatronWalletSourceImpl wallet = PatronWalletSourceImpl();

    final result = await wallet.getPatronWallet(requestData);

    return result;
  }

  static Future<Map<String, dynamic>> get205requestdata(
      Map<String, dynamic> inputData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var memberId = (prefs.getString('memberID') ?? '');
    String memberID = memberId;
    String currPIN = inputData['currPIN'];
    String newPIN = inputData['newPIN'];

    Map<String, dynamic> requestData = {
      'appSystemID': Constant.systemID,
      'memberID': memberID,
      'currPIN': currPIN,
      'newPIN': newPIN,
      'deviceType': 'RXMEMBER',
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
    };
    final PinChangeDataSourceImpl call = PinChangeDataSourceImpl();

    final result = await call.getPinChange(requestData);

    return result;
  }

  static Future<Map<String, dynamic>> get206requestdata(
      Map<String, dynamic> inputData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var memberID = (prefs.getString('memberID') ?? '');
    String memberId = memberID;
    String pin = inputData['pin'];

    Map<String, dynamic> requestData = {
      'appSystemID': Constant.systemID,
      'memberID': memberId,
      'deviceType': 'RXMEMBER',
      'pin': pin,
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
    };
    final TierDistanceSourceImpl call = TierDistanceSourceImpl();
    final result = await call.getTierDistance(requestData);

    return result;
  }

  static Future<Map<String, dynamic>> get407requestdata(
      Map<String, dynamic> inputData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var memberID = (prefs.getString('memberID') ?? '');
    var accountID = (prefs.getString('memberID') ?? '');

    String gslPurpose = inputData['purpose'];
    String amountinDollars = inputData['amount'];

    Map<String, dynamic> inputDataJson = {
      'InputData': {
        'Purpose': gslPurpose, //GSLAPI or GSL
        'AccountID': accountID,
        'MemberID': memberID,
        'Amount': amountinDollars,
      }
    };

    String gslDataJson = jsonEncode(inputDataJson);
    String gslDataJsonB64 = Common.encodeBase64String(gslDataJson);

    Map<String, dynamic> requestData = {
      'appSystemID': Constant.systemID,
      'purpose': gslPurpose,
      'memberDataB64': gslDataJsonB64,
      'deviceType': 'RXMEMBER',
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
    };
    final PointTransferSourceImpl call = PointTransferSourceImpl();
    final result = await call.getPointTransfer(requestData);

    return result;
  }

  static Future<Map<String, dynamic>> get727requestdata(
      Map<String, dynamic> inputData) async {
    // String pin = inputData['pin'];

    Map<String, dynamic> requestData = {
      "MemberData": {
        "firstName": "",
        "lastName": "",
        "email": "",
        "mobilePhone": "",
        "Address": {
          "address1": "",
          "address2": "",
          "suburb": "",
          "state": "",
          "postalCode": ""
        },
        "OtherPreferences": {
          "language": "",
          "marketingOptIn": "",
          "smsOptIn": "",
          "emailOptIn": "",
          "mailOptIn": "",
          "gamingOptIn": "",
          "gamingSmsOptIn": "",
          "gamingEmailOptIn": "",
          "patronTags": {
            "Interest": [
              {"TagID": 1, "Cap": "Food"},
              {"TagID": 2, "Cap": "Drink"}
            ],
            "System": [
              {"TagID": 1, "Cap": "GlassHouse"},
              {"TagID": 5, "Cap": "Stepless"}
            ]
          }
        }
      }
    };
    final TierDistanceSourceImpl call = TierDistanceSourceImpl();
    final result = await call.getTierDistance(requestData);

    return result;
  }

  static Future getNotificationInbox() async {
    // ignore: unused_local_variable
    Map<String, dynamic> requestData = {
      'DeviceType': APP_DEVICE_TYPE,
      'NotificationInboxURL':
          await Common.deviceConfigTable.getNotificationInboxURL(),
      'AccountID': await Common.userInfoTable.getUserAccountID(),
      'DeviceID': await Common.getDeviceID(),
      'StorageRoot': await Common.deviceConfigTable.getStoragePath(),
      'SystemID': Constant.systemID,
      'Purpose': 'GET',
    };
    NotificationInboxApi call = NotificationInboxApi();
    // ignore: unused_local_variable
    var data = await call.getNotificationInboxData(requestData);
    return data;
  }

  static Future<Map<String, dynamic>> getNodeData(systemId) async {
    NodesData nodes = NodesData();
    final nodeData = await nodes.getNodesData({'systemID': systemId});
    return nodeData;
  }

  static Future deleteNotificationInbox(
      {required messageID, required type}) async {
    Map<String, dynamic> requestData = {
      'DeviceType': APP_DEVICE_TYPE,
      'NotificationInboxURL':
          await Common.deviceConfigTable.getNotificationInboxURL(),
      'AccountID': await Common.userInfoTable.getUserAccountID(),
      'DeviceID': await Common.getDeviceID(),
      'StorageRoot': await Common.deviceConfigTable.getStoragePath(),
      'SystemID': Constant.systemID,
      'Purpose': 'UPDATE',
      'MessageID': messageID,
      'Status': 'DELETE',
      'Type': type,
    };
    NotificationInboxApi call = NotificationInboxApi();
    return call.deleteNotificationData(requestData);
  }

  static Future readNotificationInbox(
      {required messageID, required type}) async {
    Map<String, dynamic> requestData = {
      'DeviceType': APP_DEVICE_TYPE,
      'NotificationInboxURL':
          await Common.deviceConfigTable.getNotificationInboxURL(),
      'AccountID': await Common.userInfoTable.getUserAccountID(),
      'DeviceID': await Common.getDeviceID(),
      'StorageRoot': await Common.deviceConfigTable.getStoragePath(),
      'SystemID': Constant.systemID,
      'Purpose': 'UPDATE',
      'MessageID': messageID,
      'Status': 'READ',
      'Type': type,
    };
    NotificationInboxApi call = NotificationInboxApi();
    return call.updateNotificationData(requestData);
  }

  Future<String> gethandleclickFilesData(
      String htmlPath, String cssPath, String jsPath) async {
    File pageCssFile = File(cssPath);
    // File pageJsFile = File('$dirPath/${Strings.jsdirectory}/Template.js');
    File pageJsFile = File(jsPath);
    File pagePromotionFile = File(htmlPath);

    String cssContent = '';
    if (pageCssFile.existsSync()) {
      cssContent = await pageCssFile.readAsString();
    }

    String jsContent = '';
    if (pageJsFile.existsSync()) {
      jsContent = await pageJsFile.readAsString();
    }

    String htmlContent = '';
    if (pagePromotionFile.existsSync()) {
      htmlContent = await pagePromotionFile.readAsString();
    }

    final promotionPageContent = cssContent + jsContent + htmlContent;

    return promotionPageContent;
  }

  static Future<Map<String, dynamic>> getRegistrationFilesData() async {
    String dirPath = await RXP2AppSpecific.getdirPath();

    File pageCssFile = File('$dirPath/${Strings.cssdirectory}/Main.css');
    File pageJsFile = File('$dirPath/${Strings.jsdirectory}/ValidateMember.js');

    File pageMemberFile =
        File('$dirPath/${Strings.memberdirectory}/ValidateMember.html');
    File pageMobileFile =
        File('$dirPath/${Strings.memberdirectory}/MobileNumAuth.html');
    File pageEmailFile =
        File('$dirPath/${Strings.memberdirectory}/EmailAuth.html');
    File pageGuestFile =
        File('$dirPath/${Strings.memberdirectory}/MemberConnect.html');
    File pagePatronAuthFile =
        File('$dirPath/${Strings.memberdirectory}/PatronAuth.html');

    String cssContent = await pageCssFile.readAsString();
    String jsContent = await pageJsFile.readAsString();

    final memberPageContent =
        cssContent + jsContent + await pageMemberFile.readAsString();
    final mobilePageContent =
        cssContent + jsContent + await pageMobileFile.readAsString();
    final emailPageContent =
        cssContent + jsContent + await pageEmailFile.readAsString();
    final guestPageContent =
        cssContent + jsContent + await pageGuestFile.readAsString();
    final patronAuthPageContent =
        cssContent + jsContent + await pagePatronAuthFile.readAsString();
    Map<String, dynamic> profileData = {
      'memberPageContent': memberPageContent,
      'mobilePageContent': mobilePageContent,
      'emailPageContent': emailPageContent,
      'guestPageContent': guestPageContent,
      'patronAuthPageContent': patronAuthPageContent,
    };
    return profileData;
  }

  static Future updateDeviceFeaturesStatus() async {
    bool locationEnabled = await Geolocator.isLocationServiceEnabled();
    int locationStatus = locationEnabled ? 1 : 0;
    if (kDebugMode) {
      debugPrint('Location Services Enabled: $locationStatus');
    }

    // Bluetooth Status
    // BluetoothState bluetoothState = await beacon.flutterBeacon.bluetoothState;
    // int bluetoothStatus = (bluetoothState == BluetoothState.stateOn) ? 1 : 0;
    // if (kDebugMode) {
    //   debugPrint('Bluetooth State: $bluetoothStatus');
    // }

    // bool beaconInitialized;
    // try {
    //   if (locationStatus == 0 && bluetoothStatus == 0) {
    //     beaconInitialized = false;
    //   } else if (locationStatus == 1 && bluetoothStatus == 0) {
    //     beaconInitialized = false;
    //   } else if (locationStatus == 0 && bluetoothStatus == 1) {
    //     beaconInitialized = false;
    //   } else {
    //     beaconInitialized = true;
    //   }
    // } catch (e) {
    //   beaconInitialized = false;
    // }
    // int beaconStatus = beaconInitialized ? 1 : 0;
    // debugPrint('Beacon Scanning Initialized: $beaconStatus');

    // Map<String, dynamic> requestData = {
    //   "SystemID": Constant.systemID,
    //   "NotificationStatus": notification.toString(),
    //   "BeaconStatus": beaconStatus.toString(),
    // };

    // CommunicationApiCall call = CommunicationApiCall();
    // return call.updateDeviceFeaturesStatus(requestData);
  }

  static Future getAllAvailableUpdatesStatus() async {
    // SharedPreferences preference = await SharedPreferences.getInstance();
    // int notification = preference.getInt('notificationStatusCount') ?? 0;

    bool locationEnabled = await Geolocator.isLocationServiceEnabled();
    int locationStatus = locationEnabled ? 1 : 0;
    if (kDebugMode) {
      debugPrint('Location Services Enabled: $locationStatus');
    }

    // Bluetooth Status
    // BluetoothState bluetoothState = await beacon.flutterBeacon.bluetoothState;
    // int bluetoothStatus = (bluetoothState == BluetoothState.stateOn) ? 1 : 0;
    // if (kDebugMode) {
    //   debugPrint('Bluetooth State: $bluetoothStatus');
    // }

    // bool beaconInitialized;
    // try {
    //   if (locationStatus == 0 && bluetoothStatus == 0) {
    //     beaconInitialized = false;
    //   } else if (locationStatus == 1 && bluetoothStatus == 0) {
    //     beaconInitialized = false;
    //   } else if (locationStatus == 0 && bluetoothStatus == 1) {
    //     beaconInitialized = false;
    //   } else {
    //     beaconInitialized = true;
    //   }
    // } catch (e) {
    //   beaconInitialized = false;
    // }
    // int beaconStatus = beaconInitialized ? 1 : 0;
    // debugPrint('Beacon Scanning Initialized: $beaconStatus');

    // Map<String, dynamic> requestData = {
    //   "SystemID": Constant.systemID,
    //   "NotificationStatus": notification.toString(),
    //   "BeaconStatus": beaconStatus.toString(),
    // };

    // CommunicationApiCall call = CommunicationApiCall();
    // return call.updateDeviceFeaturesStatus(requestData);
  }
}

Future<void> handleSignInResult(
  BuildContext context,
  Map<String, dynamic> result,
  Function setSigningInState,
) async {
  // Close any loading dialogs or other UI elements
  safePop(context, rootNavigator: true);

  // Check the result and proceed with navigation or handle errors
  if (result['errorCode'] == '0' && result['serverResult'] == true) {
    if (await Common.userInfoTable.isRegistered()) {
      if (!context.mounted) return;

      GlobalController.isBubblePage = true;
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: const BubblePage(profile: true),
        withNavBar: false,
        pageTransitionAnimation: PageTransitionAnimation.cupertino,
      );
      setSigningInState(false); // Update signing in state
    }
  } else {
    if (!context.mounted) return;
    RXP2AppSpecific.handleSignIn(
      result['errorCode'],
      result['responseData'],
      result['serverResult'].toString(),
      context,
    );
  }
}
