import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';

class favoriteRestaurantsView extends StatelessWidget {
  const favoriteRestaurantsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BranchesCubit, BranchesStates>(
      listener: (context, state) {
        if (state is GetFavBranchesErrorState) {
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
        final BranchesCubit cubit = BranchesCubit.get(context);
        if (state is GetFavBranchesLoadingState) {
          return Center(
            child: const AppProgressBar(),
          );
        }
        if (cubit.favBranches?.isEmpty ?? true) {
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
          itemCount: cubit.favBranches?.length ?? 0,
          itemBuilder: (context, index) {
            final branch = cubit.favBranches![index];
            return BlocProvider(
              create: (context) => BranchCubit(),
              child: RestaurantCard(
                isGuest: false,
                showLoginDialog: () {},
                key: ValueKey(branch.id),
                branch: branch,
              ),
            );
          },
        );
      },
    );
  }
}
