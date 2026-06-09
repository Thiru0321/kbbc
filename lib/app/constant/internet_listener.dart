// import 'dart:async';
// import 'dart:io';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:wtlc/app/constant/constant.dart';
// import 'package:wtlc/popup/popup.dart';
// import 'package:rxp2_comms/common/common.dart';

// class ConnectionStatusListener {
//   static final _singleton = ConnectionStatusListener._internal();

//   ConnectionStatusListener._internal();

//   bool hasShownNoInternet = false;

//   final Connectivity _connectivity = Connectivity();

//   static ConnectionStatusListener getInstance() => _singleton;

//   bool hasConnection = false;

//   StreamController connectionChangeController = StreamController.broadcast();

//   Stream get connectionChange => connectionChangeController.stream;

//   void _connectionChange(ConnectivityResult result) {
//     checkConnection();
//   }

//   Future<bool> checkConnection() async {
//     bool previousConnection = hasConnection;

//     try {
//       final result = await InternetAddress.lookup('google.com');
//       if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
//         hasConnection = true;
//       } else {
//         hasConnection = false;
//       }
//     } on SocketException catch (_) {
//       hasConnection = false;
//     }

//     if (previousConnection != hasConnection) {
//       connectionChangeController.add(hasConnection);
//     }

//     return hasConnection;
//   }

//   Future<void> initialize() async {
//     _connectivity.onConnectivityChanged.listen(_connectionChange);
//     await checkConnection();
//   }

//   void dispose() {
//     connectionChangeController.close();
//   }
// }

// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Future<void> updateConnectivity(
//     dynamic hasConnection, ConnectionStatusListener connectionStatus) async {
//   String errorMessage = "No internet connection"; // Sample error message
//   if (!hasConnection) {
//     connectionStatus.hasShownNoInternet = true;

//     // Use navigatorKey to get the current context
//     _showAlertDialog(navigatorKey.currentState!.overlay!.context,
//         errorMessage); // Call the dialog function
//   } else {
//     if (connectionStatus.hasShownNoInternet) {
//       connectionStatus.hasShownNoInternet = false;
//       if (navigatorKey.currentState?.canPop() ?? false) {
//         navigatorKey.currentState?.pop();
//       }
//     }
//   }
// }

// void _showAlertDialog(BuildContext context, String message) async {
//   String errorMessage = await Common.messageTable.getMessagesByCode('100');

//   PopUpWidgets.iosStylePopup(context, Constant.systemID, errorMessage);
// }

// void initNoInternetListener() async {
//   var connectionStatus = ConnectionStatusListener.getInstance();
//   await connectionStatus.initialize();
//   if (!connectionStatus.hasConnection) {
//     updateConnectivity(false, connectionStatus);
//   }
//   connectionStatus.connectionChange.listen((event) {
//     debugPrint("initNoInternetListener $event");
//     updateConnectivity(event, connectionStatus);
//   });
// }
