import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';

class CurrentOrdersView extends StatelessWidget {
  const CurrentOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = OrdersCubit.get(context).orders;
    return orders
                ?.where((order) => order.statusId != 5 && order.statusId != 4)
                .isEmpty ??
            true
        ? Center(
            child: Text(
              tr('no_data'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w700),
            ),
          )
        : ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 20, bottom: 80),
            children: orders?.map((order) {
                  if (order.statusId == 5 || order.statusId == 4) {
                    return const SizedBox();
                  }
                  return BlocProvider<OrderCubit>(
                    create: (_) => OrderCubit(order),
                    child: OrderCard(
                      key: ValueKey(order.id),
                      statusTextStyle: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_SMALL,
                              fontWeight: FontWeight.w400),
                      statusBackgroundColor: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color!
                          .withOpacity(0.2),
                      order: order,
                    ),
                  );
                }).toList() ??
                [],
          );
  }
}
