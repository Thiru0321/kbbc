import 'package:drift/drift.dart' as d;

import '../../../../app_imports.dart';

Future<void> handleUIMsgStackData({
  required String popupSourcePrefix,
  required String message,
  String? imageUrl,
}) async {
  var uuid = const Uuid();
  final currentDate = DateTime.now();
  final formattedCurrentDate =
      DateFormat('yyyy-MM-ddTHH:mm:ss').format(currentDate);
  String randomUUID = uuid.v4();

  await Common.uiMsgstackTable.writeUIMsgStackData(
    UIMsgStackCompanion(
      popupSource: d.Value("$popupSourcePrefix$randomUUID"),
      performActionMessage: d.Value(message),
      performActionImageURL:
          imageUrl != null ? d.Value(imageUrl) : const d.Value.absent(),
      recordedDateTime: d.Value(formattedCurrentDate),
    ),
    popupSourcePrefix,
  );
}
