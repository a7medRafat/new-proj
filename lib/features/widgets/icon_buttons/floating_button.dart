import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/filter/filter_screen.dart';

class FloatingButton extends StatelessWidget {
  const FloatingButton({super.key, this.fromBranches = false});

  final bool fromBranches;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => Navigator.push(
          context,
          CupertinoPageRoute(
              builder: (_) => FilterScreen(fromBranches: fromBranches))),
      child: SvgPicture.asset('filter'.toSvg),
    );
  }
}
