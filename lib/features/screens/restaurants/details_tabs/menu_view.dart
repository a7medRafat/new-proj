import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_card.dart';

class MenuView extends StatefulWidget {
  const MenuView({super.key, required this.onCartAdded});

  final Function(bool) onCartAdded;

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  int _selectedTab = 0;

  final List<String> tabs = [
    'الأكثر طلبا',
    'اطباق متنوعة',
    'الشوربة',
    'السلطات',
    'وجبات الأطفال',
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          Row(
            children: [
              16.pw,
              SvgPicture.asset('menu_circle'.toSvg),
              Expanded(
                child: TabBar(
                  isScrollable: true,
                  indicatorPadding: EdgeInsets.zero,
                  indicatorSize: TabBarIndicatorSize.label,
                  padding: EdgeInsets.zero,
                  indicatorColor:
                      Theme.of(context).textTheme.headlineSmall?.color,
                  onTap: (value) {
                    _selectedTab = value;
                    setState(() {});
                  },
                  tabs: tabs
                      .map((tab) => Tab(
                              child: Text(
                            tab,
                            style: (tabs[_selectedTab] == tab
                                    ? Theme.of(context).textTheme.headlineSmall
                                    : Theme.of(context).textTheme.bodyLarge)
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_SMALL,
                                    fontWeight: FontWeight.w700),
                          )))
                      .toList(),
                ),
              ),
            ],
          ),
          22.ph,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                MealCard(onCartAdded: widget.onCartAdded),
                MealCard(onCartAdded: widget.onCartAdded),
                MealCard(onCartAdded: widget.onCartAdded),
                MealCard(onCartAdded: widget.onCartAdded),
                MealCard(onCartAdded: widget.onCartAdded),
                MealCard(onCartAdded: widget.onCartAdded),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
