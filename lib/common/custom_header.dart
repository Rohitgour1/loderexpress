import 'package:flutter/material.dart';
import '../core/utils/custom_text.dart';

class CustomHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBackTap;
  final Color? backgroundColor;
  final Color? textColor;
  final bool centerTitle;
  final bool? automaticallyImplyLeading;
  final Widget? titleIcon;
  final double? titleFontSize;

  const CustomHeader({
    super.key,
    required this.title,
    this.onBackTap,
    this.backgroundColor,
    this.textColor,
    this.centerTitle = true,
    this.automaticallyImplyLeading,
    this.titleIcon,
    this.titleFontSize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedTextColor = textColor ??
        theme.appBarTheme.titleTextStyle?.color ??
        theme.textTheme.titleLarge?.color;
    final leadingIconColor = theme.appBarTheme.iconTheme?.color ??
        theme.primaryColorDark;

    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading ?? true,
      backgroundColor: backgroundColor ??
          theme.appBarTheme.backgroundColor ??
          theme.scaffoldBackgroundColor,
      elevation: 0,
      shape: Border(
        bottom: BorderSide(
          color: theme.dividerColor,
          width: 1,
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titleIcon != null) ...[
            titleIcon!,
            const SizedBox(width: 8),
          ],
          MyText(
            text: title,
            textStyle: theme.textTheme.titleMedium!.copyWith(
              color: resolvedTextColor,
              fontSize: titleFontSize ??
                  theme.textTheme.titleLarge?.fontSize ??
                  18,
            ),
          ),
        ],
      ),
      centerTitle: centerTitle,
      leading: (automaticallyImplyLeading != null && automaticallyImplyLeading!)
          ? IconButton(
              icon: Icon(Icons.arrow_back, color: leadingIconColor),
              onPressed: onBackTap ?? () => Navigator.of(context).pop(),
            )
          : const SizedBox(),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
