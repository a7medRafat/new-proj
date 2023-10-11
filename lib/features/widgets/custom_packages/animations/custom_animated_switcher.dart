import 'package:flutter/material.dart';

class CustomAnimatedSwitcher extends StatelessWidget {
  const CustomAnimatedSwitcher({super.key, required this.asset});

  final Widget asset;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, anim) => RotationTransition(
        turns: child.key == const ValueKey('icon1')
            ? Tween<double>(begin: 1, end: 1).animate(anim)
            : Tween<double>(begin: 1, end: 1).animate(anim),
        child: ScaleTransition(scale: anim, child: child),
      ),
      child: asset,
    );
  }
}
