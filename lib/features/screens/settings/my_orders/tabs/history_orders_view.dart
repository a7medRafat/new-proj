import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/screens/settings/my_orders/order_details_screen.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';

class HistoryOrdersView extends StatelessWidget {
  const HistoryOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: [
        OrderCard(
          onTap: () => Navigator.push(
              context,
              CupertinoPageRoute(
                  builder: (_) => const OrderDetailsScreen(isHistory: true))),
          status: tr('details'),
          statusTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
          statusBackgroundColor:
              Theme.of(context).textTheme.labelLarge!.color!.withOpacity(0.1),
          isHistory: true,
        ),
        OrderCard(
          onTap: () => Navigator.push(
              context,
              CupertinoPageRoute(
                  builder: (_) => const OrderDetailsScreen(isHistory: true))),
          status: tr('details'),
          statusTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
          statusBackgroundColor:
              Theme.of(context).textTheme.labelLarge!.color!.withOpacity(0.1),
          isHistory: true,
        ),
      ],
    );
  }
}
