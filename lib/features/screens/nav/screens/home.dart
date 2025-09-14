import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/dialog_utils.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/notification_icon.dart';
import 'package:jai/core/widgets/open_location_widget.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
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
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/nav/screens/search_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/screens/restaurants/restaurants_screen.dart';
import 'package:jai/features/widgets/cards/base/title_widget.dart';
import 'package:jai/features/widgets/cards/home/home_banner.dart';
import 'package:jai/features/widgets/cards/home/on_my_way_banner.dart';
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
  bool _isGuest = false;
  final Logger logger = Logger();

  @override
  void initState() {
    super.initState();
    _getData();
    isOnMyWayEnable();
    checkIsGuest();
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
    _refreshController.refreshCompleted();
  }

Future<void> _getLocation({LatLng? searchedLocation}) async {
  try {
    _isLoading = true;
    if (mounted) setState(() {});

    // لو فيه موقع متبحث عنه مسبقًا، نستخدمه مباشرة
    if (searchedLocation != null) {
      _selectedLocation = searchedLocation;
    } else {
      // نطلب صلاحية الموقع بدون أي رسائل مخصصة
      LocationPermission permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // نوقف التحميل بدون أي محاولة توجيه المستخدم
        _isLoading = false;
        setState(() {});
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        _selectedLocation = LatLng(position.latitude, position.longitude);
      }
    }

    if (mounted) {
      LocationCubit.get(context).selectedLocation = _selectedLocation;
    }

    if (_selectedLocation != null) {
      _location = await Utils.getLocationName(
        _selectedLocation!.latitude,
        _selectedLocation!.longitude,
      );
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  } catch (e) {
    _isLoading = false;
    if (mounted) setState(() {});
  }
}
Widget buildLocationFallback() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('location_unavailable'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          tr('we_need_location_to_show_nearby'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => _getData(),
          child: Text(tr('try_again')),
        )
      ],
    ),
  );
}


  void _showLocationSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr("location_access_denied"),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w800)),
        content: Text(tr("enable_permissions_from_settings"),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr("cancel")),
          ),
          TextButton(
            onPressed: () {
              Geolocator.openAppSettings();
              Navigator.pop(context);
            },
            child: Text(tr("open_settings")),
          ),
        ],
      ),
    );
  }

  void _showLocationDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('location_required'),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w800)),
        content: Text(tr("enable_location_services"),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr("okay")),
          ),
        ],
      ),
    );
  }

  void _navigateToRestaurants(int selectedTab) {
    Navigator.push(
        context,
        CupertinoPageRoute(
            builder: (_) => RestaurantsScreen(
                  location: _selectedLocation,
                  filterModel: null,
                  allTypesOfBranches: true,
                  selectedTab: selectedTab,
                )));
  }

  _showSearch() {
  showSearch(
    context: context,
    delegate: SearchScreen(
      branchCubit: BranchCubit(),
      isGuest: _isGuest,
      showLoginDialog: () {
        showLoginRequiredDialog(context);
      },
    ),
    query: "",
  );
}


  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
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
              child: Container(
                padding: const EdgeInsetsDirectional.only(bottom: 28.0),
                child: Column(
                  spacing: 8,
                  children: [
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        spacing: 8,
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
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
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
                                    const SizedBox(width: 20),
                                  ],
                                ),
                              ),
                              if (!_isGuest)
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
                                          hasUnreadMessages =
                                              state.unreadMessages;
                                        }
                                        return GestureDetector(
                                            onTap: () => _selectedLocation !=
                                                    null
                                                ? Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                        builder: (_) =>
                                                            const NotificationsScreen()))
                                                : null,
                                            child: NotificationIcon(
                                                isRead: hasUnreadMessages));
                                      },
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          if (isOnMyWayActive == true)
                            OnMyWayBanner(
                              isClickable: _selectedLocation != null,
                              onClick: () {
                                if (_isGuest) {
                                  showLoginRequiredDialog(context);
                                  return;
                                }
                                // التصرف الأساسي
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                    builder: (_) => YourDestinationScreen(),
                                  ),
                                );
                              },
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: BlocProvider<BranchCubit>(
                                  create: (context) => BranchCubit(),
                                  child: InputFormField(
                                    onTap: () {
                                      _showSearch();
                                    },
                                    readOnly: true,
                                    enabled: _selectedLocation != null,
                                    fillColor: Theme.of(context).cardColor,
                                    hintText: tr('search_store'),
                                    prefixIcon: SvgPicture.asset(
                                      'search'.toSvg,
                                      matchTextDirection: true,
                                    ),
                                    borderRadius: BorderRadius.circular(40),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconContainer(
                                onTap: () {
                                  // if (_isGuest) {
                                  //   showLoginRequiredDialog(context);
                                  //   return;
                                  // }
                                  if (_selectedLocation != null) {
                                    Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                            builder: (_) => FilterScreen(
                                                  location: _selectedLocation,
                                                )));
                                  }
                                },
                                iconPath: 'filter'.toSvg,
                                iconColor: Theme.of(context).primaryColor,
                              )
                            ],
                          ),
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
                              onClick: () {
                                _getData();
                              },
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
                                        spacing: 8,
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
                                                        options:
                                                            CarouselOptions(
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
                                                            (BuildContext
                                                                    context,
                                                                int index,
                                                                int realIndex) {
                                                          return RepaintBoundary(
                                                              child: HomeBanner(
                                                            imgUrl: state
                                                                .sliders[index]
                                                                .image,
                                                            index: index,
                                                          ));
                                                        },
                                                      )
                                                    : const SizedBox.shrink();
                                              } else {
                                                return const SizedBox.shrink();
                                              }
                                            },
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              if (branchesCubit
                                                          .homeSpecialOfferBranches
                                                          ?.isNotEmpty ==
                                                      true ||
                                                  branchesCubit.branches
                                                          ?.isNotEmpty ==
                                                      true) ...{
                                                OrderTypeCard(
                                                  onTap: () =>
                                                      _navigateToRestaurants(0),
                                                  // onTap: () => Navigator.push(
                                                  //     context,
                                                  //     CupertinoPageRoute(
                                                  //         builder: (_) =>
                                                  //             RestaurantsScreen(
                                                  //               location:
                                                  //                   _selectedLocation,
                                                  //               filterModel:
                                                  //                   null,
                                                  //               allTypesOfBranches:
                                                  //                   true,
                                                  //               selectedTab: 0,
                                                  //             ))),
                                                  title: tr('all'),
                                                  assetPath: 'type_all'.toSvg,
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge!,
                                                ),
                                                OrderTypeCard(
                                                  onTap: () =>
                                                      _navigateToRestaurants(1),
                                                  // onTap: () => Navigator.push(
                                                  //     context,
                                                  //     CupertinoPageRoute(
                                                  //         builder: (_) =>
                                                  //             RestaurantsScreen(
                                                  //                 location:
                                                  //                     _selectedLocation,
                                                  //                 filterModel:
                                                  //                     null,
                                                  //                 allTypesOfBranches:
                                                  //                     true,
                                                  //                 selectedTab:
                                                  //                     1))),
                                                  title: tr('pick_up'),
                                                  assetPath:
                                                      'type_receiving'.toSvg,
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .labelMedium!,
                                                ),
                                                OrderTypeCard(
                                                  onTap: () =>
                                                      _navigateToRestaurants(2),
                                                  // onTap: () => Navigator.push(
                                                  //     context,
                                                  //     CupertinoPageRoute(
                                                  //         builder: (_) =>
                                                  //             RestaurantsScreen(
                                                  //                 location:
                                                  //                     _selectedLocation,
                                                  //                 filterModel:
                                                  //                     null,
                                                  //                 allTypesOfBranches:
                                                  //                     true,
                                                  //                 selectedTab:
                                                  //                     2))),
                                                  title: tr('to_car'),
                                                  assetPath: 'type_car'.toSvg,
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .headlineSmall!,
                                                ),
                                                OrderTypeCard(
                                                  onTap: () =>
                                                      _navigateToRestaurants(3),
                                                  // onTap: () => Navigator.push(
                                                  //     context,
                                                  //     CupertinoPageRoute(
                                                  //         builder: (_) =>
                                                  //             RestaurantsScreen(
                                                  //                 location:
                                                  //                     _selectedLocation,
                                                  //                 filterModel:
                                                  //                     null,
                                                  //                 allTypesOfBranches:
                                                  //                     true,
                                                  //                 selectedTab:
                                                  //                     3))),
                                                  title: tr('booking'),
                                                  assetPath:
                                                      'type_booking'.toSvg,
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
                                    if (branchesCubit.homeSpecialOfferBranches
                                                ?.isNotEmpty ==
                                            true ||
                                        branchesCubit.branches?.isNotEmpty ==
                                            true) ...{
                                      if (branchesCubit.homeSpecialOfferBranches
                                              ?.isNotEmpty ??
                                          false) ...{
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16),
                                          child: TitleWidget(
                                            onTap: () => Navigator.push(
                                                context,
                                                CupertinoPageRoute(
                                                    builder: (_) =>
                                                        RestaurantsScreen(
                                                            location:
                                                                _selectedLocation,
                                                            filterModel: null,
                                                            specialOffers:
                                                                true))),
                                            title: tr('special_offers'),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 200.h,
                                          child: ListView(
                                            physics:
                                                const BouncingScrollPhysics(),
                                            scrollDirection: Axis.horizontal,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8),
                                            children: branchesCubit
                                                    .homeSpecialOfferBranches
                                                    ?.take(5)
                                                    .map((branch) =>
                                                        BlocProvider<
                                                            BranchCubit>(
                                                          create: (_) =>
                                                              BranchCubit(),
                                                          child:
                                                              RestaurantHomeCard(
                                                                isGuest: _isGuest,
                                                                  key: ValueKey(
                                                                      branch
                                                                          .id),
                                                                  branch:
                                                                      branch),
                                                        ))
                                                    .toList() ??
                                                [],
                                          ),
                                        ),
                                      },
                                      if (branchesCubit.branches?.isNotEmpty ??
                                          false) ...{
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16),
                                          child: TitleWidget(
                                            onTap: () => Navigator.push(
                                                context,
                                                CupertinoPageRoute(
                                                    builder: (_) =>
                                                        RestaurantsScreen(
                                                          location:
                                                              _selectedLocation,
                                                          filterModel: null,
                                                        ))),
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
                                                        child:
                                                            RestaurantHomeCard(
                                                              isGuest: _isGuest,
                                                                key: ValueKey(
                                                                    branch.id),
                                                                branch:
                                                                    branch)))
                                                    .toList() ??
                                                [],
                                          ),
                                        ),
                                      },
                                      if (ordersCubit.lastOrders
                                              ?.where((order) =>
                                                  order.statusId == 4)
                                              .isNotEmpty ??
                                          false) ...{
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16),
                                          child:
                                              TitleWidget(title: tr('reorder')),
                                        ),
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
                                                                        order
                                                                            .id),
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
                                            tr('no_branches_found', namedArgs: {
                                              'client_name':
                                                  "${AuthCubit.get(context).currentUser?.name?.split(' ').firstOrNull}"
                                            }),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyLarge
                                                ?.copyWith(
                                                    fontSize: Dimensions
                                                        .FONT_SIZE_EXTRA_LARGE,
                                                    fontWeight:
                                                        FontWeight.w600),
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
              ),
            );
          },
        );
      },
    );
  }
}
