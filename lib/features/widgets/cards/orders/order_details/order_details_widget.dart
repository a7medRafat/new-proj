import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/features/widgets/cards/orders/order_details/order_meal_card.dart';

class OrderDetailsWidget extends StatelessWidget {
  const OrderDetailsWidget({super.key, this.languageCode});

  final String? languageCode;

  @override
  Widget build(BuildContext context) {
    final cubit = OrderCubit.get(context);
    final order = cubit.order;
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
        // OrderMealCard(languageCode: languageCode),
        // OrderMealCard(languageCode: languageCode),
        // OrderMealCard(languageCode: languageCode),
      ],
    );
  }
}
