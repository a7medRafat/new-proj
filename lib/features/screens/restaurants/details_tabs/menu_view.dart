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

class _MenuViewState extends State<MenuView> {
  int _selectedTab = 0;

  late List<BranchMealCategoryModel> tabs;

  @override
  void initState() {
    super.initState();
    _getData();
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
          tabs = cubit.mealCategories ?? [];
          setState(() {});

          if (tabs.isNotEmpty) {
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
                  16.pw,
                  SvgPicture.asset('menu_circle'.toSvg),
                  4.pw,
                  Expanded(
                    child: TabBar(
                      isScrollable: true,
                      indicatorPadding: EdgeInsets.zero,
                      indicatorSize: TabBarIndicatorSize.label,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      dividerColor: Colors.transparent,
                      tabAlignment: TabAlignment.start,
                      // dividerHeight: 0,
                      // tabAlignment: TabAlignment.start,
                      indicatorColor:
                          Theme.of(context).textTheme.headlineSmall?.color,
                      onTap: (value) {
                        if (_selectedTab == value) return;
                        _selectedTab = value;
                        setState(() {});
                        cubit.getMeals(
                            widget.branchId, tabs[_selectedTab].id ?? 0);
                      },
                      tabs: tabs
                          .map((tab) => Tab(
                                  child: Text(
                                tab.name ?? '',
                                style: (tabs[_selectedTab] == tab
                                        ? Theme.of(context)
                                            .textTheme
                                            .headlineSmall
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
                child: state is GetMealsLoadingState
                    ? Center(
                        child: Platform.isAndroid
                            ? const CircularProgressIndicator()
                            : const CupertinoActivityIndicator(),
                      )
                    : Column(
                        children: cubit.meals
                                ?.map(
                                  (meal) => BlocProvider<MealCubit>(
                                      create: (_) => MealCubit(meal),
                                      child: const MealCard()),
                                )
                                .toList() ??
                            [],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
