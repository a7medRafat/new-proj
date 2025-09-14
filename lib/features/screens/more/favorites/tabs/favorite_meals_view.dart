import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/meals/meal_cubit.dart';
import 'package:jai/cubit/meals/meals_cubit.dart';
import 'package:jai/cubit/meals/meals_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';

class favoriteMealsView extends StatelessWidget {
  const favoriteMealsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MealsCubit, MealsStates>(listener: (context, state) {
      if (state is GetFavMealsErrorState) {
        showCustomSnackBar(state.message, context, isError: true);
        if (state.statusCode == 401) {
          Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(builder: (_) => const LoginScreen()),
              (route) => false);
        }
      }
    }, builder: (context, state) {
      final MealsCubit cubit = MealsCubit.get(context);
      if (state is GetFavMealsLoadingState) {
        return Center(
          child: const AppProgressBar(),
        );
      }
      if (cubit.favMeals?.isEmpty ?? true) {
        return Center(
          child: Text(
            tr('no_data'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w700),
          ),
        );
      }
      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 20),
        itemCount: cubit.favMeals?.length ?? 0,
        itemBuilder: (context, index) {
          final meal = cubit.favMeals![index];
          return BlocProvider<MealCubit>(
            create: (_) => MealCubit(),
            child: MealCard(key: ValueKey(meal.id), meal: meal,checked: 0,),
          );
        },
      );
    });
  }
}
