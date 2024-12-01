import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/orders/order_details/order_meal_card.dart';
import 'package:jai/models/order_model.dart';

class OrderDetailsWidget extends StatelessWidget {
  const OrderDetailsWidget({super.key, this.languageCode, required this.order});

  final String? languageCode;
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('order_details'),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        12.ph,
        ...?order.details?.map(
          (detail) => OrderMealCard(
            languageCode: languageCode,
            orderDetail: detail,
          ),
        ),
      ],
    );
  }
}
