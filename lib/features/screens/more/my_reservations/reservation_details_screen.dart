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
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/cubit/reservations/reservations_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/cancel_reservation_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/order_details_restaurant_widget.dart';
import 'package:jai/features/widgets/cards/base/status_card.dart';
import 'package:jai/features/widgets/cards/reservations/reservation_details/reservation_details_widget.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReservationDetailsScreen extends StatefulWidget {
  const ReservationDetailsScreen({super.key, required this.reservationId});
  final int? reservationId;
  @override
  State<ReservationDetailsScreen> createState() =>
      _ReservationDetailsScreenState();
}

class _ReservationDetailsScreenState extends State<ReservationDetailsScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  bool _canceled = false;

  _takeAndShareScreenshot() {
    final cubit = ReservationCubit.get(context);
    final reservation = cubit.reservation;
    final String languageCode = context.locale.languageCode;

    final Widget child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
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
                  '${tr('reservation_status')}:',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
                const SizedBox(width: 4),
                StatusCard(
                  title: reservation.status ?? '',
                  textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w700),
                  color: Theme.of(context)
                      .textTheme
                      .bodyLarge!
                      .color!
                      .withValues(alpha: 0.2),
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
                  // '06/11/2023 9.00 ${tr('am')}',
                  DateFormat('dd/MM/y', 'en')
                      .format(reservation.createdAt ?? DateTime.now()),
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
              orderStatus: reservation.statusId ?? 1,
              branch: reservation.branch!,
            ),
          ),
          const SizedBox(height: 24),
          ReservationDetailsWidget(
            languageCode: languageCode,
            reservation: reservation,
          ),
        ],
      ),
    );

    takeAndShareScreenshot(
        context: context,
        child: child,
        link:
            'https://www.google.com/maps/search/?api=1&query=${reservation.branch?.addressLat},${reservation.branch?.addressLong}',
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
    final cubit = ReservationCubit.get(context);

    cubit.getReservationDetails(widget.reservationId);
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
      controller: _screenshotController,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ColorsManager.scaffoldBackgroundColor,
          title: Text(
            tr('reservation_details'),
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
        body: BlocConsumer<ReservationCubit, ReservationsStates>(
          listener: (context, state) {
            if (state is GetReservationDetailsErrorState) {
              showCustomSnackBar(state.message, context, isError: true);
              Navigator.pop(context);
              if (state.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            }
            if (state is CancelReservationErrorState) {
              showCustomSnackBar(state.message, context);
              if (state.statusCode == 401) {
                Navigator.pushAndRemoveUntil(
                    context,
                    CupertinoPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false);
              }
            } else if (state is CancelReservationSuccessState) {
              _canceled = true;
              final reservationsCubit = ReservationsCubit.get(context);
              reservationsCubit.getReservations();
            }
          },
          builder: (context, state) {
            final cubit = ReservationCubit.get(context);
            final reservation = cubit.reservation;

            if (reservation.branch == null) {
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
                        '${tr('reservation_status')}:',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w400),
                      ),
                      const SizedBox(width: 4),
                      StatusCard(
                        title: reservation.status ?? '',
                        textStyle: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_SMALL,
                                fontWeight: FontWeight.w700),
                        color: Theme.of(context)
                            .textTheme
                            .bodyLarge!
                            .color!
                            .withValues(alpha: 0.2),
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
                        DateFormat('dd/MM/y', 'en')
                            .format(reservation.createdAt ?? DateTime.now()),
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
                    branch: reservation.branch!,
                    orderStatus: reservation.statusId ?? 1,
                    onShare: _takeAndShareScreenshot,
                  ),
                ),
                const SizedBox(height: 24),
                if (state is GetReservationDetailsLoadingState) ...{
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: const AppProgressBar(),
                  ),
                } else ...{
                  ReservationDetailsWidget(
                    reservation: reservation,
                  ),
                  const SizedBox(height: 12),
                  if (reservation.statusId == 1 && !_canceled) ...{
                    const SizedBox(height: 48),
                    state is CancelReservationLoadingState
                        ? AppProgressBar()
                        : CustomButton(
                            onTap: () async {
                              _canceled = await showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.transparent,
                                    isScrollControlled: true,
                                    builder: (builder) => BlocProvider<
                                            ReservationCubit>.value(
                                        value: cubit,
                                        child:
                                            const CancelReservationBottomSheet()),
                                  ) ??
                                  false;
                              setState(() {});
                            },
                            hasVibration: true,
                            title: tr('cancel_reservation'),
                            textStyle: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    color: Colors.white,
                                    fontSize: Dimensions.FONT_SIZE_LARGE,
                                    fontWeight: FontWeight.w700),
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
