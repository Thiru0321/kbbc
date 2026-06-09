import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rxp2_common/rxcommon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:kbbc/new_ui/theme/app_colors.dart';
// import 'package:rxp2_comms/commonheader.dart';
import '../../../../common/rxp2appspecific.dart';
import '../../../constant/colors.dart';
import '../../../constant/constant.dart';
import '../../../constant/custom_text_style.dart';
import '../../common/widgets/item_interest_widget.dart';

class InterestList extends StatefulWidget {
  const InterestList({
    super.key,
    required this.itemType,
    required this.title,
  });

  final int itemType;
  final String title;

  @override
  State<InterestList> createState() => _InterestListState(itemType, title);
}

class _InterestListState extends State<InterestList> {
  final int itemType;
  final String title;

  List interestData = [];
  Set<String> caps = {};

  _InterestListState(this.itemType, this.title);

  // Helper method to safely access dynamic properties from ItemCompData
  String? _getProperty(dynamic item, String propertyName) {
    try {
      // Try to access property - wrap each access in try-catch to handle missing properties
      switch (propertyName) {
        case 'description':
          try {
            return item.description?.toString();
          } catch (_) {
            return null;
          }
        case 'itemDescription':
          try {
            return item.itemDescription?.toString();
          } catch (_) {
            return null;
          }
        case 'smartCode':
          try {
            return item.smartCode?.toString();
          } catch (_) {
            return null;
          }
        case 'isPrintable':
          try {
            return item.isPrintable?.toString();
          } catch (_) {
            return null;
          }
        case 'ticketCount':
          try {
            return item.ticketCount?.toString();
          } catch (_) {
            return null;
          }
        case 'availableTicketsCount':
          try {
            return item.availableTicketsCount?.toString();
          } catch (_) {
            return null;
          }
        case 'transactionDetailID':
          try {
            return item.transactionDetailID?.toString();
          } catch (_) {
            return null;
          }
        case 'transDetailID':
          try {
            return item.transDetailID?.toString();
          } catch (_) {
            return null;
          }
        case 'status':
          try {
            return item.status?.toString();
          } catch (_) {
            return null;
          }
        case 'actionType':
          try {
            return item.actionType?.toString();
          } catch (_) {
            return null;
          }
        case 'extCss':
          try {
            return item.extCss?.toString();
          } catch (_) {
            return null;
          }
        default:
          return null;
      }
    } catch (e) {
      // Property doesn't exist
      return null;
    }
  }

  Future<Map<String, dynamic>> item() async {
    Map<String, dynamic> itemRequestData = {
      'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
      'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
      'appSystemID': Constant.systemID,
      'deviceType': 'RXMEMBER',
      'skinType': await RXP2AppSpecific.getSkinType(),
    };
    return itemRequestData;
  }

  @override
  void initState() {
    super.initState();
    interestCommandCall();
    retrieveSelectedIndexes();
    getSharedItems();
  }

  @override
  void dispose() {
    retrieveSelectedIndexes();
    super.dispose();
  }

  Future<void> getSharedItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('refreshItemtype');
    if (sharedItem == ITEM_INTERESTS) {
      await interestCommandCall();
      await prefs.remove('refreshItemtype');
    }
  }

  Future<void> interestCommandCall() async {
    context.read<ItemBloc>().add(ItemFetched(itemType, await item(),
        status: ItemStatus.refresh.toString()));
  }

  Future<void> retrieveSelectedIndexes() async {
    if (await Common.userInfoTable.isRegistered()) {
      var res = await Common.userInfoTable.getUserInfoData();
      var tagsJsonB64 = jsonDecode(
          Common.decodeBase64String(res[0].patronTagsB64.toString()));
      List<dynamic>? interests = tagsJsonB64['Interest'];

      if (interests != null) {
        for (var interest in interests) {
          if (interest.containsKey('Cap')) {
            caps.add(interest['Cap']);
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
        future: getSharedItems(),
        builder: (context, snapshot) {
          return BlocConsumer<ItemBloc, ItemState>(listener: (context, state) {
            // Additional actions based on state
          }, builder: (context, state) {
            if (state.status == ItemStatus.initial ||
                state.status == ItemStatus.loading ||
                state.status == ItemStatus.refresh) {
              return placeholderCard();
            } else if (state.status == ItemStatus.error) {
              return const SizedBox.shrink();
            } else {
              final Map<String, dynamic> interest = state.posts["responseData"];
              final Map<String, dynamic> filteredInterest = {};
              List list = [];
              if (caps.isNotEmpty) {
                for (var cap in caps) {
                  if (interest.containsKey(cap)) {
                    filteredInterest[cap] = interest[cap];
                  }
                }
              }

              return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  itemCount:
                      caps.isEmpty ? interest.length : filteredInterest.length,
                  itemBuilder: (context, indexMain) {
                    if (caps.isNotEmpty) {
                      // Safely access index
                      if (indexMain < filteredInterest.length) {
                        list = filteredInterest[
                            filteredInterest.keys.elementAt(indexMain)];
                      } else {
                        return const SizedBox
                            .shrink(); // Prevent out of bounds access
                      }
                    } else {
                      if (indexMain < interest.length) {
                        list = interest[interest.keys.elementAt(indexMain)];
                      } else {
                        return const SizedBox
                            .shrink(); // Prevent out of bounds access
                      }
                    }

                    return Column(children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(left: 16, bottom: 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: filteredInterest.isEmpty
                              ? Text(
                                  interest.keys
                                      .elementAt(indexMain)
                                      .toString()
                                      .toUpperCase(),
                                  textScaler: const TextScaler.linear(1.0),
                                  textAlign: TextAlign.start,
                                  style: CustomTextStyle.getTitleStyle(
                                      ThemeColors.secondaryColor),
                                )
                              : Text(
                                  filteredInterest.keys
                                      .elementAt(indexMain)
                                      .toString()
                                      .toUpperCase(),
                                  textScaler: const TextScaler.linear(1.0),
                                  textAlign: TextAlign.start,
                                  style: CustomTextStyle.getTitleStyle(
                                      ThemeColors.secondaryColor),
                                ),
                        ),
                      ),
                      SizedBox(
                          height: Constant.homeWidgetImage,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Column(children: <Widget>[
                              Expanded(
                                child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    physics: const BouncingScrollPhysics(),
                                    itemCount: list.length,
                                    itemBuilder: (context, index) {
                                      if (index < list.length &&
                                          list[index].isShowInApp == "1") {
                                        final item = list[index];
                                        // Try to access properties that might exist on ItemCompData
                                        // Use dynamic access with null-aware operators
                                        final description =
                                            _getProperty(item, 'description') ??
                                                _getProperty(
                                                    item, 'itemDescription') ??
                                                '';
                                        final smartCode =
                                            _getProperty(item, 'smartCode') ??
                                                '';
                                        final isPrintable =
                                            _getProperty(item, 'isPrintable') ??
                                                '';
                                        final ticketCount =
                                            _getProperty(item, 'ticketCount') ??
                                                _getProperty(item,
                                                    'availableTicketsCount') ??
                                                '';
                                        final transactionDetailID =
                                            _getProperty(item,
                                                    'transactionDetailID') ??
                                                _getProperty(
                                                    item, 'transDetailID') ??
                                                '';
                                        final status =
                                            _getProperty(item, 'status') ?? '';
                                        final actionType =
                                            _getProperty(item, 'actionType') ??
                                                '';
                                        final extCss =
                                            _getProperty(item, 'extCss') ?? '';

                                        return ItemInterest(
                                            title: item.title,
                                            previewImagePath: item.imageURL!,
                                            actionDescription:
                                                item.itemActionDescription!,
                                            itemType: item.itemType!,
                                            sysId: item.venueSystemID!,
                                            transId: item.transactionID!,
                                            extUrl: item.extURL!,
                                            description: description,
                                            actionType: actionType,
                                            ticketCount: ticketCount,
                                            smartCode: smartCode,
                                            transactionDetailID:
                                                transactionDetailID,
                                            isPrintable: isPrintable,
                                            status: status,
                                            extCss: extCss);
                                      } else {
                                        return const SizedBox.shrink();
                                      }
                                    }),
                              ),
                            ]),
                          )),
                    ]);
                  });
            }
          });
        });
  }

  Widget placeholderCard() {
    // Light shimmer style matching My Wallet - horizontal cards
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: Constant.homeWidgetImage,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          itemBuilder: (BuildContext ctx, index) {
            return Container(
              width: 140.w,
              margin: EdgeInsets.only(right: 12.w),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Shimmer.fromColors(
                baseColor: AppColors.surfaceVariant,
                highlightColor: AppColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image placeholder
                    Container(
                      height: 120.w,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(12),
                        ),
                      ),
                    ),
                    // Text placeholder
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 12,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 10,
                            width: 80.w,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
