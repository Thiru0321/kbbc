import 'package:flutter/material.dart';

import '../../app/constant/custom_text_style.dart';

class CustomText extends StatefulWidget {
  final String text;
  final Color textColor;
  final TextStyle? style;
  final int maxLines;
  final TextOverflow overflow;
  final TextAlign textAlign;

  const CustomText({
    super.key,
    required this.text,
    this.textColor = Colors.black,
    this.style,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
    this.textAlign = TextAlign.center,
  });

  @override
  State<CustomText> createState() => _CustomTextState();
}

class _CustomTextState extends State<CustomText> {
  @override
  Widget build(BuildContext context) {
    return Text(
      textScaler: const TextScaler.linear(1.0),
      widget.text,
      style: widget.style ?? CustomTextStyle.getDescStyle(Colors.white),
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      textAlign: widget.textAlign,
    );
  }
}

class TruncatedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final int maxLines;

  const TruncatedText({
    Key? key,
    required this.text,
    required this.style,
    this.maxLines = 5,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        String truncatedText =
            _getTruncatedText(text, style, constraints.maxWidth, maxLines);
        return Text(
          truncatedText,
          textAlign: TextAlign.center,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis, // Ensure ellipsis
          style: style,
        );
      },
    );
  }

  String _getTruncatedText(
      String text, TextStyle style, double maxWidth, int maxLines) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    if (!textPainter.didExceedMaxLines) {
      return text;
    }

    // Try reducing the text length until it fits
    int endIndex = text.length;
    while (endIndex > 0) {
      String truncated = text.substring(0, endIndex).trimRight(); // Trim spaces
      final TextPainter tp = TextPainter(
        text: TextSpan(text: '$truncated...', style: style),
        maxLines: maxLines,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth);

      if (!tp.didExceedMaxLines) {
        return '$truncated...'; // Append without extra space
      }
      endIndex--;
    }

    return '...';
  }
}
