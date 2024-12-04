import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/open_location_widget.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart' as branches_state;
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/orders/orders_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/filter/filter_screen.dart';
import 'package:jai/features/screens/map/map_screen.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/nav/screens/search_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/screens/restaurants/restaurants_screen.dart';
import 'package:jai/features/widgets/cards/base/title_widget.dart';
import 'package:jai/features/widgets/cards/home/order_type_card.dart';
import 'package:jai/features/widgets/cards/home/reorder_card.dart';
import 'package:jai/features/widgets/cards/home/restaurant_home_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../cubit/general/general_states.dart';
import '../../../../cubit/notification/notifications_states.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  String? _location;
  bool _isLoading = true;
  LatLng? _selectedLocation;
  bool? isOnMyWayActive = false;
  final Logger logger = Logger();

  @override
  void initState() {
    super.initState();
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

  _getData() async {
    final BranchesCubit branchesCubit = BranchesCubit.get(context);
    final LocationCubit locationCubit = LocationCubit.get(context);
    final OrdersCubit ordersCubit = OrdersCubit.get(context);
    final NotificationsCubit notificationCubit =
        NotificationsCubit.get(context);

    notificationCubit.getNotifications();
    GeneralCubit.get(context).getSliders();
    await _getLocation(searchedLocation: locationCubit.selectedLocation);

    await branchesCubit.getBranches(location: locationCubit.selectedLocation);
    await ordersCubit.getOrders(isLastOrders: true);
    await branchesCubit.getSpecialOfferBranches(
        location: locationCubit.selectedLocation);
    _refreshController.refreshCompleted();
  }

  Future<LatLng?> getSavedLatLng() async {
    try {
      final sharedPreferences = await SharedPreferences.getInstance();

      final latitude =
          sharedPreferences.getDouble(AppConstants.userLocationLatitudeKey);
      final longitude =
          sharedPreferences.getDouble(AppConstants.userLocationLongitudeKey);

      if (latitude != null && longitude != null) {
        return LatLng(latitude, longitude);
      }
    } catch (e) {
      logger.d('Error retrieving saved LatLng: $e');
    }
    return null;
  }

  Future<void> _getLocation({LatLng? searchedLocation}) async {
    try {
      final LatLng? savedLocation = await getSavedLatLng();

      _isLoading = true;
      setState(() {});
      if (searchedLocation != null) {
        await Future.delayed(const Duration(milliseconds: 300));
        _selectedLocation = searchedLocation;
      } else {
        LocationPermission permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          Position position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high);

          if (savedLocation != null) {
            _selectedLocation = savedLocation;
          } else {
            _selectedLocation = LatLng(position.latitude, position.longitude);
          }
        }
      }
      if (!mounted) return;

      if (!mounted) return;
      context.read<LocationCubit>().selectedLocation = _selectedLocation;
      _location = await Utils.getLocationName(
        _selectedLocation?.latitude ?? 29.9728896,
        _selectedLocation?.longitude ?? 31.2377344,
      );
      _isLoading = false;
      if (mounted) {
        setState(() {});
      } else {
        _isLoading = false;
        if (mounted) setState(() {});
      }
    } catch (e) {
      _isLoading = false;
      if (mounted) setState(() {});
    }
  }

  _showSearch() {
    showSearch(
      context: context,
      delegate: SearchScreen(BranchCubit()),
      query: "",
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BranchesCubit, branches_state.BranchesStates>(
      listener: (context, state) {
        if (state is branches_state.GetSpecialOfferBranchesErrorState) {
          showCustomSnackBar(state.message, context,
              isError: true, isToast: true);
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        } else if (state is branches_state.GetBranchesErrorState) {
          showCustomSnackBar(state.message, context,
              isError: true, isToast: true);
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        }
      },
      builder: (context, branchState) {
        final BranchesCubit branchesCubit = BranchesCubit.get(context);
        return BlocBuilder<OrdersCubit, OrdersStates>(
          builder: (context, ordersState) {
            final ordersCubit = OrdersCubit.get(context);
            return SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    'logo'.toSvg,
                                    height: 30,
                                    width: 20,
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.push(
                                            context,
                                            CupertinoPageRoute(
                                                builder: (_) => const MapScreen(
                                                      fromHome: true,
                                                    )));
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tr('current_location'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_DEFAULT,
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ),
                                          const SizedBox(height: 4),
                                          _isLoading
                                              ? SizedBox(
                                                  height: 20,
                                                  width: 20,
                                                  child: const AppProgressBar(),
                                                )
                                              : Text(
                                                  _selectedLocation == null
                                                      ? tr(
                                                          'failed_get_location')
                                                      : '$_location',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displayMedium
                                                      ?.copyWith(
                                                          fontSize: Dimensions
                                                              .FONT_SIZE_SMALL,
                                                          fontWeight:
                                                              FontWeight.w400),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                // const SizedBox(width: 8),
                                // InkWell(
                                // onTap: () async {
                                //   final searchedLocation = await Navigator.push(
                                //       context,
                                //       CupertinoPageRoute(
                                //           builder: (_) => const MapScreen()));
                                //
                                //   _getLocation(searchedLocation: searchedLocation);
                                // },
                                // child: SvgPicture.asset('map'.toSvg)),
                                const SizedBox(width: 8),
                                BlocBuilder<NotificationsCubit,
                                    NotificationsState>(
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
                                      onTap: () => _selectedLocation != null
                                          ? Navigator.push(
                                              context,
                                              CupertinoPageRoute(
                                                  builder: (_) =>
                                                      const NotificationsScreen()))
                                          : null,
                                      child: SvgPicture.asset(
                                        (hasUnreadMessages ?? false
                                                ? 'notifications'
                                                : 'bell-notification')
                                            .toSvg,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        isOnMyWayActive == true
                            ? InkWell(
                                onTap: () => _selectedLocation != null
                                    ? Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                            builder: (_) =>
                                                const YourDestinationScreen()))
                                    : null,
                                child: Image.asset(
                                  context.locale.languageCode == 'ar'
                                      ? 'on_your_way_ar_img'.toPng
                                      : 'on_your_way_img'.toPng,
                                  width: double.infinity,
                                ))
                            : const SizedBox.shrink(),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: BlocProvider<BranchCubit>(
                                create: (context) => BranchCubit(),
                                child: InputFormField(
                                  onTap: _showSearch,
                                  readOnly: true,
                                  enabled: _selectedLocation != null,
                                  fillColor: Theme.of(context).cardColor,
                                  hintText: tr('search_store'),
                                  prefixIcon: SvgPicture.asset(
                                    'search'.toSvg,
                                    matchTextDirection: true,
                                  ),
                                  onChanged: (search) {
                                    return null;
                                  },
                                  borderRadius: BorderRadius.circular(40),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconContainer(
                              onTap: () => _selectedLocation != null
                                  ? Navigator.push(
                                      context,
                                      CupertinoPageRoute(
                                          builder: (_) => const FilterScreen()))
                                  : null,
                              iconPath: 'filter'.toSvg,
                              iconColor: Theme.of(context).primaryColor,
                            )
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  if (_isLoading ||
                      // generalState
                      //     is general_state.GetSlidersLoadingState ||
                      branchState is branches_state.GetBranchesLoadingState ||
                      branchState is branches_state
                          .GetSpecialOfferBranchesLoadingState ||
                      ordersState is GetOrdersLoadingState)
                    Expanded(
                      child: const AppProgressBar(),
                    )
                  else
                    _selectedLocation == null
                        ? OpenLocationWidget(
                            onClick: _getLocation,
                          )
                        : Expanded(
                            child: SmartRefresher(
                              enablePullDown: true,
                              enablePullUp: false,
                              header: WaterDropHeader(
                                complete: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.done,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 15),
                                    Text(
                                      tr('refresh_completed'),
                                      style:
                                          const TextStyle(color: Colors.grey),
                                    )
                                  ],
                                ),
                              ),
                              controller: _refreshController,
                              onRefresh: _getData,
                              child: ListView(
                                physics: const BouncingScrollPhysics(),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Column(
                                      children: [
                                        BlocBuilder<GeneralCubit,
                                            GeneralStates>(
                                          builder: (context, state) {
                                            if (state
                                                is GetSlidersLoadingState) {
                                              return SizedBox(
                                                  height: 130,
                                                  child:
                                                      const AppProgressBar());
                                            } else if (state
                                                is GetSlidersSuccessState) {
                                              final showSlider =
                                                  state.sliderCount > 1;
                                              return state.sliderCount > 0
                                                  ? CarouselSlider.builder(
                                                      options: CarouselOptions(
                                                        height: 140,
                                                        viewportFraction:
                                                            state.sliderCount ==
                                                                    1
                                                                ? 1
                                                                : 5 / 6,
                                                        enableInfiniteScroll:
                                                            showSlider,
                                                        autoPlay: showSlider,
                                                        scrollDirection:
                                                            Axis.horizontal,
                                                      ),
                                                      itemCount:
                                                          state.sliderCount,
                                                      itemBuilder:
                                                          (BuildContext context,
                                                              int index,
                                                              int realIndex) {
                                                        return RepaintBoundary(
                                                          child: Container(
                                                            margin:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        4),
                                                            child: ClipRRect(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          20),
                                                              child:
                                                                  CachedNetworkImage(
                                                                imageUrl: state
                                                                        .sliders[
                                                                            index]
                                                                        .image ??
                                                                    '',
                                                                width: double
                                                                    .maxFinite,
                                                                cacheKey:
                                                                    'slider_$index',
                                                                height: 84,
                                                                fit: BoxFit
                                                                    .cover,
                                                                progressIndicatorBuilder:
                                                                    (context,
                                                                            url,
                                                                            downloadProgress) =>
                                                                        AppProgressBar(),
                                                                errorWidget: (context,
                                                                        url,
                                                                        error) =>
                                                                    const Icon(Icons
                                                                        .error),
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    )
                                                  : const SizedBox.shrink();
                                            } else {
                                              return const SizedBox.shrink();
                                            }
                                          },
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            if (branchesCubit
                                                        .specialOfferBranches
                                                        ?.isNotEmpty ==
                                                    true ||
                                                branchesCubit
                                                        .branches?.isNotEmpty ==
                                                    true) ...{
                                              OrderTypeCard(
                                                onTap: () => Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                        builder: (_) =>
                                                            const RestaurantsScreen(
                                                                allTypesOfBranches:
                                                                    true,
                                                                selectedTab:
                                                                    0))),
                                                title: tr('all'),
                                                assetPath: 'type_all'.toSvg,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge!,
                                              ),
                                              OrderTypeCard(
                                                onTap: () => Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                        builder: (_) =>
                                                            const RestaurantsScreen(
                                                                allTypesOfBranches:
                                                                    true,
                                                                selectedTab:
                                                                    1))),
                                                title: tr('pick_up'),
                                                assetPath:
                                                    'type_receiving'.toSvg,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .labelMedium!,
                                              ),
                                              OrderTypeCard(
                                                onTap: () => Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                        builder: (_) =>
                                                            const RestaurantsScreen(
                                                                allTypesOfBranches:
                                                                    true,
                                                                selectedTab:
                                                                    2))),
                                                title: tr('to_car'),
                                                assetPath: 'type_car'.toSvg,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .headlineSmall!,
                                              ),
                                              OrderTypeCard(
                                                onTap: () => Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                        builder: (_) =>
                                                            const RestaurantsScreen(
                                                                allTypesOfBranches:
                                                                    true,
                                                                selectedTab:
                                                                    3))),
                                                title: tr('booking'),
                                                assetPath: 'type_booking'.toSvg,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .headlineMedium!,
                                              ),
                                            }
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (branchesCubit.specialOfferBranches
                                              ?.isNotEmpty ==
                                          true ||
                                      branchesCubit.branches?.isNotEmpty ==
                                          true) ...{
                                    if (branchesCubit
                                            .specialOfferBranches?.isNotEmpty ??
                                        false) ...{
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: TitleWidget(
                                          onTap: () => Navigator.push(
                                              context,
                                              CupertinoPageRoute(
                                                  builder: (_) =>
                                                      const RestaurantsScreen(
                                                          specialOffers:
                                                              true))),
                                          title: tr('special_offers'),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      SizedBox(
                                        height: 200.h,
                                        child: ListView(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          scrollDirection: Axis.horizontal,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8),
                                          children: branchesCubit
                                                  .specialOfferBranches
                                                  ?.take(5)
                                                  .map((branch) =>
                                                      BlocProvider<BranchCubit>(
                                                        create: (_) =>
                                                            BranchCubit(),
                                                        child:
                                                            RestaurantHomeCard(
                                                                key: ValueKey(
                                                                    branch.id),
                                                                branch: branch),
                                                      ))
                                                  .toList() ??
                                              [],
                                        ),
                                      ),
                                    },
                                    if (branchesCubit.branches?.isNotEmpty ??
                                        false) ...{
                                      const SizedBox(height: 6),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child: TitleWidget(
                                          onTap: () => Navigator.push(
                                              context,
                                              CupertinoPageRoute(
                                                  builder: (_) =>
                                                      const RestaurantsScreen())),
                                          title: tr('stores'),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 210.h,
                                        child: ListView(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          scrollDirection: Axis.horizontal,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8),
                                          children: branchesCubit.branches
                                                  ?.take(5)
                                                  .map((branch) => BlocProvider<
                                                          BranchCubit>(
                                                      create: (_) =>
                                                          BranchCubit(),
                                                      child: RestaurantHomeCard(
                                                          key: ValueKey(
                                                              branch.id),
                                                          branch: branch)))
                                                  .toList() ??
                                              [],
                                        ),
                                      ),
                                    },
                                    if (ordersCubit.lastOrders
                                            ?.where(
                                                (order) => order.statusId == 4)
                                            .isNotEmpty ??
                                        false) ...{
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16),
                                        child:
                                            TitleWidget(title: tr('reorder')),
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        height: 74.h,
                                        child: ListView(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          scrollDirection: Axis.horizontal,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8),
                                          children: ordersCubit.lastOrders
                                                  ?.where((order) =>
                                                      order.statusId == 4)
                                                  .map((order) => Row(
                                                        children: [
                                                          BlocProvider<
                                                                  BranchCubit>(
                                                              create: (_) =>
                                                                  BranchCubit(),
                                                              child: ReorderCard(
                                                                  key: ValueKey(
                                                                      order.id),
                                                                  order:
                                                                      order)),
                                                          const SizedBox(
                                                              width: 8),
                                                        ],
                                                      ))
                                                  .toList() ??
                                              [],
                                        ),
                                      ),
                                    },
                                  } else ...{
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 32, vertical: 100),
                                      child: Center(
                                        child: Text(
                                          tr('no_branches_found'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                  fontSize: Dimensions
                                                      .FONT_SIZE_EXTRA_LARGE,
                                                  fontWeight: FontWeight.w600),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    )
                                  },
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                          ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
