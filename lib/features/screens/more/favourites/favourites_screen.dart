import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/meals/meals_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/more/favourites/tabs/favourite_meals_view.dart';
import 'package:jai/features/screens/more/favourites/tabs/favourite_restaurants_view.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/custom_packages/animations/tween_animation.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final List<String> tabs = [
    tr('meals'),
    tr('stores'),
  ];

  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  _getData() async {
    final BranchesCubit branchesCubit = BranchesCubit.get(context);
    final MealsCubit mealsCubit = MealsCubit.get(context);

    branchesCubit.getFavBranches();
    mealsCubit.getFavMeals();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            tr('favourites'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                fontWeight: FontWeight.w700),
          ),
          leading: const Back(),
          elevation: 0,
          actions: [
            InkWell(
                onTap: () => Navigator.push(
                    context,
                    CupertinoPageRoute(
                        builder: (_) => const YourDestinationScreen())),
                child: SvgPicture.asset('route'.toSvg)),
            // 8.pw,
            // InkWell(
            // onTap: () => Navigator.push(context,
            //     CupertinoPageRoute(builder: (_) => const MapScreen())),
            // child: SvgPicture.asset('map'.toSvg)),
            8.pw,
            BlocBuilder<NotificationsCubit, NotificationsStates>(
                builder: (context, state) {
              final NotificationsCubit notificationsCubit =
                  NotificationsCubit.get(context);
              return InkWell(
                  onTap: () => Navigator.push(
                      context,
                      CupertinoPageRoute(
                          builder: (_) => const NotificationsScreen())),
                  child: SvgPicture.asset((notificationsCubit.unreadMessages
                          ? 'notifications'
                          : 'bell-notification')
                      .toSvg));
            }),
            8.pw,
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
              CustomTabBar(
                  onTap: (value) {
                    if (_selectedTab == value) return;
                    _selectedTab = value;
                    setState(() {});
                  },
                  tabs: tabs,
                  takeFullSize: true),
              Expanded(
                child: _selectedTab == 0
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
