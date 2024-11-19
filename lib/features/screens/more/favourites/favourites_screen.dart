import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/app_constants.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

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
    isOnMyWayEnable();
  }

  _getData() async {
    final BranchesCubit branchesCubit = BranchesCubit.get(context);
    final MealsCubit mealsCubit = MealsCubit.get(context);

    branchesCubit.getFavBranches();
    mealsCubit.getFavMeals();
  }

  Future<void> isOnMyWayEnable() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();

    setState(() {
      isOnMyWayActive =
          sharedPreferences.getBool(AppConstants.onMyWayKey) ?? false;
    });
  }

  bool? isOnMyWayActive = false;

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
            isOnMyWayActive == true
                ? InkWell(
                    onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                            builder: (_) => const YourDestinationScreen())),
                    child: SvgPicture.asset('route'.toSvg))
                : SizedBox.shrink(),
            8.pw,
            BlocBuilder<NotificationsCubit, NotificationsStates>(
              buildWhen: (previous, current) =>
                  current is GetNotificationsErrorState ||
                  current is GetNotificationsSuccessState,
              builder: (context, state) {
                bool hasUnreadMessages = false;

                if (state is GetNotificationsErrorState) {
                  hasUnreadMessages = false;
                } else if (state is GetNotificationsSuccessState) {
                  hasUnreadMessages = state.unreadMessages;
                }
                return InkWell(
                  onTap: () => Navigator.push(
                      context,
                      CupertinoPageRoute(
                          builder: (_) => const NotificationsScreen())),
                  child: SvgPicture.asset(
                    (hasUnreadMessages ? 'notifications' : 'bell-notification')
                        .toSvg,
                  ),
                );
              },
            ),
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
              ),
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
