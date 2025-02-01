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
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/cubit/orders/orders_cubit.dart';
import 'package:jai/cubit/orders/orders_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/cancel_order_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/custom_data_row.dart';
import 'package:jai/features/widgets/cards/base/order_details_restaurant_widget.dart';
import 'package:jai/features/widgets/cards/base/status_card.dart';
import 'package:jai/features/widgets/cards/orders/order_details/car_details_widget.dart';
import 'package:jai/features/widgets/cards/orders/order_details/order_details_widget.dart';
import 'package:jai/features/widgets/cards/orders/order_details/price_details_widget.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/pop_ups/action_done_popup.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool _canceled = false;

  final ScreenshotController _screenshotController = ScreenshotController();

  _takeAndShareScreenshot() {
    final String languageCode = context.locale.languageCode;
    final cubit = OrderCubit.get(context);
    final order = cubit.order;

    final Widget child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            // width: double.maxFinite,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${tr('order_number')}:',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
                const SizedBox(width: 4),
                Text(
                  '#${order.id}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 12),
                Row(
                  textDirection: Directionality.of(
                      context), // This respects the current locale's direction
                  children: [
                    SvgPicture.asset(
                      'clock'.toSvg,
                      color: Theme.of(context).colorScheme.secondary,
                      height: 16,
                      width: 16,
                    ),
                    const SizedBox(width: 4), // Space between icon and text
                    Text(
                      order.date ?? '',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w400,
                          ),
                    ),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 24),
          BlocProvider<BranchCubit>(
              create: (_) => BranchCubit(),
              child: OrderDetailRestaurantWidget(
                  orderStatus: order.statusId ?? 1, branch: order.branch!)),
          const SizedBox(height: 24),
          CustomDataRow(
            title: tr('status'),
            tileWidget: StatusCard(
              title: order.status ?? '',
              color: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .color!
                  .withValues(alpha: 0.1),
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                  fontWeight: FontWeight.w400),
            ),
          ),
          CustomDataRow(
            title: tr('receive_way'),
            tileWidget: StatusCard(
              title: order.deliveryType ?? '',
              textStyle: (order.deliveryTypeId == 2
                      ? Theme.of(context).textTheme.bodyLarge
                      : Theme.of(context).textTheme.bodySmall)
                  ?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w400),
              color: (order.deliveryTypeId == 2
                      ? Theme.of(context).textTheme.bodyLarge!.color!
                      : Theme.of(context).colorScheme.secondary)
                  .withValues(alpha: 0.2),
            ),
            isLast: true,
          ),
          const SizedBox(height: 12),
          CustomDataRow(
            title: tr('preparing_time'),
            tileWidget: StatusCard(
              title:
                  '${order.processingTime} ${order.processingTime == 1 ? tr('minute') : tr('minutes')}',
              textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w400),
              color: Colors.transparent,
            ),
            isLast: true,
          ),
          const SizedBox(height: 12),
          if (order.deliveryTypeId == 2 && order.car != null) ...{
            CarDetailsWidget(car: order.car!),
            const SizedBox(height: 24),
          },
          OrderDetailsWidget(
            languageCode: languageCode,
            order: cubit.order,
          ),
          const SizedBox(height: 24),
          PriceDetailsWidget(languageCode: languageCode, order: cubit.order),
        ],
      ),
    );
    takeAndShareScreenshot(
        context: context,
        child: child,
        link:
            'https://www.google.com/maps/search/?api=1&query=${order.branch?.addressLat},${order.branch?.addressLong}',
        screenshotController: _screenshotController);
  }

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
    final cubit = OrderCubit.get(context);

    cubit.getOrderDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
      controller: _screenshotController,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ColorsManager.scaffoldBackgroundColor,
          title: Text(
            tr('order_details'),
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
        body: BlocConsumer<OrderCubit, OrdersStates>(
          listener: (context, state) {
            if (state is GetOrderDetailsErrorState) {
              showCustomSnackBar(state.message, context, isError: true);
              Navigator.pop(context);
              if (state.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            }
          },
          builder: (context, state) {
            final cubit = OrderCubit.get(context);
            final ordersCubit = OrdersCubit.get(context);
            final order = cubit.order;

            if (order.branch == null) {
              return const AppProgressBar();
            }
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              physics: const BouncingScrollPhysics(),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${tr('order_number')}:',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w400),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${order.id}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 12),
                      SvgPicture.asset(
                        'clock'.toSvg,
                        color: Theme.of(context).colorScheme.secondary,
                        height: 16,
                        width: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        order.date ?? '',
                        // '06/11/2023 9.00 ${tr('am')}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                BlocProvider<BranchCubit>(
                  create: (_) => BranchCubit(),
                  child: OrderDetailRestaurantWidget(
                      orderStatus: order.statusId ?? 1,
                      branch: order.branch!,
                      // isHistory: order.statusId != 1 && order.statusId != 2,
                      onShare: _takeAndShareScreenshot),
                ),
                const SizedBox(height: 24),
                CustomDataRow(
                  title: tr('status'),
                  tileWidget: StatusCard(
                    title: order.status ?? '',
                    color: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .color!
                        .withValues(alpha: 0.1),
                    textStyle: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                            fontWeight: FontWeight.w400),
                  ),
                ),
                CustomDataRow(
                  title: tr('receive_way'),
                  tileWidget: StatusCard(
                    title: order.deliveryType ?? '',
                    textStyle: (order.deliveryTypeId == 2
                            ? Theme.of(context).textTheme.bodyLarge
                            : Theme.of(context).textTheme.bodySmall)
                        ?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w400),
                    color: (order.deliveryTypeId == 2
                            ? Theme.of(context).textTheme.bodyLarge!.color!
                            : Theme.of(context).colorScheme.secondary)
                        .withValues(alpha: 0.2),
                  ),
                  isLast: true,
                ),
                const SizedBox(height: 12),
                CustomDataRow(
                  title: tr('preparing_time'),
                  tileWidget: StatusCard(
                    title:
                        '${order.processingTime} ${order.processingTime == 1 ? tr('minute') : tr('minutes')}',
                    textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w400),
                    color: Colors.transparent,
                  ),
                  isLast: true,
                ),
                const SizedBox(height: 12),
                if (order.deliveryTypeId == 2 && order.car != null) ...{
                  CarDetailsWidget(car: order.car!),
                  const SizedBox(height: 24),
                },
                if (state is GetOrderDetailsLoadingState) ...{
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: const AppProgressBar(),
                  ),
                } else ...{
                  OrderDetailsWidget(
                    languageCode: context.locale.languageCode,
                    order: cubit.order,
                  ),
                  const SizedBox(height: 24),
                  PriceDetailsWidget(order: order),
                  if ((order.statusId == 1
                      // || order.statusId == 2
                      ) &&
                      !_canceled) ...{
                    // &&
                    //                       !_canceled &&
                    //                       !(order.arrived ?? false)
                    const SizedBox(height: 48),
                    BlocConsumer<OrderCubit, OrdersStates>(
                      listener: (context, state) {
                        if (state is ConfirmArrivalErrorState) {
                          showCustomSnackBar(state.message, context);
                          if (state.statusCode == 401) {
                            Navigator.pushAndRemoveUntil(
                                context,
                                CupertinoPageRoute(
                                    builder: (_) => const LoginScreen()),
                                (route) => false);
                          }
                        } else if (state is ConfirmArrivalSuccessState) {
                          order.arrived = true;
                          ordersCubit.getOrders();
                          showDialog(
                              context: context,
                              builder: (_) => ActionDonePopUp(
                                  title: tr('arrival_confirmed')));
                        }
                      },
                      builder: (context, state) {
                        if (state is ConfirmArrivalLoadingState) {
                          return const AppProgressBar();
                        }
                        return Column(
                          children: [
                            Row(
                              children: [
                                if ((order.deliveryTypeId == 2 ||
                                        order.deliveryTypeId == 1) &&
                                    !(order.arrived ?? false) &&
                                    order.car != null)
                                  Expanded(
                                    child: CustomButton(
                                      onTap: cubit.confirmArrival,
                                      hasVibration: true,
                                      title: tr('confirm_arrival'),
                                      color: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.color,
                                    ),
                                  ),
                                if ((
                                        // order.deliveryTypeId == 2 ||
                                        order.deliveryTypeId == 1) &&
                                    !(order.arrived ?? false) &&
                                    order.car != null)
                                  const SizedBox(width: 10),
                                Expanded(
                                  child: CustomButton(
                                    onTap: () async {
                                      _canceled = await showModalBottomSheet(
                                            context: context,
                                            backgroundColor: Colors.transparent,
                                            isScrollControlled: true,
                                            builder: (builder) => BlocProvider<
                                                    OrderCubit>.value(
                                                value: cubit,
                                                child:
                                                    const CancelOrderBottomSheet()),
                                          ) ??
                                          false;
                                      setState(() {});
                                    },
                                    hasVibration: true,
                                    title: tr('cancel_order'),
                                    color:
                                        Theme.of(context).colorScheme.surface,
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            if (order.isRefundable == false) ...{
                              const SizedBox(height: 12),
                              Text(
                                tr('refund_not_available'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                        fontWeight: FontWeight.w400),
                              )
                            }
                          ],
                        );
                      },
                    ),
                  },
                },
              ],
            );
          },
        ),
      ),
    );
  }
}
