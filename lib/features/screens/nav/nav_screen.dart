import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/cart/cart_cubit.dart';
import 'package:jai/cubit/cart/cart_states.dart';
import 'package:jai/features/screens/nav/screens/cart_screen.dart';
import 'package:jai/features/screens/nav/screens/home.dart';
import 'package:jai/features/screens/nav/screens/more.dart';
import 'package:jai/features/screens/nav/screens/my_orders_screen.dart';
import 'package:jai/features/screens/nav/screens/my_reservations_screen.dart';

class NavScreen extends StatefulWidget {
  const NavScreen({super.key, this.index});
  final int? index;

  @override
  State<NavScreen> createState() => _NavScreenState();
}

class _NavScreenState extends State<NavScreen> {
  late List<Widget> _widgetOptions = <Widget>[];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.index ?? 0;
    _getData();
    _widgetOptions = <Widget>[
      const HomeScreen(),
      const CartScreen(fromNav: true),
      const MyOrdersScreen(fromNav: true),
      const MyReservationsScreen(fromNav: true),
      const MoreScreen(),
    ];
  }

  _getData() {
    final cartCubit = CartCubit.get(context);

    cartCubit.getCartCounts();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop,
      child: Scaffold(
        body: _widgetOptions.elementAt(_selectedIndex),
        extendBody: true,
        bottomNavigationBar: CurvedNavigationBar(
          backgroundColor: Colors.transparent,
          color: Theme.of(context).cardColor,
          onTap: (index) {
            _selectedIndex = index;
            setState(() {});
          },
          items: [
            CurvedNavigationBarItem(
                child: SvgPicture.asset(
                  'home'.toSvg,
                  color: _selectedIndex == 0
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).textTheme.labelSmall!.color!,
                ),
                label: tr('home'),
                labelStyle: (_selectedIndex == 0
                        ? Theme.of(context).textTheme.labelLarge
                        : Theme.of(context).textTheme.labelSmall)
                    ?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w700)),
            CurvedNavigationBarItem(
                child: BlocBuilder<CartCubit, CartStates>(
                    builder: (context, state) {
                  final cartCubit = CartCubit.get(context);
                  return Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SvgPicture.asset(
                          'cart'.toSvg,
                          color: _selectedIndex == 1
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).textTheme.labelSmall!.color!,
                        ),
                      ),
                      if ((cartCubit.cartCounts?.itemsCount ?? 0) != 0)
                        Container(
                          height: 20,
                          width: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                          child: Text(
                            cartCubit.cartCounts?.itemsCount.toString() ?? '0',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ),
                    ],
                  );
                }),
                label: tr('cart'),
                labelStyle: (_selectedIndex == 1
                        ? Theme.of(context).textTheme.labelLarge
                        : Theme.of(context).textTheme.labelSmall)
                    ?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w700)),
            CurvedNavigationBarItem(
                child: SvgPicture.asset(
                  'orders'.toSvg,
                  color: _selectedIndex == 3
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).textTheme.labelSmall!.color!,
                ),
                label: tr('orders'),
                labelStyle: (_selectedIndex == 3
                        ? Theme.of(context).textTheme.labelLarge
                        : Theme.of(context).textTheme.labelSmall)
                    ?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w700)),
            CurvedNavigationBarItem(
                child: SvgPicture.asset(
                  'reservations'.toSvg,
                  height: 24,
                  width: 24,
                  color: _selectedIndex == 2
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).textTheme.labelSmall!.color!,
                ),
                label: tr('reservations'),
                labelStyle: (_selectedIndex == 2
                        ? Theme.of(context).textTheme.labelLarge
                        : Theme.of(context).textTheme.labelSmall)
                    ?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w700)),
            CurvedNavigationBarItem(
                child: SvgPicture.asset(
                  'logo'.toSvg,
                  height: 18,
                  width: 18,
                  color: _selectedIndex == 4
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).textTheme.labelSmall!.color!,
                ),
                label: tr('more'),
                labelStyle: (_selectedIndex == 4
                        ? Theme.of(context).textTheme.labelLarge
                        : Theme.of(context).textTheme.labelSmall)
                    ?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
