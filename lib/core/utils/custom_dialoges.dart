import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common/common.dart';
import '../../l10n/app_localizations.dart';
import 'custom_button.dart';
import 'custom_text.dart';

class CustomSingleButtonDialoge extends StatelessWidget {
  final String title;
  final String content;
  final String btnName;
  final Color? btnNameColor;
  final Color? btnColor;
  final Function()? onTap;

  const CustomSingleButtonDialoge(
      {super.key,
      required this.title,
      required this.content,
      required this.btnName,
      this.btnNameColor,
      this.btnColor,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      title: MyText(
        text: title,
        textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
      ),
      content: MyText(
        text: content,
        maxLines: 4,
      ),
      actions: [
        CustomButton(
          buttonName: btnName,
          width: size.width,
          buttonColor: btnColor,
          textColor: btnNameColor ?? AppColors.white,
          onTap: onTap ?? () {},
        )
      ],
    );
  }
}

class CustomDoubleButtonDialoge extends StatelessWidget {
  final String title;
  final String content;
  final String yesBtnName;
  final String noBtnName;
  final Color? yesBtnTextColor;
  final Color? noBtnTextColor;
  final Color? yesBtnColor;
  final Color? noBtnColor;
  final Function()? yesBtnFunc;
  final Function()? noBtnFunc;

  const CustomDoubleButtonDialoge({
    super.key,
    required this.title,
    required this.content,
    required this.yesBtnName,
    required this.noBtnName,
    this.yesBtnTextColor,
    this.noBtnTextColor,
    this.yesBtnColor,
    this.noBtnColor,
    this.yesBtnFunc,
    this.noBtnFunc,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      title: MyText(
        text: title,
        textStyle: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
      ),
      content: MyText(
        text: content,
        textStyle: Theme.of(context).textTheme.bodyMedium,
        maxLines: 4,
      ),
      contentPadding: EdgeInsets.only(
          top: size.width * 0.03,
          left: size.width * 0.06,
          right: size.width * 0.06),
      actionsPadding: EdgeInsets.all(size.width * 0.05),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        CustomButton(
          buttonName: noBtnName,
          width: size.width * 0.3,
          isBorder: true,
          buttonColor: noBtnColor ?? Theme.of(context).cardColor,
          textColor: noBtnTextColor ?? Theme.of(context).primaryColor,
          onTap: noBtnFunc ??
              () {
                Navigator.pop(context);
              },
        ),
        CustomButton(
          buttonName: yesBtnName,
          width: size.width * 0.3,
          buttonColor: yesBtnColor ?? Theme.of(context).primaryColor,
          textColor: yesBtnTextColor ?? AppColors.white,
          onTap: yesBtnFunc ?? () {},
        )
      ],
    );
  }
}

void showDeliveryMismatchPopup({
  required BuildContext context,
  required String title,
  required String message,
  required double distanceMeters,
  String? driverNumber,
}) {
  final ap = AppLocalizations.of(context);
  final size = MediaQuery.sizeOf(context);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: Theme.of(ctx).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: MyText(
              text: title,
              textStyle: Theme.of(ctx).textTheme.titleLarge!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyText(
            text: message,
            textStyle: Theme.of(ctx).textTheme.bodyMedium,
            maxLines: 8,
          ),
          if (distanceMeters > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Text(
                ap?.driverDistanceAway
                        .replaceAll('1111', distanceMeters.toStringAsFixed(0)) ??
                    'Driver Distance: ${distanceMeters.toStringAsFixed(0)} meters away',
                style: TextStyle(
                  color: Colors.orange.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
      actionsPadding: EdgeInsets.all(size.width * 0.05),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        CustomButton(
          buttonName: ap?.dismiss ?? 'Dismiss',
          width: size.width * 0.32,
          isBorder: true,
          buttonColor: Theme.of(ctx).cardColor,
          textColor: Theme.of(ctx).primaryColor,
          onTap: () => Navigator.pop(ctx),
        ),
        CustomButton(
          buttonName: ap?.contactDriver ?? 'Contact Driver',
          width: size.width * 0.42,
          buttonColor: Theme.of(ctx).primaryColor,
          textColor: AppColors.white,
          onTap: () {
            Navigator.pop(ctx);
            if (driverNumber != null && driverNumber.isNotEmpty) {
              launchUrl(Uri.parse('tel:$driverNumber'));
            }
          },
        ),
      ],
    ),
  );
}
