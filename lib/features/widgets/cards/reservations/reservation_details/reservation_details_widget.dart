import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';
import 'package:jai/features/widgets/custom_packages/divider/half_and_quarter_divider.dart';

class ReservationDetailsWidget extends StatelessWidget {
  const ReservationDetailsWidget({super.key, this.languageCode});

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
        DetailsRow(
          title: tr('the_table'),
          data: '${tr('table')} (5)',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('reservation_date'),
          data: '14/05/2023',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('time'),
          data: '11.00 ${tr('am')}',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('table_position'),
          data: tr('outside'),
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('members_count'),
          data: '5 ${tr('members')}',
          languageCode: languageCode,
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('notes'),
          data: tr('nothing'),
          languageCode: languageCode,
        ),
      ],
    );
  }
}
