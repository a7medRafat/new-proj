import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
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

  List<BranchModel>? branches;
  List<BranchModel>? filterBranches;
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
        UserModel.deleteToken();
        emit(SearchBranchesErrorState(data['message'],
            statusCode: value.statusCode));
        return [];
      } else if (value.statusCode == 404) {
        emit(SearchBranchesErrorState(data['message']));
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
      debugPrint(e.toString());
      debugPrint(s.toString());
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
            if (!branch['has_special_offer']) {
              branches?.add(BranchModel.fromJson(branch));
            }
          }
        }

        emit(GetBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetBranchesErrorState(data['message']));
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
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetBranchesErrorState(e.toString()));
    });
  }

  Future<void> getAllBranches(
      {bool isFilter = false,
      LatLng? location,
      double? rates,
      double? radius,
      List<int>? categories}) async {
    emit(GetBranchesLoadingState());
    final token = await UserModel.getToken;
    if (isFilter) {
      filterBranches = null;
    } else {
      branches = null;
    }

    await _api
        .getData(
      isFilter ? ApiNames.getFilterBranches : ApiNames.getBranches,
      query: {
        'address_lat': location?.latitude,
        'address_long': location?.longitude,
        if (rates != null && rates != 0) 'rate': rates,
        if (radius != null && rates != 0) 'radius': radius,
        if (categories?.isNotEmpty ?? false) 'categories': categories,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (isFilter) {
          debugPrint('kokokokoko');
          filterBranches = [];

          for (final branch in data['data']) {
            filterBranches?.add(BranchModel.fromJson(branch));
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
        UserModel.deleteToken();
        emit(GetBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetBranchesErrorState(data['message']));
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
      debugPrint(e.toString());
      debugPrint(s.toString());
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
        UserModel.deleteToken();
        emit(GetSpecialOfferBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetSpecialOfferBranchesErrorState(data['message']));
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
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetSpecialOfferBranchesErrorState(e.toString()));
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
        UserModel.deleteToken();
        emit(GetFavBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetFavBranchesErrorState(data['message']));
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
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetFavBranchesErrorState(e.toString()));
    });
  }

  // checkFavInSpecialOffers(int branchId, bool fav) async {
  //   // emit(GetSpecialOfferBranchesLoadingState());
  //   final tmpIndex =
  //       specialOfferBranches?.indexWhere((branch) => branch.id == branchId) ??
  //           -1;
  //   if (tmpIndex >= 0) {
  //     specialOfferBranches![tmpIndex].favourite = fav;
  //     final tmpData = List.of(specialOfferBranches!);
  //     specialOfferBranches = null;
  //     emit(GetSpecialOfferBranchesSuccessState());
  //     await Future.delayed(const Duration(milliseconds: 500));
  //     specialOfferBranches = List.of(tmpData);
  //     debugPrint('helloooooo $tmpIndex $fav');
  //     emit(GetSpecialOfferBranchesSuccessState());
  //   }
  //   // emit(GetSpecialOfferBranchesSuccessState());
  // }
}
