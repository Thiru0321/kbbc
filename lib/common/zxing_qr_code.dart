// QR rendering via flutter_zxing (encode → PNG) — same approach as FRSL
// (replaces qr_flutter; native iOS [secure-qr-view] remains in Swift, unchanged here).

import 'dart:io' show Platform;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_zxing/flutter_zxing.dart';

Uint8List? zxingEncodeQrPng(
  String data,
  double size, {
  EccLevel eccLevel = EccLevel.high,
  int margin = 0,
}) {
  if (data.isEmpty) {
    return null;
  }
  final int dim = size.round().clamp(1, 4096);
  final Encode result = zx.encodeBarcode(
    contents: data,
    params: EncodeParams(
      format: Format.qrCode,
      width: dim,
      height: dim,
      margin: margin,
      eccLevel: eccLevel,
    ),
  );
  if (result.isValid && result.data != null) {
    final Uint8List raw = Uint8List.fromList(result.data!);
    return pngFromBytes(raw, dim, dim);
  }
  return null;
}

/// FRSL `_memberCardZxingQrPng` (profile card uses [EccLevel.high]).
Uint8List? zxingProfileMemberPng(String data, double size) {
  if (data.isEmpty) {
    return null;
  }
  return zxingEncodeQrPng(data, size, eccLevel: EccLevel.high, margin: 0);
}

bool _bytesIdentical(Uint8List? a, Uint8List? b) {
  if (identical(a, b)) {
    return true;
  }
  if (a == null || b == null) {
    return a == b;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// iOS: [UiKitView] → `secure-qr-view` (Swift [SecureQRView]).
class IosSecureZxingQrView extends StatefulWidget {
  const IosSecureZxingQrView({
    super.key,
    required this.data,
    required this.size,
  });

  final String data;
  final double size;

  @override
  State<IosSecureZxingQrView> createState() => _IosSecureZxingQrViewState();
}

class _IosSecureZxingQrViewState extends State<IosSecureZxingQrView> {
  Uint8List? _png;

  @override
  void initState() {
    super.initState();
    _png = zxingProfileMemberPng(widget.data, widget.size);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final Uint8List? retry = zxingProfileMemberPng(widget.data, widget.size);
      if (!_bytesIdentical(_png, retry)) {
        setState(() => _png = retry);
      }
    });
  }

  @override
  void didUpdateWidget(covariant IosSecureZxingQrView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data || oldWidget.size != widget.size) {
      setState(() {
        _png = zxingProfileMemberPng(widget.data, widget.size);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _png;
    final double s = widget.size;
    if (bytes == null || bytes.isEmpty) {
      return SizedBox(
        width: s,
        height: s,
        child: const ColoredBox(color: Color.fromARGB(255, 255, 255, 255)),
      );
    }
    final Uint8List payload = Uint8List.fromList(bytes);
    return SizedBox(
      width: s,
      height: s,
      child: UiKitView(
        key: ValueKey<String>('${widget.data}_${s}_${payload.length}'),
        viewType: 'secure-qr-view',
        layoutDirection: ui.TextDirection.ltr,
        creationParams: <String, dynamic>{'qrPngBytes': payload},
        creationParamsCodec: const StandardMessageCodec(),
      ),
    );
  }
}

class ZxingQrImage extends StatefulWidget {
  const ZxingQrImage({
    super.key,
    required this.data,
    required this.size,
    this.eccLevel = EccLevel.high,
  });

  final String data;
  final double size;
  final EccLevel eccLevel;

  @override
  State<ZxingQrImage> createState() => _ZxingQrImageState();
}

class _ZxingQrImageState extends State<ZxingQrImage> {
  Uint8List? _png;

  @override
  void initState() {
    super.initState();
    _rebuildPng();
  }

  @override
  void didUpdateWidget(covariant ZxingQrImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data ||
        oldWidget.size != widget.size ||
        oldWidget.eccLevel != widget.eccLevel) {
      setState(_rebuildPng);
    }
  }

  void _rebuildPng() {
    if (widget.data.isEmpty) {
      _png = null;
      return;
    }
    _png = zxingEncodeQrPng(
      widget.data,
      widget.size,
      eccLevel: widget.eccLevel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double s = widget.size;
    if (_png == null) {
      return SizedBox(
        width: s,
        height: s,
        child: const ColoredBox(color: Color.fromARGB(255, 255, 255, 255)),
      );
    }
    return Image.memory(
      _png!,
      width: s,
      height: s,
      fit: BoxFit.contain,
    );
  }
}

/// Profile tab: iOS = [IosSecureZxingQrView] (FRSL), else = [ZxingQrImage].
Widget zxingProfileQrOrFallback(String data, double size) {
  if (!kIsWeb && Platform.isIOS) {
    return IosSecureZxingQrView(
      data: data,
      size: size,
    );
  }
  return ZxingQrImage(
    data: data,
    size: size,
    eccLevel: EccLevel.high,
  );
}
