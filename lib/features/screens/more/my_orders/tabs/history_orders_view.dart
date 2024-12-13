import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';

class HistoryOrdersView extends StatelessWidget {
  const HistoryOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = OrdersCubit.get(context).orders;
    return orders
                ?.where((order) => order.statusId != 1 && order.statusId != 2)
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
        : ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 20, bottom: 80),
            itemCount: orders?.length ?? 0,
            itemBuilder: (context, index) {
              final order = orders![index];

              // Only render items with statusId 4 or 5
              if (order.statusId != 4 && order.statusId != 5) {
                return const SizedBox.shrink();
              }

              return BlocProvider<OrderCubit>(
                create: (_) => OrderCubit(order),
                child: OrderCard(
                  key: ValueKey(order.id),
                  statusTextStyle:
                      Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w400,
                          ),
                  statusBackgroundColor: Theme.of(context)
                      .textTheme
                      .bodyLarge!
                      .color!
                      .withValues(alpha: 0.2),
                  order: order,
                ),
              );
            },
          );
  }
}
