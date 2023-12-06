import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/screens/more/my_orders/order_details_screen.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';
import 'package:jai/models/order_model.dart';

class CurrentOrdersView extends StatelessWidget {
  const CurrentOrdersView({super.key, required this.orders});

  final List<OrderModel> orders;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: orders.map((order) {
        if (order.statusId != 1 && order.statusId != 2) return const SizedBox();
        return OrderCard(
          onTap: () => Navigator.push(
              context,
              CupertinoPageRoute(
                  builder: (_) =>
                      const OrderDetailsScreen(isCarReceiving: true))),
          order: order,
          statusTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
          statusBackgroundColor:
              Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.2),
        );
      }).toList(),
      // [
      // OrderCard(
      //   onTap: () => Navigator.push(
      //       context,
      //       CupertinoPageRoute(
      //           builder: (_) =>
      //               const OrderDetailsScreen(isCarReceiving: true))),
      //   isCarReceiving: true,
      //   status: tr('car_deliver'),
      //   statusTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
      //       fontSize: Dimensions.FONT_SIZE_SMALL,
      //       fontWeight: FontWeight.w400),
      //   statusBackgroundColor:
      //       Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.2),
      // ),
      // OrderCard(
      //   onTap: () => Navigator.push(context,
      //       CupertinoPageRoute(builder: (_) => const OrderDetailsScreen())),
      //   status: tr('receive'),
      //   statusTextStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
      //       fontSize: Dimensions.FONT_SIZE_SMALL,
      //       fontWeight: FontWeight.w400),
      //   statusBackgroundColor:
      //       Theme.of(context).colorScheme.secondary.withOpacity(0.2),
      // ),
      // ],
    );
  }
}
