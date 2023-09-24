import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class MealDetailsCard extends StatelessWidget {
  const MealDetailsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset('food'.toImage),
            16.pw,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'وجبة دجاج',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      fontWeight: FontWeight.w700),
                ),
                Text(
                  '${tr('quantity')}: 1',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w700),
                ),
                5.ph,
                Text(
                  'جبن أضافي / صغير',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ],
        ),
        Text(
          '50 ${tr('rs')}',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
