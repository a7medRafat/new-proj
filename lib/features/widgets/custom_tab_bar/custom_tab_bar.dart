import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar(
      {super.key,
      required this.onTap,
      required this.tabs,
      this.selectedTab,
      this.takeFullSize = false,
      this.isSmall = false});

  final List<String> tabs;
  final int? selectedTab;
  final Function(int) onTap;
  final bool takeFullSize;
  final bool isSmall;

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
    final double width = MediaQuery.of(context).size.width;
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
        // isScrollable: true,
        indicatorPadding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        dividerColor: Colors.transparent,
        // dividerHeight: 0,
        padding: EdgeInsets.zero,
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
            .map((tab) => SizedBox(
                  // width: widget.tabs.length == 2 && widget.takeFullSize
                  //     ? widget.isSmall
                  //         ? width * 0.15
                  //         : width * 0.35
                  //     : widget.tabs.length == 1 && widget.takeFullSize
                  //         ? width * 0.15
                  //         : width / widget.tabs.length,
                  /////////////////////////////////
                  // width: widget.tabs.length == 2 && widget.takeFullSize
                  //     //     // ? widget.isSmall
                  //     //     //     ? width * 0.15
                  //     //     //     : width * 0.35
                  //     //     // : widget.tabs.length == 1 && widget.takeFullSize
                  //     //     //     ? width * 0.15
                  //     //     //     : width * 0.35,
                  //     ? widget.isSmall
                  //         ? (width - 24) * 0.5 //width * 0.15
                  //         : (width - 28) * 0.5
                  //     : widget.tabs.length == 1 && widget.takeFullSize
                  //         ? width * 0.15
                  //         : (width - 24) / (widget.tabs.length - 1),
                  child: Tab(
                      child: FittedBox(
                    child: Text(
                      tab,
                      style: (widget.tabs[_tabController.index] == tab
                              ? Theme.of(context).textTheme.labelMedium
                              : Theme.of(context).textTheme.displaySmall)
                          ?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              fontWeight: FontWeight.w700),
                    ),
                  )),
                ))
            .toList(),
      ),
    );
  }
}
