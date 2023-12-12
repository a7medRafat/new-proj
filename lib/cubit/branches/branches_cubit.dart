import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/branch_model.dart';
import 'package:jai/models/user_model.dart';

import 'branches_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class BranchesCubit extends Cubit<BranchesStates> {
  BranchesCubit() : super(BranchesInitState());

  final _api = DioHelper.instance;

  static BranchesCubit get(context) => BlocProvider.of(context);

  BranchModel? branch;
  List<BranchModel>? branches;
  List<BranchModel>? mapBranches;
  List<BranchModel>? searchedBranches;
  List<BranchModel>? specialOfferBranches;
  List<BranchModel>? favBranches;

  Future<List<BranchModel>?> searchBranches(String name) async {
    emit(SearchBranchesLoadingState());
    final token = await UserModel.getToken;

    searchedBranches = null;
    await _api
        .getData(
      ApiNames.searchBranches,
      query: {'name': name},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        searchedBranches = [];

        for (final branch in data['data']) {
          searchedBranches?.add(BranchModel.fromJson(branch));
        }

        emit(SearchBranchesSuccessState(
          message: data['message'] ?? "",
        ));

        return searchedBranches;
      } else if (value.statusCode == 401) {
        emit(SearchBranchesErrorState(data['message'],
            statusCode: value.statusCode));
        return [];
      } else if (value.statusCode == 404) {
        emit(SearchBranchesErrorState(data['message']['errors'][0]));
        return [];
      } else if (value.statusCode == 442) {
        emit(SearchBranchesErrorState(data['message']));
        return [];
      } else {
        if (data['message'] != null) {
          emit(SearchBranchesErrorState('${data['message']}'));
          return [];
        } else {
          emit(SearchBranchesErrorState(tr('server_error')));
          return [];
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(SearchBranchesErrorState(e.toString()));
      return [];
    });
    return searchedBranches;
  }

  Future<void> getBranches(
      {bool isMap = false,
      LatLng? location,
      double? rates,
      double? radius,
      List<int>? categories}) async {
    emit(GetBranchesLoadingState());
    final token = await UserModel.getToken;

    if (isMap) {
      mapBranches = null;
    } else {
      branches = null;
    }
    await _api
        .getData(
      ApiNames.getBranches,
      query: {
        'address_lat': location?.latitude,
        'address_long': location?.longitude,
        'rate': rates,
        'radius': radius,
        'categories': categories,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (isMap) {
          mapBranches = [];

          for (final branch in data['data']) {
            mapBranches?.add(BranchModel.fromJson(branch));
          }
        } else {
          branches = [];

          for (final branch in data['data']) {
            branches?.add(BranchModel.fromJson(branch));
          }
        }

        emit(GetBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 401) {
        emit(GetBranchesErrorState(data['message'],
            statusCode: value.statusCode));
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
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(GetBranchesErrorState(e.toString()));
    });
  }

  Future<void> getSpecialOfferBranches({LatLng? location}) async {
    emit(GetSpecialOfferBranchesLoadingState());
    final token = await UserModel.getToken;

    specialOfferBranches = null;
    await _api
        .getData(
      ApiNames.getSpecialOfferBranches,
      query: {
        'address_lat': location?.latitude ?? '',
        'address_long': location?.longitude ?? '',
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        specialOfferBranches = [];

        for (final branch in data['data']) {
          specialOfferBranches?.add(BranchModel.fromJson(branch));
        }

        emit(GetSpecialOfferBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 401) {
        emit(GetSpecialOfferBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetSpecialOfferBranchesErrorState(data['message']['errors'][0]));
      } else if (value.statusCode == 442) {
        emit(GetSpecialOfferBranchesErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetSpecialOfferBranchesErrorState('${data['message']}'));
        } else {
          emit(GetSpecialOfferBranchesErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(GetSpecialOfferBranchesErrorState(e.toString()));
    });
  }

  Future<void> getBranchDetails(int id) async {
    emit(GetBranchDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getBranches}/$id',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        branch = BranchModel.fromJson(data['data']);

        emit(GetBranchDetailsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        emit(GetBranchDetailsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetBranchDetailsErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(GetBranchDetailsErrorState(e.toString()));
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

        for (final branch in data['data']) {
          favBranches?.add(BranchModel.fromJson(branch));
        }

        emit(GetFavBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 401) {
        emit(GetFavBranchesErrorState(data['message'],
            statusCode: value.statusCode));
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
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(GetFavBranchesErrorState(e.toString()));
    });
  }

  Future<void> rateBranch({int? branchId, double? rate, String? body}) async {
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
      } else if (value.statusCode == 401) {
        emit(RateBranchErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(RateBranchErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(RateBranchErrorState(e.toString()));
    });
  }
}
