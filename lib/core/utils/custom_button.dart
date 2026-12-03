import 'package:flutter/material.dart';
import '../../../../common/common.dart';
import 'custom_loader.dart';
import 'custom_text.dart';

class CustomButton extends StatelessWidget {
  final String buttonName;
  final double? height;
  final double? width;
  final double? borderRadius;
  final Color? buttonColor;
  final Color? textColor;
  final double? textSize;
  final Function()? onTap;
  final bool? isLoader;
  final bool? isBorder;
  final Border? border;
  final TextStyle? style;

  const CustomButton({
    super.key,
    required this.buttonName,
    this.height,
    this.width,
    this.borderRadius,
    this.buttonColor,
    this.textColor,
    this.textSize,
    this.border,
    this.onTap,
    this.isLoader = false,
    this.isBorder,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final primaryColor = Theme.of(context).primaryColor;
    final isBorderBtn = isBorder == true;
    final defaultBgColor = isBorderBtn
        ? (buttonColor ?? Theme.of(context).cardColor)
        : (buttonColor ?? primaryColor);
    final defaultTextColor = textColor ??
        (isBorderBtn
            ? primaryColor
            : Theme.of(context).colorScheme.onPrimary);
    final defaultBorder = isBorderBtn
        ? Border.all(color: buttonColor ?? primaryColor)
        : border;

    return InkWell(
      onTap: (isLoader != null && !isLoader!) ? onTap : null,
      child: Container(
        height: height ?? 56,
        width: width,
        decoration: BoxDecoration(
          border: defaultBorder,
          color: defaultBgColor,
          borderRadius: BorderRadius.circular(borderRadius ?? 16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Center(
          child: !isLoader!
              ? MyText(
                  text: buttonName,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  textStyle: style ??
                      AppTextStyle.boldStyle().copyWith(
                        color: defaultTextColor,
                        fontSize: textSize ?? 18,
                      ),
                )
              : SizedBox(
                  height: size.width * 0.05,
                  width: size.width * 0.05,
                  child: Loader(
                    color: defaultTextColor,
                  ),
                ),
        ),
      ),
    );
  }
}
