import 'package:flutter/material.dart';

class AppColors {
  static const Color lightPrimary = Color(0xff2c1e6b);
  static const Color lightSecondary = Color(0xff2c1e6b);

  static const Color darkPrimary = Color(0xff9B8AFB);
  static const Color primary = Color(0xff2c1e6b);
  static const Color secondary = Color(0xff2c1e6b);
  static const Color secondaryDark = Color.fromRGBO(84, 197, 248, 1);

// Common colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color.fromARGB(200, 218, 212, 212);
  static const Color green = Color(0xff0BC333);
  static const Color greyHeader = Color(0xFF99AABE);
  static const Color transparent = Colors.transparent;
  static const Color yellowColor = Color(0xFFCFA829);

  static const MaterialColor darkGrey = Colors.grey;
  static const Color red = Color(0xffFB270B);
  static const MaterialColor blue = Colors.blue;
  static const MaterialColor orange = Colors.orange;
  static const Color errorLight = Color(0xFFc4204e);
  static const Color greyHintColor = Color(0xFF696969);
  static Color textSelectionColor =
      greyHintColor.withAlpha((0.5 * 255).toInt());
  static const Color goldenColor = Color(0xffFFD700);

  // static const Color buttonColor = Color(0xFF001CAD);
  static const Color buttonColor = Color(0xff2c1e6b);
  static const Color buttonTextColor = Color(0xFFFFFFFF);

  static const Color hintColor = Color(0xFF565D6D);
  static const Color hintColorGrey = Color(0xFF171A1F);
  static const Color borderColor = Color(0xFFF3F4F6);
  static const Color waitingForApprovel = Color(0xFFFBC02D);
  static const Color uploadedAndApproved = Color(0xFF001CAD);
  static const Color uploadedAndDeclined = Color(0xFFD32F2F);
  static const Color borderColors = Color(0xFFDEE1E6);
  static const Color textColor = Color(0xFF19191F);
  static const Color redBackground = Color(0xFFE0D0D1);
  static const Color toggleButtonColor = Color(0xFFBDC1CA);

  // Light and Dark theme colors
  static const Color lightScaffoldBg = Color(0xFFFFFFFF);
  static const Color darkScaffoldBg = Color(0xFF121214);
  static const Color lightCardBg = Color(0xFFFFFFFF);
  static const Color darkCardBg = Color(0xFF1E1E26);
  static const Color lightSecondaryCardBg = Color(0xFFF5F6F8);
  static const Color darkSecondaryCardBg = Color(0xFF262632);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color darkBorder = Color(0xFF2C2C38);
  static const Color lightTextPrimary = Color(0xFF19191F);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color darkTextSecondary = Color(0xFF9E9EA7);

  // Toast colors
  static const Color lightToastBg = Color(0xFF323232);
  static const Color darkToastBg = Color(0xFF2C2C38);
  static const Color lightToastErrorBg = Color(0xFFD32F2F);
  static const Color darkToastErrorBg = Color(0xFFCF6679);
  static const Color toastTextColor = Color(0xFFFFFFFF);
}
