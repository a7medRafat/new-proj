import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/meals/meal_cubit.dart';
import 'package:jai/cubit/meals/meals_cubit.dart';
import 'package:jai/cubit/meals/meals_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/menu_category_bottom_sheet.dart';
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

  List<BranchMealCategoryModel> tabs = [];
  TabController? _tabController;
  @override
  void initState() {
    super.initState();

    _getData();
  }

  @override
  void dispose() {
    if (_tabController != null) {
      _tabController?.dispose();
    }
    super.dispose();
  }

  _getData() async {
    MealsCubit.get(context).getBranchMealCategories(widget.branchId);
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
          showCustomSnackBar(state.message, context, isError: true);
        }

        if (state is GetMealsErrorState) {
          showCustomSnackBar(state.message, context, isError: true);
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
            child: const AppProgressBar(),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Padding(
                  //   padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 0, 0),
                  //   child: PopupMenuButton<int>(
                  //     onSelected: (index) {
                  //       setState(() {
                  //         _selectedTab = index;
                  //         _tabController?.index = _selectedTab;
                  //       });

                  //       cubit.getMeals(
                  //           widget.branchId, tabs[_selectedTab].id ?? 0);
                  //     },
                  //     itemBuilder: (context) {
                  //       return List.generate(tabs.length, (index) {
                  //         return PopupMenuItem<int>(
                  //           value: index,
                  //           child: Text(
                  //             tabs[index].name ??
                  //                 'Tab ${index + 1}', // Show tab name
                  //             style: Theme.of(context)
                  //                 .textTheme
                  //                 .bodyLarge
                  //                 ?.copyWith(
                  //                   fontSize: Dimensions.FONT_SIZE_SMALL,
                  //                   fontWeight: FontWeight.w700,
                  //                 ),
                  //           ),
                  //         );
                  //       });
                  //     },
                  //     child:
                  //   ),
                  //),
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 0, 0),
                    child: InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          useSafeArea: true,
                          builder: (builder) => MenuCategoryBottomSheet(
                            onTab: (index) {
                              setState(() {
                                _selectedTab = index;
                                _tabController?.index = _selectedTab;
                              });
                              cubit.getMeals(
                                  widget.branchId, tabs[_selectedTab].id ?? 0);
                            },
                            selectedIndex: _selectedTab,
                            menus: tabs,
                          ),
                        );
                      },
                      child: SvgPicture.asset(
                        'menu_circle'.toSvg,
                        width: 30,
                        height: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      // indicatorPadding: const EdgeInsets.only(),
                      indicatorSize: TabBarIndicatorSize.label,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                      tabAlignment: TabAlignment.start,
                      dividerColor: Colors.transparent,
                      indicatorColor: ColorsManager.primaryTeal,
                      onTap: (value) {
                        if (_selectedTab != value) {
                          setState(() {
                            _selectedTab = value;
                            _tabController?.index = _selectedTab;
                          });

                          cubit.getMeals(widget.branchId, tabs[value].id ?? 0);
                        }
                      },
                      tabs: tabs.map((tab) {
                        final isSelected = tabs[_selectedTab] == tab;
                        final textStyle = isSelected
                            ? Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(color: ColorsManager.primaryTeal)
                            : Theme.of(context).textTheme.bodyLarge;

                        return Tab(
                          child: Text(
                            tab.name ?? '',
                            style: textStyle?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: state is GetMealsLoadingState
                    ? const AppProgressBar()
                    : cubit.meals?.isNotEmpty == true
                        ? ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(0),
                            itemCount: cubit.meals?.length ?? 0,
                            itemBuilder: (context, index) {
                              final meal = cubit.meals?[index];
                              return BlocProvider<MealCubit>(
                                create: (_) => MealCubit(),
                                child: MealCard(
                                  checked: 0,
                                    key: ValueKey(meal?.id), meal: meal!),
                              );
                            },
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
