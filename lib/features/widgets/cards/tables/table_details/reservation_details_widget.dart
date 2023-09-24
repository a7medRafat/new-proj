import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';

class ReservationDetailsWidget extends StatelessWidget {
  const ReservationDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('reservation_details'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        const Divider(),
        20.ph,
        DetailsRow(
          title: tr('reservation_number'),
          data: '#3',
        ),
        DetailsRow(
          title: tr('name'),
          data: 'Ahmed Hassan',
        ),
        DetailsRow(
          title: tr('phone_number'),
          data: '053644421',
          // dataAssetPath: 'phone',
          isClickableLauncher: true,
        ),
        DetailsRow(
          title: tr('day'),
          data: 'الأربعاء 16 يونيو 2023',
          isSecondaryColor: true,
        ),
        DetailsRow(
          title: tr('time'),
          data: '04.00 ${tr('pm')}',
          isSecondaryColor: true,
        ),
        DetailsRow(
          title: tr('members_number'),
          data: '2 ${tr('member')}',
        ),
        DetailsRow(
          title: tr('table_position'),
          data: 'داخلية',
        ),
        DetailsRow(
          title: tr('table_type'),
          data: 'عائلية',
        ),
      ],
    );
  }
}
