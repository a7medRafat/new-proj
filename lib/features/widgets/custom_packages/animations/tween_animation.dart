import 'package:flutter/material.dart';

class TweenAnimation extends StatelessWidget {
  const TweenAnimation({super.key, required this.child, this.topPadding});

  final Widget child;
  final num? topPadding;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (BuildContext context, double val, Widget? child) {
        return Opacity(
          opacity: val,
          child: Padding(
            padding: EdgeInsets.only(top: val * (topPadding ?? 8)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
