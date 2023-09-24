import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/utils/values_via_data.dart';
import 'package:jai/features/screens/tables/table_details_screen.dart';
import 'package:jai/features/widgets/cards/tables/table_asset_widget.dart';
import 'package:jai/features/widgets/pop_ups/change_status_popup.dart';

class TableCard extends StatelessWidget {
  const TableCard({super.key, required this.status, required this.membersNum});

  final String status;
  final int membersNum;

  @override
  Widget build(BuildContext context) {
    TextStyle? textStyle = getStatusTextStyle(context, status);
    return InkWell(
      onTap: () => Navigator.push(
          context,
          CupertinoPageRoute(
              builder: (_) =>
                  TableDetailsScreen(status: status, membersNum: membersNum))),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: textStyle?.color?.withOpacity(0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                TableAssetWidget(membersNum: membersNum),
                16.pw,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${tr('order_number')}:',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w400),
                          ),
                          TextSpan(
                            text: ' 29',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    5.ph,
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
                      child: Row(
                        children: [
                          Text(
                            tr(status),
                            style: textStyle?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w700),
                          ),
                          if (status != 'canceled' && status != 'done') ...{
                            8.pw,
                            SvgPicture.asset(
                              'arrow_down'.toSvg,
                              color: textStyle?.color,
                            ),
                          },
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '24-09-2023',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w700),
                ),
                2.ph,
                Text(
                  '02:00 ${tr('pm')}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w700),
                ),
                // 5.ph,
                // Text(
                //   '2 ${tr('member')}',
                //   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                //       fontSize: Dimensions.FONT_SIZE_DEFAULT,
                //       fontWeight: FontWeight.w400),
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
