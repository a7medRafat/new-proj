import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/pop_ups/filter_popup.dart';

class FloatingButton extends StatelessWidget {
  const FloatingButton({super.key, this.isTables = false});

  final bool isTables;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () =>
          showDialog(context: context, builder: (_) => const FilterPopUp()),
      child: SvgPicture.asset('filter'.toSvg),
    );
  }
}
