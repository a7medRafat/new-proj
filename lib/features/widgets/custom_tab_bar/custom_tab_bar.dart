import 'package:flutter/material.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar({
    super.key,
    required this.onTap,
    required this.tabs,
    this.selectedTab,
    this.tabColor = ColorsManager.primaryTeal,
  });

  final List<String> tabs;
  final int? selectedTab;
  final Function(int) onTap;

  final Color tabColor;

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar>
    with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: widget.tabs.length,
        vsync: this,
        initialIndex: widget.selectedTab ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(2),
      width: double.infinity,
      decoration: BoxDecoration(
        color: widget.tabColor,
        borderRadius: BorderRadius.circular(30),
      ),
      alignment: Alignment.center,
      child: TabBar(
        controller: _tabController,
        // isScrollable: true,
        indicatorPadding: const EdgeInsets.only(),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        dividerColor: Colors.transparent,
        // dividerHeight: 0,
        padding: const EdgeInsets.only(),
        indicatorColor: Colors.transparent,
        // tabAlignment: TabAlignment.fill,
        indicatorSize: TabBarIndicatorSize.tab,
        onTap: (value) {
          widget.onTap(value);
          setState(() {});
        },
        indicator: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(50),
        ),
        tabs: widget.tabs
            .map((tab) => Tab(
                    child: FittedBox(
                  child: Text(
                    tab,
                    style: (widget.tabs[_tabController.index] == tab
                            ? Theme.of(context).textTheme.labelMedium
                            : Theme.of(context).textTheme.displaySmall)
                        ?.copyWith(
                            color: widget.tabs[_tabController.index] == tab
                                ? (widget.tabColor)
                                : null,
                            fontSize: Dimensions.FONT_SIZE_DEFAULT,
                            fontWeight: FontWeight.w700),
                  ),
                )))
            .toList(),
      ),
    );
  }
}
