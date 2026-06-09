## All Popup Checking Code (Legacy `PopUpWidgets`)

These dialogs are mostly created with `barrierDismissible: false`, so your callbacks **must call** `Navigator.pop()`; otherwise the popup will never close and the next `await` won’t run.

```dart
ElevatedButton(
  onPressed: () async {
    void closeDialog() => Navigator.of(context, rootNavigator: true).pop();

    // Ticket Success Popup
    await PopUpWidgets.ticketSuccess(
      context,
      title: 'Burget Night',
      content: 'Burget Night offer was claimed successfully',
      imgUrl: 'https://res.cloudinary.com/demo/basketball_shot.jpg',
      close: closeDialog,
      ok: () {
        closeDialog();
        debugPrint('Proceed to rewards button pressed');
      },
    );

    // Ticket with QR Popup
    await PopUpWidgets.ticketWithQr(
      context,
      qrData: 'SAMPLE_QR_DATA',
      content: 'Scan the QR code to redeem your ticket.',
      imgUrl: 'https://res.cloudinary.com/demo/basketball_shot.jpg',
      ticketCount: 'Ticket(S) 2',
    );

    // Ticket Without QR Popup
    await PopUpWidgets.ticketWithOutQr(
      context,
      title: 'Free Ticket!',
      content: "You've received a free ticket!",
      imgUrl: 'https://res.cloudinary.com/demo/basketball_shot.jpg',
      ticketCount: 'Ticket(S) 2',
    );

    // Attendance Points Popup
    await PopUpWidgets.attendancePoints(
      context,
      title: 'Vish',
      points: '100',
      close: closeDialog,
      onPressed: () {
        closeDialog();
        debugPrint('Go to profile button pressed');
      },
    );

    // Attendance Ticket Popup
    await PopUpWidgets.attendanceTicket(
      context,
      title: 'Vish',
      count: '3',
      close: closeDialog,
      onPressed: () {
        closeDialog();
        debugPrint('Go to rewards button pressed');
      },
    );

    // Attendance Game Popup
    await PopUpWidgets.attendanceGame(
      context,
      title: 'Vish',
      gameCount: '1',
      buttonText: 'Play Now',
      close: closeDialog,
      onPressed: () {
        closeDialog();
        debugPrint('Play button pressed');
      },
    );

    await PopUpWidgets.gameSuccessPoint(
      context,
      point: '150', // Replace with your actual points earned
      gameName: 'Spin to Win Game', // Replace with your game name
      close: closeDialog,
      ok: () {
        closeDialog();
        debugPrint('Go to Profile button pressed');
      },
    );

    await PopUpWidgets.gameSuccessTicket(
      context,
      ticket: '2', // Replace with your actual ticket count
      gameName: 'Lucky Draw', // Replace with your game name
      close: closeDialog,
      ok: () {
        closeDialog();
        debugPrint('Go to Rewards button pressed');
      },
    );

    await PopUpWidgets.gameFailure(
      context,
      name: 'Vish', // Replace with actual player name
      message: 'Better luck next time', // Replace with your failure message
      close: closeDialog,
    );

    await PopUpWidgets.registrationGame(
      context,
      title: 'Vish', // Replace with actual player name
      gameCount: '3',
      close: closeDialog,
      onPressed: () {
        closeDialog();
        debugPrint('Play button pressed');
      },
      buttonText: 'Play Now',
    );
  },
  child: const Text('Test popups'),
);
```
