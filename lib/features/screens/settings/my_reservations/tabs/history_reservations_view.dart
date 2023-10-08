import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/screens/settings/my_reservations/reservation_details_screen.dart';
import 'package:jai/features/widgets/cards/reservations/reservation_card.dart';

class HistoryReservationsView extends StatelessWidget {
  const HistoryReservationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: [
        ReservationCard(
          onTap: () => Navigator.push(
              context,
              CupertinoPageRoute(
                  builder: (_) =>
                      const ReservationDetailsScreen(isHistory: true))),
          status: tr('came'),
          statusTextStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w700),
          statusBackgroundColor: Theme.of(context)
              .textTheme
              .headlineMedium!
              .color!
              .withOpacity(0.1),
        ),
        ReservationCard(
          onTap: () => Navigator.push(
              context,
              CupertinoPageRoute(
                  builder: (_) =>
                      const ReservationDetailsScreen(isHistory: true))),
          status: tr('canceled'),
          statusTextStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w700),
          statusBackgroundColor:
              Theme.of(context).textTheme.bodySmall!.color!.withOpacity(0.1),
        ),
      ],
    );
  }
}
