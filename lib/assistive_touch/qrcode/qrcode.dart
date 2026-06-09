// import 'package:device_display_brightness/device_display_brightness.dart';
// // import 'package:firebase_analytics/firebase_analytics.dart';
// import 'package:flutter/material.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:sizer/sizer.dart';
// import '../../app/constant/asset_images.dart';
// import '../../app/constant/constant.dart';
// import '../../profilescreen/model.dart';

// // ignore: must_be_immutable
// class DemoPage extends StatefulWidget {
//   // ignore: prefer_typing_uninitialized_variables

//   const DemoPage({
//     super.key,
//   });

//   @override
//   State<DemoPage> createState() => _DemoPageState();
// }

// class _DemoPageState extends State<DemoPage> {
//   String? data;
//   // late FirebaseAnalytics analytics;

//   void setMessage(String message) {
//     setState(() {});
//   }

//   // Uint8List? createdCodeBytes;
//   MembershipDetails details = MembershipDetails();
//   ProfileItems item = ProfileItems();
//   // Future<void> _sendAnalyticsEvent() async {
//   //   await analytics.logEvent(
//   //     name: 'test_event',
//   //     parameters: <String, dynamic>{
//   //       'string': 'string',
//   //       'int': 42,
//   //       'long': 12345678910,
//   //       'double': 42.0,
//   //       'bool': true,
//   //     },
//   //   );
//   //   setMessage('logEvent succeeded');
//   // }

//   @override
//   void initState() {
//     super.initState();
//     // _sendAnalyticsEvent();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final height = MediaQuery.of(context).size.height;
//     // ignore: unused_local_variable
//     final width = MediaQuery.of(context).size.width;
//     // ignore: unused_local_variable
//     final heightforimg = MediaQuery.of(context).size.height * 0.75;
//     // ignore: unused_local_variable
//     final widthforimg = MediaQuery.of(context).size.width * 0.80;

//     return GestureDetector(
//       onTap: () {
//         safePop(context);
//         DeviceDisplayBrightness.resetBrightness();
//       },
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           // SizedBox(s
//           Stack(
//             children: [
//               Center(
//                 // ignore: sized_box_for_whitespace
//                 child: Container(
//                   // width: 740,
//                   height: 148.w,
//                   child: Image.asset(
//                     '${profileAssetImage}card.png',
//                     fit: BoxFit.fitHeight,
//                   ),
//                 ),
//               ),
//               // ignore: avoid_unnecessary_containers, sized_box_for_whitespace
//               Container(
//                 // color: Color.fromARGB(100, 0, 0, 0),
//                 height: 148.w,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       margin: EdgeInsets.only(top: 5.h),
//                       height: 18.h,
//                       // width: width / 6,
//                       // ignore: prefer_const_constructors
//                       color: Color.fromARGB(255, 255, 255, 255), //
//                       child: QrImageView(
//                         data: details.memberQr.toString(),
//                         // backgroundColor: Color.fromARGB(255, 255, 255, 255),
//                         // size: 300.0,\
//                       ),
//                     ),
//                     SizedBox(
//                       width: 14.w,
//                     ),
//                     Container(
//                       margin:
//                           EdgeInsets.only(right: 8.h, top: 5.h, bottom: 5.h),
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               RotatedBox(
//                                 quarterTurns: 7,
//                                 child: Text(
//                                   'Valid to:',
//                                   textScaler: const TextScaler.linear(1.0),
//                                   style: TextStyle(
//                                       fontFamily: Constant.fontFamily,
//                                       fontSize: height * 0.025,
//                                       color: const Color.fromARGB(255, 0, 0, 0),
//                                       fontWeight: FontWeight.bold,
//                                       decoration: TextDecoration.none),
//                                 ),
//                               ),
//                               const SizedBox(
//                                 width: 8,
//                               ),
//                               RotatedBox(
//                                 quarterTurns: 7,
//                                 child: Text(
//                                   details.memberValidDate
//                                       .toString()
//                                       .toUpperCase(),
//                                   textScaler: const TextScaler.linear(1.0),
//                                   style: TextStyle(
//                                       fontFamily: Constant.fontFamily,
//                                       fontSize: height * 0.025,
//                                       color: const Color.fromARGB(255, 0, 0, 0),
//                                       fontWeight: FontWeight.bold,
//                                       decoration: TextDecoration.none),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.end,
//                             children: [
//                               RotatedBox(
//                                 quarterTurns: 7,
//                                 child: Text(
//                                   details.memberName.toString().toUpperCase(),
//                                   textScaler: const TextScaler.linear(1.0),
//                                   style: TextStyle(
//                                       fontFamily: Constant.fontFamily,
//                                       fontSize: height * 0.025,
//                                       color: const Color.fromARGB(255, 0, 0, 0),
//                                       fontWeight: FontWeight.bold,
//                                       decoration: TextDecoration.none),
//                                 ),
//                               ),
//                               const SizedBox(
//                                 width: 8,
//                               ),
//                               RotatedBox(
//                                 quarterTurns: 7,
//                                 child: Text(
//                                   details.memberId.toString(),
//                                   textScaler: const TextScaler.linear(1.0),
//                                   style: TextStyle(
//                                       fontFamily: Constant.fontFamily,
//                                       fontSize: height * 0.025,
//                                       color: const Color.fromARGB(255, 0, 0, 0),
//                                       fontWeight: FontWeight.bold,
//                                       decoration: TextDecoration.none),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // ignore: unused_element
//   _size(var value) {
//     var setheight = MediaQuery.of(context).size.height * value;
//     return setheight;
//   }
// }

// dialogBuilder(
//   BuildContext context,
// ) async {
//   DeviceDisplayBrightness.setBrightness(1.0);
//   await showDialog(
//     context: context,
//     barrierColor: const Color.fromARGB(178, 0, 0, 0),
//     builder: (BuildContext context) {
//       // debugPrint(createdCodeBytes);
//       // ignore: missing_required_param
//       return const DemoPage();
//     },
//   ).then((value) {
//     DeviceDisplayBrightness.resetBrightness();
//   });
// }
