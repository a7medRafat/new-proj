import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/nav/screens/cart_screen.dart';
import 'package:jai/features/screens/nav/screens/home.dart';
import 'package:jai/features/screens/nav/screens/more.dart';
import 'package:jai/features/screens/nav/screens/my_orders_screen.dart';
import 'package:jai/features/screens/nav/screens/my_reservations_screen.dart';

class NavScreen extends StatefulWidget {
  const NavScreen({Key? key, this.index}) : super(key: key);
  final int? index;

  @override
  State<NavScreen> createState() => _NavScreenState();
}

class _NavScreenState extends State<NavScreen> {
  late List<Widget> _widgetOptions = <Widget>[];
  int _selectedIndex = 0;
  // final NotchBottomBarController _notchBottomBarController =
  //     NotchBottomBarController();

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.index ?? 0;
    _widgetOptions = <Widget>[
      const HomeScreen(),
      const CartScreen(fromNav: true),
      const MyReservationsScreen(fromNav: true),
      const MyOrdersScreen(fromNav: true),
      const MoreScreen(),
    ];
    // SystemChrome.setSystemUIOverlayStyle(
    //   const SystemUiOverlayStyle(
    //     statusBarColor: Colors.transparent,
    //     statusBarIconBrightness: Brightness.light,
    //     statusBarBrightness: Brightness.light,
    //   ),
    // );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //body: IndexedStack(
      //         index: _selectedIndex,
      //         children: [
      //           ..._widgetOptions.map((e) => e).toList(),
      //         ],
      //       ),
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
              child: SvgPicture.asset(
                'cart'.toSvg,
                color: _selectedIndex == 1
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).textTheme.labelSmall!.color!,
              ),
              label: tr('cart'),
              labelStyle: (_selectedIndex == 1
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

      // bottomNavigationBar: AnimatedNotchBottomBar(
      //   onTap: (index) {
      //     _selectedIndex = index;
      //     print(_selectedIndex);
      //     setState(() {});
      //   },
      //   notchBottomBarController: _notchBottomBarController,
      //   bottomBarItems: [
      //     BottomBarItem(
      //       inActiveItem: SvgPicture.asset(
      //         'home'.toSvg,
      //         color: Theme.of(context).textTheme.labelSmall!.color!,
      //       ),
      //       activeItem: SvgPicture.asset(
      //         'home'.toSvg,
      //         color: Theme.of(context).primaryColor,
      //       ),
      //       // activeItem: Icon(
      //       //   Icons.home_filled,
      //       //   color: Colors.blueAccent,
      //       // ),
      //       itemLabel: tr('home'),
      //     ),
      //     const BottomBarItem(
      //       inActiveItem: Icon(
      //         Icons.star,
      //         color: Colors.blueGrey,
      //       ),
      //       activeItem: Icon(
      //         Icons.star,
      //         color: Colors.blueAccent,
      //       ),
      //       itemLabel: 'Page 2',
      //     ),
      //
      //     ///svg item
      //     BottomBarItem(
      //       inActiveItem: SvgPicture.asset(
      //         'assets/search_icon.svg',
      //         color: Colors.blueGrey,
      //       ),
      //       activeItem: SvgPicture.asset(
      //         'assets/search_icon.svg',
      //         color: Colors.black,
      //       ),
      //       itemLabel: 'Page 3',
      //     ),
      //   ],
      // ),
    );
  }
}
