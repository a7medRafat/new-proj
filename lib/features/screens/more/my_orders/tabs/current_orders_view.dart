import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';

class CurrentOrdersView extends StatelessWidget {
  final ScrollController? scrollController;
  final bool shrinkWrap;

  const CurrentOrdersView({
    super.key,
    this.scrollController,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final orders = OrdersCubit.get(context).orders;
    final filteredOrders = orders
        ?.where((order) => order.statusId != 5 && order.statusId != 4)
        .toList();

    if (filteredOrders?.isEmpty ?? true) {
      return Center(
        child: Text(
          tr('no_data'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_LARGE,
              fontWeight: FontWeight.w700),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 16, bottom: 80),
      itemCount: filteredOrders?.length ?? 0,
      controller: scrollController,
      shrinkWrap: shrinkWrap,
      itemBuilder: (context, index) {
        final order = filteredOrders![index];
        return BlocProvider<OrderCubit>(
          key: ValueKey(order.id),
          create: (_) => OrderCubit(order),
          child: OrderCard(
            key: ValueKey(order.id),
            statusTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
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
