import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/filter/filter_screen.dart';

class FloatingButton extends StatelessWidget {
  const FloatingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => Navigator.push(
          context, CupertinoPageRoute(builder: (_) => const FilterScreen())),
      child: SvgPicture.asset('filter'.toSvg),
    );
  }
}
