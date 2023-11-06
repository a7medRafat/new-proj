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
import 'package:jai/features/widgets/cards/base/custom_data_row.dart';
import 'package:jai/features/widgets/cards/base/order_details_restaurant_widget.dart';
import 'package:jai/features/widgets/cards/base/status_card.dart';
import 'package:jai/features/widgets/cards/orders/order_details/car_details_widget.dart';
import 'package:jai/features/widgets/cards/orders/order_details/order_details_widget.dart';
import 'package:jai/features/widgets/cards/orders/order_details/price_details_widget.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/features/widgets/pop_ups/action_done_popup.dart';
import 'package:screenshot/screenshot.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen(
      {super.key, this.isCarReceiving = false, this.isHistory = false});

  final bool isCarReceiving;
  final bool isHistory;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  bool _arrived = false;
  bool _canceled = false;

  final ScreenshotController _screenshotController = ScreenshotController();

  _takeAndShareScreenshot() {
    final String languageCode = context.locale.languageCode;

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
          CustomDataRow(
            title: tr('status'),
            tileWidget: StatusCard(
              title: tr('processing'),
              color: Theme.of(context)
                  .textTheme
                  .headlineMedium!
                  .color!
                  .withOpacity(0.1),
              textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                  fontWeight: FontWeight.w400),
            ),
          ),
          CustomDataRow(
            title: tr('receive_way'),
            tileWidget: StatusCard(
              title: widget.isCarReceiving ? tr('car_deliver') : tr('receive'),
              textStyle: (widget.isCarReceiving
                      ? Theme.of(context).textTheme.bodyLarge
                      : Theme.of(context).textTheme.bodySmall)
                  ?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w400),
              color: (widget.isCarReceiving
                      ? Theme.of(context).textTheme.bodyLarge!.color!
                      : Theme.of(context).colorScheme.secondary)
                  .withOpacity(0.2),
            ),
            isLast: true,
          ),
          12.ph,
          if (widget.isCarReceiving) ...{
            const CarDetailsWidget(),
            24.ph,
          },
          OrderDetailsWidget(languageCode: languageCode),
          24.ph,
          PriceDetailsWidget(languageCode: languageCode),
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
            tr('order_details'),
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
                    '${tr('order_number')}:',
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
            CustomDataRow(
              title: tr('status'),
              tileWidget: StatusCard(
                title: tr('processing'),
                color: Theme.of(context)
                    .textTheme
                    .headlineMedium!
                    .color!
                    .withOpacity(0.1),
                textStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    fontWeight: FontWeight.w400),
              ),
            ),
            CustomDataRow(
              title: tr('receive_way'),
              tileWidget: StatusCard(
                title:
                    widget.isCarReceiving ? tr('car_deliver') : tr('receive'),
                textStyle: (widget.isCarReceiving
                        ? Theme.of(context).textTheme.bodyLarge
                        : Theme.of(context).textTheme.bodySmall)
                    ?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w400),
                color: (widget.isCarReceiving
                        ? Theme.of(context).textTheme.bodyLarge!.color!
                        : Theme.of(context).colorScheme.secondary)
                    .withOpacity(0.2),
              ),
              isLast: true,
            ),
            12.ph,
            if (widget.isCarReceiving) ...{
              const CarDetailsWidget(),
              24.ph,
            },
            const OrderDetailsWidget(),
            24.ph,
            const PriceDetailsWidget(),
            if (!widget.isHistory && !_canceled && !_arrived) ...{
              48.ph,
              Row(
                children: [
                  if (widget.isCarReceiving && !_arrived)
                    Expanded(
                      child: CustomButton(
                        onTap: () {
                          _arrived = true;
                          setState(() {});

                          showDialog(
                              context: context,
                              builder: (_) => ActionDonePopUp(
                                  title: tr('arrival_confirmed')));
                          // final snackBar = SnackBar(
                          //   content: Center(
                          //     child: Text(
                          //       tr('arrival_confirmed'),
                          //       style: Theme.of(context)
                          //           .textTheme
                          //           .displaySmall
                          //           ?.copyWith(
                          //               fontSize: Dimensions.FONT_SIZE_LARGE,
                          //               fontWeight: FontWeight.w400),
                          //     ),
                          //   ),
                          //   backgroundColor:
                          //       Theme.of(context).textTheme.headlineMedium?.color,
                          //   behavior: SnackBarBehavior.floating,
                          //   shape: const StadiumBorder(),
                          // );
                          // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                        },
                        hasVibration: true,
                        title: tr('confirm_arrival'),
                        color:
                            Theme.of(context).textTheme.headlineMedium?.color,
                      ),
                    ),
                  if (widget.isCarReceiving && !_arrived) 10.pw,
                  Expanded(
                    child: CustomButton(
                      onTap: () async {
                        _canceled = await showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              builder: (builder) => const CancelBottomSheet(),
                            ) ??
                            false;
                        setState(() {});
                      },
                      hasVibration: true,
                      title: tr('cancel_order'),
                      color: Theme.of(context).colorScheme.background,
                      textStyle: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_LARGE,
                              fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            },
          ],
        ),
      ),
    );
  }
}
