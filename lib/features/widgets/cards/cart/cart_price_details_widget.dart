import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';

class CartPriceDetailsWidget extends StatelessWidget {
  const CartPriceDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('payment_summary'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        6.ph,
        DetailsRow(
          title: tr('product_price'),
          data: '200 ${tr('rs')}',
        ),
        DetailsRow(
          title: tr('discounts'),
          data: '0.0 ${tr('rs')}',
        ),
        DetailsRow(
          title: tr('extras'),
          data: '6.0 ${tr('rs')}',
        ),
        DetailsRow(
          title: tr('tax'),
          data: '0.0 ${tr('rs')}',
        ),
        const Divider(thickness: 0.5),
        DetailsRow(
          title: tr('total'),
          data: '206 ${tr('rs')}',
          isSecondaryColor: true,
          withBackground: true,
        ),
      ],
    );
  }
}
