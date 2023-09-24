import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/tables/table_asset_widget.dart';
import 'package:jai/features/widgets/cards/tables/table_details/status_card.dart';
import 'package:jai/features/widgets/pop_ups/change_status_popup.dart';

class TableDetailsCard extends StatelessWidget {
  const TableDetailsCard(
      {super.key, required this.status, required this.membersNum});

  final String status;
  final int membersNum;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            TableAssetWidget(membersNum: membersNum),
            16.pw,
            Text(
              'عائلية',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        InkWell(
            onTap: status == 'canceled' ||
                    status == 'delivered' ||
                    status == 'done'
                ? null
                : () => showDialog(
                    context: context,
                    builder: (_) => ChangeStatusPopUp(
                          selectedOption: status,
                          options: const [
                            'pending',
                            'done',
                            'not_attend',
                            'cancel_reservation',
                          ],
                        )),
            child: StatusCard(status: status)),
      ],
    );
  }
}
