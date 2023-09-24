import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';

class PriceDetailsWidget extends StatelessWidget {
  const PriceDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('price_details'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        const Divider(),
        20.ph,
        DetailsRow(
          title: tr('subtotal'),
          data: '50 ${tr('rs')}',
          isSecondaryColor: true,
        ),
        DetailsRow(
          title: tr('tax'),
          data: '6.75 ${tr('rs')}',
          isSecondaryColor: true,
        ),
        DetailsRow(
          title: tr('total'),
          data: '56.75 ${tr('rs')}',
          isSecondaryColor: true,
          withBackground: true,
        ),
      ],
    );
  }
}
