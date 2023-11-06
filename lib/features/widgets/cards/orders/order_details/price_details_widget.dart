import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';

class PriceDetailsWidget extends StatelessWidget {
  const PriceDetailsWidget({super.key, this.languageCode});

  final String? languageCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailsRow(
          title: tr('product_price'),
          data: '400 ${tr('rs')}',
          languageCode: languageCode,
        ),
        DetailsRow(
          title: tr('discounts'),
          data: '0.0 ${tr('rs')}',
          languageCode: languageCode,
        ),
        DetailsRow(
          title: tr('extras'),
          data: '4.0 ${tr('rs')}',
          languageCode: languageCode,
        ),
        DetailsRow(
          title: tr('tax'),
          data: '0.0 ${tr('rs')}',
          languageCode: languageCode,
        ),
        const Divider(),
        DetailsRow(
          title: tr('total'),
          data: '404 ${tr('rs')}',
          isSecondaryColor: true,
          withBackground: true,
          languageCode: languageCode,
        ),
      ],
    );
  }
}
