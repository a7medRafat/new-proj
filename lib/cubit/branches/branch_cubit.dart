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
  BranchCubit(this.branch) : super(BranchesInitState());

  final _api = DioHelper.instance;

  static BranchCubit get(context) => BlocProvider.of(context);

  BranchModel branch;

  Future<void> addFavBranch() async {
    emit(AddFavBranchLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.addFavBranch,
      body: {
        'branch_id': branch.id,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        branch.favourite = !(branch.favourite ?? false);

        emit(AddFavBranchSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(AddFavBranchErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddFavBranchErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(AddFavBranchErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(AddFavBranchErrorState('${data['message']}'));
        } else {
          emit(AddFavBranchErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(AddFavBranchErrorState(e.toString()));
    });
  }

  Future<void> getBranchDetails() async {
    emit(GetBranchDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getBranches}/${branch.id}',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        branch = BranchModel.fromJson(data['data']);

        emit(GetBranchDetailsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetBranchDetailsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetBranchDetailsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetBranchDetailsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetBranchDetailsErrorState('${data['message']}'));
        } else {
          emit(GetBranchDetailsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetBranchDetailsErrorState(e.toString()));
    });
  }

  Future<void> rateBranch({double? rate, String? body}) async {
    emit(RateBranchLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.rateBranch,
      body: {
        'branch_id': branch.id,
        'rate': rate,
        'body': body,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(RateBranchSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(RateBranchErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(RateBranchErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(RateBranchErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(RateBranchErrorState('${data['message']}'));
        } else {
          emit(RateBranchErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(RateBranchErrorState(e.toString()));
    });
  }
}
