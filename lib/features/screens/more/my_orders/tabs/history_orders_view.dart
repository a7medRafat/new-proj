import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';
import 'package:jai/models/order_model.dart';

class HistoryOrdersView extends StatelessWidget {
  const HistoryOrdersView({super.key, required this.orders});

  final List<OrderModel> orders;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: orders.map((order) {
        if (order.statusId == 1 || order.statusId == 2) return const SizedBox();
        return BlocProvider<OrderCubit>(
          create: (_) => OrderCubit(order),
          child: OrderCard(
            // onTap: () => Navigator.push(
            //     context,
            //     CupertinoPageRoute(
            //         builder: (_) => OrderDetailsScreen(order: order))),
            statusTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                fontWeight: FontWeight.w400),
            statusBackgroundColor:
                Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.2),
          ),
        );
      }).toList(),
      // children: [
      //   OrderCard(
      //     onTap: () => Navigator.push(
      //         context,
      //         CupertinoPageRoute(
      //             builder: (_) => const OrderDetailsScreen(isHistory: true))),
      //     status: tr('details'),
      //     statusTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
      //         fontSize: Dimensions.FONT_SIZE_SMALL,
      //         fontWeight: FontWeight.w400),
      //     statusBackgroundColor:
      //         Theme.of(context).textTheme.labelLarge!.color!.withOpacity(0.1),
      //     isHistory: true,
      //   ),
      //   OrderCard(
      //     onTap: () => Navigator.push(
      //         context,
      //         CupertinoPageRoute(
      //             builder: (_) => const OrderDetailsScreen(isHistory: true))),
      //     status: tr('details'),
      //     statusTextStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
      //         fontSize: Dimensions.FONT_SIZE_SMALL,
      //         fontWeight: FontWeight.w400),
      //     statusBackgroundColor:
      //         Theme.of(context).textTheme.labelLarge!.color!.withOpacity(0.1),
      //     isHistory: true,
      //   ),
      // ],
    );
  }
}
