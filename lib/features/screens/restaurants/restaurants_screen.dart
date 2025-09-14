import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dialog_utils.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/notification_icon.dart';
import 'package:jai/core/widgets/on_may_way_icon.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/cubit/restaurant/restaurant_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/filter/filter_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';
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
      required this.filterModel,
      required this.location});

  final bool specialOffers;
  final bool allTypesOfBranches;
  final int? selectedTab;
  final bool fromFilter;
  final FilterModel? filterModel;
  final LatLng? location;

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  int? _selectedTab;
  bool _isGuest = false;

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
    // _getData();
    checkIsGuest();
    isOnMyWayEnable();
  }

  Future<void> checkIsGuest() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final isGuest = prefs.getBool(AppConstants.IS_GUEST_KEY) ?? false;
    if (!mounted) return;
    setState(() {
      _isGuest = isGuest;
    });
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

  bool _isBranchEligible(BranchModel branch) {
    final isReceiving = branch.receiving ?? false;
    switch (_selectedTab) {
      case 1:
        return isReceiving;
      case 2:
        return (branch.carDelivering ?? false) && isReceiving;
      case 3:
        return (branch.tableBooking ?? false) && isReceiving;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        if (widget.specialOffers) {
          return RestaurantCubit()
            ..getSpecialOfferBranches(location: widget.location);
        } else if (widget.allTypesOfBranches || widget.fromFilter) {
          return RestaurantCubit()
            ..getAllBranches(
              isFilter: widget.fromFilter,
              filterModel: widget.filterModel,
              location: widget.location,
            );
        } else {
          return RestaurantCubit()..getBranches(location: widget.location);
        }
      },
      child: DefaultTabController(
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
              if (!_isGuest)
                if (isOnMyWayActive == true) OnMayWayIcon(),
              const SizedBox(width: 8),
              if (!_isGuest)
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
                    return GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => const NotificationsScreen())),
                        child: NotificationIcon(isRead: hasUnreadMessages));
                  },
                ),
              const SizedBox(width: 8),
            ],
          ),
          // floatingActionButton: FloatingButton(
          //   location: widget.location,
          // ),
          body: BlocConsumer<RestaurantCubit, RestaurantState>(
            listener: (context, state) {
              if (state.isError) {
                if (state.statusCode == 401) {
                  Navigator.pushAndRemoveUntil(
                      context,
                      CupertinoPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false);
                }
              }
            },
            builder: (context, state) {
              if (state.isLoading) {
                return Center(
                  child: const AppProgressBar(),
                );
              } else if (state.isError) {
                return Center(
                  child: Text(
                    state.errorMessage.toString(),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                );
              }

              filterList =
                  (state.branches ?? []).where(_isBranchEligible).toList();

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: CustomTabBar(
                            onTap: (value) {
                              // if (_isGuest) {
                              //   showLoginRequiredDialog(context);
                              //   return;
                              // }
                              _selectedTab = value;
                              setState(() {});
                            },
                            tabs: _tabs,
                            selectedTab: widget.selectedTab,
                          ),
                        ),
                        IconContainer(
                          onTap: () {
                            // if (_isGuest) {
                            //   showLoginRequiredDialog(context);
                            //   return;
                            // }
                            Navigator.push(
                                context,
                                CupertinoPageRoute(
                                    builder: (_) => FilterScreen(
                                          location: widget.location,
                                        )));
                          },
                          iconPath: 'filter'.toSvg,
                          iconColor: Theme.of(context).primaryColor,
                        )
                      ],
                    ),
                    Expanded(
                      child: (filterList.isEmpty)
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
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              itemCount: filterList.length,
                              itemBuilder: (context, index) {
                                final branch = filterList[index];
                                return BlocProvider<BranchCubit>(
                                  create: (context) => BranchCubit(),
                                  child: RestaurantCard(
                                    key: ValueKey(branch.id),
                                    branch: branch,
                                    isGuest: _isGuest,
                                    showLoginDialog: () {
                                      showLoginRequiredDialog(context);
                                    },
                                  ),
                                );
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) =>
                                      const SizedBox.shrink(),
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
