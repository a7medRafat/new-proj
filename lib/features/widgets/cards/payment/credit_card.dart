import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';

class CreditCard extends StatelessWidget {
  const CreditCard(
      {super.key,
      required this.index,
      required this.onDelete,
      this.onTap,
      this.onCVVChanged,
      this.selected = false,
      required this.groupTag});

  final int index;
  final VoidCallback? onTap;
  final Function(int) onDelete;
  final String? Function(String?)? onCVVChanged;
  final bool selected;
  final String groupTag;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Slidable(
        key: ValueKey(index.toString()),
        groupTag: groupTag,
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          children: [
            // SlidableAction(
            //   onPressed: (_) {},
            //   autoClose: true,
            //   key: ValueKey(index.toString()),
            //   borderRadius: BorderRadius.horizontal(
            //     left: context.locale.languageCode == 'ar'
            //         ? const Radius.circular(20)
            //         : const Radius.circular(0),
            //     right: context.locale.languageCode == 'en'
            //         ? const Radius.circular(20)
            //         : const Radius.circular(0),
            //   ),
            //   backgroundColor: Theme.of(context).colorScheme.secondary,
            //   foregroundColor: Theme.of(context).cardColor,
            //   icon: Icons.delete_outline,
            //   label: tr('delete'),
            // ),
            Expanded(
              child: InkWell(
                onTap: () => onDelete(index),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.horizontal(
                      left: context.locale.languageCode == 'ar'
                          ? const Radius.circular(20)
                          : const Radius.circular(0),
                      right: context.locale.languageCode == 'en'
                          ? const Radius.circular(20)
                          : const Radius.circular(0),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'delete'.toSvg,
                        color: Theme.of(context).cardColor,
                      ),
                      2.ph,
                      Text(
                        tr('delete'),
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight:
                  Radius.circular(context.locale.languageCode == 'ar' ? 10 : 0),
              topLeft:
                  Radius.circular(context.locale.languageCode == 'en' ? 10 : 0),
              bottomRight:
                  Radius.circular(context.locale.languageCode == 'ar' ? 10 : 0),
              bottomLeft:
                  Radius.circular(context.locale.languageCode == 'en' ? 10 : 0),
            ),
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border.all(
                color: selected
                    ? Theme.of(context).primaryColor
                    : Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  tr('card_ending_with', namedArgs: {'number': '8766'}),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
              ),
              if (selected) ...{
                10.pw,
                Expanded(
                  flex: 1,
                  child: InputFormField(
                    onChanged: onCVVChanged,
                    hasConstraints: false,
                    maxLength: 3,
                    obscure: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    // validator: Validator(
                    //   rules: [
                    //     RequiredRule(validationMessage: tr('ccv_validation')),
                    //     MinLengthRule(3,
                    //         validationMessage: tr('ccv_length_validation')),
                    //   ],
                    // ),
                    borderColor: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}
