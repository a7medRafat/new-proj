import 'package:flutter/material.dart';

class CustomRouterAnimation extends MaterialPageRoute {
  CustomRouterAnimation(this.screen)
      : super(builder: (BuildContext context) => screen);

  final Widget screen;

  // OPTIONAL IF YOU WISH TO HAVE SOME EXTRA ANIMATION WHILE ROUTING
  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) {
    return ScaleTransition(scale: animation, child: screen);
  }

  // @override
  // Widget buildPage(BuildContext context, Animation<double> animation,
  //     Animation<double> secondaryAnimation) {
  //   return RotationTransition(
  //       turns: animation,
  //       child: ScaleTransition(
  //         scale: animation,
  //         child: FadeTransition(
  //           opacity: animation,
  //           child: screen,
  //         ),
  //       ));
  // }
}
