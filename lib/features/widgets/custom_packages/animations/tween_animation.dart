import 'package:flutter/material.dart';

class TweenAnimation extends StatelessWidget {
  const TweenAnimation({
    super.key,
    required this.child,
    this.topPadding,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOut,
  });

  final Widget child;
  final num? topPadding;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: curve,
      builder: (BuildContext context, double val, Widget? child) {
        return Opacity(
          opacity: val,
          child: Transform.translate(
            offset: Offset(0, (1 - val) * (topPadding ?? 8)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
