import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/icon_buttons/floating_button.dart';

class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen(
      {super.key, this.specialOffers = false, this.selectedTab});

  final bool specialOffers;
  final int? selectedTab;

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  final List<String> tabs = [
    tr('all'),
    tr('receiving'),
    tr('car_deliver'),
    tr('booking'),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            tr('restaurants'),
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
            8.pw,
            InkWell(
                // onTap: () => Navigator.push(context,
                //     CupertinoPageRoute(builder: (_) => const MapScreen())),
                child: SvgPicture.asset('map'.toSvg)),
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
        floatingActionButton: const FloatingButton(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
              CustomTabBar(
                onTap: (value) {},
                tabs: tabs,
                selectedTab: widget.selectedTab,
              ),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  children: [
                    RestaurantCard(
                        specialOffer: widget.specialOffers,
                        hasReservations: false),
                    RestaurantCard(
                        specialOffer: widget.specialOffers,
                        hasReservationFees: true),
                    RestaurantCard(
                      specialOffer: widget.specialOffers,
                    ),
                    RestaurantCard(
                      specialOffer: widget.specialOffers,
                    ),
                    RestaurantCard(
                      specialOffer: widget.specialOffers,
                    ),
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
