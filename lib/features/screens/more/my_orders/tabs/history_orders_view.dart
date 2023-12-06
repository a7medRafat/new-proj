import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';
import 'package:jai/models/order_model.dart';

class HistoryOrdersView extends StatefulWidget {
  const HistoryOrdersView({super.key, required this.orders});

  final List<OrderModel> orders;

  @override
  State<HistoryOrdersView> createState() => _HistoryOrdersViewState();
}

class _HistoryOrdersViewState extends State<HistoryOrdersView> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: widget.orders.map((order) {
        if (order.statusId == 1 || order.statusId == 2) {
          _counter++;
          if (_counter == widget.orders.length) {
            return Center(
              child: Text(
                tr('no_data'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    fontWeight: FontWeight.w700),
              ),
            );
          } else {
            return const SizedBox();
          }
        }
        return BlocProvider<OrderCubit>(
          create: (_) => OrderCubit(order),
          child: OrderCard(
            statusTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                fontWeight: FontWeight.w400),
            statusBackgroundColor:
                Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.2),
          ),
        );
      }).toList(),
    );
  }
}
