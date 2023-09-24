import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';

class MenuButton extends StatelessWidget {
  const MenuButton({super.key, required this.scaffoldKey});

  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => scaffoldKey.currentState?.openDrawer(),
      icon: SvgPicture.asset('menu'.toSvg),
    );
  }
}
