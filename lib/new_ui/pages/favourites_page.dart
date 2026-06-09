import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import '../../app/utils/tap_debouncer.dart';
import '../../app_imports.dart';
import '../../app/injection.dart';
import '../../app/services/refresh_service.dart';
import '../theme/theme.dart';
import '../widgets/cards/reward_card.dart';
import '../widgets/widgets.dart';
import '../../app/presentation/common/widgets/textfield.dart';
import '../../app/presentation/common/pages/quickViewClick.dart';
import '../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../registerpage/browserviewwidget.dart';
import '../../bubble/selet_bubble.dart';

class FavouritesPage extends StatefulWidget {
  final String? initialCategory;

  const FavouritesPage({super.key, this.initialCategory});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  Set<String> caps = {};
  late String selectedCategory;
  List<String> availableCategories = ['All'];
  StreamSubscription<RefreshEvent>? _refreshSubscription;

  @override
  void initState() {
    super.initState();
    // Set initial category if provided, otherwise default to 'All'
    selectedCategory = widget.initialCategory ?? 'All';
    retrieveSelectedIndexes();

    // Listen for refresh events from silent push
    _setupRefreshListener();
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      // Check if this is a relevant item type for favourites
      if (event.itemType == ITEM_INTERESTS || event.itemType == -1) {
        debugPrint(
            '🔄 Favourites Page: Received refresh event - ${event.toString()}');
        _handleSilentPushRefresh();
      }
    });
  }

  Future<void> _handleSilentPushRefresh() async {
    debugPrint('🔄 Favourites Page: Handling refresh');
    try {
      await retrieveSelectedIndexes();
      debugPrint('✅ Favourites Page: Refresh completed');
    } catch (e) {
      debugPrint('❌ Favourites Page: Error refreshing: $e');
    }
  }

  @override
  void dispose() {
    _refreshSubscription?.cancel();
    super.dispose();
  }

  Future<void> getSharedItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? sharedItem = prefs.getInt('refreshItemtype');
    if (sharedItem == ITEM_INTERESTS) {
      await prefs.remove('refreshItemtype');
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

  Future<void> retrieveSelectedIndexes() async {
    if (await Common.userInfoTable.isRegistered()) {
      var res = await Common.userInfoTable.getUserInfoData();
      var tagsJsonB64 = jsonDecode(
          Common.decodeBase64String(res[0].patronTagsB64.toString()));
      final rawInterests = tagsJsonB64['Interest'];

      // Backend may return a single map when there's one interest, or a list
      List<dynamic>? interests;
      if (rawInterests == null) {
        interests = null;
      } else if (rawInterests is List) {
        interests = rawInterests;
      } else if (rawInterests is Map) {
        interests = [rawInterests];
      } else {
        interests = null;
      }

      if (interests != null) {
        Set<String> newCaps = {};
        for (var interest in interests) {
          if (interest is Map && interest.containsKey('Cap')) {
            final cap = interest['Cap'];
            if (cap != null && cap.toString().isNotEmpty) {
              newCaps.add(cap.toString());
            }
          }
        }
        if (mounted) {
          setState(() {
            caps = newCaps;
          });
        }
      }
    } else {
      // Non-registered: selected categories remembered via SharedPreferences
      // (same key as BubblePage: selectedIndexes = list of bubble indices)
      try {
        final res = await Common.deviceConfigTable.getDeviceConfigData();
        if (res.isEmpty) return;
        final tagsJsonB64 = jsonDecode(
            Common.decodeBase64String(res[0].tagsJsonB64.toString()));
        if (tagsJsonB64 is! List || tagsJsonB64.isEmpty) return;
        if (tagsJsonB64[0]['Type'] != 'Interest') return;

        final List<String> capList = [];
        for (var item in tagsJsonB64) {
          if (item['Type'] == 'Interest' &&
              item['Tags'] != null &&
              item['Tags'] is List) {
            for (var tag in item['Tags']) {
              if (tag['Cap'] != null &&
                  tag['ImgURL'] != null &&
                  tag['TagID'] != null) {
                capList.add(tag['Cap'].toString());
              }
            }
          }
        }

        final prefs = await SharedPreferences.getInstance();
        final storedIndexes = prefs.getStringList('selectedIndexes');
        if (storedIndexes == null || storedIndexes.isEmpty) return;

        final Set<String> newCaps = {};
        for (final s in storedIndexes) {
          final index = int.tryParse(s);
          if (index != null && index >= 0 && index < capList.length) {
            newCaps.add(capList[index]);
          }
        }
        if (mounted) {
          setState(() {
            caps = newCaps;
          });
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('FavouritesPage retrieveSelectedIndexes (non-reg): $e');
        }
      }
    }
  }

  void _onCategorySelected(String category) {
    setState(() {
      selectedCategory = category;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: homeBaseScaffold(
          context,
          "Your Favourite's",
          "",
          BlocProvider(
            create: (_) {
              final bloc = ItemBloc(locator());
              // Trigger initial fetch immediately (same pattern as InterestList)
              interestCommandCallWithBloc(bloc);
              return bloc;
            },
            child: FutureBuilder<void>(
              future: getSharedItems(),
              builder: (context, snapshot) {
                return _FavouritesContent(
                  caps: caps,
                  selectedCategory: selectedCategory,
                  onCategorySelected: _onCategorySelected,
                  availableCategories: availableCategories,
                  onCategoriesUpdated: (categories) {
                    if (mounted) {
                      setState(() {
                        availableCategories = categories;
                      });
                    }
                  },
                  onEditTap: () {
                    // Navigate to BubblePage to edit favourites
                    GlobalController.isBubblePage = true;
                    PersistentNavBarNavigator.pushNewScreen(
                      context,
                      screen: const BubblePage(profile: false),
                      withNavBar: false,
                    ).then((_) {
                      // Refresh favourites when returning
                      retrieveSelectedIndexes();
                    });
                  },
                  onRefresh: () async {
                    // Refresh favourites data
                    final bloc = context.read<ItemBloc>();
                    bloc.add(ItemFetched(ITEM_INTERESTS, await item(),
                        status: ItemStatus.refresh.toString()));
                    await Future.delayed(const Duration(milliseconds: 300));
                  },
                );
              },
            ),
          ),
          0,
        ));
  }

  Future<void> interestCommandCallWithBloc(ItemBloc bloc) async {
    bloc.add(ItemFetched(ITEM_INTERESTS, await item(),
        status: ItemStatus.refresh.toString()));
  }
}

class _FavouritesContent extends StatefulWidget {
  final Set<String> caps;
  final String selectedCategory;
  final Function(String) onCategorySelected;
  final List<String> availableCategories;
  final Function(List<String>) onCategoriesUpdated;
  final VoidCallback? onEditTap;
  final Future<void> Function()? onRefresh;

  const _FavouritesContent({
    required this.caps,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.availableCategories,
    required this.onCategoriesUpdated,
    this.onEditTap,
    this.onRefresh,
  });

  @override
  State<_FavouritesContent> createState() => _FavouritesContentState();
}

class _FavouritesContentState extends State<_FavouritesContent>
    with AutomaticKeepAliveClientMixin {
  StreamSubscription? _itemCompWatchSubscription;
  Timer? _watchDebounceTimer;
  bool _isFirstWatchEmission = true;
  DateTime? _last502At;
  final TapDebouncer _tapDebouncer = TapDebouncer();
  static const Duration _502Cooldown = Duration(seconds: 15);
  @override
  bool get wantKeepAlive => true;
  @override
  void initState() {
    super.initState();
    // Assume initial 502 was just dispatched (by parent in BlocProvider create)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _last502At = DateTime.now();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _itemCompWatchSubscription = Common.itemCompTable
          .watchItemCompByType(
              Constant.systemID, Item.getItemText(ITEM_INTERESTS))
          .listen((_) {
        if (!mounted) return;
        if (_isFirstWatchEmission) {
          _isFirstWatchEmission = false;
          return;
        }
        _watchDebounceTimer?.cancel();
        _watchDebounceTimer = Timer(const Duration(milliseconds: 400), () {
          if (!mounted) return;
          _maybeRefreshFromWatch();
        });
      });
    });
  }

  void _maybeRefreshFromWatch() {
    if (!mounted) return;
    final now = DateTime.now();
    if (_last502At != null && now.difference(_last502At!) < _502Cooldown) {
      return;
    }
    _last502At = DateTime.now();
    widget.onRefresh?.call();
  }

  Future<void> _onPullToRefresh() async {
    _last502At = DateTime.now();
    await widget.onRefresh?.call();
  }

  @override
  void dispose() {
    _watchDebounceTimer?.cancel();
    _itemCompWatchSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use key to force rebuild when category changes
    return BlocConsumer<ItemBloc, ItemState>(
      // key: ValueKey(widget.selectedCategory),
      listener: (context, state) {},
      builder: (context, state) {
        if (state.status == ItemStatus.initial ||
            state.status == ItemStatus.loading ||
            state.status == ItemStatus.refresh) {
          return _buildPlaceholder();
        } else if (state.status == ItemStatus.error) {
          return const Center(
            child: Text('Error loading favourites'),
          );
        } else {
          final Map<String, dynamic> interest =
              state.posts["responseData"] ?? {};

          // Filter by selected caps if any (same logic as InterestList)
          Map<String, dynamic> filteredInterest = {};
          if (widget.caps.isNotEmpty) {
            for (var cap in widget.caps) {
              if (interest.containsKey(cap)) {
                filteredInterest[cap] = interest[cap];
              }
            }
          } else {
            filteredInterest = interest;
          }

          // Update available categories - defer to avoid setState during build
          final categories = filteredInterest.keys.toList()..sort();
          if (widget.availableCategories.length == 1 ||
              !categories
                  .every((cat) => widget.availableCategories.contains(cat))) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                widget.onCategoriesUpdated(['All', ...categories]);
              }
            });
          }

          // Filter by selected category
          Map<String, dynamic> displayData = {};
          if (widget.selectedCategory == 'All') {
            displayData = filteredInterest;
          } else {
            // Find matching category (case-insensitive)
            for (var key in filteredInterest.keys) {
              if (key.toLowerCase() == widget.selectedCategory.toLowerCase()) {
                displayData[key] = filteredInterest[key];
                break;
              }
            }
          }

          // Compute navBarHeight for FAB positioning and to avoid overlap
          final navBarHeight = ThemeService.isInitialized
              ? ThemeService.current.navBarIconRowHeight +
                  ThemeService.current.navBarVisiblePadding
              : 70.0;

          // Bottom offset for FAB (nav bar height + small gap)
          final fabBottomOffset = navBarHeight + 80.0;

          return Stack(
            children: [
              Transform.translate(
                offset: const Offset(0, -12),
                child: Column(
                  children: [
                    // Category filters (show user's selected favorites, even when listing is empty)
                    if (widget.caps.isNotEmpty)
                      _buildCategoryFilters(widget.caps),
                    // Content with pull-to-refresh
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _onPullToRefresh,
                        color: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        child: filteredInterest.isEmpty
                            ? _buildEmptyState()
                            // Pass extra bottom inset to keep list above FAB
                            : _buildFavouritesList(
                                displayData,
                                extraBottom: 60,
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              // Floating edit button anchored above bottom nav
              if (widget.onEditTap != null)
                Positioned(
                  right: 16,
                  bottom: 16, // increased from 16 to 50 to look better
                  child: FloatingActionButton(
                    onPressed: widget.onEditTap,
                    backgroundColor: AppColors.primary,
                    child: const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          );
        }
      },
    );
  }

  Widget _buildCategoryFilters(Set<String> selectedCaps) {
    // Show user's selected favorite categories (from caps)
    final categories = selectedCaps.toList()..sort();
    final allCategories = ['All', ...categories];

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: allCategories.length,
        itemBuilder: (context, index) {
          final category = allCategories[index];
          final isSelected = category == widget.selectedCategory;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              selected: isSelected,
              label: Text(
                category,
                style: AppTypography.labelMedium.copyWith(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              avatar: category == 'All'
                  ? Icon(
                      Icons.favorite,
                      size: 18,
                      color: isSelected
                          ? AppColors.navBarIconActive
                          : AppColors.primary,
                    )
                  : null,
              checkmarkColor: AppColors.navBarIconActive,
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.cardBorder,
                width: 1,
              ),
              onSelected: (selected) {
                if (selected) {
                  widget.onCategorySelected(category);
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    // Calculate offset to center in the full content area
    // Need to account for Edit button (60px) and Category filters (60px) above
    // Plus additional 30px to move it up slightly
    const editButtonHeight = 60.0;
    final categoryFiltersHeight = widget.caps.isNotEmpty ? 60.0 : 0.0;
    final totalAboveHeight = editButtonHeight + categoryFiltersHeight;
    final centerOffset =
        -(totalAboveHeight / 2) - 30; // Shift up by half + 30px extra

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Center(
              child: Transform.translate(
                offset: Offset(0, centerOffset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 6), // Reduced from 16 to 6
                    Text(
                      'No favourites found',
                      style: AppTypography.headlineSmall.copyWith(
                        color: AppColors.textSecondary,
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

  Widget _buildFavouritesList(Map<String, dynamic> data,
      {double extraBottom = 0}) {
    if (data.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            'No favourites found',
            style: AppTypography.headlineSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    }

    // Calculate bottom padding for navigation bar and extra inset for FAB
    final navBarHeight = ThemeService.isInitialized
        ? ThemeService.current.navBarIconRowHeight +
            ThemeService.current.navBarVisiblePadding
        : 70.0;
    final bottomPadding = navBarHeight + 60 + extraBottom;

    return ListView.builder(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: bottomPadding,
      ),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final category = data.keys.elementAt(index);
        final items = data[category] as List;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category header
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 16, bottom: 8),
              child: Text(
                category.toUpperCase(),
                style: AppTypography.headlineSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                ),
              ),
            ),
            // Items as reward cards
            ...items.asMap().entries.map<Widget>((entry) {
              final item = entry.value;
              // Access properties same way as InterestList does
              if (item.isShowInApp != "1") {
                return const SizedBox.shrink();
              }

              // Get description safely (ItemCompData may not have this)
              String description = '';
              try {
                description = item.description ?? '';
              } catch (_) {
                try {
                  description = item.itemDescription ?? '';
                } catch (_) {}
              }

              return RewardCard(
                data: RewardCardData(
                  title: item.title ?? '',
                  description: description,
                  imageUrl: item.imageURL ?? '',
                  expiryDate: null, // Favourites don't have expiry
                  ticketCount: null,
                  actionType: '',
                  status: '',
                  isPrintable: false,
                  smartCode: '',
                ),
                onTap: () {
                  _tapDebouncer.run(() => _handleItemTap(item));
                },
              );
            }).toList(),
          ],
        );
      },
    );
  }

  Future<void> _handleItemTap(dynamic item) async {
    try {
      var open = false;
      // Use correct property names from ItemCompData
      final itemType = item.itemType ?? '';
      final transId = item.transactionID ?? '';

      List itemInfoData = await Common.itemInfoTable
          .getItemInfoDataforItemType(Constant.systemID, itemType, transId);
      bool isExists =
          await RXP2AppSpecific.checkItemContentAvailable(itemType, transId);

      if (isExists) {
        if (itemInfoData.isNotEmpty && !open) {
          open = true;

          String cssFileName = itemInfoData.map((e) => e.cssFileName).join();
          String jsFileName = itemInfoData.map((e) => e.jsFileName).join();
          final htmlPageContent = await RXP2AppSpecific.getItemContent(
              itemType, transId, cssFileName, jsFileName);

          // Get transactionDetailID safely
          String transactionDetailID = '';
          try {
            transactionDetailID = item.transactionDetailID ?? '';
          } catch (_) {
            try {
              transactionDetailID = item.transDetailID ?? '';
            } catch (_) {}
          }

          String updateInfoString = await RXP2AppSpecific.frameUpdateInfoJSCode(
              '', itemType, '', '', '', transId, transactionDetailID);
          debugPrint(updateInfoString);
          if (!mounted) return;

          // Navigate using PersistentNavBarNavigator like ItemInterest does
          await PersistentNavBarNavigator.pushNewScreen(
            context,
            screen: BrowserViewWidget(
              title: item.title ?? '',
              htmlData: htmlPageContent.toString(),
              hideStatus: false,
              previewImagePath: item.imageURL ?? '',
              transId: transId,
              itemType: itemType,
            ),
            withNavBar: false,
          ).then((value) => open = false);
        }
      } else {
        // Get transactionDetailID safely
        String transactionDetailID = '';
        try {
          transactionDetailID = item.transactionDetailID ?? '';
        } catch (_) {
          try {
            transactionDetailID = item.transDetailID ?? '';
          } catch (_) {}
        }

        // Use handleQuickClickItem for items without content (same as ItemInterest)
        if (!mounted) return;
        await handleQuickClickItem(
          context,
          item.title ?? '',
          item.imageURL ?? '',
          item.itemActionDescription ?? '',
          itemType,
          item.venueSystemID ?? '',
          transId,
          item.extURL ?? '',
          "",
          "",
          "",
          "",
          transactionDetailID,
        );
      }
    } catch (e) {
      debugPrint('Error handling item tap: $e');
    }
  }

  Widget _buildPlaceholder() {
    // Light shimmer style matching My Wallet
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 120, left: 16, right: 16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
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
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                ),
                // Content placeholder
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 16,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: 200,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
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
    );
  }
}
