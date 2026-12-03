import 'package:flutter/material.dart';

class MyText extends StatelessWidget {
  final String? text;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final TextStyle? textStyle;

  const MyText({
    super.key,
    required this.text,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle =
        Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    TextStyle resolvedStyle;
    if (textStyle != null) {
      if (textStyle!.color == null) {
        resolvedStyle = textStyle!.copyWith(color: defaultStyle.color);
      } else {
        resolvedStyle = textStyle!;
      }
    } else {
      resolvedStyle = defaultStyle;
    }

    return Text(
      text ?? '',
      style: resolvedStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.ellipsis,
    );
  }
}
