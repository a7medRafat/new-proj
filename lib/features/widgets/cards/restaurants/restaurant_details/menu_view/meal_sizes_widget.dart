import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/custom_radio_selector.dart';

class MealSizesWidget extends StatelessWidget {
  const MealSizesWidget(
      {super.key,
      required this.title,
      required this.onSelect,
      required this.selectedSize});

  final String title;
  final Function(String) onSelect;
  final String selectedSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        12.ph,
        CustomRadioSelector(
          onSelect: onSelect,
          title: tr('small'),
          price: 0,
          selected: selectedSize == tr('small'),
        ),
        10.ph,
        CustomRadioSelector(
          onSelect: onSelect,
          title: tr('medium'),
          price: 10,
          selected: selectedSize == tr('medium'),
        ),
        10.ph,
        CustomRadioSelector(
          onSelect: onSelect,
          title: tr('large'),
          price: 20,
          selected: selectedSize == tr('large'),
        ),
      ],
    );
  }
}
