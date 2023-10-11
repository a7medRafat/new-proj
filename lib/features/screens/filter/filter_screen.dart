import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/filter/filter_type_selector.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  final List<String> _types = [];
  double _rating = 4;
  RangeValues _selectedRange = const RangeValues(1, 5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('filter'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
                minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('type'),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_LARGE,
                            fontWeight: FontWeight.w700),
                      ),
                      12.ph,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterTypeSelector(
                            onTap: () {
                              if (_types.contains('cafe')) {
                                _types.removeWhere(
                                    (dietary) => dietary == 'cafe');
                                setState(() {});
                                return;
                              }
                              _types.add('cafe');
                              setState(() {});
                            },
                            selected: _types.contains('cafe'),
                            title: 'كافيه',
                          ),
                          FilterTypeSelector(
                            onTap: () {
                              if (_types.contains('turkish_food')) {
                                _types.removeWhere(
                                    (dietary) => dietary == 'turkish_food');
                                setState(() {});
                                return;
                              }
                              _types.add('turkish_food');
                              setState(() {});
                            },
                            selected: _types.contains('turkish_food'),
                            title: 'اكل تركي',
                          ),
                          FilterTypeSelector(
                            onTap: () {
                              if (_types.contains('cafe2')) {
                                _types.removeWhere(
                                    (dietary) => dietary == 'cafe2');
                                setState(() {});
                                return;
                              }
                              _types.add('cafe2');
                              setState(() {});
                            },
                            selected: _types.contains('cafe2'),
                            title: 'كافيه',
                          ),
                          FilterTypeSelector(
                            onTap: () {
                              if (_types.contains('turkish_food2')) {
                                _types.removeWhere(
                                    (dietary) => dietary == 'turkish_food2');
                                setState(() {});
                                return;
                              }
                              _types.add('turkish_food2');
                              setState(() {});
                            },
                            selected: _types.contains('turkish_food2'),
                            title: 'اكل تركي',
                          ),
                          FilterTypeSelector(
                            onTap: () {
                              if (_types.contains('cafe3')) {
                                _types.removeWhere(
                                    (dietary) => dietary == 'cafe3');
                                setState(() {});
                                return;
                              }
                              _types.add('cafe3');
                              setState(() {});
                            },
                            selected: _types.contains('cafe3'),
                            title: 'كافيه',
                          ),
                          FilterTypeSelector(
                            onTap: () {
                              if (_types.contains('turkish_food3')) {
                                _types.removeWhere(
                                    (dietary) => dietary == 'turkish_food3');
                                setState(() {});
                                return;
                              }
                              _types.add('turkish_food3');
                              setState(() {});
                            },
                            selected: _types.contains('turkish_food3'),
                            title: 'اكل تركي',
                          ),
                        ],
                      ),
                      26.ph,
                      Text(
                        tr('rate'),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_LARGE,
                            fontWeight: FontWeight.w700),
                      ),
                      12.ph,
                      Row(
                        children: [
                          RatingBar(
                            initialRating: 4,
                            direction: Axis.horizontal,
                            allowHalfRating: true,
                            itemSize: 20,
                            itemCount: 5,
                            glow: false,
                            ratingWidget: RatingWidget(
                              full: SvgPicture.asset(
                                'star_filled'.toSvg,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              half: SvgPicture.asset(
                                'star_half'.toSvg,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              empty: SvgPicture.asset(
                                'star'.toSvg,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                            itemPadding:
                                const EdgeInsets.symmetric(horizontal: 5),
                            onRatingUpdate: (rating) {
                              _rating = rating;
                              setState(() {});
                            },
                          ),
                          10.pw,
                          Text(
                            '$_rating ${tr('stars')}',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      26.ph,
                      Text(
                        tr('distance'),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_LARGE,
                            fontWeight: FontWeight.w700),
                      ),
                      12.ph,
                      RangeSlider(
                        values: _selectedRange,
                        onChanged: (value) {
                          _selectedRange = value;
                          setState(() {});
                        },
                        min: 0,
                        max: 10,
                        divisions: 10,
                        labels: RangeLabels(
                            '${_selectedRange.start} ${tr('km')}',
                            '${_selectedRange.end} ${tr('km')}'),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_selectedRange.start} ${tr('km')}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${_selectedRange.end} ${tr('km')}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  color: Theme.of(context).cardColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          onTap: () {},
                          title: tr('apply'),
                        ),
                      ),
                      12.pw,
                      Expanded(
                        child: CustomButton(
                          onTap: () => Navigator.pop(context),
                          title: tr('cancel'),
                          color: Theme.of(context).colorScheme.background,
                          textStyle: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                  fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
