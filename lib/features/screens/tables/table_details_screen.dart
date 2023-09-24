import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/tables/table_details/reservation_details_widget.dart';
import 'package:jai/features/widgets/cards/tables/table_details/table_details_card.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class TableDetailsScreen extends StatefulWidget {
  const TableDetailsScreen(
      {super.key, required this.status, required this.membersNum});

  final String status;
  final int membersNum;

  @override
  State<TableDetailsScreen> createState() => _TableDetailsScreenState();
}

class _TableDetailsScreenState extends State<TableDetailsScreen> {
  String? _notes;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).cardColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          tr('details'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TableDetailsCard(
                  status: widget.status, membersNum: widget.membersNum),
              24.ph,
              const ReservationDetailsWidget(),
              if (widget.status == 'pending') ...{
                24.ph,
                InkWell(
                  onTap: () {
                    _open = !_open;
                    setState(() {});
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('add_notes'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w700),
                      ),
                      SvgPicture.asset(
                        (_open ? 'arrow_up' : 'arrow_down').toSvg,
                        height: 10,
                        width: 10,
                      ),
                    ],
                  ),
                ),
                const Divider(),
                if (_open) ...{
                  20.ph,
                  InputFormField(
                    above: true,
                    labelText: tr('notes'),
                    hintText: tr('add_notes'),
                    maxLines: 2,
                    keyboardType: TextInputType.emailAddress,
                    onSaved: (notes) => _notes = notes,
                  ),
                  36.ph,
                  CustomButton(
                    onTap: () {},
                    title: tr('edit'),
                  ),
                },
              },
            ],
          ),
        ),
      ),
    );
  }
}
