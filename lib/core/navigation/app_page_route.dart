import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  AppPageRoute({
    required this.page,
    super.settings,
  }) : super(
          transitionDuration: const Duration(milliseconds: 340),
          reverseTransitionDuration: const Duration(milliseconds: 260),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.horizontal,
              fillColor: Colors.transparent,
              child: child,
            );
          },
        );

  static Future<T?> push<T>(
    BuildContext context,
    Widget page,
  ) {
    HapticFeedback.selectionClick();
    return Navigator.push<T>(
      context,
      AppPageRoute<T>(page: page),
    );
  }

  static Future<T?> replace<T, TO>(
    BuildContext context,
    Widget page,
  ) {
    HapticFeedback.selectionClick();
    return Navigator.pushReplacement<T, TO>(
      context,
      AppPageRoute<T>(page: page),
    );
  }

  static Future<T?> replaceAll<T>(
    BuildContext context,
    Widget page,
  ) {
    HapticFeedback.selectionClick();
    return Navigator.pushAndRemoveUntil<T>(
      context,
      AppPageRoute<T>(page: page),
      (route) => false,
    );
  }
}
