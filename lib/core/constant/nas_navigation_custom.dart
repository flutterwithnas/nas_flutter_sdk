import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';

PageRoute<T> nasPageRoute<T>({required Widget page}) {
  if (Platform.isIOS) {
    return CupertinoPageRoute(builder: (_) => page);
  }
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(1.0, 0.0), end: Offset.zero).chain(CurveTween(curve: Curves.easeInOut)),
        ),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

Future<T?> nasPushPage<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(nasPageRoute(page: page));
}

/// Push replacement
Future<T?> nasPushReplacementPage<T>(BuildContext context, Widget page) {
  return Navigator.of(context).pushReplacement<T, T>(nasPageRoute(page: page));
}

/// Push and remove until (clears all backstack)
Future<T?> nasPushAndRemoveAll<T>(BuildContext context, Widget page) {
  return Navigator.of(context).pushAndRemoveUntil<T>(nasPageRoute(page: page), (Route<dynamic> route) => false);
}

/// Pop page
void nasPopPage(BuildContext context) {
  Navigator.of(context).pop();
}
