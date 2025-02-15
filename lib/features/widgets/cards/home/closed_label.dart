import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

class ClosedLabel extends StatelessWidget {
  const ClosedLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: ColorsManager.secondaryColor),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text(
          tr('closed'),
          style: TextStyle(
              color: ColorsManager.whiteColor,
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w400),
        ),
      ),
    );
  }
}
