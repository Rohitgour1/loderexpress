import 'package:flutter/material.dart';

final navigatorKey = GlobalKey<NavigatorState>();
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

class CustomLoader {
  static BuildContext? _dialogContext;
  static bool _isOpen = false;

  static Future loader(BuildContext context) async {
    if (_isOpen) return;
    _isOpen = true;
    final targetContext = navigatorKey.currentContext ?? context;
    final isDark = Theme.of(targetContext).brightness == Brightness.dark;
    return showDialog<dynamic>(
      context: targetContext,
      barrierColor: (isDark ? Colors.black : Colors.white)
          .withAlpha((0.7 * 255).toInt()),
      barrierDismissible: true,
      builder: (BuildContext ctx) {
        _dialogContext = ctx;
        return const AlertDialog(
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          titlePadding: EdgeInsets.zero,
          contentPadding: EdgeInsets.zero,
          content: Loader(),
        );
      },
    ).then((_) {
      _isOpen = false;
      _dialogContext = null;
    });
  }

  static void dismiss(BuildContext context) {
    if (_isOpen) {
      _isOpen = false;
      if (_dialogContext != null && _dialogContext!.mounted) {
        final navigator = Navigator.of(_dialogContext!, rootNavigator: true);
        if (navigator.canPop()) {
          navigator.pop();
        }
        _dialogContext = null;
      } else if (navigatorKey.currentContext != null) {
        final navigator =
            Navigator.of(navigatorKey.currentContext!, rootNavigator: true);
        if (navigator.canPop()) {
          navigator.pop();
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_dialogContext != null && _dialogContext!.mounted) {
          final navigator = Navigator.of(_dialogContext!, rootNavigator: true);
          if (navigator.canPop()) {
            navigator.pop();
          }
          _dialogContext = null;
        }
      });
    }
  }
}

class Loader extends StatefulWidget {
  final Color? color;
  const Loader({super.key, this.color});

  @override
  State<Loader> createState() => _LoaderState();
}

class _LoaderState extends State<Loader> with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: widget.color ?? Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
