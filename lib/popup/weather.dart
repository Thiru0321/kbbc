// import 'dart:async';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/cupertino.dart';
// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:http/http.dart' as http;
// import '../app/constant/colors.dart';
// import '../app/constant/constant.dart';
// import '../app/presentation/home/view/home_page.dart';

// String weatherData = '--';
// String iconData = '';

// class WeatherScreen extends StatefulWidget {
//   const WeatherScreen({super.key});
//   static VoidCallback? updateWeatherData;

//   static Future<void> fetchWeatherData(
//       String latitude, String longitude) async {
//     HomePage.isActiveWeather();
//     const String weatherApiKey = '830bf0f4d538002cc4ee41b1b6fc1f50';
//     String url =
//         'http://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&units=metric&appid=$weatherApiKey';

//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final jsonResponse = json.decode(response.body);
//         weatherData = jsonResponse['main']['temp'].toStringAsFixed(0);
//         iconData = jsonResponse['weather'][0]['icon'];
//         updateWeatherData!.call();
//       } else {
//         throw Exception('Failed to load weather data');
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         debugPrint('Error fetching weather data: $e');
//       }
//     }
//   }

//   @override
//   _WeatherScreenState createState() => _WeatherScreenState();
// }

// class _WeatherScreenState extends State<WeatherScreen> {
//   Timer? _timer;

//   @override
//   void initState() {
//     super.initState();
//     _updateLocation();
//     WeatherScreen.updateWeatherData = () {
//       if (mounted) {
//         debugPrint('updateWeatherData callback triggered.');
//         updateData();
//         _updateLocation();
//       }
//     };
//     updateData();
//   }

//   Future<void> fetchWeather(String latitude, String longitude) async {
//     const String weatherApiKey = '830bf0f4d538002cc4ee41b1b6fc1f50';
//     String url =
//         'http://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&units=metric&appid=$weatherApiKey';

//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final jsonResponse = json.decode(response.body);
//         weatherData = jsonResponse['main']['temp'].toStringAsFixed(0);
//         iconData = jsonResponse['weather'][0]['icon'];
//       } else {
//         throw Exception('Failed to load weather data');
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         debugPrint('Error fetching weather data: $e');
//       }
//     }
//   }

//   void updateData() async {
//     LocationPermission statusLocation = await Geolocator.checkPermission();
//     if (statusLocation == LocationPermission.whileInUse ||
//         statusLocation == LocationPermission.always) {
//       Position position = await Geolocator.getCurrentPosition();
//       await fetchWeather(
//           position.latitude.toString(), position.longitude.toString());
//     } else {}
//   }

//   void _updateLocation() {
//     _timer = Timer.periodic(const Duration(minutes: 1), (timer) async {
//       if (!mounted) return;
//       try {
//         Position position = await Geolocator.getCurrentPosition();
//         LocationPermission statusLocation = await Geolocator.checkPermission();
//         if (statusLocation == LocationPermission.whileInUse ||
//             statusLocation == LocationPermission.always) {
//           await fetchWeather(
//               position.latitude.toString(), position.longitude.toString());
//         }
//       } catch (e) {
//         if (kDebugMode) {
//           debugPrint('Error in location listener: $e');
//         }
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Container(
//           margin: const EdgeInsets.only(right: 12),
//           decoration: BoxDecoration(
//             color: ThemeColors.white,
//             border: Border.all(
//               color: const Color.fromARGB(95, 255, 255, 255),
//               width: 2.0,
//             ),
//             borderRadius: const BorderRadius.all(Radius.circular(25)),
//           ),
//           height: 24.w,
//           width: 70.w,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CachedNetworkImage(
//                 fit: BoxFit.cover,
//                 height: 15.w,
//                 width: 15.w,
//                 progressIndicatorBuilder: (context, url, progress) {
//                   return SvgPicture.asset(
//                     'assets/images/icons/home/weather_sun.svg',
//                     height: 10.w,
//                     width: 10.w,
//                   );
//                 },
//                 imageUrl: 'http://openweathermap.org/img/w/$iconData.png',
//                 errorWidget: (context, url, error) => SvgPicture.asset(
//                   'assets/images/icons/home/weather_sun.svg',
//                   height: 10.w,
//                   width: 10.w,
//                 ),
//               ),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 3.w),
//                 child: Text(
//                   '$weatherData°C',
//                   textScaler: const TextScaler.linear(1.0),
//                   style: TextStyle(
//                       color: ThemeColors.primaryColor,
//                       fontFamily: Constant.fontFamily,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 10.sp),
//                 ),
//               ),
//               SvgPicture.asset(
//                 'assets/images/icons/home/weather_location_Icon.svg',
//                 height: 10.w,
//                 width: 10.w,
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
