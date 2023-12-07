import 'package:easy_localization/easy_localization.dart';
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
        // final tmpBranch =
        //     branches?.firstWhere((branch) => branch.id == branchId);
        // if (tmpBranch != null) {
        //   tmpBranch.favourite = !(tmpBranch.favourite ?? false);
        //   branches?.removeWhere((branch) => branch.id == branchId);
        //   branches?.add(tmpBranch);
        // }

        emit(AddFavBranchSuccessState(message: data['message']));
      } else if (value.statusCode == 401) {
        emit(AddFavBranchErrorState(data['message'],
            statusCode: value.statusCode));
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
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(AddFavBranchErrorState(e.toString()));
    });
  }
}
