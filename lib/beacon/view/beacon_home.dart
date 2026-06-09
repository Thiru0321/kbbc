// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';

// import 'package:drift/drift.dart' as d;
// import 'package:firebase_analytics/firebase_analytics.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter/widgets.dart';
// // import 'package:flutter_blue_plus/flutter_blue_plus.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:permission_handler/permission_handler.dart';
// // import 'package:rxp2_beacon/flutter_beacon.dart';
// import 'package:rxp2_common/rxcommon.dart';
// // import 'package:rxp2_comms/commonheader.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:uuid/uuid.dart';

// import '../../app/constant/constant.dart';
// import '../../app/constant/deviceappfeatures.dart';
// import '../../command_call.dart';
// import '../../common/rxp2appspecific.dart';
// import '../../popup/popup.dart';
// import '../../push/platform_specific/android.dart';

// Future<void> requestBluetoothPermission(context) async {
//   bool beaconDAF =
//       await RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_BEACON);

//   final BeaconScanner beaconScanner = BeaconScanner.instance;

//   if (Platform.isAndroid) {
//     // Check if permissions are denied
//     if (await Permission.bluetoothScan.isDenied ||
//         await Permission.bluetoothConnect.isDenied ||
//         await Permission.locationWhenInUse.isDenied) {
//       SharedPreferences preference = await SharedPreferences.getInstance();
//       bool bluetoothRXPopUp = preference.getBool('bluetoothRXPopUp') ?? false;
//       int bluetoothSatusCount = preference.getInt('bluetoothSatusCount') ?? 0;

//       if (!bluetoothRXPopUp && bluetoothSatusCount < 2) {
//         await PopUpWidgets.bluetoothPermission(context, allow: () async {
//           safePop(context, rootNavigator: true);
//           await preference.setBool('bluetoothRXPopUp', true);
//         }, notNow: () async {
//           preference.setBool('test', true);
//           RXP2AppSpecific.setSharedPreferencesIntForKey(
//               'bluetoothSatusCount', bluetoothSatusCount += 1);
//           safePop(context, rootNavigator: true);
//         });
//         await Future.delayed(const Duration(milliseconds: 100));
//         bluetoothRXPopUp = preference.getBool('bluetoothRXPopUp') ?? false;
//         if (bluetoothRXPopUp) {
//           Map<Permission, PermissionStatus> statuses = await [
//             Permission.bluetoothScan,
//             Permission.bluetoothConnect,
//             Permission.locationWhenInUse,
//           ].request();

//           // Check if permissions were granted
//           if (!statuses[Permission.bluetoothScan]!.isGranted ||
//               !statuses[Permission.bluetoothConnect]!.isGranted) {
//             // await flutterBeacon.initializeScanning;
//             RXP2AppSpecific.setSharedPreferencesIntForKey(
//                 'bluetoothSatusCount', 2);
//             debugPrint('Bluetooth permissions not granted on Android.');
//             return;
//           }
//         }
//       } else {
//         await Future.delayed(const Duration(milliseconds: 500));

//         // Request permissions
//         Map<Permission, PermissionStatus> statuses = await [
//           Permission.bluetoothScan,
//           Permission.bluetoothConnect,
//           Permission.locationWhenInUse,
//         ].request();

//         // Check if permissions were granted
//         if (!statuses[Permission.bluetoothScan]!.isGranted ||
//             !statuses[Permission.bluetoothConnect]!.isGranted) {
//           debugPrint('Bluetooth permissions not granted on Android.');
//           // await flutterBeacon.initializeScanning;
//           return;
//         }
//       }
//       await Future.delayed(const Duration(milliseconds: 500));

//       // Check if Bluetooth is turned on
//       // final flutterBlue = FlutterBluePlus();
//       // bool isBluetoothOn = await FlutterBluePlus.isOn;

//       // if (!isBluetoothOn) {
//       //   // Prompt user to enable Bluetooth
//       //   await FlutterBluePlus.turnOn();
//       //   debugPrint('Bluetooth is now turned on.');
//       // } else {
//       //   debugPrint('Bluetooth is already enabled.');
//       // }
//     } else {
//       debugPrint('This feature is only available on Android.');
//     }

//     // Turn on Bluetooth and initialize scanner
//     try {
//       if (beaconDAF) {
//         var nodeData = await CommandCall.getNodeData(Constant.systemID);
//         if (nodeData['serverResult'] == true) {
//           // await beaconScanner.initialize(context, true);
//           // await flutterBeacon.initializeScanning;
//           debugPrint('Beacon scanner initialized for Android.');
//         } else {
//           debugPrint('NodeData error for Android');
//         }
//       } else {
//         debugPrint('beaconDAF is not available for Android');
//       }
//     } catch (e) {
//       debugPrint('Error turning on Bluetooth for Android: $e');
//     }
//   } else if (Platform.isIOS) {
//     // Request Bluetooth permissions
//     Map<Permission, PermissionStatus> statuses = await [
//       Permission.bluetooth,
//       Permission.bluetoothScan,
//       Permission.bluetoothConnect,
//       Permission.locationWhenInUse,
//     ].request();

//     // Listen for Bluetooth state changes
//     // FlutterBluePlus.adapterState.listen(
//     //   (BluetoothAdapterState state) async {
//     //     debugPrint('iOS Bluetooth state: $state');
//     //     if (state == BluetoothAdapterState.on) {
//     //       // Ensure Beacon Detection Starts Only After Permission is Granted
//     //       if (beaconDAF) {
//     //         var nodeData = await CommandCall.getNodeData(Constant.systemID);
//     //         if (nodeData['serverResult'] == true) {
//     //           try {
//     //             // await beaconScanner.initialize(context, true);

//     //             debugPrint('Beacon scanner initialized for iOS.');
//     //           } on PlatformException catch (e) {
//     //             debugPrint('Initialization failed: ${e.code} ${e.message}');
//     //           }
//     //         } else {
//     //           debugPrint('NodeData error for iOS');
//     //         }
//     //       } else {
//     //         debugPrint('beaconDAF is not available for iOS');
//     //       }
//     //     } else {
//     //       debugPrint('Bluetooth is off. Prompt user to enable it.');
//     //     }
//     //   },
//     // );

//     // Prompt the user to enable Bluetooth if it's off
//     debugPrint('Requesting user to enable Bluetooth on iOS.');
//   } else {
//     debugPrint('Unsupported platform');
//   }
// }

// Future<void> checkPermissions() async {
//   try {
//     // await flutterBeacon.requestAuthorization;
//     debugPrint('Permissions checked.');
//   } catch (e) {
//     debugPrint('Error checking permissions: $e');
//   }
// }

// class BeaconScanner with WidgetsBindingObserver {
//   static final BeaconScanner _instance = BeaconScanner._internal();

//   static BeaconScanner get instance => _instance;

//   // StreamSubscription<RangingResult>? _streamRanging;
//   // StreamSubscription<MonitoringResult>? _streamMonitoring;
//   Future<LocationPermission> statusLocation = Geolocator.checkPermission();

//   // BeaconScanner._internal();
//   // final RequirementStateController controller =
//   //     Get.put(RequirementStateController());

//   // void dispose() {
//   //   clearRangingAndMonitoringAllRegions();
//   // }
//   BeaconScanner._internal() {
//     WidgetsBinding.instance.addObserver(this);
//   }

//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     // clearRangingAndMonitoringAllRegions();
//   }

//   /*Future<void> clearRangingAndMonitoringAllRegions() async {
//     try {
//       if (_streamRanging != null) {
//         _streamRanging?.cancel();
//         _streamRanging = null;
//         debugPrint('Stopped ranging all regions');
//       }
//       if (_streamMonitoring != null) {
//         _streamMonitoring?.cancel();
//         _streamMonitoring = null;
//         debugPrint('Stopped monitoring all regions');
//       }
//     } catch (e) {
//       debugPrint('Error stopping ranging/monitoring regions: $e');
//     }
//   }*/

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.inactive && Platform.isIOS) {
//       checkPermissions();
//     }
//   }

//   Future<void> initialize(context, bool autoCheckPermissions) async {
//     try {
//       // Clear existing ranging and monitoring regions
//       // await clearRangingAndMonitoringAllRegions();

//       debugPrint('Initializing beacon scanner...$autoCheckPermissions');

//       if (autoCheckPermissions) {
//         // await flutterBeacon.initializeScanning;
//       }

//       // List<Region> regions = [];
//       List<Map<String, dynamic>> itemDataList = [];

//       bool isInternetAvailable = await RXCommon.isInternetConnected();

//       if (isInternetAvailable) {
//         var nodeData = await CommandCall.getNodeData(Constant.systemID);

//         debugPrint('Node Data: ${jsonEncode(nodeData)}');

//         if (nodeData['serverResult'] == true) {
//           itemDataList = await Common.nodesTable.getAllData();
//         } else {
//           debugPrint('Failed to fetch node data from API.');
//           return;
//         }
//       } else {
//         debugPrint('No internet connection. Using offline data.');
//         itemDataList = await Common.nodesTable.getAllData();
//       }

//       List<Map<String, dynamic>> filteredData = itemDataList.where((item) {
//         return item['uuid'] != null &&
//             item['major'] != null &&
//             item['minor'] != null;
//       }).toList();

//       if (filteredData.isNotEmpty) {
//         for (var item in filteredData) {
//           String majorValue =
//               Common.replaceNullsWithEmpty(item['major']?.toString() ?? '');
//           String minorValue =
//               Common.replaceNullsWithEmpty(item['minor']?.toString() ?? '');
//           String beaconUUID =
//               Common.replaceNullsWithEmpty(item['uuid']?.toString() ?? '');
//           String nodeID =
//               Common.replaceNullsWithEmpty(item['nodeID']?.toString() ?? '');
//           String purpose =
//               Common.replaceNullsWithEmpty(item['purpose']?.toString() ?? '');
//           int major = int.tryParse(majorValue) ?? 0;
//           int minor = int.tryParse(minorValue) ?? 0;

//           String entryMessage = buildEntryMessage(item);
//           String exitMessage = buildExitMessage(item);

//           // Construct the identifier string
//           String identifier = '$nodeID^$entryMessage^$exitMessage';

//           // Define the beacon region
//           /*Region beaconRegion = Region(
//             identifier: identifier,
//             proximityUUID: beaconUUID.toUpperCase(),
//             major: major,
//             minor: minor,
//           );*/

//           // regions.add(beaconRegion);
//         }
//         // Start monitoring after adding all regions
//         // await startMonitoring(context, regions);
//       } else {
//         debugPrint('No valid beacon data found.');
//       }
//     } on PlatformException catch (e) {
//       debugPrint('BeaconScanner failed to initialize: ${e.code} ${e.message}');
//       rethrow;
//     } catch (e) {
//       debugPrint('An unexpected error occurred: $e');
//       rethrow;
//     }
//   }

//   // Helper method to build entry message
//   String buildEntryMessage(Map<String, dynamic> item) {
//     String nodeDescription =
//         Common.replaceNullsWithEmpty(item['nodeDescription']?.toString() ?? '');
//     String nodeEntryImagePath = Common.replaceNullsWithEmpty(
//         item['nodeEntryImagePath']?.toString() ?? '');

//     return [nodeDescription, nodeEntryImagePath]
//         .where((e) => e.isNotEmpty)
//         .join(' ');
//   }

//   // Helper method to build exit message
//   String buildExitMessage(Map<String, dynamic> item) {
//     String nodeLocationImagePath = Common.replaceNullsWithEmpty(
//         item['nodeLocationImagePath']?.toString() ?? '');
//     String nodeExitImagePath = Common.replaceNullsWithEmpty(
//         item['nodeExitImagePath']?.toString() ?? '');

//     return [nodeLocationImagePath, nodeExitImagePath]
//         .where((e) => e.isNotEmpty)
//         .join(' ');
//   }

//   // Method to start ranging or monitoring based on region purpose
// /*  Future<void> startMonitoring(
//       BuildContext context, List<Region> regions) async {
//     debugPrint('Start monitoring...');
//     // Cancel previous monitoring stream if exists
//     await _streamMonitoring?.cancel();
//     _streamMonitoring = null;
//     await Future.delayed(Duration(seconds: 2));

//     // Check permissions and Bluetooth state before monitoring
//     // if (await Permission.bluetoothScan.isDenied ||
//     //     await Permission.bluetoothConnect.isDenied ||
//     //     await Permission.locationWhenInUse.isDenied) {
//     //   debugPrint(
//     //       'Required permissions are not granted. Monitoring not started.');
//     //   return;
//     // }
//     // bool isBluetoothOn = await FlutterBluePlus.isOn;
//     // if (!isBluetoothOn) {
//     //   debugPrint('Bluetooth is OFF. Monitoring not started.');
//     //   return;
//     // }
//     try {
//       // await flutterBeacon.initializeScanning;
//       _streamMonitoring = flutterBeacon.monitoring(regions).listen(
//         (MonitoringResult result) async {
//           debugPrint(
//               'Monitoring result: UUID: \\${result.region.proximityUUID}, '
//               'State: \\${result.monitoringState}');
//           // await checkMonitor(result, context);
//           // Check if we've entered the region
//           bool enterRegion = result.monitoringState == MonitoringState.inside;

//           if (enterRegion) {
//             await handleBeacon(context, result, 'MONITORING', enterRegion);
//           }
//         },
//         onError: (e) {
//           debugPrint('Monitoring error: \\${e.toString()}');
//         },
//         cancelOnError: false,
//       );
//     } catch (e) {
//       debugPrint('Exception in startMonitoring: \\${e.toString()}');
//       rethrow;
//     }
//   }*/

//   /* Future<void> checkMonitor(result, context) async {
//     switch (result.monitoringEventType) {
//       case MonitoringEventType.didEnterRegion:
//         {
//           debugPrint(
//               'Monitoring result didEnterRegion: UUID: ${result.region.proximityUUID}, '
//               'Major: ${result.region.major}, Minor: ${result.region.minor}, '
//               'State: ${result.monitoringState}');
//         }
//         break;
//       case MonitoringEventType.didExitRegion:
//         {
//           debugPrint(
//               'Monitoring result didExitRegion: UUID: ${result.region.proximityUUID}, '
//               'Major: ${result.region.major}, Minor: ${result.region.minor}, '
//               'State: ${result.monitoringState}');
//         }
//         break;
//       case MonitoringEventType.didDetermineStateForRegion:
//         {
//           bool enterRegion = result.monitoringState == MonitoringState.inside;

//           if (enterRegion) {
//             await handleBeacon(context, result, 'MONITORING', enterRegion);
//           }
//           debugPrint(
//               'Monitoring result didDetermineStateForRegion: UUID: ${result.region.proximityUUID}, '
//               'Major: ${result.region.major}, Minor: ${result.region.minor}, '
//               'State: ${result.monitoringState}');

//           break;
//         }
//       default:
//         debugPrint(
//             'Unknown monitoring event type: ${result.monitoringEventType}');
//     }
//   }*/

//   Future<void> handleBeacon(BuildContext context, dynamic result,
//       String beaconType, bool? enterRegion) async {
//     // Filter nodes based on the beacon result
//     String majorValue =
//         Common.replaceNullsWithEmpty(result.region.major?.toString() ?? "");
//     String minorValue =
//         Common.replaceNullsWithEmpty(result.region.minor?.toString() ?? "");
//     String proximityUUID = Common.replaceNullsWithEmpty(
//         result.region.proximityUUID?.toString() ?? "");
//     if (proximityUUID.isNotEmpty &&
//         majorValue.isNotEmpty &&
//         minorValue.isNotEmpty) {
//       List<Map<String, dynamic>> matchingNodes =
//           await Common.nodesTable.getFilteredDataByAttributes(
//         uuid: proximityUUID.toUpperCase(),
//         major: majorValue,
//         minor: minorValue,
//       );

//       if (matchingNodes.isNotEmpty) {
//         for (var node in matchingNodes) {
//           if (node['purpose'] == "swipe".toUpperCase() &&
//               beaconType.isNotEmpty &&
//               beaconType == "RANGING") {
//             await _handleRegion(context, node, result);
//           } else if (beaconType.isNotEmpty && beaconType == "MONITORING") {
//             await _handleMonitoring(context, node, enterRegion!, result);
//           }
//         }
//       } else {
//         debugPrint('No matching nodes found.');
//       }
//     }
//   }

//   Future<void> _handleRegion(
//       context, Map<String, dynamic> node, dynamic result) async {
//     bool lastDetectedTimeFlag = false;

//     String nodeId =
//         Common.replaceNullsWithEmpty(node["nodeID"]?.toString() ?? '');

//     String nodeAccessLogFlag =
//         Common.replaceNullsWithEmpty(node["accessLogFlag"]?.toString() ?? '');
//     String lastDetectedTime = Common.replaceNullsWithEmpty(
//         node['lastDetectedTime']?.toString() ?? '');
//     String nodelastUpdatedDateTime = Common.replaceNullsWithEmpty(
//         node["lastUpdatedDateTime"]?.toString() ?? '');
//     String nodetimeInterval =
//         Common.replaceNullsWithEmpty(node["timeInterval"]?.toString() ?? '');

//     String nodeUUID =
//         Common.replaceNullsWithEmpty(node["uuid"]?.toString() ?? '');
//     String nodeMajorValue =
//         Common.replaceNullsWithEmpty(node["major"]?.toString() ?? '');
//     String nodeMinorValue =
//         Common.replaceNullsWithEmpty(node["minor"]?.toString() ?? '');

//     String nodeProximity =
//         Common.replaceNullsWithEmpty(node["proximity"]?.toString() ?? '')
//             .toUpperCase();
//     String nodeDescription =
//         Common.replaceNullsWithEmpty(node["nodeDescription"]?.toString() ?? '');
//     String nodeEntryImagePath = Common.replaceNullsWithEmpty(
//         node["nodeEntryImagePath"]?.toString() ?? '');
//     String compTypeButtonText = Common.replaceNullsWithEmpty(
//         node["compTypeButtonText"]?.toString() ?? '');
//     String purpose =
//         Common.replaceNullsWithEmpty(node['purpose']?.toString() ?? '');
//     String showClaimButton =
//         Common.replaceNullsWithEmpty(node['showClaimButton']?.toString() ?? '');
//     String itemTransactionID = Common.replaceNullsWithEmpty(
//         node['itemTransactionID']?.toString() ?? '');
//     String transactionDetailID = Common.replaceNullsWithEmpty(
//         node['itemTransactionDetailID']?.toString() ?? '');
//     String compTypeDescription =
//         Common.replaceNullsWithEmpty(node["compTypeDescription"]);
//     String compTypeImageURL =
//         Common.replaceNullsWithEmpty(node["compTypeImageURL"]);

//     int accessLogFlag = int.tryParse(nodeAccessLogFlag) ?? 0;
//     int timeInterval = int.tryParse(nodetimeInterval) ?? 0;
//     int major = int.tryParse(nodeMajorValue) ?? 0;
//     int minor = int.tryParse(nodeMinorValue) ?? 0;
//     DateTime currentDateTime = DateTime.now();
//     final formattedLastUpdatedDataTime = DateFormat('yyyy-MM-dd HH:mm:ss')
//         .format(DateTime.parse(nodelastUpdatedDateTime));
//     debugPrint(formattedLastUpdatedDataTime);

//     // List<Beacon> beacons = result.beacons;
//     // String beaconProximity = '';
//     // if (beacons.isNotEmpty) {
//     //   beaconProximity = beacons[0].proximity.toString();
//     // }

//     // bool proximityFlag =
//     //     await updateProximityFlag(nodeProximity, beaconProximity);

//     bool isRegister = await Common.userInfoTable.isRegistered();
//     String isLoggedIn = await Common.userInfoTable.getLoggedInStatus();
//     DateTime? lastDetectedDateTime;
//     var beaconIdentifier =
//         "${nodeId}_${major}_${minor.toString()}_$showClaimButton";
//     String majorValue =
//         Common.replaceNullsWithEmpty(result.region.major?.toString() ?? "");
//     String minorValue =
//         Common.replaceNullsWithEmpty(result.region.minor?.toString() ?? "");
//     String proximityUUID = Common.replaceNullsWithEmpty(
//         result.region.proximityUUID?.toString() ?? "");
//     String identifier = Common.replaceNullsWithEmpty(
//         result.region.identifier?.toString() ?? "");
//     try {
//       lastDetectedDateTime =
//           DateFormat('yyyy-MM-dd HH:mm:ss').parse(lastDetectedTime);
//     } catch (e) {
//       debugPrint('exception on Date parsing');
//     }

//     if (lastDetectedDateTime != null) {
//       DateTime currentDateTime = DateTime.now();
//       Duration differenceInSeconds =
//           currentDateTime.difference(lastDetectedDateTime);

//       int diff = differenceInSeconds.inSeconds;

//       if (timeInterval == 0) {
//         lastDetectedTimeFlag = false;
//       } else {
//         debugPrint('Ranging sec--$diff');
//         if (diff >= timeInterval) {
//           lastDetectedTimeFlag = true;
//         }
//       }
//     } else {
//       lastDetectedTimeFlag = true;
//     }

//     /* if (lastDetectedTimeFlag && proximityFlag) {
//       await updateNode_LastDetectedTime(nodeId);
//       bool isAutoClaim = isRegister &&
//           isLoggedIn != '0' &&
//           purpose == 'LOCATION' &&
//           showClaimButton == '0' &&
//           itemTransactionID.isNotEmpty &&
//           transactionDetailID.isNotEmpty;
//       if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
//         int nodeIDData = int.tryParse(nodeId) ?? 0;
//         List confirmText = compTypeButtonText.split('|');

//         if (isAutoClaim) {
//           CommandCall cmd = CommandCall();
//           final result = await cmd.getClickItem202("PROMOTION",
//               itemTransactionID.toString(), transactionDetailID.toString(), '');
//           if (result['errorCode'] == '0' && result['serverResult'] == true) {
//             String errorMsg = result['errorMessage'] ?? '';
//             String modifiedString = result['responseData'].replaceAll("|", "");
//             if (kDebugMode) {
//               debugPrint(modifiedString);
//             }
//             var uuid = const Uuid();
//             final currentDate = DateTime.now();
//             final formattedCurrentDate =
//                 DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
//             // Generate a random UUID
//             String randomUUID = uuid.v4();
//             String popupSource = 'PERFORMACTION_$randomUUID';
//             await Common.uiMsgstackTable.writeUIMsgStackData(
//                 UIMsgStackCompanion(
//                     popupSource: d.Value("PERFORMACTION_$randomUUID"),
//                     performActionMessage: d.Value(errorMsg.isEmpty
//                         ? "Your offer was claimed successfully"
//                         : errorMsg),
//                     performActionImageURL: d.Value(compTypeImageURL),
//                     itemTitle: d.Value(compTypeDescription),
//                     recordedDateTime: d.Value(formattedCurrentDate)),
//                 'PERFORMACTION');
//           } else if (result['responseData'] == '' &&
//               result['serverResult'] == false) {
//             RXP2AppSpecific.handleSignIn(
//                 result['errorCode'],
//                 result['responseData'],
//                 result['serverResult'].toString(),
//                 context);
//           } else if (result['responseData'].isNotEmpty &&
//               result['serverResult'] == false) {
//             if (!context.mounted) {}
//             RXP2AppSpecific.handleSignIn(
//                 result['errorCode'],
//                 result['responseData'],
//                 result['serverResult'].toString(),
//                 context);
//           }
//         } else {
//           // await insert_into_UIMsgStack(nodeidData);
//           String nodeShowClaimButton =
//               Common.replaceNullsWithEmpty(node["showClaimButton"]);

//           if (nodeShowClaimButton.isNotEmpty) {
//             nodeShowClaimButton = "0";
//           } else {
//             nodeShowClaimButton = "1";
//           }
//           String popupSource = 'LOCATIONOFFER_$nodeShowClaimButton$nodeId';
//           SharedPreferences prefs = await SharedPreferences.getInstance();
//           await Common.uiMsgstackTable.writeUIMsgStackData(
//               UIMsgStackCompanion(
//                 nodeID: d.Value(nodeIDData),
//                 popupSource: d.Value(popupSource),
//               ),
//               popupSource);
//           await saveBeaconPrefs(nodeIDData.toString(), popupSource);
//         }
//       } else {
//         // App is not active, send local notification

//         // Beacon Auto Claim - Registered,
//         // LoggedIn,
//         // Beacon Node with Purpose is equal to LOCATION,
//         // ShowClaimButton is equal to 0,
//         // TransactionID length > 0 and TransactionDetailID length >0
//         bool isAutoClaim = isRegister &&
//             isLoggedIn != '0' &&
//             purpose == 'LOCATION' &&
//             showClaimButton == '0' &&
//             itemTransactionID.isNotEmpty &&
//             transactionDetailID.isNotEmpty;
//         var beaconData = {
//           "IBEACONLocalNotification": nodeEntryImagePath.replaceAll('|', ''),
//           "IBEACONLNID": beaconIdentifier,
//           "IBEACONState": '',
//           "IBEACONIdentifier": identifier,
//           "IBEACONUUID": proximityUUID,
//           "IBEACONMajor": majorValue,
//           "IBEACONMinor": minorValue,
//           "IBEACONNodeID": nodeId,
//           "IBEACONIsAutoClaim": isAutoClaim,
//           "IBEACONIsAutoClaimed": false
//         };
//         var notificationIdString = "$nodeId$major${minor.toString()}";

//         int notificationID = int.parse(notificationIdString) %
//             (1 << 31); // Using bitwise shift for 2^31
//         debugPrint(notificationID.toString());
//         await _sendLocalNotification(beaconData, notificationID);
//         String nodeShowClaimButton =
//             Common.replaceNullsWithEmpty(node["showClaimButton"]);
//         int nodeIDData = int.tryParse(nodeId) ?? 0;
//         String popupSource = 'LOCATIONOFFER_$nodeShowClaimButton$nodeId';

//         await Common.uiMsgstackTable.writeUIMsgStackData(
//             UIMsgStackCompanion(
//               nodeID: d.Value(nodeIDData),
//               popupSource: d.Value(popupSource),
//             ),
//             popupSource);
//         await saveBeaconPrefs(nodeIDData.toString(), popupSource);
//       }
//     }*/
//   }

//   Future<void> _handleMonitoring(context, Map<String, dynamic> node,
//       bool enterRegion, dynamic result) async {
//     String nodeId =
//         Common.replaceNullsWithEmpty(node["nodeID"]?.toString() ?? '');

//     String nodeAccessLogFlag =
//         Common.replaceNullsWithEmpty(node["accessLogFlag"]?.toString() ?? '');
//     String lastDetectedTime = Common.replaceNullsWithEmpty(
//         node['lastDetectedTime']?.toString() ?? '');
//     String nodelastUpdatedDateTime = Common.replaceNullsWithEmpty(
//         node["lastUpdatedDateTime"]?.toString() ?? '');
//     String nodetimeInterval =
//         Common.replaceNullsWithEmpty(node["timeInterval"]?.toString() ?? '');

//     String nodeUUID =
//         Common.replaceNullsWithEmpty(node["uuid"]?.toString() ?? '');
//     String nodeMajorValue =
//         Common.replaceNullsWithEmpty(node["major"]?.toString() ?? '');
//     String nodeMinorValue =
//         Common.replaceNullsWithEmpty(node["minor"]?.toString() ?? '');

//     String nodeProximity =
//         Common.replaceNullsWithEmpty(node["proximity"]?.toString() ?? '')
//             .toUpperCase();
//     String nodeDescription =
//         Common.replaceNullsWithEmpty(node["nodeDescription"]?.toString() ?? '');
//     String nodeEntryImagePath = Common.replaceNullsWithEmpty(
//         node["nodeEntryImagePath"]?.toString() ?? '');
//     String compTypeButtonText = Common.replaceNullsWithEmpty(
//         node["compTypeButtonText"]?.toString() ?? '');
//     String purpose =
//         Common.replaceNullsWithEmpty(node['purpose']?.toString() ?? '');
//     String showClaimButton =
//         Common.replaceNullsWithEmpty(node['showClaimButton']?.toString() ?? '');
//     String itemTransactionID = Common.replaceNullsWithEmpty(
//         node['itemTransactionID']?.toString() ?? '');
//     String transactionDetailID = Common.replaceNullsWithEmpty(
//         node['itemTransactionDetailID']?.toString() ?? '');

//     int accessLogFlag = int.tryParse(nodeAccessLogFlag) ?? 0;
//     int timeInterval = int.tryParse(nodetimeInterval) ?? 0;
//     int major = int.tryParse(nodeMajorValue) ?? 0;
//     int minor = int.tryParse(nodeMinorValue) ?? 0;
//     DateTime currentDateTime = DateTime.now();
//     final formattedLastUpdatedDataTime = DateFormat('yyyy-MM-dd HH:mm:ss')
//         .format(DateTime.parse(nodelastUpdatedDateTime));
//     debugPrint(formattedLastUpdatedDataTime);

//     bool isRegister = await Common.userInfoTable.isRegistered();
//     String isLoggedIn = await Common.userInfoTable.getLoggedInStatus();
//     // DateTime? lastDetectedDateTime;
//     bool lastDetectedTimeFlag = false;
//     var beaconIdentifier =
//         "${nodeId}_${major}_${minor.toString()}_$showClaimButton";
//     String majorValue =
//         Common.replaceNullsWithEmpty(result.region.major?.toString() ?? "");
//     String minorValue =
//         Common.replaceNullsWithEmpty(result.region.minor?.toString() ?? "");
//     String proximityUUID = Common.replaceNullsWithEmpty(
//         result.region.proximityUUID?.toString() ?? "");
//     String identifier = Common.replaceNullsWithEmpty(
//         result.region.identifier?.toString() ?? "");
//     String compTypeDescription =
//         Common.replaceNullsWithEmpty(node["compTypeDescription"]);
//     String compTypeImageURL =
//         Common.replaceNullsWithEmpty(node["compTypeImageURL"]);

//     if (accessLogFlag == 1) {
//       if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
//           enterRegion) {
//         // Log into Firebase Analytics
//         await logToFirebaseAnalytics('NODE-IN', nodeUUID);
//       } else {
//         // Log into Firebase Analytics
//         await logToFirebaseAnalytics('NODE-OUT', nodeUUID);
//       }
//     } else {
//       debugPrint('accessLogFlag is not set');
//     }
//     DateTime? parseDateTime(String dateTimeString) {
//       try {
//         return DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateTimeString);
//       } catch (e) {
//         debugPrint('Exception on Date parsing: $e');
//         return null;
//       }
//     }

//     DateTime? lastDetectedDateTime = parseDateTime(lastDetectedTime);
//     debugPrint("lastDetectedDateTime--$lastDetectedDateTime");
//     debugPrint('current_time--${DateTime.now()}');

//     if (lastDetectedDateTime != null) {
//       int diffInSeconds =
//           DateTime.now().difference(lastDetectedDateTime).inSeconds;

//       debugPrint('Monitoring sec-- $diffInSeconds');

//       lastDetectedTimeFlag = timeInterval > 0 && diffInSeconds >= timeInterval;
//     } else {
//       lastDetectedTimeFlag = true;
//     }

//     debugPrint('Last Detected Time Flag: $lastDetectedTimeFlag');

//     /// Parses a datetime string safely.
//     bool isAutoClaim = isRegister &&
//         isLoggedIn != '0' &&
//         purpose == 'LOCATION' &&
//         showClaimButton == '0' &&
//         itemTransactionID.isNotEmpty &&
//         transactionDetailID.isNotEmpty;
//     if (lastDetectedTimeFlag) {
//       await updateNode_LastDetectedTime(nodeId);

//       if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
//         int nodeIDData = int.tryParse(nodeId) ?? 0;
//         List confirmText = compTypeButtonText.split('|');

//         if (isAutoClaim) {
//           CommandCall cmd = CommandCall();
//           final result = await cmd.getClickItem202("PROMOTION",
//               itemTransactionID.toString(), transactionDetailID.toString(), '');
//           if (result['errorCode'] == '0' && result['serverResult'] == true) {
//             String errorMsg = result['errorMessage'] ?? '';
//             String modifiedString = result['responseData'].replaceAll("|", "");
//             if (kDebugMode) {
//               debugPrint(modifiedString);
//             }
//             var uuid = const Uuid();
//             final currentDate = DateTime.now();
//             final formattedCurrentDate =
//                 DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
//             // Generate a random UUID
//             String randomUUID = uuid.v4();
//             await Common.uiMsgstackTable.writeUIMsgStackData(
//                 UIMsgStackCompanion(
//                     popupSource: d.Value("PERFORMACTION_$randomUUID"),
//                     performActionMessage: d.Value(errorMsg.isEmpty
//                         ? "Your offer was claimed successfully"
//                         : errorMsg),
//                     performActionImageURL: d.Value(compTypeImageURL),
//                     itemTitle: d.Value(compTypeDescription),
//                     recordedDateTime: d.Value(formattedCurrentDate)),
//                 'PERFORMACTION');
//           } else if (result['responseData'] == '' &&
//               result['serverResult'] == false) {
//             RXP2AppSpecific.handleSignIn(
//                 result['errorCode'],
//                 result['responseData'],
//                 result['serverResult'].toString(),
//                 context);
//           } else if (result['responseData'].isNotEmpty &&
//               result['serverResult'] == false) {
//             if (!context.mounted) {}
//             RXP2AppSpecific.handleSignIn(
//                 result['errorCode'],
//                 result['responseData'],
//                 result['serverResult'].toString(),
//                 context);
//           }
//         } else {
//           if (showClaimButton.isNotEmpty) {
//             showClaimButton = "0";
//           } else {
//             showClaimButton = "1";
//           }
//           String popupSource = 'LOCATIONOFFER_$showClaimButton$nodeId';
//           await Common.uiMsgstackTable.writeUIMsgStackData(
//               UIMsgStackCompanion(
//                 nodeID: d.Value(nodeIDData),
//                 popupSource: d.Value(popupSource),
//               ),
//               popupSource);
//           await saveBeaconPrefs(nodeIDData.toString(), popupSource);
//         }
//       } else {
//         var beaconData = {
//           "IBEACONLocalNotification": nodeEntryImagePath.replaceAll('|', ''),
//           "IBEACONLNID": beaconIdentifier,
//           "IBEACONState": '',
//           "IBEACONIdentifier": identifier,
//           "IBEACONUUID": proximityUUID,
//           "IBEACONMajor": majorValue,
//           "IBEACONMinor": minorValue,
//           "IBEACONNodeID": nodeId,
//           "IBEACONIsAutoClaim": isAutoClaim,
//           "IBEACONIsAutoClaimed": false
//         };
//         var notificationIdString = "$nodeId$major${minor.toString()}";

//         int notificationID = int.parse(notificationIdString) %
//             (1 << 31); // Using bitwise shift for 2^31

//         await _sendLocalNotification(beaconData, notificationID);
//         if (isAutoClaim) {
//           List present = await Common.uiMsgstackTable.getUIMsgStackData();
//           // Remove any existing entries for this node regardless of key casing or type
//           for (var element in present) {
//             final dynamic elemNodeId = element["nodeID"] ?? element["nodeId"];
//             if (elemNodeId != null &&
//                 elemNodeId.toString() == nodeId.toString()) {
//               await Common.uiMsgstackTable.deleteItem(element["uIMsgStackID"]);
//             }
//           }
//           CommandCall cmd = CommandCall();
//           final result = await cmd.getClickItem202("PROMOTION",
//               itemTransactionID.toString(), transactionDetailID.toString(), '');
//           if (result['errorCode'] == '0' && result['serverResult'] == true) {
//             String errorMsg = result['errorMessage'] ?? '';
//             // String modifiedString = result['responseData'].replaceAll("|", "");
//             // if (kDebugMode) {
//             //   debugPrint(modifiedString);
//             // }
//             var uuid = const Uuid();
//             final currentDate = DateTime.now();
//             final formattedCurrentDate =
//                 DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
//             // Generate a random UUID
//             String randomUUID = uuid.v4();
//             await Common.uiMsgstackTable.writeUIMsgStackData(
//                 UIMsgStackCompanion(
//                     popupSource: d.Value("PERFORMACTION_$randomUUID"),
//                     performActionMessage: d.Value(errorMsg.isEmpty
//                         ? "Your offer was claimed successfully"
//                         : errorMsg),
//                     performActionImageURL: d.Value(compTypeImageURL),
//                     itemTitle: d.Value(compTypeDescription),
//                     recordedDateTime: d.Value(formattedCurrentDate)),
//                 'PERFORMACTION');
//           } else if (result['responseData'] == '' &&
//               result['serverResult'] == false) {
//             List present = await Common.uiMsgstackTable.getUIMsgStackData();
//             // Remove any existing entries for this node regardless of key casing or type
//             for (var element in present) {
//               final dynamic elemNodeId = element["nodeID"] ?? element["nodeId"];
//               if (elemNodeId != null &&
//                   elemNodeId.toString() == nodeId.toString()) {
//                 await Common.uiMsgstackTable
//                     .deleteItem(element["uIMsgStackID"]);
//               }
//             }
//             RXP2AppSpecific.handleSignIn(
//                 result['errorCode'],
//                 result['responseData'],
//                 result['serverResult'].toString(),
//                 context);
//           } else if (result['responseData'].isNotEmpty &&
//               result['serverResult'] == false) {
//             List present = await Common.uiMsgstackTable.getUIMsgStackData();
//             // Remove any existing entries for this node regardless of key casing or type
//             for (var element in present) {
//               final dynamic elemNodeId = element["nodeID"] ?? element["nodeId"];
//               if (elemNodeId != null &&
//                   elemNodeId.toString() == nodeId.toString()) {
//                 await Common.uiMsgstackTable
//                     .deleteItem(element["uIMsgStackID"]);
//               }
//             }
//             if (!context.mounted) {}
//             RXP2AppSpecific.handleSignIn(
//                 result['errorCode'],
//                 result['responseData'],
//                 result['serverResult'].toString(),
//                 context);
//           }
//         } else {
//           int nodeIDData = int.tryParse(nodeId) ?? 0;
//           String popupSource = 'LOCATIONOFFER_$showClaimButton$nodeId';

//           List present = await Common.uiMsgstackTable.getUIMsgStackData();
//           // Remove any existing entries for this node regardless of key casing or type
//           for (var element in present) {
//             final dynamic elemNodeId = element["nodeID"] ?? element["nodeId"];
//             if (elemNodeId != null &&
//                 elemNodeId.toString() == nodeId.toString()) {
//               await Common.uiMsgstackTable.deleteItem(element["uIMsgStackID"]);
//             }
//           }

//           if (!await Common.getPreferenceBool("CONTACT")) {
//             await Common.uiMsgstackTable.writeUIMsgStackData(
//                 UIMsgStackCompanion(
//                   nodeID: d.Value(nodeIDData),
//                   popupSource: d.Value(popupSource),
//                 ),
//                 popupSource);
//             await saveBeaconPrefs(nodeIDData.toString(), popupSource);
//           }
//         }
//       }
//     }
//   }

//   Future<void> updateNode_LastDetectedTime(nodeId) async {
//     DateTime currentDateTime = DateTime.now();
//     final formattedDate =
//         DateFormat('yyyy-MM-dd HH:mm:ss').format(currentDateTime);
//     DateTime format = DateTime.parse(formattedDate);
//     await Common.nodesTable
//         .updateLastDetectedDateTimeIfNotNull(int.parse(nodeId), format);
//   }

//   /* Future<bool> updateProximityFlag(
//       String proximityValue, String beaconProximity) async {
//     bool proximityFlag = false;

//     switch (proximityValue.toUpperCase()) {
//       case 'ALL':
//       case 'ANY':
//         proximityFlag = true;
//         break;
//       case 'UNKNOWN':
//         proximityFlag =
//             (beaconProximity == Proximity.unknown.toString().toUpperCase());
//         break;
//       case 'IMMEDIATE':
//         proximityFlag =
//             (beaconProximity == Proximity.immediate.toString().toUpperCase());
//         break;
//       case 'NEAR':
//         proximityFlag =
//             (beaconProximity == Proximity.near.toString().toUpperCase());
//         break;
//       case 'FAR':
//         proximityFlag =
//             (beaconProximity == Proximity.far.toString().toUpperCase());
//         break;
//     }
//     return proximityFlag;
//   }*/

//   Future<void> _sendLocalNotification(
//       Map<String, dynamic> beaconData, int notificatonId) async {
//     // Notification details
//     var jsonString = '';
//     var alert = '';
//     jsonString = jsonEncode(beaconData);
//     alert = beaconData['IBEACONLocalNotification'];
//     final androidOptions =
//         AndroidNotificationDetails(debugChannel.id, debugChannel.name,
//             channelDescription: debugChannel.description,
//             importance: Importance.max,
//             priority: Priority.high,
//             ticker: "A manually-sent push notification.",
//             icon: '@mipmap/launcher_icon',
//             styleInformation: const DefaultStyleInformation(
//               false,
//               false,
//             ));
//     const iosOptions = DarwinNotificationDetails(
//         presentAlert: true, presentBadge: true, presentSound: true);
//     final platformChannelSpecifics =
//         NotificationDetails(android: androidOptions, iOS: iosOptions);

//     final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
//     // Show the local notification
//     await flutterLocalNotificationsPlugin.show(
//         notificatonId, // Notification ID
//         await RXP2AppSpecific.getSystemName(), // Notification title
//         alert,
//         platformChannelSpecifics,
//         payload: jsonString);
//   }

//   Future<void> logToFirebaseAnalytics(String source, String uuid) async {
//     Map<String, Object> parameters = {
//       'source': source,
//     };

//     await FirebaseAnalytics.instance.logEvent(
//       name: 'node_log',
//       parameters: parameters,
//     );
//   }

//   Future<void> insert_into_UIMsgStack(beaconData) async {
//     List<Map<String, dynamic>> matchingNodes =
//         await Common.nodesTable.getFilteredDataByAttributes(
//       uuid: beaconData['IBEACONUUID'].toString().toUpperCase(),
//       major: beaconData["IBEACONMajor"],
//       minor: beaconData['IBEACONMinor'],
//     );
//     Map<String, dynamic> matchedNode = matchingNodes.first;
//     String nodeShowClaimButton =
//         Common.replaceNullsWithEmpty(matchedNode["showClaimButton"]);
//     if (nodeShowClaimButton == "") {
//       nodeShowClaimButton = "1";
//     }
//     var nodeId = matchedNode['nodeID'];
//     String popupSource = 'LOCATIONOFFER_$nodeShowClaimButton$nodeId';
//     List present = await Common.uiMsgstackTable.getUIMsgStackData();
//     // Only add a new entry if one doesn't already exist for this node (handle both key casings)
//     bool exists = present.any((element) {
//       final dynamic elemNodeId = element["nodeID"] ?? element["nodeId"];
//       return elemNodeId != null && elemNodeId.toString() == nodeId.toString();
//     });
//     if (!exists) {
//       await Common.uiMsgstackTable.writeUIMsgStackData(
//           UIMsgStackCompanion(
//             nodeID: d.Value(nodeId),
//             popupSource: d.Value(popupSource),
//           ),
//           popupSource);
//     }

//     List isPresent1 = await Common.uiMsgstackTable.getUIMsgStackData();

//     await saveBeaconPrefs(nodeId.toString(), popupSource);
//   }
// }

// Future<List<Map<String, dynamic>>> getDataByNodeID(int nodeID) async {
//   List<Map<String, dynamic>> allData = await Common.nodesTable.getAllData();
//   List<Map<String, dynamic>> filteredData = allData.where((item) {
//     return item['nodeID'] == nodeID;
//   }).toList();

//   return filteredData;
// }

// Future<void> saveBeaconPrefs(String nodeID, String popupSource) async {
//   final prefs = await SharedPreferences.getInstance();

//   final nodeDataList = await getDataByNodeID(int.parse(nodeID.toString()));
// // Convert DateTime objects to string format before encoding
//   final encodedNodeData = jsonEncode(nodeDataList.map((item) {
//     return item.map((key, value) => value is DateTime
//         ? MapEntry(key, value.toIso8601String())
//         : MapEntry(key, value));
//   }).toList());

//   await prefs.setString('POPUPSOURCE_', encodedNodeData);
// }

// Future<void> deleteBeaconPrefs() async {
//   final prefs = await SharedPreferences.getInstance();

//   await prefs.remove('POPUPSOURCE_');
// }

// Future<Map<String, String>?> getBeaconPrefs() async {
//   final prefs = await SharedPreferences.getInstance();
//   final String? jsonString = prefs.getString('POPUPSOURCE_');

//   if (jsonString != null) {
//     final List<dynamic> decodedList = jsonDecode(jsonString);
//     final List<Map<String, dynamic>> nodeDataList =
//         List<Map<String, dynamic>>.from(decodedList);

//     // Convert the list of maps into a single map (if that's the intended behavior)
//     final Map<String, String> result = {
//       for (var item in nodeDataList)
//         ...item.map((key, value) => MapEntry(key, value.toString()))
//     };

//     return result;
//   } else {
//     return null;
//   }
// }

// Future<void> writeBeaconPrefs() async {
//   final data = await getBeaconPrefs();
//   if (data != null) {
//     String nodeShowClaimButton =
//         Common.replaceNullsWithEmpty(data["showClaimButton"]);
//     // Determine the showClaimButton flag (0 when not empty, 1 otherwise)
//     if (nodeShowClaimButton.isNotEmpty) {
//       nodeShowClaimButton = "0";
//     } else {
//       nodeShowClaimButton = "1";
//     }
//     String popupSource = 'LOCATIONOFFER_$nodeShowClaimButton${data['nodeID']}';
//     debugPrint(
//         "Node ID: ${data['nodeID']}, Popup Source: ${data['popupSource']}");
//     var nodeId = int.parse(data['nodeID'].toString());

//     // Prevent duplicate entries for the same node by checking existing stack records
//     List present = await Common.uiMsgstackTable.getUIMsgStackData();
//     bool exists = present.any((element) {
//       final dynamic elemNodeId = element["nodeID"] ?? element["nodeId"];
//       return elemNodeId != null && elemNodeId.toString() == nodeId.toString();
//     });
//     if (!exists) {
//       await Common.uiMsgstackTable.writeUIMsgStackData(
//           UIMsgStackCompanion(
//             nodeID: d.Value(nodeId),
//             popupSource: d.Value(popupSource),
//           ),
//           popupSource);
//     }
//   }
// }
