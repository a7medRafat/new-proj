import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/models/branch_model.dart';
import 'package:quiver/strings.dart';

class SearchScreen extends SearchDelegate<String> {
  final BranchCubit branchCubit;
  final bool isGuest;
  final VoidCallback showLoginDialog;

  SearchScreen({
    required this.branchCubit,
    required this.isGuest,
    required this.showLoginDialog,
  });

  Future<List<BranchModel>?> _search(BuildContext context) async {
    final cubit = BranchesCubit.get(context);
    if (isBlank(query)) return null;
    return cubit.searchBranches(query);
  }

  @override
  String get searchFieldLabel => tr('search_store');

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = "";
        },
      )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: AnimatedIcon(
        icon: AnimatedIcons.menu_arrow,
        progress: transitionAnimation,
      ),
      onPressed: () {
        close(context, 'null');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<List<BranchModel>?>(
      future: _search(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AppProgressBar();
        }

        final data = snapshot.data;

        if (data == null || data.isEmpty) {
          return Center(
            child: Text(
              tr('no_data'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_LARGE,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          );
        }

        return BlocProvider<BranchCubit>.value(
          value: branchCubit,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 24),
            itemCount: data.length,
            itemBuilder: (context, index) => RestaurantCard(
              key: ValueKey(data[index].id),
              branch: data[index],
              isGuest: isGuest,
              showLoginDialog: showLoginDialog,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const SizedBox();
  }
}
