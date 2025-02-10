import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/status_color.dart';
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
        : ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 20, bottom: 80),
            itemCount: reservations?.length ?? 0,
            itemBuilder: (context, index) {
              final reservation = reservations![index];

              if (reservation.statusId != 1) {
                return const SizedBox();
              }

              return BlocProvider<ReservationCubit>(
                create: (_) => ReservationCubit(reservation),
                child: ReservationCard(
                  key: ValueKey(reservation.id),
                  reservation: reservation,
                  statusTextStyle: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(
                        color:getStatusReservationColor(reservation.statusId, context) ,
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w700),
                  statusBorderColor: getStatusReservationBorderColor(
                      reservation.statusId, context),
                ),
              );
            });
  }
}
