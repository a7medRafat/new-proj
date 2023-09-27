import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar({super.key, required this.onTap, required this.tabs});

  final List<String> tabs;
  final Function(int) onTap;

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar>
    with TickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.tabs.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(2),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(30),
      ),
      alignment: Alignment.center,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorPadding: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        indicatorColor: Colors.transparent,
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
                    child: Text(
                  tab,
                  style: (widget.tabs[_tabController.index] == tab
                          ? Theme.of(context).textTheme.labelMedium
                          : Theme.of(context).textTheme.displaySmall)
                      ?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          fontWeight: FontWeight.w700),
                )))
            .toList(),
      ),
    );
  }
}
