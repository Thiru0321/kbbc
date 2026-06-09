import 'package:flutter/material.dart';
import 'package:wtlc/app/utils/safe_pop.dart';
import 'package:wtlc/popup/popup.dart';

import '../new_ui/theme/app_assets.dart';

class PopupTestPage extends StatelessWidget {
  const PopupTestPage({super.key});

  void _closeDialog(BuildContext context) {
    safePop(context, rootNavigator: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Popup Tester'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.ticketSuccess(
                context,
                title: 'Burger Night',
                content: 'Burger Night offer was claimed successfully',
                imgUrl: 'https://res.cloudinary.com/demo/basketball_shot.jpg',
                close: () => _closeDialog(context),
                ok: () {
                  _closeDialog(context);
                  debugPrint('Proceed to rewards button pressed');
                },
              );
            },
            child: const Text('Ticket Success'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.ticketWithQr(
                context,
                qrData: 'SAMPLE_QR_DATA',
                content: 'Scan the QR code to redeem your ticket.',
                imgUrl: 'https://res.cloudinary.com/demo/basketball_shot.jpg',
                ticketCount: 'Ticket(S) 2',
              );
            },
            child: const Text('Ticket With QR'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.ticketWithOutQr(
                context,
                title: 'Free Ticket!',
                content: "You've received a free ticket!",
                imgUrl: 'https://res.cloudinary.com/demo/basketball_shot.jpg',
                ticketCount: 'Ticket(S) 2',
              );
            },
            child: const Text('Ticket Without QR'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.attendancePoints(
                context,
                title: 'Vish',
                points: '100',
                close: () => _closeDialog(context),
                onPressed: () {
                  _closeDialog(context);
                  debugPrint('Go to profile button pressed');
                },
              );
            },
            child: const Text('Attendance Points'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.attendanceTicket(
                context,
                title: 'Vish',
                count: '3',
                close: () => _closeDialog(context),
                onPressed: () {
                  _closeDialog(context);
                  debugPrint('Go to rewards button pressed');
                },
              );
            },
            child: const Text('Attendance Ticket'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.attendanceGame(
                svgPath: AppAssets.attendanceGame,
                context,
                title: 'Vish',
                gameCount: '1',
                buttonText: 'Play Now',
                close: () => _closeDialog(context),
                onPressed: () {
                  _closeDialog(context);
                  debugPrint('Play button pressed');
                },
              );
            },
            child: const Text('Attendance Game'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.gameSuccessPoint(
                context,
                point: '150',
                gameName: 'Spin to Win Game',
                close: () => _closeDialog(context),
                ok: () {
                  _closeDialog(context);
                  debugPrint('Go to Profile button pressed');
                },
              );
            },
            child: const Text('Game Success (Points)'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.gameSuccessTicket(
                context,
                ticket: '2',
                gameName: 'Lucky Draw',
                close: () => _closeDialog(context),
                ok: () {
                  _closeDialog(context);
                  debugPrint('Go to Rewards button pressed');
                },
              );
            },
            child: const Text('Game Success (Tickets)'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.gameFailure(
                svgPath: AppAssets.wtlcGameLoss,
                context,
                name: 'Vish',
                message: 'Better luck next time',
                close: () => _closeDialog(context),
              );
            },
            child: const Text('Game Failure'),
          ),
          ElevatedButton(
            onPressed: () async {
              await PopUpWidgets.registrationGame(
                context,
                title: 'Vish',
                gameCount: '3',
                buttonText: 'Play Now',
                close: () => _closeDialog(context),
                onPressed: () {
                  _closeDialog(context);
                  debugPrint('Play button pressed');
                },
              );
            },
            child: const Text('Registration Game'),
          ),
        ],
      ),
    );
  }
}
