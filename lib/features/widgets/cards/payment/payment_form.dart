import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/payment/available_payment_way_card.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';

class PaymentForm extends StatefulWidget {
  const PaymentForm(
      {super.key,
      this.onSaveCard,
      required this.onCardHolderNameSaved,
      required this.onCardNumbersSaved,
      required this.onExpiryDateSaved,
      required this.onPayMethodSelected,
      required this.onCCVSaved});

  final Function(bool)? onSaveCard;
  final String? Function(String?) onCardNumbersSaved;
  final String? Function(String?) onCardHolderNameSaved;
  final String? Function(String?) onExpiryDateSaved;
  final String? Function(String?) onCCVSaved;
  final String? Function(String?) onPayMethodSelected;

  @override
  State<PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<PaymentForm> {
  final TextEditingController _dateController = TextEditingController();
  String? _date = DateFormat('yyyy-MM-dd', 'en').format(DateTime.now());
  DateTime? date;
  String? _selectedMethod;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('available_payment_ways'),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                AvailablePaymentWayCard(
                  onTap: () {
                    _selectedMethod = 'visa';
                    widget.onPayMethodSelected(_selectedMethod);
                    setState(() {});
                  },
                  selected: _selectedMethod == 'visa',
                  assetPath: 'visa'.toPng,
                ),
                AvailablePaymentWayCard(
                  onTap: () {
                    _selectedMethod = 'mastercard';
                    widget.onPayMethodSelected(_selectedMethod);
                    setState(() {});
                  },
                  selected: _selectedMethod == 'mastercard',
                  assetPath: 'mastercard'.toPng,
                ),
                AvailablePaymentWayCard(
                  onTap: () {
                    _selectedMethod = 'mada';
                    widget.onPayMethodSelected(_selectedMethod);
                    setState(() {});
                  },
                  selected: _selectedMethod == 'mada',
                  assetPath: 'mada'.toPng,
                ),
                // AvailablePaymentWayCard(
                //   onTap: () {
                //     _selectedMethod = 'applepay';
                //     widget.onPayMethodSelected(_selectedMethod);
                //     setState(() {});
                //   },
                //   selected: _selectedMethod == 'applepay',
                //   assetPath: 'applepay'.toPng,
                // ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InputFormField(
            above: true,
            isShowRequired: true,
            labelText: tr('card_holder_name'),
            keyboardType: TextInputType.text,
            onSaved: widget.onCardHolderNameSaved,
            validator: Validator(
              rules: [
                RequiredRule(
                    validationMessage: tr('card_holder_name_validation')),
              ],
            ).call,
          ),
          const SizedBox(height: 12),
          InputFormField(
            above: true,
            isShowRequired: true,
            labelText: tr('card_number'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSaved: widget.onCardNumbersSaved,
            validator: Validator(
              rules: [
                RequiredRule(validationMessage: tr('card_number_validation')),
              ],
            ).call,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: InputFormField(
                  controller: _dateController,
                  onTap: () async {
                    date = await showMonthPicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(DateTime.now().year + 10),
                        monthPickerDialogSettings: MonthPickerDialogSettings(
                          dialogSettings:
                              PickerDialogSettings(locale: context.locale),
                          buttonsSettings: PickerButtonsSettings(
                            selectedMonthBackgroundColor:
                                Theme.of(context).primaryColor,
                            selectedMonthTextColor: Theme.of(context).cardColor,
                          ),
                        ));

                    if (date != null) {
                      _date = DateFormat('yy/MM', 'en').format(date!);
                      _dateController.text = _date ?? "";
                    }
                    setState(() {});
                  },
                  above: true,
                  readOnly: true,
                  isShowRequired: true,
                  onSaved: widget.onExpiryDateSaved,
                  labelText: tr('expiry_date'),
                  validator: Validator(
                    rules: [
                      RequiredRule(
                          validationMessage: tr('expiry_date_validation')),
                    ],
                  ).call,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: InputFormField(
                  above: true,
                  isShowRequired: true,
                  labelText: 'CCV',
                  onSaved: widget.onCCVSaved,
                  maxLength: 3,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: Validator(
                    rules: [
                      RequiredRule(validationMessage: tr('ccv_validation')),
                      MinLengthRule(3,
                          validationMessage: tr('ccv_length_validation')),
                    ],
                  ).call,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // if (widget.onSaveCard != null)
          //   CheckboxTitled(
          //     onTap: () {
          //       _saveCard = !_saveCard;
          //       setState(() {});
          //       widget.onSaveCard!(_saveCard);
          //     },
          //     title: tr('save_card'),
          //     selected: _saveCard,
          //   ),
        ],
      ),
    );
  }
}
