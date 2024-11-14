import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';
import 'package:jai/features/widgets/custom_packages/divider/half_and_quarter_divider.dart';
import 'package:quiver/strings.dart';

class ReservationDetailsWidget extends StatelessWidget {
  const ReservationDetailsWidget({super.key, this.languageCode});

  final String? languageCode;

  @override
  Widget build(BuildContext context) {
    final cubit = ReservationCubit.get(context);
    final reservation = cubit.reservation;
    return Column(
      children: [
        Row(
          children: [
            Text(
              tr('reservation_details'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const Divider(),
        // DetailsRow(
        //   title: tr('the_table'),
        //   data: '${tr('table')} (${reservation.tableId})',
        //   languageCode: languageCode,
        // ),
        // const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('reservation_date'),
          data: reservation.date ?? '',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('time'),
          data:
              '${reservation.timeFrom?.split(':').first} ${num.parse(reservation.timeFrom!.split(':').first) >= 12 ? tr('pm') : tr('am')}',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('table_position'),
          data: reservation.tablePosition ?? '',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('members_count'),
          data: '${reservation.membersCount} ${tr('members')}',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('notes'),
          data: isNotBlank(reservation.notes)
              ? reservation.notes ?? ''
              : tr('nothing'),
          languageCode: languageCode,
        ),
      ],
    );
  }
}
