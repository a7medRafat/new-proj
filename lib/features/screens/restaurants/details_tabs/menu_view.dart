import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/wigets/app_progress_bar.dart';
import 'package:jai/cubit/meals/meal_cubit.dart';
import 'package:jai/cubit/meals/meals_cubit.dart';
import 'package:jai/cubit/meals/meals_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/branch_meal_category_model.dart';

class MenuView extends StatefulWidget {
  const MenuView({super.key, required this.branchId});

  final int branchId;

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView>
    with SingleTickerProviderStateMixin {
  int _selectedTab = 0;

  late List<BranchMealCategoryModel> tabs;
  late TabController _tabController;
  @override
  void initState() {
    super.initState();

    _getData();
  }

  @override
  void dispose() {
    if (_tabController != null) {
      _tabController.dispose();
    }
    super.dispose();
  }

  _getData() async {
    final MealsCubit cubit = MealsCubit.get(context);

    cubit.getBranchMealCategories(widget.branchId);
  }

  @override
  Widget build(BuildContext context) {
    final MealsCubit cubit = MealsCubit.get(context);

    return BlocConsumer<MealsCubit, MealsStates>(
      listener: (context, state) {
        if (state is GetBranchMealCategoriesSuccessState) {
          tabs = state.mealCategories;

          setState(() {});

          if (tabs.isNotEmpty) {
            _tabController = TabController(length: tabs.length, vsync: this);
            cubit.getMeals(widget.branchId, tabs[_selectedTab].id ?? 0);
          }
        } else if (state is GetBranchMealCategoriesErrorState) {
          showCustomSnackBar(state.error, context, isError: true);
        }

        if (state is GetMealsErrorState) {
          showCustomSnackBar(state.error, context, isError: true);
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        }
      },
      builder: (context, state) {
        if (state is GetBranchMealCategoriesLoadingState) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: AppProgressBar(),
            ),
          );
        } else if (tabs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                tr('no_data'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    fontWeight: FontWeight.w700),
              ),
            ),
          );
        }
        return DefaultTabController(
          length: tabs.length,
          child: Column(
            children: [
              Row(
                children: [
                  // Menu Icon with PopupMenuButton
                  Padding(
                    padding: const EdgeInsets.only(
                        left: 16), // Space before the menu icon
                    child: PopupMenuButton<int>(
                      onSelected: (index) {
                        setState(() {
                          // Select the tab based on the menu option selected
                          _selectedTab = index;
                          _tabController.index = _selectedTab;
                        });
                        // Trigger the API call or any other action when a tab is selected
                        cubit.getMeals(
                            widget.branchId, tabs[_selectedTab].id ?? 0);
                      },
                      itemBuilder: (context) {
                        return List.generate(tabs.length, (index) {
                          return PopupMenuItem<int>(
                            value: index,
                            child: Text(
                              tabs[index].name ??
                                  'Tab ${index + 1}', // Show tab name
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_SMALL,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          );
                        });
                      },
                      child: SvgPicture.asset(
                        'menu_circle'.toSvg,
                        width: 24, // Adjust size if needed
                        height: 24, // Adjust size if needed
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // Space between the menu and TabBar

                  // TabBar
                  Expanded(
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      indicatorPadding: EdgeInsets.zero,
                      indicatorSize: TabBarIndicatorSize.label,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      dividerColor: Colors.transparent,
                      indicatorColor:
                          Theme.of(context).textTheme.headlineSmall?.color,
                      onTap: (value) {
                        if (_selectedTab != value) {
                          setState(() {
                            _selectedTab = value;
                            _tabController.index = _selectedTab;
                          });
                          // Trigger API call when a tab is tapped
                          cubit.getMeals(widget.branchId, tabs[value].id ?? 0);
                        }
                      },
                      // Tabs UI
                      tabs: tabs.map((tab) {
                        final isSelected = tabs[_selectedTab] == tab;
                        final textStyle = isSelected
                            ? Theme.of(context).textTheme.headlineSmall
                            : Theme.of(context).textTheme.bodyLarge;

                        return Tab(
                          child: Text(
                            tab.name ?? '',
                            style: textStyle?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_SMALL,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              26.ph,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: state is GetMealsLoadingState
                    ? Center(child: AppProgressBar())
                    : cubit.meals?.isNotEmpty == true
                        ? Column(
                            children: cubit.meals!
                                .map((meal) => BlocProvider<MealCubit>(
                                      create: (_) => MealCubit(meal),
                                      child: MealCard(meal: meal),
                                    ))
                                .toList(),
                          )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                  0, 60, 0, 0),
                              child: Text(
                                tr('no_data'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_LARGE,
                                      fontWeight: FontWeight.w700,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}
