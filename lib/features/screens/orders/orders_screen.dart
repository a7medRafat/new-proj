import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/orders/order_card.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/drawer/my_drawer.dart';
import 'package:jai/features/widgets/icon_buttons/floating_button.dart';
import 'package:jai/features/widgets/icon_buttons/menu_button.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final List<String> tabs = [
      tr('all'),
      tr('pending'),
      tr('processing'),
      tr('ready'),
      tr('delivered'),
      tr('canceled'),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            tr('orders'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                fontWeight: FontWeight.w700),
          ),
          leading: MenuButton(scaffoldKey: _scaffoldKey),
          elevation: 0,
        ),
        floatingActionButton: const FloatingButton(),
        drawer: const MyDrawer(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
              // Row(
              //   children: [
              //     InkWell(
              //       onTap: () => _scaffoldKey.currentState?.openDrawer(),
              //       child: SvgPicture.asset('menu'.toSvg),
              //     ),
              //     10.pw,
              //     Text(
              //       tr('orders'),
              //       style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              //           fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              //           fontWeight: FontWeight.w700),
              //     ),
              //   ],
              // ),
              // 20.ph,
              CustomTabBar(onTap: (value) {}, tabs: tabs),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  children: const [
                    OrderCard(isCar: true, status: 'processing'),
                    OrderCard(status: 'pending'),
                    OrderCard(isCar: true, status: 'ready'),
                    OrderCard(isCar: true, status: 'delivered'),
                    OrderCard(isCar: true, status: 'canceled'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
