import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/branches_model.dart';
import 'package:jai/models/user_model.dart';

import 'branches_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class BranchesCubit extends Cubit<BranchesStates> {
  BranchesCubit() : super(BranchesInitState());

  final _api = DioHelper.instance;

  static BranchesCubit get(context) => BlocProvider.of(context);

  List<BranchModel>? branches;
  List<BranchModel>? favBranches;

  Future<void> getBranches({LatLng? location}) async {
    emit(GetBranchesLoadingState());
    final token = await UserModel.getToken;

    branches = null;
    await _api
        .getData(
      ApiNames.getBranches,
      query: {
        'address_lat': location?.latitude ?? '',
        'address_long': location?.longitude ?? '',
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        branches = [];

        for (final faq in data['data']) {
          branches?.add(BranchModel.fromJson(faq));
        }

        emit(GetBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 404) {
        emit(GetBranchesErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(GetBranchesErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetBranchesErrorState('${data['message']}'));
        } else {
          emit(GetBranchesErrorState(tr('server_error')));
        }
      }
    }).catchError((e) {
      emit(GetBranchesErrorState(e.toString()));
    });
  }

  Future<void> addFavBranch(int? branchId) async {
    emit(AddFavBranchLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.addFavBranch,
      body: {
        'branch_id': branchId,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        // branches = [];
        //
        // for (final faq in data['data']) {
        //   branches?.add(BranchModel.fromJson(faq));
        // }

        emit(AddFavBranchSuccessState(message: data['message']));
      } else if (value.statusCode == 404) {
        emit(AddFavBranchErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(AddFavBranchErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(AddFavBranchErrorState('${data['message']}'));
        } else {
          emit(AddFavBranchErrorState(tr('server_error')));
        }
      }
    }).catchError((e) {
      emit(AddFavBranchErrorState(e.toString()));
    });
  }

  Future<void> getFavBranches() async {
    emit(GetFavBranchesLoadingState());
    final token = await UserModel.getToken;

    favBranches = null;
    await _api
        .getData(
      ApiNames.getFavBranches,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        favBranches = [];

        for (final faq in data['data']) {
          favBranches?.add(BranchModel.fromJson(faq));
        }

        emit(GetFavBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 404) {
        emit(GetFavBranchesErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(GetFavBranchesErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetFavBranchesErrorState('${data['message']}'));
        } else {
          emit(GetFavBranchesErrorState(tr('server_error')));
        }
      }
    }).catchError((e) {
      emit(GetFavBranchesErrorState(e.toString()));
    });
  }
}
