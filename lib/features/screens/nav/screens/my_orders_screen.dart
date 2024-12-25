import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/orders/orders_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/more/my_orders/tabs/current_orders_view.dart';
import 'package:jai/features/screens/more/my_orders/tabs/history_orders_view.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/custom_packages/animations/tween_animation.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key, this.fromNav = false});

  final bool fromNav;

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  final List<String> tabs = [
    tr('current'),
    tr('history'),
  ];

  int _selectedTab = 0;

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

  bool? isOnMyWayActive = false;

  _getData() async {
    final OrdersCubit cubit = OrdersCubit.get(context);

    cubit.getOrders();
    _refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ColorsManager.scaffoldBackgroundColor,
          title: Text(
            tr('my_orders'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                fontWeight: FontWeight.w700),
          ),
          leading: widget.fromNav ? null : const Back(),
          elevation: 0,
          actions: [
            isOnMyWayActive == true
                ? InkWell(
                    onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                            builder: (_) => const YourDestinationScreen())),
                    child: SvgPicture.asset('route'.toSvg))
                : const SizedBox.shrink(),
            // const SizedBox(width: 8),
            // InkWell(
            // onTap: () => Navigator.push(context,
            //     CupertinoPageRoute(builder: (_) => const MapScreen())),
            // child: SvgPicture.asset('map'.toSvg)),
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
        body: SmartRefresher(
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
                  style: const TextStyle(color: Colors.grey),
                )
              ],
            ),
          ),
          controller: _refreshController,
          onRefresh: _getData,
          child: BlocConsumer<OrdersCubit, OrdersStates>(
            listener: (context, state) {
              if (state is GetOrdersErrorState) {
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
            builder: (context, state) {
              OrdersCubit cubit = OrdersCubit.get(context);
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                      child: Builder(
                        builder: (context) {
                          if (state is GetOrdersLoadingState) {
                            return AppProgressBar();
                          } else if (state is GetOrdersSuccessState) {
                            if (cubit.orders?.isEmpty ?? true) {
                              return Center(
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
                              );
                            } else {
                              return _selectedTab == 0
                                  ? TweenAnimation(
                                      key: ValueKey(_selectedTab),
                                      child: const CurrentOrdersView(),
                                    )
                                  : TweenAnimation(
                                      key: ValueKey(_selectedTab),
                                      child: const HistoryOrdersView(),
                                    );
                            }
                          } else if (state is GetOrdersErrorState) {
                            return Center(
                              child: Text(
                                state.message,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            );
                          } else {
                            return SizedBox.shrink();
                          }
                        },
                      ),
                    )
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
