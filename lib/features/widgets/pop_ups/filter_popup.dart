import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/radio_selector_widget.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class FilterPopUp extends StatefulWidget {
  const FilterPopUp({super.key});

  @override
  State<FilterPopUp> createState() => _FilterPopUpState();
}

class _FilterPopUpState extends State<FilterPopUp> {
  final TextEditingController _generalDateController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  String? _startDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  final TextEditingController _endDateController = TextEditingController();
  String? _endDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  String? _selectedOption;
  DateTime? startDate; //
  DateTime? endDate; //

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // insetPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      contentPadding: const EdgeInsets.all(20),
      titlePadding: EdgeInsets.only(
          right: context.locale.languageCode == 'ar' ? 20 : 0,
          left: context.locale.languageCode == 'en' ? 20 : 0),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            tr('filter'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const Close()
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioSelectorWidget(
              onTap: (value) {
                _selectedOption = value;
                setState(() {});
              },
              title: 'all',
              selected: _selectedOption == 'all',
            ),
            const Divider(),
            RadioSelectorWidget(
              onTap: (value) {
                _selectedOption = value;
                setState(() {});
              },
              title: 'day',
              selected: _selectedOption == 'day',
            ),
            const Divider(),
            RadioSelectorWidget(
              onTap: (value) {
                _selectedOption = value;
                setState(() {});
              },
              title: 'choose_time_period',
              selected: _selectedOption == 'choose_time_period',
            ),
            if (_selectedOption == 'choose_time_period') ...{
              20.ph,
              InkWell(
                onTap: () async {
                  var results = await showCalendarDatePicker2Dialog(
                    context: context,
                    config: CalendarDatePicker2WithActionButtonsConfig(
                      calendarType: CalendarDatePicker2Type.range,
                    ),
                    dialogSize: const Size(325, 400),
                    value: [startDate, endDate],
                    borderRadius: BorderRadius.circular(15),
                  );

                  if (results != null && results.first != null) {
                    _startDate =
                        DateFormat('yyyy-MM-dd').format(results.first!);
                    startDate = results.first!;
                    _startDateController.text = _startDate ?? "";
                    _endDate = DateFormat('yyyy-MM-dd').format(results.last!);
                    endDate = results.last!;
                    _endDateController.text = _endDate ?? "";
                    _generalDateController.text =
                        '${_startDateController.text}   -   ${_endDateController.text}';
                    setState(() {});
                  }
                },
                child: Stack(
                  children: [
                    InputFormField(
                      above: true,
                      controller: _generalDateController,
                      textDirection: TextDirection.rtl,
                      readOnly: true,
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      suffixIcon: SvgPicture.asset('calendar'.toSvg),
                    ),
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: InputFormField(
                    //         above: true,
                    //         controller: _startDateController,
                    //         readOnly: true,
                    //         fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    //         keyboardType: TextInputType.emailAddress,
                    //         suffixIcon: SvgPicture.asset('calendar'.toSvg),
                    //       ),
                    //     ),
                    //     8.pw,
                    //     Expanded(
                    //       child: InputFormField(
                    //         above: true,
                    //         controller: _endDateController,
                    //         readOnly: true,
                    //         fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    //         keyboardType: TextInputType.emailAddress,
                    //         suffixIcon: SvgPicture.asset('calendar'.toSvg),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    Container(height: 44, color: Colors.transparent),
                  ],
                ),
              ),
            },
          ],
        ),
      ),
    );
  }
}
