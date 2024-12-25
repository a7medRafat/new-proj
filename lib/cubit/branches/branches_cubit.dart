import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/branch_model.dart';
import 'package:jai/models/filter_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'branches_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class BranchesCubit extends Cubit<BranchesStates> {
  BranchesCubit() : super(BranchesInitState());

  final _api = DioHelper.instance;

  static BranchesCubit get(context) => BlocProvider.of(context);
  final logger = Logger();

  List<BranchModel>? branches;
  List<BranchModel>? specialOfferBranches;

  List<BranchModel>? allBranches;

  List<BranchModel>? filterBranches;
  List<BranchModel>? mapBranches;
  List<BranchModel>? searchedBranches;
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
        UserModel.removeUserData();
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
      logger.e('error:$e message :$s');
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
        final branchData = data['data'] as List;
        if (isMap) {
          mapBranches =
              branchData.map((branch) => BranchModel.fromJson(branch)).toList();
        } else {
          specialOfferBranches = branchData
              .where((branch) =>
                  branch['has_special_offer'] && branch['receiving'])
              .map((branch) => BranchModel.fromJson(branch))
              .toList();

          branches = branchData
              // .where((branch) => !branch['has_special_offer'])
              .map((branch) => BranchModel.fromJson(branch))
              .toList();
        }

        emit(GetBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(GetBranchesErrorState(data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetBranchesErrorState(e.toString()));
    });
  }

  Future<void> getAllBranches(
      {bool isFilter = false,
      LatLng? location,
      FilterModel? filterModel}) async {
    emit(GetBranchesLoadingState());
    final token = await UserModel.getToken;
    if (isFilter) {
      filterBranches = null;
    } else {
      allBranches = null;
    }

    await _api
        .getData(
      isFilter ? ApiNames.getFilterBranches : ApiNames.getBranches,
      query: {
        'address_lat': location?.latitude,
        'address_long': location?.longitude,
        if (filterModel?.rates != null && filterModel?.rates != 0)
          'rate': filterModel?.rates,
        'radius': filterModel?.radius,
        if (filterModel?.categories.isNotEmpty ?? false)
          'categories[]': filterModel?.categories,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (isFilter) {
          filterBranches = data['data']
              .map<BranchModel>((branch) => BranchModel.fromJson(branch))
              .toList();
        } else {
          allBranches = data['data']
              .map<BranchModel>((branch) => BranchModel.fromJson(branch))
              .toList();
        }
        emit(GetBranchesSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(GetBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else {
        emit(GetBranchesErrorState(data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetBranchesErrorState(e.toString()));
    });
  }

  Future<void> getSpecialOfferBranches({LatLng? location}) async {
    emit(GetSpecialOfferBranchesLoadingState());
    final token = await UserModel.getToken;

    specialOfferBranches = [];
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
        UserModel.removeUserData();
        emit(GetSpecialOfferBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else {
        emit(GetSpecialOfferBranchesErrorState(
            data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetSpecialOfferBranchesErrorState(e.toString()));
    });
  }

  Future<void> getHomeBranchesData({LatLng? location}) async {
    try {
      emit(GetHomeBranchesDataLoadingState());
      final token = await UserModel.getToken;

      // Initialize local variables to store data
      List<BranchModel>? branches = [];
      List<BranchModel>? specialOffersBranches = [];

      // Fetch branches
      final branchResponse = await _api.getData(
        ApiNames.getBranches,
        query: {
          'address_lat': location?.latitude,
          'address_long': location?.longitude,
        },
        token: token,
      );

      if (branchResponse.statusCode == 200 && branchResponse.data['status']) {
        final data = branchResponse.data['data'] as List;
        branches = data
            .where((branch) => !branch['has_special_offer'])
            .map((branch) => BranchModel.fromJson(branch))
            .toList();
      } else if (branchResponse.statusCode == 401) {
        UserModel.removeUserData();
        emit(GetHomeBranchesDataErrorState(
          branchResponse.data['message'] ?? tr('server_error'),
          statusCode: branchResponse.statusCode,
        ));
        return;
      } else {
        emit(GetHomeBranchesDataErrorState(
          branchResponse.data['message'] ?? tr('server_error'),
          statusCode: branchResponse.statusCode,
        ));
        return;
      }

      // Fetch special offer branches
      final specialOfferResponse = await _api.getData(
        ApiNames.getSpecialOfferBranches,
        query: {
          'address_lat': location?.latitude ?? '',
          'address_long': location?.longitude ?? '',
        },
        token: token,
      );

      if (specialOfferResponse.statusCode == 200 &&
          specialOfferResponse.data['status']) {
        final data = specialOfferResponse.data['data'] as List;
        specialOffersBranches =
            data.map((branch) => BranchModel.fromJson(branch)).toList();
      } else if (specialOfferResponse.statusCode == 401) {
        UserModel.removeUserData();
        emit(GetHomeBranchesDataErrorState(
          specialOfferResponse.data['message'],
          statusCode: specialOfferResponse.statusCode,
        ));
        return;
      } else {
        emit(GetHomeBranchesDataErrorState(
          specialOfferResponse.data['message'] ?? tr('server_error'),
        ));
        return;
      }

      // Emit success state with both branches and special offers
      emit(GetHomeBranchesDataSuccessState(
        branches: branches,
        specialOffersBranches: specialOffersBranches,
      ));
    } catch (e, s) {
      // General error handling
      logger.e('Error: $e, Stacktrace: $s');
      emit(GetHomeBranchesDataErrorState(e.toString()));
    }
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
        UserModel.removeUserData();
        emit(GetFavBranchesErrorState(data['message'],
            statusCode: value.statusCode));
      } else {
        emit(GetFavBranchesErrorState(data['message'] ?? tr('server_error')));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetFavBranchesErrorState(e.toString()));
    });
  }

  // checkFavInSpecialOffers(int branchId, bool fav) async {
  //   // emit(GetSpecialOfferBranchesLoadingState());
  //   final tmpIndex =
  //       specialOfferBranches?.indexWhere((branch) => branch.id == branchId) ??
  //           -1;
  //   if (tmpIndex >= 0) {
  //     specialOfferBranches![tmpIndex].favourite= fav;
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
