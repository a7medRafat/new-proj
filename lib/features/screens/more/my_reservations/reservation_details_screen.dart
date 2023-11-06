import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/map/your_destination_screen.dart';
import 'package:jai/features/screens/notifications/notifications_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/cancel_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/order_details_restaurant_widget.dart';
import 'package:jai/features/widgets/cards/reservations/reservation_details/reservation_details_widget.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:screenshot/screenshot.dart';

class ReservationDetailsScreen extends StatefulWidget {
  const ReservationDetailsScreen({super.key, this.isHistory = false});

  final bool isHistory;

  @override
  State<ReservationDetailsScreen> createState() =>
      _ReservationDetailsScreenState();
}

class _ReservationDetailsScreenState extends State<ReservationDetailsScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  bool _canceled = false;

  _takeAndShareScreenshot() {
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
                  '${tr('reservation_number')}:',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
                4.pw,
                Text(
                  '100097',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w700),
                ),
                12.pw,
                SvgPicture.asset(
                  'clock'.toSvg,
                  color: Theme.of(context).colorScheme.secondary,
                  height: 16,
                  width: 16,
                ),
                4.pw,
                Text(
                  '06/11/2023 9.00 ${tr('am')}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          24.ph,
          OrderDetailRestaurantWidget(isHistory: widget.isHistory),
          24.ph,
          ReservationDetailsWidget(languageCode: languageCode),
        ],
      ),
    );

    takeAndShareScreenshot(
        context: context,
        child: child,
        screenshotController: _screenshotController);
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
      controller: _screenshotController,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            tr('reservation_details'),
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
        body: ListView(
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
                    '${tr('reservation_number')}:',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w400),
                  ),
                  4.pw,
                  Text(
                    '100097',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w700),
                  ),
                  12.pw,
                  SvgPicture.asset(
                    'clock'.toSvg,
                    color: Theme.of(context).colorScheme.secondary,
                    height: 16,
                    width: 16,
                  ),
                  4.pw,
                  Text(
                    '06/11/2023 9.00 ${tr('am')}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
            24.ph,
            OrderDetailRestaurantWidget(
                isHistory: widget.isHistory, onShare: _takeAndShareScreenshot),
            24.ph,
            const ReservationDetailsWidget(),
            12.ph,
            if (!widget.isHistory && !_canceled) ...{
              48.ph,
              CustomButton(
                onTap: () async {
                  _canceled = await showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (builder) =>
                            const CancelBottomSheet(isReservation: true),
                      ) ??
                      false;
                  setState(() {});
                },
                hasVibration: true,
                title: tr('cancel_reservation'),
                color: Theme.of(context).colorScheme.background,
                textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    fontWeight: FontWeight.w700),
              ),
            },
          ],
        ),
      ),
    );
  }
}
