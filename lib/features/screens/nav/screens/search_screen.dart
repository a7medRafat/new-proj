import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';
import 'package:jai/models/branch_model.dart';
import 'package:quiver/strings.dart';

class SearchScreen extends SearchDelegate<String> {
  SearchScreen({this.context});

  BuildContext? context;

  Future<List<BranchModel>?> _search() async {
    try {
      final cubit = BranchesCubit.get(context);
      if (isBlank(query)) return null;
      return await cubit.searchBranches(query);
    } on DioException catch (e) {
      // if (e.is500) {
      //   FirebaseCrashlytics.instance
      //       .recordError('Api Crash ${e.response?.data}', s);
      // }
      // showDialog(
      //   context: context!,
      //   builder: (_) => ErrorPopUp(message: e.readableError),
      // );
    } catch (e) {
      // FirebaseCrashlytics.instance.recordError('Manuel Reporting Crash $e', s);
      // showDialog(
      //   context: context!,
      //   builder: (_) => ErrorPopUp(message: tr('something_wrong')),
      // );
    }
    return null;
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
  buildResults(BuildContext context) {
    return FutureBuilder<List<BranchModel>?>(
      future: _search(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Platform.isAndroid
                ? const CircularProgressIndicator()
                : const CupertinoActivityIndicator(),
          );
        }

        if (snapshot.data?.isEmpty ?? true) {
          return Center(
            child: Text(
              tr('no_data'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w700),
            ),
          );
        }
        return snapshot.data != null
            ? ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 24),
                itemCount: snapshot.data?.length ?? 0,
                itemBuilder: (content, index) => BlocProvider<BranchCubit>(
                    create: (_) => BranchCubit(snapshot.data![index]),
                    child: RestaurantCard(branch: snapshot.data![index])),
              )
            : Container();
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container();
  }
}
