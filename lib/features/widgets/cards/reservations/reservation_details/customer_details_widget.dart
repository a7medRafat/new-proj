import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/base/details_row.dart';
import 'package:jai/features/widgets/custom_packages/divider/half_and_quarter_divider.dart';
import 'package:jai/models/reservation_model.dart';

class CustomerDetailsWidget extends StatelessWidget {
  const CustomerDetailsWidget(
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
              tr('customer_details'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const Divider(),
        DetailsRow(
          title: tr('name'),
          data: reservation.name ?? '',
          languageCode: languageCode,
          dataAssetPath: 'user',
        ),
        const HalfAndQuarterDivider(),
        DetailsRow(
          title: tr('phone'),
          data: reservation.phone.toString(),
          languageCode: languageCode,
          dataAssetPath: 'phone',
        ),
      ],
    );
  }
}
