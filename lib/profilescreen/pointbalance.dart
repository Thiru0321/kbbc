import 'package:wtlc/app_imports.dart';
import 'package:wtlc/command_call.dart';
import 'package:wtlc/profilescreen/wallet.dart';
import '../app/constant/asset_images.dart';
import '../new_ui/theme/app_assets.dart';
import '../new_ui/theme/app_colors.dart';
import '../common/widget/svg_image.dart';
import '../custom-widget-tabs.widget.dart';
import 'model.dart';

class PointBalance extends StatefulWidget {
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
  final bool showTotalPoints;

  final String totalPointsText;
  final bool enablePoints;
  final bool enableWallet;

  /// A constructor.
  const PointBalance(
      {super.key,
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
      required this.showTotalPoints,
      required this.totalPointsText,
      required this.enablePoints,
      required this.enableWallet});

  @override
  // ignore: library_private_types_in_public_api
  _PointBalanceState createState() => _PointBalanceState();
}

class _PointBalanceState extends State<PointBalance>
    with SingleTickerProviderStateMixin {
  ProfileItems item = const ProfileItems();
  late AnimationController controller;
  late Animation<double> rotateAnimation;

  // ignore: prefer_typing_uninitialized_variables
  var pointBalance;

  // ignore: prefer_typing_uninitialized_variables
  var pointData;

  // String value = '';
  var walletB64 = '';
  List<dynamic> _quickdata = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // value = widget.title;
    controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    rotateAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(controller);
  }

  //     String subSys = res.map((e) => e.patronWalletTypesData).join();
  //     var actionDecode = Common.decodeBase64String(subSys);

  Future<void> readJsonWithMasterData() async {
    setState(() {
      walletB64 = '';
    });

    try {
      // ALWAYS fetch fresh data from 725 command first (live data from server)
      debugPrint('🔍 Fetching 725 function data...');
      List<Map<String, dynamic>> function725Data =
          await _fetch725FunctionData();
      debugPrint('✅ Got ${function725Data.length} items from 725');

      if (function725Data.isNotEmpty) {
        // We have fresh data from API, use it
        await _initializeWalletData();

        // Get master data only for supplementary info (like URLs)
        var res = await Common.deviceConfigTable.getDeviceConfigData();
        String? subSys = res.map((e) => e.patronWalletTypesData).join();
        List<Map<String, dynamic>> masterData = [];

        if (subSys.isNotEmpty) {
          var actionDecode = Common.decodeBase64String(subSys);
          if (actionDecode.isNotEmpty) {
            debugPrint('🔍 Decoding master data...');
            masterData = _decodeMasterData(actionDecode);
            debugPrint('✅ Got ${masterData.length} items from master');
          }
        }

        // Merge: prioritize 725 data for balances, use master for URLs
        String blobUrl = await Common.deviceConfigTable.getStoragePath();
        debugPrint('🔍 Merging function and master data...');
        final mergedData =
            _mergeFunctionWithMasterData(function725Data, masterData, blobUrl);
        debugPrint('✅ Merged data has ${mergedData.length} items');

        setState(() {
          _quickdata = mergedData;
        });
      } else {
        debugPrint('⚠️ No 725 data, using master data fallback...');
        // Fallback: No API data, try master data from DB
        var res = await Common.deviceConfigTable.getDeviceConfigData();
        String? subSys = res.map((e) => e.patronWalletTypesData).join();

        if (subSys.isNotEmpty) {
          var actionDecode = Common.decodeBase64String(subSys);
          if (actionDecode.isNotEmpty) {
            List<Map<String, dynamic>> masterData =
                _decodeMasterData(actionDecode);
            String blobUrl = await Common.deviceConfigTable.getStoragePath();

            // Use master data with URLs
            debugPrint('🔍 Formatting master data...');
            final dataWithUrls = masterData.map((item) {
              debugPrint(
                  'Processing item: ID=${item['ID']}, Cap=${item['Cap']}, Bal=${item['Bal']} (type: ${item['Bal'].runtimeType})');
              return {
                "ID": item['ID'],
                "Cap": item['Cap'],
                "URL": "$blobUrl${Constant.systemID}/${item['URL']}",
                "Bal": _formatBalance(item['Bal']),
              };
            }).toList();

            setState(() {
              _quickdata = dataWithUrls;
            });
          }
        }
        await getPointBalanceData();
      }
    } catch (e, stackTrace) {
      if (kDebugMode) {
        debugPrint("❌ Error in readJsonWithMasterData: $e");
        debugPrint("Stack trace: $stackTrace");
      }
    }
  }

  Future<void> _initializeWalletData() async {
    try {
      await getPointBalanceData();
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error initializing wallet data: $e");
      }
    }
  }

  List<Map<String, dynamic>> _decodeMasterData(String actionDecode) {
    try {
      Map<String, dynamic> walletData = jsonDecode(actionDecode);
      return (walletData['PatronWalletTypes'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error decoding master data: $e");
      }
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _fetch725FunctionData() async {
    List<Map<String, dynamic>> data = [];
    if (await RXCommon.isInternetConnected()) {
      var responseData = await CommandCall.get725requestdata();
      if (responseData["errorCode"] == '0') {
        walletB64 = responseData['responseData'];
        if (walletB64.isNotEmpty) {
          data = _decode725FunctionData(walletB64);
        }
      }
    }
    return data;
  }

  List<Map<String, dynamic>> _decode725FunctionData(String walletB64) {
    try {
      var walletJson = utf8.decode(base64.decode(walletB64));
      Map<String, dynamic> walletData = jsonDecode(walletJson);
      String patronWalletTypeB64 =
          walletData['PatronAdditionData']['PatronWalletTypesB64'];
      var decoded = utf8.decode(base64.decode(patronWalletTypeB64));
      return (jsonDecode(decoded) as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          [];
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error decoding wallet data: $e");
      }
      return [];
    }
  }

  Future<void> getPointBalanceData() async {
    try {
      var res = await Common.userInfoTable.getUserInfoData();
      if (res.isNotEmpty) {
        pointBalance = await RXP2AppSpecific.getPointBalanceData(
            res.last.points.toString());
        pointData = pointBalance;
      } else {
        setState(() {
          pointBalance = '';
        });
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error fetching point balance data: $e");
      }
    }
  }

  List<Map<String, dynamic>> _mergeMasterAndFunctionData(
      List<Map<String, dynamic>> masterData,
      List<Map<String, dynamic>> functionData,
      String blobUrl) {
    Map<String, Map<String, dynamic>> functionDataMap = {
      for (var item in functionData)
        item['ID'].toString(): item // Convert ID to String for map key
    };

    return masterData.map((masterItem) {
      final id = masterItem['ID'].toString(); // Convert ID to String for lookup
      final functionItem = functionDataMap[id] ?? {};
      return {
        "ID": masterItem['ID'] ?? functionItem['ID'],
        "Cap": masterItem['Cap'] ?? functionItem['Cap'],
        "URL": "$blobUrl${Constant.systemID}/${masterItem['URL']}",
        // Prioritize fresh function data (725 command) over stale master data
        "Bal": _formatBalance(functionItem['Bal'] ?? masterItem['Bal']),
      };
    }).toList();
  }

  /// Merge function (API) data with master data
  /// PRIORITIZES function data (fresh from server) over master data (DB)
  /// Master data only provides URLs and fallback values
  List<Map<String, dynamic>> _mergeFunctionWithMasterData(
      List<Map<String, dynamic>> functionData,
      List<Map<String, dynamic>> masterData,
      String blobUrl) {
    Map<String, Map<String, dynamic>> masterDataMap = {
      for (var item in masterData)
        item['ID'].toString(): item // Convert ID to String for map key
    };

    return functionData.map((functionItem) {
      final id =
          functionItem['ID'].toString(); // Convert ID to String for lookup
      final masterItem = masterDataMap[id] ?? {};
      return {
        "ID": functionItem['ID'] ?? masterItem['ID'],
        "Cap": functionItem['Cap'] ?? masterItem['Cap'],
        // Use master URL if available, otherwise try to construct from function data
        "URL": masterItem['URL'] != null
            ? "$blobUrl${Constant.systemID}/${masterItem['URL']}"
            : "",
        // ALWAYS use fresh function data balance
        "Bal": _formatBalance(functionItem['Bal'] ?? masterItem['Bal']),
      };
    }).toList();
  }

  String _formatBalance(dynamic balance) {
    final formatter = NumberFormat("#,##0.##");
    // Handle both String and int/double types from backend
    double doubleValue = 0.0;
    if (balance is String) {
      doubleValue = double.tryParse(balance) ?? 0.0;
    } else if (balance is num) {
      doubleValue = balance.toDouble();
    }
    return formatter.format(doubleValue);
  }

  Future<void> _fetchDataFrom725Command() async {
    try {
      if (await RXCommon.isInternetConnected()) {
        var responseData = await CommandCall.get725requestdata();

        if (responseData["errorCode"] == '0') {
          walletB64 = responseData['responseData'];
          if (walletB64.isNotEmpty) {
            var walletJson = utf8.decode(base64.decode(walletB64));
            await _handleWalletData(walletJson);
          } else {
            _setQuickData([]);
            await getPointBalanceData();
          }
        } else {
          _handleError(responseData["errorCode"]);
        }
      } else {
        _handleError('100');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error fetching data from 725 command: $e");
      }
      _setQuickData([]);
    }
  }

  Future<void> _handleWalletData(String walletJson) async {
    try {
      Map<String, dynamic> walletData = jsonDecode(walletJson);
      String patronWalletTypeB64 =
          walletData['PatronAdditionData']['PatronWalletTypesB64'];
      var decoded = utf8.decode(base64.decode(patronWalletTypeB64));
      final data = jsonDecode(decoded);
      _setQuickData(data);
      // Also fetch point balance data
      await getPointBalanceData();
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error decoding wallet data: $e");
      }
      _setQuickData([]);
    }
  }

  void _setQuickData(dynamic data) {
    setState(() {
      _quickdata = data ?? [];
    });
  }

  Future<void> _handleError(String errorCode) async {
    var message = await RXCommon.isInternetConnected() ? errorCode : '100';
    var errorMessage = await Common.messageTable.getMessagesByCode(message);

    final systemName = await RXP2AppSpecific.getSystemName();
    if (!mounted) return; // allowed
    PopUpWidgets.iosStylePopup(
      context,
      systemName,
      errorMessage,
    );

    setState(() {
      isExpandPatronWallet = true;
    });
  }

  Future<void> _refreshList() async {
    setState(() {
      pointData = null;
    });
    var response = await CommandCall.get720requestdata();
    final systemName = await RXP2AppSpecific.getSystemName();
    if (response["errorCode"] == '0') {
      pointBalance =
          await RXP2AppSpecific.getPointBalanceData(response['responseData']);
      setState(() {
        pointData = pointBalance;
      });
    } else {
      var message =
          await RXCommon.isInternetConnected() ? response['errorCode'] : '100';

      var errorMessage = await Common.messageTable.getMessagesByCode(message);

      if (isExpandPointBalance == false) {
        setState(() {
          isExpandPointBalance = !isExpandPointBalance;
        });
        if (!mounted) return;

        PopUpWidgets.iosStylePopup(
          context,
          systemName,
          errorMessage,
        );
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool scrollable = widget.scrollable ?? false;
    return InkWell(
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      onTap: () async {
        String errorMessage =
            await Common.messageTable.getMessagesByCode('100');
        final systemName = await RXP2AppSpecific.getSystemName();
        if (await RXCommon.isInternetConnected() == false) {
          if (!context.mounted) return;
          await PopUpWidgets.iosStylePopup(context, systemName, errorMessage);
        } else {
          // Toggle expand/collapse directly without PIN verification
          if (isExpandPointBalance) {
            // Expanding - load data
            setState(() {
              isExpandPointBalance = false;
              pointData = null; // Reset to show loading indicator
            });

            if (widget.enableWallet) {
              await readJsonWithMasterData();
            } else {
              await _refreshList();
            }
          } else {
            // Collapsing
            setState(() {
              isExpandPointBalance = true;
            });
          }
        }
      },
      child: AnimatedSize(
        duration: widget.duration ?? const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              !isExpandPointBalance
                  ? BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 8.0,
                      offset: const Offset(0, 2),
                    )
                  : const BoxShadow(
                      color: Color.fromARGB(0, 0, 0, 0),
                      blurRadius: 0.0,
                    ),
            ],
            // Both states: white background with golden border
            color: ThemeColors.white,
            border: Border.all(
              color: AppColors.primary,
              width: isExpandPointBalance ? 1.5 : 2,
            ),
            borderRadius: BorderRadius.all(
              Radius.circular(widget.borderRadius ?? 12.w),
            ),
          ),
          child: isExpandPointBalance
              // COLLAPSED STATE - Simple row with icon, title, chevron
              ? Container(
                  height: widget.closedHeight ?? 56,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      svgPicture(
                        assetPath: ProfileImage.walletIcon,
                        color: AppColors.primary,
                        height: 22.w,
                        width: 22.w,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          widget.title.isNotEmpty
                              ? widget.title
                              : 'My Wallet Balance',
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize: 14.sp,
                            color: const Color(0xFF1A1A2E),
                            fontVariations: const [FontVariation('wght', 600)],
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primary,
                        size: 24.w,
                      ),
                    ],
                  ),
                )
              // EXPANDED STATE
              : scrollable
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header row with icon, title, and up chevron - TAP TO COLLAPSE
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              isExpandPointBalance = true;
                            });
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 14.w, vertical: 10.w),
                            child: Row(
                              children: [
                                svgPicture(
                                  assetPath: ProfileImage.walletIcon,
                                  color: AppColors.primary,
                                  height: 22.w,
                                  width: 22.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    widget.title.isNotEmpty
                                        ? widget.title
                                        : 'My Wallet Balance',
                                    style: TextStyle(
                                      fontFamily: Constant.fontFamily,
                                      fontSize: 14.sp,
                                      color: const Color(0xFF1A1A2E),
                                      fontVariations: const [
                                        FontVariation('wght', 600)
                                      ],
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_up,
                                  color: AppColors.primary,
                                  size: 24.w,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Dashed divider with golden color
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: CustomPaint(
                            size: Size(double.infinity, 1),
                            painter: DashedLinePainter(
                                color:
                                    AppColors.primary.withValues(alpha: 0.5)),
                          ),
                        ),

                        SizedBox(height: 8.h),

                        // Available Points row
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: svgPicture(
                                  assetPath: AppAssets.iconPointBalance,
                                  color: AppColors.primary,
                                  height: 14.w,
                                  width: 14.w,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Available Points: ',
                                style: TextStyle(
                                  fontFamily: Constant.fontFamily,
                                  fontSize: 13.sp,
                                  color: const Color(0xFF1A1A2E),
                                  fontVariations: const [
                                    FontVariation('wght', 500)
                                  ],
                                ),
                              ),
                              Text(
                                pointBalance ?? '0',
                                style: TextStyle(
                                  fontFamily: Constant.fontFamily,
                                  fontSize: 15.sp,
                                  color: const Color(0xFF1A1A2E),
                                  fontVariations: const [
                                    FontVariation('wght', 700)
                                  ],
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () async {
                                  if (await RXCommon.isInternetConnected()) {
                                    controller.repeat();
                                    if (widget.enableWallet) {
                                      await readJsonWithMasterData();
                                    } else {
                                      await _refreshList();
                                    }
                                    controller.stop();
                                    controller.reset();
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.all(5.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: AnimatedBuilder(
                                    animation: rotateAnimation,
                                    builder: (context, child) {
                                      return Transform.rotate(
                                        angle:
                                            rotateAnimation.value * 2 * 3.14159,
                                        child: Icon(
                                          Icons.refresh,
                                          color: AppColors.primary,
                                          size: 16.w,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Description text
                        Padding(
                          padding: EdgeInsets.only(left: 16.w, top: 4.h),
                          child: Text(
                            'Your total wallet points is shown here',
                            style: TextStyle(
                              fontFamily: Constant.fontFamily,
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                              fontVariations: const [
                                FontVariation('wght', 400)
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 12.h),

                        // Wallet cards
                        if (pointData != null && pointData != '')
                          Visibility(
                            visible: widget.enableWallet,
                            child: Wallet(data: _quickdata),
                          )
                        else
                          SizedBox(
                            height: 80.w,
                            child: Center(
                              child: CircularProgressIndicator(
                                backgroundColor: Colors.grey.shade300,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    ThemeColors.secondaryColor),
                              ),
                            ),
                          ),
                      ],
                    )
                  : Column(
                      children: [
                        /// Creating a row with two widgets. The first widget is the title widget and the
                        /// second widget is the trailing widget. If the trailing widget is null, then it will
                        /// show an arrow icon.
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            widget.title1,
                          ],
                        ),

                        /// Used to add some space between the title and the content.
                        isExpandPointBalance
                            ? const SizedBox()
                            : const SizedBox(height: 20),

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
                          secondChild: const Text(
                            '',
                            textScaler: TextScaler.linear(1.0),
                            style: TextStyle(
                              fontFamily: Constant.fontFamily,
                              fontSize: 0,
                            ),
                          ),
                          crossFadeState: isExpandPointBalance
                              ? CrossFadeState.showFirst
                              : CrossFadeState.showSecond,

                          /// Used to set the duration of the animation.
                          duration: widget.duration ??
                              const Duration(milliseconds: 1200),
                          reverseDuration: Duration.zero,

                          /// Used to set the curve of the animation.
                          sizeCurve: Curves.fastLinearToSlowEaseIn,
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}

class AnimatedSync extends AnimatedWidget {
  final VoidCallback callback;

  const AnimatedSync({
    super.key,
    required Animation<double> animation,
    required this.callback,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final Animation<double> animation = listenable as Animation<double>;
    return RotationTransition(
      turns: animation,
      child: GestureDetector(
        onTap: callback,
        child: svgPicture(
          assetPath: InboxImages.notificationRefresh,
          height: 27,
          width: 27,
          color: ThemeColors.black,
        ),
      ),
    );
  }
}

/// Custom painter for dashed line
class DashedLinePainter extends CustomPainter {
  final Color color;

  DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
