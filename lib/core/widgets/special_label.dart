import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

class SpecialLabel extends StatelessWidget {
  const SpecialLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ColorsManager.primaryTeal,
        borderRadius: BorderRadiusDirectional.only(
            bottomEnd: Radius.circular(8), topStart: Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          tr('special_offer'),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
        ),
      ),
    );
  }
}
