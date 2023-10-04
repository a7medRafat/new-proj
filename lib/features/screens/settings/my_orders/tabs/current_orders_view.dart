import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';

class CurrentOrdersView extends StatelessWidget {
  const CurrentOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: [
        OrderCard(
          status: tr('car_deliver'),
          statusTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
          statusBackgroundColor:
              Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.2),
        ),
        OrderCard(
          status: tr('receive'),
          statusTextStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
          statusBackgroundColor:
              Theme.of(context).colorScheme.secondary.withOpacity(0.2),
        ),
      ],
    );
  }
}
