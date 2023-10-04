import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/screens/settings/favourites/tabs/favourite_meals_view.dart';
import 'package:jai/features/screens/settings/favourites/tabs/favourite_restaurants_view.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_card.dart';
import 'package:jai/features/widgets/custom_packages/animations/tween_animation.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<String> tabs = [
    tr('meals'),
    tr('restaurants'),
  ];

  int _selectedtab = 0;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: Theme.of(context).cardColor,
          title: Text(
            tr('favourites'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                fontWeight: FontWeight.w700),
          ),
          leading: const Back(),
          elevation: 0,
          actions: [
            SvgPicture.asset('route'.toSvg),
            8.pw,
            SvgPicture.asset('map'.toSvg),
            8.pw,
            InkWell(
                onTap: () => Navigator.push(
                    context,
                    CupertinoPageRoute(
                        builder: (_) => const NotificationsScreen())),
                child: SvgPicture.asset('notifications'.toSvg)),
            8.pw,
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
              CustomTabBar(
                  onTap: (value) {
                    if (_selectedtab == value) return;
                    _selectedtab = value;
                    setState(() {});
                  },
                  tabs: tabs,
                  takeFullSize: true),
              Expanded(
                // child: Center(
                //   child: SvgPicture.asset('fav_empty'.toSvg),
                // ),
                child: _selectedtab == 0
                    ? TweenAnimation(
                        key: UniqueKey(),
                        child: const FavouriteMealsView(),
                      )
                    : TweenAnimation(
                        key: UniqueKey(),
                        child: const FavouriteRestaurantsView(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
