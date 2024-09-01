import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/icon_buttons/floating_button.dart';

class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen(
      {super.key,
      this.specialOffers = false,
      this.allTypesOfBranches = false,
      this.fromFilter = false,
      this.selectedTab});

  final bool specialOffers;
  final bool allTypesOfBranches;
  final int? selectedTab;
  final bool fromFilter;

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  int? _selectedTab;

  final List<String> _tabs = [
    tr('all'),
    tr('pick_up'),
    tr('to_car'),
    tr('booking'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.selectedTab ?? 0;
    if (!widget.fromFilter) _getData();
  }

  _getData() async {
    final BranchesCubit branchesCubit = BranchesCubit.get(context);
    final LocationCubit locationCubit = LocationCubit.get(context);

    if (widget.specialOffers) {
      branchesCubit.getSpecialOfferBranches(
          location: locationCubit.selectedLocation);
    } else if (widget.allTypesOfBranches) {
      branchesCubit.getAllBranches(location: locationCubit.selectedLocation);
    } else {
      branchesCubit.getBranches(location: locationCubit.selectedLocation);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            widget.specialOffers ? tr('special_offers') : tr('stores'),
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
        floatingActionButton: const FloatingButton(fromBranches: true),
        body: BlocConsumer<BranchesCubit, BranchesStates>(
          listener: (context, state) {},
          builder: (context, state) {
            final BranchesCubit cubit = BranchesCubit.get(context);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                children: [
                  CustomTabBar(
                    onTap: (value) {
                      _selectedTab = value;
                      setState(() {});
                    },
                    tabs: _tabs,
                    selectedTab: widget.selectedTab,
                  ),
                  Expanded(
                    child: state is GetBranchesLoadingState ||
                            state is GetSpecialOfferBranchesLoadingState
                        ? Center(
                            child: Platform.isAndroid
                                ? const CircularProgressIndicator()
                                : const CupertinoActivityIndicator(),
                          )
                        : (widget.specialOffers
                                        ? cubit.specialOfferBranches
                                        : widget.fromFilter
                                            ? cubit.filterBranches
                                            : cubit.branches)
                                    ?.isEmpty ??
                                true
                            ? Center(
                                child: Text(
                                  tr('no_data'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          fontSize: Dimensions.FONT_SIZE_LARGE,
                                          fontWeight: FontWeight.w700),
                                ),
                              )
                            : ListView(
                                physics: const BouncingScrollPhysics(),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                children: (widget.specialOffers
                                            ? cubit.specialOfferBranches
                                            : widget.fromFilter
                                                ? cubit.filterBranches
                                                : cubit.branches)
                                        ?.map((branch) {
                                      if (_selectedTab == 0 ||
                                          (_selectedTab == 1 &&
                                              (branch.receiving ?? false)) ||
                                          _selectedTab == 2 &&
                                              (branch.carDelivering ?? false) ||
                                          _selectedTab == 3 &&
                                              (branch.tableBooking ?? false)) {
                                        return BlocProvider<BranchCubit>(
                                            create: (_) => BranchCubit(branch),
                                            child: const RestaurantCard());
                                      }
                                      return const SizedBox();
                                    }).toList() ??
                                    [],
                              ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
