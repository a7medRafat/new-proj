import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/branch_model.dart';
import 'package:jai/models/user_model.dart';

import 'branches_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class BranchCubit extends Cubit<BranchesStates> {
  BranchCubit() : super(BranchesInitState());

  final _api = DioHelper.instance;

  static BranchCubit get(context) => BlocProvider.of(context);

  Future<bool> addFavBranch(int branchId, bool isBranchFavourite) async {
    emit(AddFavBranchLoadingState());
    final token = await UserModel.getToken;
    bool isFavorite = false;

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
        isFavorite = !isBranchFavourite;

        emit(AddFavBranchSuccessState(
            message: data['message'], isFav: isFavorite));
      } else {
        if (value.statusCode == 401) {
          UserModel.deleteToken();
        }
        emit(AddFavBranchErrorState(
          data['message'] ?? tr('server_error'),
          isBranchFavourite,
          statusCode: value.statusCode,
        ));
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(AddFavBranchErrorState(e.toString(), isBranchFavourite));
    });
    return isFavorite;
  }

  Future<void> getBranchDetails(int branchId) async {
    emit(GetBranchDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getBranches}/$branchId',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(GetBranchDetailsSuccessState(
            message: data['message'] ?? "",
            branch: BranchModel.fromJson(data['data'])));
      } else {
        if (value.statusCode == 401) {
          UserModel.deleteToken();
        }
        emit(GetBranchDetailsErrorState(data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetBranchDetailsErrorState(e.toString()));
    });
  }

  Future<void> rateBranch({double? rate, String? body, int? branchId}) async {
    emit(RateBranchLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.rateBranch,
      body: {
        'branch_id': branchId,
        'rate': rate,
        'body': body,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(RateBranchSuccessState(message: data['message']));
      } else {
        if (value.statusCode == 401) {
          UserModel.deleteToken();
        }
        emit(RateBranchErrorState(data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(RateBranchErrorState(e.toString()));
    });
  }
}
