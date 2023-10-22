import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/payment/payment_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/booking_table_view/date_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/booking_table_view/table_position_card.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/booking_table_view/time_widget.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/pop_ups/action_done_popup.dart';

class TableBookingView extends StatefulWidget {
  const TableBookingView({super.key, this.hasReservationFees = false});

  final bool hasReservationFees;

  @override
  State<TableBookingView> createState() => _TableBookingViewState();
}

class _TableBookingViewState extends State<TableBookingView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  bool _isLoading = false;
  String? _name;
  String? _phone;
  String? _membersCount;
  String? _notes;
  int _tablePosition = 1;

  _submit() async {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();
    try {
      _isLoading = true;
      setState(() {});
      // final fcmToken = await context.read<AppProvider>().getFCMToken();
      // if (!mounted) return;
      // await context.read<AuthProvider>().login(_phone!, _password!, fcmToken!);
      // if (!mounted) return;
      // _isLoading = false;
      // setState(() {});
      _isLoading = false;
      setState(() {});
      if (widget.hasReservationFees) {
        Navigator.push(
            context, CupertinoPageRoute(builder: (_) => const PaymentScreen()));
      } else {
        // showCustomSnackBar(tr('table_reserved_successfully'), context,
        //     isError: false);
        showDialog(
            context: context,
            builder: (_) => ActionDonePopUp(
                title: tr('table_reserved_successfully')));
        Navigator.pop(context);
      }
    } catch (e) {
      _isLoading = false;
      setState(() {});
      // showCustomSnackBar(readableError(e), context, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode:
          _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            12.ph,
            DateWidget(
              onChanged: (date) {},
              disabledDates: [
                DateTime.now().add(const Duration(days: 1)),
                DateTime.now().add(const Duration(days: 5)),
              ],
            ),
            16.ph,
            TimeWidget(
              onChanged: (time) {},
              disabledDates: const [
                '12:00',
                '4:00',
                '1:00',
              ],
            ),
            24.ph,
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  if (widget.hasReservationFees)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .secondary
                            .withOpacity(0.2),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        tr('table_fees', namedArgs: {'amount': '10'}),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  9.ph,
                  InputFormField(
                    above: true,
                    readOnly: _isLoading,
                    labelText: tr('full_name'),
                    hintText: tr('enter_full_name'),
                    suffixIcon: SvgPicture.asset('user'.toSvg),
                    onSaved: (name) => _name = name,
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('full_name_validation')),
                      ],
                    ),
                  ),
                  12.ph,
                  InputFormField(
                    above: true,
                    readOnly: _isLoading,
                    labelText: tr('phone'),
                    hintText: '543543543',
                    suffixIcon: SvgPicture.asset('phone'.toSvg),
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (phone) => _phone = phone,
                    validator: Validator(
                      rules: [
                        RequiredRule(validationMessage: tr('phone_validation')),
                      ],
                    ),
                  ),
                  12.ph,
                  Row(
                    children: [
                      Text(
                        tr('table_position'),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  6.ph,
                  Row(
                    children: [
                      TablePositionCard(
                        onTap: () => setState(() => _tablePosition = 1),
                        title: tr('inside'),
                        selected: _tablePosition == 1,
                      ),
                      19.pw,
                      TablePositionCard(
                        onTap: () => setState(() => _tablePosition = 2),
                        title: tr('outside'),
                        selected: _tablePosition == 2,
                      ),
                    ],
                  ),
                  12.ph,
                  InputFormField(
                    above: true,
                    readOnly: _isLoading,
                    labelText: tr('members_count'),
                    hintText: '0',
                    suffixIcon: SvgPicture.asset('members'.toSvg),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (membersCount) => _membersCount = membersCount,
                    validator: Validator(
                      rules: [
                        RequiredRule(
                            validationMessage: tr('members_count_validation')),
                      ],
                    ),
                  ),
                  12.ph,
                  InputFormField(
                    above: true,
                    readOnly: _isLoading,
                    maxLines: 3,
                    labelText: tr('notes'),
                    hintText: tr('add_notes'),
                    onChanged: (notes) => _notes = notes,
                  ),
                ],
              ),
            ),
            24.ph,
            CustomButton(
              onTap: _submit,
              title: tr('book_table'),
              assetPath: 'booking_calendar'.toSvg,
            ),
          ],
        ),
      ),
    );
  }
}
