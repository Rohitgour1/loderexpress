import 'package:flutter/material.dart';
import '../../../../common/common.dart';
import '../../l10n/app_localizations.dart';
import '../utils/custom_text.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          Image.asset(AppImages.noInternet),
          Center(
            child:
                MyText(text: AppLocalizations.of(context)!.pleaseTryAgainLater, maxLines: 3),
          ),
        ],
      ),
    );
  }
}
