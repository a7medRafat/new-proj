import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/custom_packages/easy_date_timeline/easy_date_timeline.dart';

class DateWidget extends StatelessWidget {
  const DateWidget({super.key, this.onChanged, this.disabledDates});

  final Function(DateTime)? onChanged;
  final List<DateTime>? disabledDates;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('select_date'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_DEFAULT,
              fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: EasyDateTimeLine(
            headerProps: EasyHeaderProps(
                centerHeader: true,
                showSelectedDate: false,
                monthPickerType: MonthPickerType.switcher,
                selectedDateFormat: SelectedDateFormat.monthAndYear,
                monthStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w400)),
            activeColor: Theme.of(context).colorScheme.primary,
            dayProps: EasyDayProps(
              height: 80,
              activeDayStyle: DayStyle(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Theme.of(context).colorScheme.primary,
                ),
                dayNumStyle: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
                monthStrStyle: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w700),
                dayStrStyle: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w700),
              ),
              inactiveDayStyle: DayStyle(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: ColorsManager.surface,
                ),
                dayNumStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
                monthStrStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w700),
                dayStrStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w700),
              ),
              disabledDayStyle: DayStyle(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Theme.of(context)
                      .colorScheme
                      .surface
                      .withValues(alpha: 0.2),
                ),
                dayNumStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
                monthStrStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w700),
                dayStrStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w700),
              ),
              todayStyle: DayStyle(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: ColorsManager.surface,
                  border:
                      Border.all(color: Theme.of(context).colorScheme.primary),
                ),
                dayNumStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700),
                monthStrStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w700),
                dayStrStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w700),
              ),
            ),
            showSwitcherYear: true,
            disabledDates: disabledDates,
            locale: context.locale.languageCode,
            initialDate: DateTime.now(),
            onDateChange: onChanged,
          ),
        ),
      ],
    );
  }
}
