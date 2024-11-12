import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';
import 'package:jai/models/order_model.dart';

class PriceDetailsWidget extends StatelessWidget {
  const PriceDetailsWidget({super.key, this.languageCode, required this.order});

  final String? languageCode;
  final OrderModel? order;

  _calculateTaxAmount(BuildContext context) {
    return order?.paymentSummary?.tax;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailsRow(
          title: tr('product_price'),
          data: '${order?.paymentSummary?.price} ${tr('rs')}',
          languageCode: languageCode,
        ),
        DetailsRow(
          title: tr('extras'),
          data: '${order?.paymentSummary?.extras} ${tr('rs')}',
          languageCode: languageCode,
        ),
        if (order?.paymentSummary?.discount != 0)
          DetailsRow(
            title: tr('discounts'),
            data:
                '- ${(order?.paymentSummary?.discount ?? 0).toStringAsFixed(2)} ${tr('rs')}',
            languageCode: languageCode,
            isSecondaryColor: true,
          ),
        if (order?.paymentSummary?.tax != 0)
          DetailsRow(
            title: tr('tax'),
            data:
                '${_calculateTaxAmount(context).toStringAsFixed(2)} ${tr('rs')}',
            languageCode: languageCode,
          ),
        const Divider(),
        DetailsRow(
          title: tr('total'),
          data: '${order?.paymentSummary?.finalPrice} ${tr('rs')}',
          isSecondaryColor: false,
          withBackground: true,
          languageCode: languageCode,
        ),
      ],
    );
  }
}
