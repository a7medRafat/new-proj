import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/features/widgets/cards/reservations/reservation_card.dart';

class CurrentReservationsView extends StatelessWidget {
  const CurrentReservationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final reservations = ReservationsCubit.get(context).reservations;
    return reservations
                ?.where((reservation) => reservation.statusId == 1)
                .isEmpty ??
            true
        ? Center(
            child: Text(
              tr('no_data'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w700),
            ),
          )
        : ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 20),
            children: reservations?.map((reservation) {
                  if (reservation.statusId != 1) {
                    return const SizedBox();
                  }
                  return BlocProvider<ReservationCubit>(
                    create: (_) => ReservationCubit(reservation),
                    child: ReservationCard(
                      statusTextStyle: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_SMALL,
                              fontWeight: FontWeight.w700),
                      statusBackgroundColor: Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color!
                          .withOpacity(0.2),
                    ),
                  );
                }).toList() ??
                [],
            // children: [
            //   ReservationCard(
            //     onTap: () => Navigator.push(
            //         context,
            //         CupertinoPageRoute(
            //             builder: (_) => const ReservationDetailsScreen())),
            //     status: tr('reserved'),
            //     statusTextStyle: Theme.of(context)
            //         .textTheme
            //         .bodyLarge
            //         ?.copyWith(
            //             fontSize: Dimensions.FONT_SIZE_SMALL,
            //             fontWeight: FontWeight.w700),
            //     statusBackgroundColor: Theme.of(context)
            //         .textTheme
            //         .bodyLarge!
            //         .color!
            //         .withOpacity(0.2),
            //   ),
            // ],
          );
  }
}
