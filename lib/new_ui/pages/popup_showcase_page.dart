import 'package:flutter/services.dart';
import 'package:kbbc/new_ui/widgets/header/app_header.dart';
import 'package:kbbc/new_ui/theme/theme.dart';
import 'package:kbbc/new_ui/widgets/popups/popup_button.dart';
import 'package:kbbc/new_ui/widgets/popups/ticket_reward_popup.dart';
import 'package:kbbc/new_ui/widgets/popups/ticket_reward_popup_no_qr.dart';
import 'package:kbbc/new_ui/widgets/popups/qr_code_popup.dart';
import 'package:kbbc/persistentBottomNavigationBar/persistent_tab_view.dart';

import '../../app_imports.dart';
import '../../custom-widget-tabs.widget.dart';

/// Showcase page to preview all popup types
/// Access via hamburger menu or debug settings
class PopupShowcasePage extends StatelessWidget {
  const PopupShowcasePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BaseScaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // Header
            AppHeader(
              isInnerPage: true,
              title: 'Popup Showcase',
              onBackTap: () => safePop(context),
              skipSafeArea: true,
            ),

            // Popup list
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(16.w),
                children: [
                  _buildSectionHeader('NEW UI POPUPS'),
                  PopupButton(
                    title: 'Ticket Reward (with QR)',
                    subtitle: 'Modern popup with QR code',
                    color: Colors.green,
                    onTap: () => _showNewTicketWithQr(context),
                  ),
                  PopupButton(
                    title: 'Ticket Reward (no QR)',
                    subtitle: 'Modern popup without QR code',
                    color: Colors.green,
                    onTap: () => _showNewTicketNoQr(context),
                  ),
                  PopupButton(
                    title: 'QR Code Popup',
                    subtitle: 'Standalone QR display',
                    color: Colors.green,
                    onTap: () => _showQrCodePopup(context),
                  ),

                  SizedBox(height: 24.h),
                  _buildSectionHeader('LEGACY ATTENDANCE POPUPS'),
                  PopupButton(
                    title: 'Attendance Points',
                    subtitle: 'Points earned on check-in',
                    color: Colors.blue,
                    onTap: () => _showAttendancePoints(context),
                  ),
                  PopupButton(
                    title: 'Attendance Ticket',
                    subtitle: 'Ticket earned on check-in',
                    color: Colors.blue,
                    onTap: () => _showAttendanceTicket(context),
                  ),
                  PopupButton(
                    title: 'Attendance Game',
                    subtitle: 'Game available on check-in',
                    color: Colors.blue,
                    onTap: () => _showAttendanceGame(context),
                  ),

                  SizedBox(height: 24.h),
                  _buildSectionHeader('LEGACY TICKET POPUPS'),
                  PopupButton(
                    title: 'Ticket Success',
                    subtitle: 'Ticket claimed successfully',
                    color: Colors.orange,
                    onTap: () => _showTicketSuccess(context),
                  ),
                  PopupButton(
                    title: 'Ticket With QR',
                    subtitle: 'Legacy ticket with QR code',
                    color: Colors.orange,
                    onTap: () => _showTicketWithQr(context),
                  ),
                  PopupButton(
                    title: 'Ticket Without QR',
                    subtitle: 'Legacy ticket without QR',
                    color: Colors.orange,
                    onTap: () => _showTicketWithoutQr(context),
                  ),

                  SizedBox(height: 24.h),
                  _buildSectionHeader('LEGACY GAME POPUPS'),
                  PopupButton(
                    title: 'Game Success (Points)',
                    subtitle: 'Won points in a game',
                    color: Colors.purple,
                    onTap: () => _showGameSuccessPoint(context),
                  ),
                  PopupButton(
                    title: 'Game Success (Ticket)',
                    subtitle: 'Won ticket in a game',
                    color: Colors.purple,
                    onTap: () => _showGameSuccessTicket(context),
                  ),
                  PopupButton(
                    title: 'Game Failure',
                    subtitle: 'Lost a game',
                    color: Colors.purple,
                    onTap: () => _showGameFailure(context),
                  ),
                  PopupButton(
                    title: 'Registration Game',
                    subtitle: 'Game available after registration',
                    color: Colors.purple,
                    onTap: () => _showRegistrationGame(context),
                  ),

                  SizedBox(height: 24.h),
                  _buildSectionHeader('LEGACY UTILITY POPUPS'),
                  PopupButton(
                    title: 'iOS Style Alert',
                    subtitle: 'Generic alert dialog',
                    color: Colors.grey,
                    onTap: () => _showIosStylePopup(context),
                  ),

                  SizedBox(height: 100.h), // Bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h, top: 8.h),
      child: Text(
        title,
        style: AppTypography.sectionTitle.copyWith(
          color: AppColors.textSecondary,
          fontSize: 12,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  // ============== NEW UI POPUPS ==============

  void _showNewTicketWithQr(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const TicketRewardPopup(
        title: 'Jan Offer Ticket',
        qrData: 'SAMPLE_QR_CODE_DATA_12345',
        imageUrl: 'https://picsum.photos/400/300',
        ticketCount: '2',
        ticketLabel: "TICKET'S",
      ),
    );
  }

  void _showNewTicketNoQr(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const TicketRewardPopupNoQr(
        title: 'Burger Night Special',
        imageUrl: 'https://picsum.photos/400/300',
        ticketCount: '3',
        ticketLabel: "eTICKET'S",
        content:
            'Enjoy a free burger with any main meal purchase. Valid weekdays only.',
      ),
    );
  }

  void _showQrCodePopup(BuildContext context) {
    // QrCodePopup uses internal member data, shown as bottom sheet
    QrCodePopup.show(
      context,
      onAddToWallet: () => debugPrint('Add to wallet tapped'),
      onRenew: () => debugPrint('Renew tapped'),
    );
  }

  // ============== LEGACY ATTENDANCE POPUPS ==============

  void _showAttendancePoints(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.attendancePoints(
      context,
      title: 'Welcome John!',
      points: '100',
      close: close,
      // onPressed: () {
      //   close();
      //   debugPrint('Go to profile pressed');
      // },
      onPressed: () async {
        lastUIMsgStackID = 0;
        await Common.uiMsgstackTable.deleteItem(1);
        CustomWidgetExample.isDialogOpen = false;

        // if (!mounted) return;
        PersistentNavBarNavigator.pushNewScreen(
          context,
          screen: CustomWidgetExample(
            menuScreenContext: context,
            // dirPath: widget.dirPath,
            initIndex: 4,
          ),
          withNavBar: false, // OPTIONAL VALUE. True by default.
        );
        // await handlePopup();

        // _showNextDialog();
      },
    );
  }

  void _showAttendanceTicket(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.attendanceTicket(
      context,
      title: 'Welcome John!',
      count: '3',
      close: close,
      onPressed: () {
        close();
        debugPrint('Go to rewards pressed');
      },
    );
  }

  void _showAttendanceGame(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.attendanceGame(
      context,
      svgPath: AppAssets.attendanceGame,
      title: 'Welcome John!',
      gameCount: '1',
      buttonText: 'Play Now',
      close: close,
      onPressed: () {
        close();
        debugPrint('Play button pressed');
      },
    );
  }

  // ============== LEGACY TICKET POPUPS ==============

  void _showTicketSuccess(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.ticketSuccess(
      context,
      title: 'Burger Night',
      content: 'Burger Night offer was claimed successfully!',
      imgUrl: 'https://picsum.photos/400/300',
      close: close,
      ok: () {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
        // PersistentNavBarNavigator.pushNewScreen(
        //   context,
        //   screen: CustomWidgetExample(
        //     menuScreenContext: context,
        //     // dirPath: widget.dirPath,
        //     initIndex: 2,
        //   ),
        //   withNavBar: false, // OPTIONAL VALUE. True by default.
        // );
        CustomWidgetExample.updateIndex(2);
        debugPrint('Proceed to rewards pressed');
      },
    );
  }

  void _showTicketWithQr(BuildContext context) {
    PopUpWidgets.ticketWithQr(
      context,
      qrData: 'LEGACY_QR_DATA_67890',
      content: 'Scan this QR code to redeem your ticket.',
      imgUrl: 'https://picsum.photos/400/300',
      ticketCount: 'Ticket(S) 2',
    );
  }

  void _showTicketWithoutQr(BuildContext context) {
    PopUpWidgets.ticketWithOutQr(
      context,
      title: 'Free Entry Pass',
      content: "You've received a free entry pass for Friday night!",
      imgUrl: 'https://picsum.photos/400/300',
      ticketCount: 'Ticket(S) 1',
    );
  }

  // ============== LEGACY GAME POPUPS ==============

  void _showGameSuccessPoint(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.gameSuccessPoint(
      context,
      point: '150',
      gameName: 'Spin to Win',
      close: close,
      ok: () {
        close();
        debugPrint('Go to Profile pressed');
      },
    );
  }

  void _showGameSuccessTicket(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.gameSuccessTicket(context,
        ticket: '2', gameName: 'Lucky Draw', close: close, ok: () async {
      lastUIMsgStackID = 0;

      // await Common.uiMsgstackTable.deleteItem(item.uIMsgStackID);
      CustomWidgetExample.isDialogOpen = false;

      await Common.handleSilentPush(Common.getUpdateRecordPack(ITEM_MYOFFERS));
      // if (!mounted) return;
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: CustomWidgetExample(
          menuScreenContext: context,
          initIndex: 2,
        ),
        withNavBar: false,
      );
      // await handlePopup();
    });
  }

  void _showGameFailure(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.gameFailure(
      svgPath: AppAssets.wtlcGameLoss,
      context,
      name: 'John',
      message: 'Better luck next time',
      close: close,
    );
  }

  void _showRegistrationGame(BuildContext context) {
    void close() => safePop(context, rootNavigator: true);
    PopUpWidgets.registrationGame(
      context,
      title: 'Welcome John!',
      gameCount: '3',
      close: close,
      onPressed: () {
        close();
        debugPrint('Play button pressed');
      },
      buttonText: 'Play Now',
    );
  }

  // ============== LEGACY UTILITY POPUPS ==============

  void _showIosStylePopup(BuildContext context) {
    PopUpWidgets.iosStylePopup(
      context,
      'Alert Title',
      'This is a sample iOS-style alert message.',
    );
  }
}
