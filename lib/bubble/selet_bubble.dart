import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wtlc/app_imports.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wtlc/command_call.dart';
import 'package:shimmer/shimmer.dart';
import '../app/constant/deviceappfeatures.dart';
import '../custom-widget-tabs.widget.dart';
import '../new_ui/theme/app_typography.dart';
import '../new_ui/theme/theme_service.dart';

class BubblePage extends StatefulWidget {
  final bool profile;
  final bool interest;
  final bool showCloseButton;

  const BubblePage(
      {super.key,
      this.profile = false,
      this.interest = false,
      this.showCloseButton = true});

  @override
  // ignore: library_private_types_in_public_api
  _BubblePageState createState() => _BubblePageState();
}

class _BubblePageState extends State<BubblePage> {
  List<int> selectedIndexes = [];
  List<BubbleModel> bubbles = [];
  int? selectedCardIndex; // For blue border selection

  bool isNavigating = false;
  bool isLoading = false;
  String? storagePath = '';

  // late bool _hideNavBar;
  String isLogIn = '';

  void toggleSelection(int index) {
    setState(() {
      bubbles[index].isSelected = !bubbles[index].isSelected;
      if (bubbles[index].isSelected) {
        selectedIndexes.add(index);
      } else {
        selectedIndexes.remove(index);
      }
      // Update selected card index for blue border
      selectedCardIndex = bubbles[index].isSelected ? index : null;
    });
  }

  void toggleFavorite(int index) {
    setState(() {
      // Toggle favorite state (separate from selection)
      // For now, we'll use isSelected as favorite indicator
      bubbles[index].isSelected = !bubbles[index].isSelected;
      if (bubbles[index].isSelected) {
        if (!selectedIndexes.contains(index)) {
          selectedIndexes.add(index);
        }
      } else {
        selectedIndexes.remove(index);
      }
    });
  }

  /// Maps category name (cap) to local icon asset path
  /// Returns null if no matching icon is found (will fallback to network image)
  String? _getCategoryIconAsset(String categoryName) {
    // Normalize the category name for matching
    final normalized = categoryName.toLowerCase().trim();

    // Map category names to icon assets
    final iconMap = {
      'sports': 'assets/new_ui/icons/categories/Sports.svg',
      'dining': 'assets/new_ui/icons/categories/Dining.svg',
      'bar': 'assets/new_ui/icons/categories/Bar.svg',
      'event': 'assets/new_ui/icons/categories/Events.svg',
      'events': 'assets/new_ui/icons/categories/Events.svg',
      'poker': 'assets/new_ui/icons/categories/Poker.svg',
      // Add more mappings as needed
      'food':
          'assets/new_ui/icons/categories/Dining.svg', // Food maps to Dining icon
      'drink':
          'assets/new_ui/icons/categories/Bar.svg', // Drink maps to Bar icon
      'game':
          'assets/new_ui/icons/categories/Poker.svg', // Game maps to Poker icon
      'play':
          'assets/new_ui/icons/categories/Sports.svg', // Play maps to Sports icon
    };

    return iconMap[normalized];
  }

  void saveBooleanToPrefs(String key, bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  void isToShowInterestPage() {
    if (widget.profile) {
      saveBooleanToPrefs("interestPage", true);
    } else {
      saveBooleanToPrefs("interestPage", false);
    }
  }

  @override
  void initState() {
    super.initState();
    GlobalController.isBubblePage = true;
    _getRecords().then((_) {
      retrieveSelectedIndexes();
    });
    isToShowInterestPage();
  }

  @override
  void dispose() {
    // _saveSelectedIndexes(selectedIndexes);
    GlobalController.isBubblePage = false;
    super.dispose();
  }

  // final BeaconScanner beaconScanner = BeaconScanner.instance;

  Future<void> _getRecords() async {
    var res = await Common.deviceConfigTable.getDeviceConfigData();
    storagePath = await Common.deviceConfigTable.getStoragePath() == ''
        ? Constant.storageRootPath
        : await Common.deviceConfigTable.getStoragePath() + Constant.systemID;
    if (res.isNotEmpty) {
      setState(() {
        var tagsJsonB64 = jsonDecode(
            Common.decodeBase64String(res[0].tagsJsonB64.toString()));
        debugPrint(tagsJsonB64[0]["Tags"].toString());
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

  Future<bool> _saveSelectedIndexes(List<int> selectedIndexes) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      if (kDebugMode) {
        debugPrint(selectedIndexes.toString());
      }
      List<String> stringIndexes =
          selectedIndexes.map((index) => index.toString()).toList();

      // Print the selected Cap and TagID before saving the indexes
      if (await Common.userInfoTable.isRegistered()) {
        List selectedBubbles = selectedIndexes
            .where((index) => index >= 0 && index < bubbles.length)
            .map((index) => bubbles[index])
            .toList();

        List<Map<String, dynamic>> interestList = selectedBubbles
            .map((b) => {
                  "TagID": b.tagID.toString(),
                  "Cap": b.cap,
                })
            .toList();

        Map<String, dynamic> jsonData = {
          "patronTags": {
            "Interest": interestList,
          }
        };

        CommandCall cmd = CommandCall();
        await cmd.get727cmd(jsonData);
        final bool isGiftshopEnabled =
            await RXP2AppSpecific.isAppFeatureEnabled(
                DeviceAppFeatures.DAF_RXGIFTSHOP);

        final bool quickviewData = await RXP2AppSpecific.isAppFeatureEnabled(
            DeviceAppFeatures.DAF_PROFILEQUICKVIEWS);
        final bool isInterestEnabled =
            await RXP2AppSpecific.isAppFeatureEnabled(
                DeviceAppFeatures.DAF_RXINTEREST);

        // Fetch Giftshop items
        if (isGiftshopEnabled) {
          final giftshopData = await Common.itemCompTable
              .getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_GIFTSHOP));

          if (giftshopData.isEmpty && mounted) {
            BlocProvider.of<ItemBloc>(context).add(
              ItemFetched(ITEM_GIFTSHOP, await cmd.getItemRequestData()),
            );
          }
        }

        // Fetch Interest items
        if (isInterestEnabled) {
          final interestData = await Common.itemCompTable
              .getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_INTERESTS));

          if (interestData.isEmpty && mounted) {
            BlocProvider.of<ItemBloc>(context).add(
              ItemFetched(
                ITEM_INTERESTS,
                await cmd.getItemRequestData(),
                status: ItemStatus.initial.toString(),
              ),
            );
          }
        }
        if (quickviewData) {
          final interestData = await Common.itemCompTable
              .getItemCompDataforItemType(
                  Constant.systemID, Item.getItemText(ITEM_QUICKVIEWS));

          if (interestData.isEmpty && mounted) {
            BlocProvider.of<ItemBloc>(context).add(
              ItemFetched(
                ITEM_QUICKVIEWS,
                await cmd.getItemRequestData(),
                status: ItemStatus.initial.toString(),
              ),
            );
          }
        }
        await prefs.setBool('selectFavourites', true);
        return true;
      } else {
        await prefs.setStringList('selectedIndexes', stringIndexes);

        await prefs.setBool('selectFavourites', true);
        if (kDebugMode) {
          debugPrint('Selected indexes saved successfully');
        }
        return true;
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Error saving selected indexes: $error');
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    RXP2AppSpecific.browserViewInnerContext = null;
    RXP2AppSpecific.browserViewContext = null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: isLoading
          ? const LoadingScreen() // Show loading screen when isLoading is true
          : PopScope(
              canPop: false,
              child: BaseScaffold(
                resizeToAvoidBottomInset: false,
                backgroundColor: AppColors.background,
                appBar: AppBar(
                  toolbarHeight: 80,
                  shadowColor: Colors.transparent,
                  backgroundColor: AppColors.background,
                  surfaceTintColor: Colors.transparent,
                  centerTitle: true,
                  automaticallyImplyLeading: false,
                  title: Text(
                    'Tell Us What You Enjoy',
                    textScaler: const TextScaler.linear(1.0),
                    style: AppTypography.headlineLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: widget.showCloseButton
                      ? [
                          Padding(
                            padding: EdgeInsets.only(right: 16.w),
                            child: IconButton(
                              icon: Icon(Icons.close,
                                  color: AppColors.textPrimary),
                              onPressed: () {
                                safePop(context);
                              },
                            ),
                          ),
                        ]
                      : null,
                ),
                body: Container(
                  color: AppColors.background,
                  child: Column(
                    children: [
                      Expanded(
                        child: bubbles.isNotEmpty
                            ? Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: GridView.builder(
                                  padding: EdgeInsets.symmetric(vertical: 16.h),
                                  itemCount: bubbles.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 12.w,
                                    mainAxisSpacing: 12.h,
                                    childAspectRatio:
                                        1.05, // Adjusted to provide more height for smaller screens
                                  ),
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    final isSelected =
                                        selectedCardIndex == index;
                                    final isFavorite =
                                        bubbles[index].isSelected;
                                    return GestureDetector(
                                      onTap: () => toggleSelection(index),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: AppColors
                                              .secondaryGradient, // Use dark blue gradient
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: isSelected
                                              ? Border.all(
                                                  color: AppColors.primary,
                                                  width: 1,
                                                )
                                              : null,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.cardShadow,
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Stack(
                                          children: [
                                            // Content
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 12.h,
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                mainAxisSize: MainAxisSize.max,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  // Icon - centered
                                                  SizedBox(
                                                    height: 48.h,
                                                    child: Center(
                                                      child: _buildCategoryIcon(
                                                        bubbles[index].cap,
                                                        bubbles[index].imgURL,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(height: 10.h),
                                                  // Text - use textOnPrimary (white) for dark gradient, 2 lines
                                                  Expanded(
                                                    child: Text(
                                                      bubbles[index].cap,
                                                      textScaler:
                                                          const TextScaler
                                                              .linear(1.0),
                                                      style: AppTypography
                                                          .sectionTitle
                                                          .copyWith(
                                                        fontSize: 13.sp,
                                                        height: 1.2,
                                                        color: AppColors
                                                            .textOnPrimary, // White text on dark background
                                                      ),
                                                      textAlign:
                                                          TextAlign.center,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // Heart icon (top right) - animate when selected
                                            Positioned(
                                              top: 8.h,
                                              right: 8.w,
                                              child: GestureDetector(
                                                onTap: () =>
                                                    toggleFavorite(index),
                                                child: isFavorite
                                                    ? TweenAnimationBuilder<
                                                        double>(
                                                        tween: Tween(
                                                            begin: 0.6,
                                                            end: 1.0),
                                                        duration:
                                                            const Duration(
                                                                milliseconds:
                                                                    400),
                                                        curve:
                                                            Curves.elasticOut,
                                                        builder: (context,
                                                            value, _) {
                                                          return Transform
                                                              .scale(
                                                            scale: value,
                                                            child: Icon(
                                                              Icons.favorite,
                                                              color: AppColors
                                                                  .navBarIconActive,
                                                              size: 18.sp,
                                                            ),
                                                          );
                                                        },
                                                      )
                                                    : Icon(
                                                        Icons.favorite_border,
                                                        color: AppColors
                                                            .textOnPrimary
                                                            .withValues(
                                                                alpha: 0.6),
                                                        size: 18.sp,
                                                      ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : _buildPlaceholder(),
                      ),
                      // Update button at bottom - moved up 20px
                      Padding(
                        padding: EdgeInsets.only(
                            left: 16.w, right: 16.w, bottom: 16.w),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48.h, // Standard medium button height
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppColors.primary, // Primary/Gold color
                              foregroundColor: AppColors.textOnPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    10), // Standard button radius
                              ),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              // final String loginStatus = await Common
                              //     .userInfoTable
                              //     .getLoggedInStatus();
                              // final bool isLoggedIn =
                              //     await Common.userInfoTable.isRegistered() &&
                              //         loginStatus == '1';

                              // if (!isLoggedIn) {
                              //   if (!context.mounted) return;
                              //   redirectToRegisterPage(context);
                              //   return;
                              // }
                              if (await RXCommon.isInternetConnected() ==
                                  false) {
                                RXP2AppSpecific.browserViewInnerContext = null;
                                RXP2AppSpecific.browserViewContext = null;
                                String errorMessage = await Common.messageTable
                                    .getMessagesByCode('100');

                                if (!context.mounted) return;
                                PopUpWidgets.iosStylePopup(
                                    context,
                                    await RXP2AppSpecific.getSystemName(),
                                    errorMessage);
                              } else {
                                if (selectedIndexes.isEmpty) {
                                  if (!context.mounted) return;
                                  PopUpWidgets.iosStylePopup(
                                      context,
                                      await RXP2AppSpecific.getSystemName(),
                                      'Please Select Your Favourites');
                                } else {
                                  if (!context.mounted) return;
                                  final rootNav = Navigator.of(context,
                                      rootNavigator: true);
                                  openLoadingDialog(context);
                                  GlobalController.isBubblePage = false;
                                  try {
                                    await _saveSelectedIndexes(selectedIndexes);
                                  } finally {
                                    // Always close loading dialog so it never stays on screen
                                    if (rootNav.context.mounted) {
                                      rootNav.pop();
                                    }
                                  }

                                  if (!context.mounted) return;
                                  // Close the bubble screen (second pop) so it doesn't stay visible
                                  if (rootNav.canPop()) {
                                    rootNav.pop();
                                  }
                                  saveBooleanToPrefs("interestPage", false);

                                  // Use root navigator context for navigation (bubble may be disposed)
                                  final ctx = rootNav.context;
                                  if (widget.profile) {
                                    if (!isNavigating) {
                                      isNavigating = true;
                                      if (!ctx.mounted) return;
                                      GlobalController.isBubblePage = false;
                                      GlobalController
                                          .uiMsgStackStreamListener = true;

                                      if (!widget.interest) {
                                        bool isLogged = await Common
                                            .userInfoTable
                                            .isRegistered();
                                        if (!isLogged) {
                                          if (!ctx.mounted) return;
                                          Navigator.of(ctx).popUntil(
                                              (route) => route.isFirst);
                                          if (!ctx.mounted) return;
                                          await redirectToRegisterPage(ctx);
                                          CustomWidgetExample.updateIndex(0);
                                          CustomWidgetExample
                                              .onBubbleUpdateComplete
                                              ?.call();
                                        } else {
                                          if (!ctx.mounted) return;
                                          if (Navigator.of(context).canPop()) {
                                            Navigator.of(context).popUntil(
                                                (route) => route.isFirst);
                                          }
                                          CustomWidgetExample.updateIndex(1);
                                          await AuthService.checkAuth();
                                          var res = await Common.userInfoTable
                                              .getUserInfoData();
                                          SharedPreferences prefs =
                                              await SharedPreferences
                                                  .getInstance();
                                          if (res.isNotEmpty) {
                                            await prefs.setString('memberID',
                                                res.first.memberID.toString());
                                            await prefs.setString('AccountID',
                                                res.first.accountID.toString());
                                            await prefs.setString('memberDOB',
                                                res.first.dob.toString());
                                          }
                                          // redirectToRegisterPage(context);
                                          // PersistentNavBarNavigator.pushNewScreen(
                                          //   ctx,
                                          //   screen: CustomWidgetExample(
                                          //     menuScreenContext: ctx,
                                          //     initIndex: 1,
                                          //   ),
                                          //   withNavBar: false,
                                          //   pageTransitionAnimation:
                                          //       PageTransitionAnimation
                                          //           .slideRight,
                                          // ).then((_) {
                                          //   Future.delayed(
                                          //       const Duration(seconds: 1), () {
                                          //     isNavigating = false;
                                          //   });
                                          // });

                                          if (!ctx.mounted) return;
                                          GlobalController
                                                  .uiMsgStackStreamListener =
                                              false; // Reset to false
                                          // Force re-process pending popups
                                          CustomWidgetExample.isDialogOpen =
                                              false;
                                          await permissions(ctx);
                                          CustomWidgetExample
                                              .onBubbleUpdateComplete
                                              ?.call();
                                        }
                                      } else {
                                        GlobalController.isBubblePage = false;
                                        Navigator.of(ctx, rootNavigator: true)
                                            .pop();
                                      }
                                      RXP2AppSpecific.profileupdate =
                                          'profilepage';
                                    } else {
                                      safePop(ctx, rootNavigator: true);
                                    }
                                  } else {
                                    GlobalController.isBubblePage = false;
                                    safePop(ctx);
                                    CustomWidgetExample.updateIndex(0);
                                    CustomWidgetExample.onBubbleUpdateComplete
                                        ?.call();
                                  }
                                }
                              }
                            },
                            child: Text(
                              "Update",
                              textScaler: const TextScaler.linear(1.0),
                              style: AppTypography.button.copyWith(
                                color: AppColors.textOnPrimary,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// Builds the icon widget, preferring local assets over network images
  Widget _buildCategoryIcon(String categoryName, String networkImageUrl) {
    final localAssetPath = _getCategoryIconAsset(categoryName);

    if (localAssetPath != null) {
      // Use local asset icon - white color for dark gradient background
      return SvgPicture.asset(
        localAssetPath,
        colorFilter: ColorFilter.mode(
          AppColors.textOnPrimary, // White for dark background
          BlendMode.srcIn,
        ),
        height: 48.h,
        width: 48.w,
        fit: BoxFit.contain,
        placeholderBuilder: (BuildContext context) => _buildThemeLogoFallback(),
      );
    } else if (networkImageUrl.isNotEmpty && networkImageUrl != 'null') {
      // Try network image if URL is valid - white color for dark gradient background
      return SvgPicture.network(
        '$storagePath/$networkImageUrl',
        colorFilter: ColorFilter.mode(
          AppColors.textOnPrimary, // White for dark background
          BlendMode.srcIn,
        ),
        height: 48.h,
        width: 48.w,
        fit: BoxFit.contain,
        placeholderBuilder: (BuildContext context) => _buildThemeLogoFallback(),
      );
    } else {
      // No local asset and no valid network URL - show theme logo
      return _buildThemeLogoFallback();
    }
  }

  /// Builds the theme logo as fallback icon - uses mastheadLogoPath (white logo)
  Widget _buildThemeLogoFallback() {
    // Use mastheadLogoPath for white logo on dark background
    final logoPath = ThemeService.isInitialized
        ? ThemeService.current.mastheadLogoPath
        : null;

    if (logoPath != null && logoPath.isNotEmpty) {
      if (logoPath.toLowerCase().endsWith('.svg')) {
        return SvgPicture.asset(
          logoPath,
          height: 48.h,
          width: 48.w,
          fit: BoxFit.contain,
        );
      } else {
        return Image.asset(
          logoPath,
          height: 48.h,
          width: 48.w,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _buildDefaultIcon(),
        );
      }
    }

    return _buildDefaultIcon();
  }

  /// Builds a simple default icon when no logo available - white for dark background
  Widget _buildDefaultIcon() {
    return Container(
      height: 48.h,
      width: 48.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.textOnPrimary
            .withValues(alpha: 0.2), // White with transparency
      ),
      child: Icon(
        Icons.star_outline_rounded,
        size: 28.h,
        color: AppColors.textOnPrimary, // White icon
      ),
    );
  }

  Widget _buildPlaceholder() {
    // Light shimmer style matching My Wallet
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: GridView.builder(
        itemCount: 6,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 0.85,
        ),
        itemBuilder: (BuildContext context, int index) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Shimmer.fromColors(
              baseColor: AppColors.surfaceVariant,
              highlightColor: AppColors.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image placeholder
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  // Text placeholder
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class BubbleModel {
  String imgURL;
  String cap;
  String tagID;
  bool isSelected;

  BubbleModel({
    required this.imgURL,
    required this.cap,
    required this.tagID,
    this.isSelected = false,
  });

  factory BubbleModel.fromJson(Map<String, dynamic> json) {
    return BubbleModel(
      imgURL: json['imgURL'] as String,
      cap: json['cap'] as String,
      tagID: json['tagID'] as String,
      isSelected: json['isSelected'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imgURL': imgURL,
      'cap': cap,
      'tagID': tagID,
      'isSelected': isSelected,
    };
  }

  @override
  String toString() {
    return 'BubbleModel(imgURL: $imgURL, cap: $cap, tagID: $tagID, isSelected: $isSelected)';
  }
}
