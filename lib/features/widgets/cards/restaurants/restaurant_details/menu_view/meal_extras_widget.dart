import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/radio_selector_widget.dart';
import 'package:jai/models/extra_model.dart';

class MealExtrasWidget extends StatelessWidget {
  const MealExtrasWidget(
      {super.key,
      required this.title,
      required this.onSelect,
      required this.extras,
      required this.selectedExtras});

  final String title;
  final Function(int) onSelect;
  final List<ExtraModel> selectedExtras;
  final List<ExtraModel> extras;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 4),
            Text(
              tr('optional'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                  fontWeight: FontWeight.w400),
            ),
          ],
        ),
        2.ph,
        Text(
          tr('extra_condition'),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
              fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 12),
        ...extras.map(
          (extra) => Column(
            children: [
              RadioSelectorWidget(
                onTap: onSelect,
                title: extra.name ?? '',
                price: extra.price,
                isCheckbox: true,
                selected: selectedExtras.contains(extra),
                id: extra.id!,
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }
}
