import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';
import 'package:jai/features/widgets/custom_packages/divider/half_and_quarter_divider.dart';
import 'package:jai/models/reservation_model.dart';
import 'package:quiver/strings.dart';

class ReservationDetailsWidget extends StatelessWidget {
  const ReservationDetailsWidget(
      {super.key, this.languageCode, required this.reservation});
  final ReservationModel reservation;
  final String? languageCode;

  @override
  Widget build(BuildContext context) {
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
          dataAssetPath: 'clock',
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('time'),
          data: reservation.timeFrom.toString(),
          languageCode: languageCode,
          dataAssetPath: 'calendar',
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('table_position'),
          data: reservation.tablePosition ?? '',
          languageCode: languageCode,
          dataAssetPath: 'location',
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('members_count'),
          data: '${reservation.membersCount} ${tr('members')}',
          languageCode: languageCode,
          dataAssetPath: 'number_customers',
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('notes'),
          data: isNotBlank(reservation.notes)
              ? reservation.notes ?? ''
              : tr('nothing'),
          languageCode: languageCode,
          dataAssetPath: 'note',
        ),
      ],
    );
  }
}
