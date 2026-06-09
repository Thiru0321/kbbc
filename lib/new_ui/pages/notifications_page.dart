import 'dart:async';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kbbc/app/utils/tap_debouncer.dart';
import 'package:kbbc/app/services/refresh_service.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../app/constant/asset_images.dart';
import '../../app/constant/deviceappfeatures.dart';
import '../../app_imports.dart';
import '../../command_call.dart';
import '../../persistentBottomNavigationBar/persistent_tab_view.dart';
import '../../app/presentation/common/pages/inboxwebview.dart';
import '../theme/theme.dart';
import '../widgets/header/app_header.dart';

/// Notifications page with new theme styling
/// - Unread notifications appear darker/bolder
/// - Read notifications appear lighter/faded
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<dynamic> notifications = [];
  bool isLoading = true;
  Timer? _refreshTimer;
  StreamSubscription<RefreshEvent>? _refreshSubscription;
  String _pageTitle = 'Notifications';

  @override
  void initState() {
    super.initState();

    initTitle();
    _handleSilentPushRefresh();
    // Refresh every 30 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      _handleSilentPushRefresh();
    });

    // Listen for refresh events from silent push
    _setupRefreshListener();
  }

  Future<void> initTitle() async {
    try {
      final inboxDafTitle = await RXP2AppSpecific.isAppFeatureValue(
        DeviceAppFeatures.DAF_RXINBOX,
      );
      setState(() {
        _pageTitle = inboxDafTitle.isEmpty ? 'Notifications' : inboxDafTitle;
      });
    } catch (_) {
      // On error, keep default title.
      debugPrint('Inbox name DAF was getting error');
    }
  }

  void _setupRefreshListener() {
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;

      // Check if this is a notification-related refresh
      // Notifications can be updated by various events
      if (event.itemType == -1 || event.source == 'notification') {
        debugPrint(
            '🔄 Notifications Page: Received refresh event - ${event.toString()}');
        _handleSilentPushRefresh();
      }
    });
  }

  Future<void> _handleSilentPushRefresh() async {
    debugPrint('🔄 Notifications Page: Handling refresh');
    try {
      if (await RXCommon.isInternetConnected()) {
        await CommandCall.getNotificationInbox();
      }
      await _loadNotifications();
      debugPrint('✅ Notifications Page: Refresh completed');
    } catch (e) {
      debugPrint('❌ Notifications Page: Error refreshing: $e');
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _refreshSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    try {
      debugPrint(
          '📥 Notifications Page: Loading notifications for systemID: ${Constant.systemID}');

      var data = await Common.notificationInboxTable
          .getNotificationInboxData(Constant.systemID);

      debugPrint('📥 Notifications Page: Loaded ${data.length} notifications');

      if (mounted) {
        setState(() {
          notifications = data;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Notifications Page: Error loading notifications: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshNotifications() async {
    setState(() => isLoading = true);

    if (await RXCommon.isInternetConnected()) {
      await CommandCall.getNotificationInbox();
    }

    await _loadNotifications();
  }

  Future<void> _clearAllNotifications() async {
    String systemName = await RXP2AppSpecific.getSystemName();

    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(systemName),
        content: const Padding(
          padding: EdgeInsets.only(top: 8.0),
          child: Text('Do you want to clear all notifications ?'),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No', style: TextStyle(color: Colors.black)),
          ),
          CupertinoDialogAction(
            // isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Yes',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final messageIDs =
          notifications.map((n) => n.notificationID.toString()).join('|');

      if (messageIDs.isNotEmpty) {
        await CommandCall.deleteNotificationInbox(
          messageID: messageIDs,
          type: '',
        );
      }

      await _loadNotifications();
    }
  }

  Future<Map<String, dynamic>> _getInputData(int index) async {
    Map<String, dynamic> inboxData = {
      "InboxID": notifications[index].notificationID,
      "MessageType": notifications[index].notificationType,
      "SystemID": notifications[index].niSystemID,
      "AccountID": await Common.userInfoTable.getUserAccountID(),
      "DeviceType": "RXMEMBER",
      "DeviceID": await Common.getDeviceID(),
      "PatronType": "PATRON",
      "DeviceSkin": await RXP2AppSpecific.getSkinType()
    };
    return {"InputData": inboxData};
  }

  Future<void> _handleNotificationTap(int index) async {
    String errorMessage = await Common.messageTable.getMessagesByCode('100');

    if (await RXCommon.isInternetConnected() == false) {
      if (!mounted) return;
      await PopUpWidgets.iosStylePopup(
          context, await RXP2AppSpecific.getSystemName(), errorMessage);
      return;
    }

    var inboxData = await _getInputData(index);

    // Mark as read and wait for it to complete
    await CommandCall.readNotificationInbox(
      messageID: notifications[index].notificationID,
      type: notifications[index].notificationType,
    );

    // Reload notifications to reflect the status change immediately
    await _loadNotifications();

    if (!mounted) return;

    PersistentNavBarNavigator.pushNewScreen(
      context,
      screen: InboxWebView(
        clickevent:
            'https://${Constant.systemID}.redeemx.net/RX/index.php/loadcontent',
        title: notifications[index].notificationTitle,
        input: jsonEncode(inboxData),
      ),
      withNavBar: false,
    ).then((_) => _loadNotifications()); // Reload again when returning
  }

  /// Get SVG icon path based on notification type
  String _getIconPathForType(String type) {
    switch (type.toUpperCase()) {
      case 'EMAIL':
        return AppAssets.wtlcNotificationMail;
      case 'SMS':
        return AppAssets.wtlcSms;
      case 'PUSH':
      default:
        return AppAssets.wtlcPush;
    }
  }

  String _formatTimeAgo(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString);
      return timeago.format(date);
    } catch (_) {
      return dateString;
    }
  }

  final TapDebouncer _tapDebouncer = TapDebouncer();

  @override
  Widget build(BuildContext context) {
    final bgColor = ThemeService.isInitialized
        ? ThemeService.current.background
        : const Color(0xFFF7F2E8);

    return BaseScaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // Header
          AppHeader(
            isInnerPage: true,
            title: _pageTitle,
            onBackTap: () => Navigator.of(context).maybePop(),
            skipSafeArea: true,
          ),

          // Content with 16px top padding
          Expanded(
            child: isLoading
                ? Center(
                    child: Platform.isAndroid
                        ? CircularProgressIndicator(
                            backgroundColor: Color.fromARGB(42, 255, 255, 255),
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary),
                          )
                        : CupertinoActivityIndicator(
                            radius: 14,
                            color: ThemeColors.primaryColor,
                          ),
                  )
                : notifications.isEmpty
                    ? _buildEmptyState()
                    : _buildNotificationsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 64,
            color: AppColors.textPrimary,
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications',
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    return RefreshIndicator(
      onRefresh: _refreshNotifications,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.w),
        itemCount: notifications.length + 1, // +1 for clear all button
        itemBuilder: (context, index) {
          if (index == 0 && notifications.isNotEmpty) {
            // Clear all button at top
            return Padding(
              padding: EdgeInsets.only(bottom: 8.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: _clearAllNotifications,
                    icon: Icon(Icons.clear_all,
                        size: 18, color: AppColors.textSecondary),
                    label: Text(
                      'Clear All',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final notificationIndex = index - 1;
          final notification = notifications[notificationIndex];
          final isUnread = notification.notificationStatus == 'UNREAD';

          return _NotificationCard(
            title: notification.notificationTitle ?? 'Notification',
            message: notification.notificationDescription ?? '',
            type: notification.notificationType ?? 'PUSH',
            timeAgo: _formatTimeAgo(notification.notificationDateTime),
            isUnread: isUnread,
            iconPath:
                _getIconPathForType(notification.notificationType ?? 'PUSH'),
            onTap: () => _tapDebouncer
                .run(() => _handleNotificationTap(notificationIndex)),
            onDismiss: () async {
              await CommandCall.deleteNotificationInbox(
                messageID: notification.notificationID.toString(),
                type: notification.notificationType ?? '',
              );
              await _loadNotifications();
            },
          );
        },
      ),
    );
  }
}

/// Individual notification card with read/unread styling
class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.title,
    required this.message,
    required this.type,
    required this.timeAgo,
    required this.isUnread,
    required this.iconPath,
    required this.onTap,
    required this.onDismiss,
  });

  final String title;
  final String message;
  final String type;
  final String timeAgo;
  final bool isUnread;
  final String iconPath; // Changed from IconData to String for SVG path
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('notification_$title$timeAgo'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.only(bottom: 8.w),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: isUnread
                ? AppColors.cardBackground
                : AppColors.cardBackground.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(10),
            border: isUnread
                ? Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3), width: 1)
                : null,
            boxShadow: isUnread
                ? [
                    BoxShadow(
                      color: AppColors.cardShadow.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type icon
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: isUnread
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    iconPath,
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      title,
                      style: AppTypography.cardTitle.copyWith(
                        fontSize: 14,
                        fontWeight:
                            isUnread ? FontWeight.w600 : FontWeight.w500,
                        color: isUnread
                            ? AppColors.textPrimary
                            : AppColors.textPrimary.withValues(alpha: 0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    if (message.isNotEmpty) ...[
                      SizedBox(height: 4.w),
                      Text(
                        message,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12,
                          color: isUnread
                              ? AppColors.textSecondary
                              : AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    SizedBox(height: 6.w),

                    // Time and type
                    Row(
                      children: [
                        Text(
                          timeAgo,
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        if (type.isNotEmpty) ...[
                          Text(
                            ' • ',
                            style: TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            type,
                            style: AppTypography.labelSmall.copyWith(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (isUnread)
                          Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
