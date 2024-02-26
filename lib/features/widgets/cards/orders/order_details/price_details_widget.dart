import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';

class PriceDetailsWidget extends StatelessWidget {
  const PriceDetailsWidget({super.key, this.languageCode});

  final String? languageCode;

  _calculateTotal(BuildContext context) {
    final cubit = OrderCubit.get(context);
    final order = cubit.order;
    return (order.paymentSummary?.price ?? 0) -
        (order.paymentSummary?.discount ?? 0) +
        (order.paymentSummary?.extras ?? 0) +
        (order.paymentSummary?.tax ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = OrderCubit.get(context);
    final order = cubit.order;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailsRow(
          title: tr('product_price'),
          data: '${order.paymentSummary?.price} ${tr('rs')}',
          languageCode: languageCode,
        ),
        if (order.paymentSummary?.discount != 0)
          DetailsRow(
            title: tr('discounts'),
            data: '- ${order.paymentSummary?.discount} ${tr('rs')}',
            languageCode: languageCode,
            isGreenColor: true,
          ),
        DetailsRow(
          title: tr('extras'),
          data: '${order.paymentSummary?.extras} ${tr('rs')}',
          languageCode: languageCode,
        ),
        if (order.paymentSummary?.tax != 0)
          DetailsRow(
            title: tr('tax'),
            data: '${order.paymentSummary?.tax} ${tr('rs')}',
            languageCode: languageCode,
          ),
        const Divider(),
        DetailsRow(
          title: tr('total'),
          data: '${_calculateTotal(context)} ${tr('rs')}',
          isSecondaryColor: true,
          withBackground: true,
          languageCode: languageCode,
        ),
      ],
    );
  }
}
