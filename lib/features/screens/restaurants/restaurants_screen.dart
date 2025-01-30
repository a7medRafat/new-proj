import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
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
import 'package:jai/models/branch_model.dart';
import 'package:jai/models/filter_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen(
      {super.key,
      this.specialOffers = false,
      this.allTypesOfBranches = false,
      this.fromFilter = false,
      this.selectedTab,
      required this.filterModel});

  final bool specialOffers;
  final bool allTypesOfBranches;
  final int? selectedTab;
  final bool fromFilter;
  final FilterModel? filterModel;

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  int? _selectedTab;

  List<BranchModel> filterList = [];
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
    _getData();

    isOnMyWayEnable();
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

  void _getData() async {
    final branchesCubit = BranchesCubit.get(context);
    final location = LocationCubit.get(context).selectedLocation;

    if (widget.specialOffers) {
      branchesCubit.getSpecialOfferBranches(location: location);
    } else if (widget.allTypesOfBranches || widget.fromFilter) {
      branchesCubit.getAllBranches(
        isFilter: widget.fromFilter,
        filterModel: widget.filterModel,
        location: location,
      );
    } else {
      branchesCubit.getBranches(location: location);
    }
  }

  bool _isBranchEligible(BranchModel branch) {
    switch (_selectedTab) {
      case 1:
        return (branch.receiving ?? false) && (branch.receiving == true);
      case 2:
        return (branch.carDelivering ?? false) && (branch.receiving == true);
      case 3:
        return (branch.tableBooking ?? false) && (branch.receiving == true);
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ColorsManager.scaffoldBackgroundColor,
          title: Text(
            widget.specialOffers ? tr('special_offers') : tr('stores'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                fontWeight: FontWeight.w700),
          ),
          leading: const Back(),
          elevation: 0,
          actions: [
            if (isOnMyWayActive == true)
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => const YourDestinationScreen(),
                  ),
                ),
                child: SvgPicture.asset('route'.toSvg),
              ),
            const SizedBox(width: 8),
            BlocBuilder<NotificationsCubit, NotificationsState>(
              buildWhen: (previous, current) =>
                  current.isError || current.isLoaded,
              builder: (context, state) {
                bool? hasUnreadMessages = false;

                if (state.isError) {
                  hasUnreadMessages = false;
                } else if (state.isLoaded) {
                  hasUnreadMessages = state.unreadMessages;
                }
                return InkWell(
                  onTap: () => Navigator.push(
                      context,
                      CupertinoPageRoute(
                          builder: (_) => const NotificationsScreen())),
                  child: SvgPicture.asset(
                    (hasUnreadMessages ?? false
                            ? 'notifications'
                            : 'bell-notification')
                        .toSvg,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        floatingActionButton: const FloatingButton(fromBranches: true),
        body: BlocBuilder<BranchesCubit, BranchesStates>(
          builder: (context, state) {
            final cubit = BranchesCubit.get(context);

            final branchesList = widget.specialOffers
                ? cubit.specialOfferBranches
                : widget.fromFilter
                    ? cubit.filterBranches
                    : widget.allTypesOfBranches
                        ? cubit.allBranches
                        : cubit.branches;

            filterList = branchesList?.where(_isBranchEligible).toList() ?? [];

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
                        ? AppProgressBar()
                        : (filterList.isEmpty)
                            ? Center(
                                child: Text(
                                  tr('no_data'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_LARGE,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              )
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 20),
                                itemCount: filterList.length,
                                itemBuilder: (context, index) {
                                  final branch = filterList[index];
                                  return BlocProvider<BranchCubit>(
                                    create: (context) => BranchCubit(),
                                    child: RestaurantCard(
                                        key: ValueKey(branch.id),
                                        branch: branch),
                                  );
                                },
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
