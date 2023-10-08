import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/screens/settings/my_reservations/reservation_details_screen.dart';
import 'package:jai/features/widgets/cards/reservations/reservation_card.dart';

class CurrentReservationsView extends StatelessWidget {
  const CurrentReservationsView({super.key});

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
                  builder: (_) => const ReservationDetailsScreen())),
          status: tr('reserved'),
          statusTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w700),
          statusBackgroundColor:
              Theme.of(context).textTheme.bodyLarge!.color!.withOpacity(0.2),
        ),
      ],
    );
  }
}
