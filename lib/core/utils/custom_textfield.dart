import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../common/common.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final Function(String)? onChange;
  final VoidCallback? onTap;
  final Function(String)? onSubmitted;
  final String? hintText;
  final int? maxLine;
  final String? counterText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FloatingLabelBehavior? labelBehavior;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final String? labelText;
  final EdgeInsets? contentPadding;
  final bool? filled;
  final TextStyle? labelStyle;
  final Widget? prefixIcon;
  final Color? fillColor;
  final bool? readOnly;
  final Widget? suffixIcon;
  final TextStyle? hintTextStyle;
  final Widget? suffix;
  final int? maxLength;
  final TextStyle? style;
  final TextStyle? errorStyle;
  final TextInputAction? textInputAction;
  final Color? cursorColor;
  final BoxConstraints? suffixConstraints;
  final BoxConstraints? prefixConstraints;
  final bool? dense;
  final bool obscureText;
  final FocusNode? focusNode;
  final String? Function(String? string)? validator;
  final TextAlign textAlign;
  final bool? enabled;
  final InputBorder? disabledBorder;
  final double borderRadius;
  final bool? autofocus;
  const CustomTextField(
      {super.key,
      this.cursorColor,
      required this.controller,
      this.readOnly = false,
      this.obscureText = false,
      this.onChange,
      this.onTap,
      this.hintText,
      this.maxLine = 1,
      this.keyboardType = TextInputType.text,
      this.inputFormatters = const [],
      this.focusedBorder,
      this.enabledBorder,
      this.contentPadding,
      this.labelBehavior,
      this.labelText,
      this.filled = false,
      this.fillColor,
      this.labelStyle,
      this.prefixIcon,
      this.suffixIcon,
      this.hintTextStyle,
      this.suffix,
      this.maxLength,
      this.style,
      this.textInputAction,
      this.onSubmitted,
      this.suffixConstraints,
      this.dense,
      this.prefixConstraints,
      this.validator,
      this.errorStyle,
      this.focusNode,
      this.textAlign = TextAlign.start,
      this.enabled,
      this.borderRadius = 5,
      this.autofocus = false,
      this.counterText,
      this.disabledBorder});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputTheme = theme.inputDecorationTheme;
    final isDark = theme.brightness == Brightness.dark;
    final effectiveBorderRadius = BorderRadius.circular(borderRadius);

    return TextFormField(
      enabled: enabled,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      obscureText: obscureText,
      cursorColor: cursorColor ?? theme.colorScheme.primary,
      readOnly: readOnly!,
      focusNode: focusNode,
      onChanged: onChange,
      onTap: onTap,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      textAlign: textAlign,
      style: style ??
          theme.textTheme.bodyMedium!.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            overflow: TextOverflow.ellipsis,
            fontFamily: GoogleFonts.notoSans().fontFamily,
          ),
      maxLength: maxLength,
      autofocus: autofocus!,
      decoration: InputDecoration(
        isDense: dense ?? inputTheme.isDense,
        counterText: counterText,
        suffix: suffix,
        suffixIcon: suffixIcon,
        contentPadding: contentPadding ?? inputTheme.contentPadding ??
            const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        hintText: hintText,
        hintStyle: hintTextStyle ??
            inputTheme.hintStyle ??
            theme.textTheme.bodyMedium!.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: theme.hintColor,
            ),
        filled: filled ?? inputTheme.filled,
        fillColor: fillColor ??
            inputTheme.fillColor ??
            (isDark ? theme.cardColor : theme.scaffoldBackgroundColor),
        errorStyle: TextStyle(
          color: theme.colorScheme.error,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        labelText: labelText,
        labelStyle: labelStyle ??
            inputTheme.labelStyle ??
            theme.textTheme.labelLarge!.copyWith(
              fontSize: 14,
              color: theme.hintColor,
              fontWeight: FontWeight.w500,
            ),
        floatingLabelBehavior: labelBehavior ?? FloatingLabelBehavior.always,
        suffixIconConstraints: suffixConstraints,
        border: enabledBorder == InputBorder.none || focusedBorder == InputBorder.none
            ? InputBorder.none
            : null,
        focusedErrorBorder: enabledBorder == InputBorder.none || focusedBorder == InputBorder.none
            ? InputBorder.none
            : inputTheme.focusedErrorBorder?.copyWith(
                borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
              ) ??
              OutlineInputBorder(
                borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
                borderRadius: effectiveBorderRadius,
              ),
        errorBorder: enabledBorder == InputBorder.none || focusedBorder == InputBorder.none
            ? InputBorder.none
            : focusedBorder ??
                inputTheme.errorBorder ??
                OutlineInputBorder(
                  borderSide: BorderSide(color: theme.colorScheme.error, width: 1),
                  borderRadius: effectiveBorderRadius,
                ),
        focusedBorder: focusedBorder ??
            (enabledBorder == InputBorder.none ? InputBorder.none : null) ??
            inputTheme.focusedBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                  color: isDark ? AppColors.secondaryDark : theme.colorScheme.primary,
                  width: 1.5),
              borderRadius: effectiveBorderRadius,
            ),
        enabledBorder: enabledBorder ??
            inputTheme.enabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(color: theme.dividerColor, width: 1),
              borderRadius: effectiveBorderRadius,
            ),
        disabledBorder: disabledBorder ??
            (enabledBorder == InputBorder.none ? InputBorder.none : null) ??
            inputTheme.disabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(color: theme.dividerColor, width: 1),
              borderRadius: effectiveBorderRadius,
            ),
        prefixIconConstraints: prefixConstraints,
        prefixIcon: prefixIcon,
      ),
      inputFormatters: inputFormatters,
      maxLines: maxLine == 0 ? null : maxLine,
      textInputAction: textInputAction ?? TextInputAction.done,
      controller: controller,
      keyboardType: keyboardType ?? TextInputType.multiline,
    );
  }
}
