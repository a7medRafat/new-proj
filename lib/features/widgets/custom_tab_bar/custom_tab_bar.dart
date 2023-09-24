import 'package:flutter/material.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar({super.key, required this.onTap, required this.tabs});

  final List<String> tabs;
  final Function(int) onTap;

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(30),
      ),
      alignment: Alignment.center,
      child: TabBar(
        isScrollable: true,
        indicatorPadding: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        indicatorColor: Colors.transparent,
        onTap: (value) => widget.onTap(value),
        tabs: widget.tabs.map((tab) => Tab(text: tab)).toList(),
      ),
    );
  }
}
