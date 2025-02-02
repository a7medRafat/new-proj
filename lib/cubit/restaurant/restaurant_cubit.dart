import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/branch_model.dart';
import 'package:jai/models/filter_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

part 'restaurant_state.dart';

class RestaurantCubit extends Cubit<RestaurantState> {
  RestaurantCubit() : super(RestaurantState(status: RestaurantStatus.loading));

  final _api = DioHelper.instance;
  final logger = Logger();

  // static RestaurantCubit get(context) => BlocProvider.of(context);

  Future<void> getSpecialOfferBranches({LatLng? location}) async {
    emit(RestaurantState(status: RestaurantStatus.loading));

    final token = await UserModel.getToken;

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
        List<BranchModel> branches = data['data']
            .map<BranchModel>((branch) => BranchModel.fromJson(branch))
            .toList();

        emit(RestaurantState(
            status: RestaurantStatus.loaded, branches: branches));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(RestaurantState(
            status: RestaurantStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(RestaurantState(
          status: RestaurantStatus.error, errorMessage: e.toString()));
    });
  }

  Future<void> getAllBranches(
      {bool isFilter = false,
      LatLng? location,
      FilterModel? filterModel}) async {
    emit(RestaurantState(status: RestaurantStatus.loading));
    final token = await UserModel.getToken;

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
        List<BranchModel> branches = data['data']
            .map<BranchModel>((branch) => BranchModel.fromJson(branch))
            .toList();

        emit(RestaurantState(
            status: RestaurantStatus.loaded, branches: branches));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(RestaurantState(
            status: RestaurantStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');

      emit(RestaurantState(
          status: RestaurantStatus.error, errorMessage: e.toString()));
    });
  }

  Future<void> getBranches(
      {LatLng? location,
      double? rates,
      double? radius,
      List<int>? categories}) async {
    emit(RestaurantState(status: RestaurantStatus.loading));

    final token = await UserModel.getToken;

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
        List<BranchModel> branches = data['data']
            .map<BranchModel>((branch) => BranchModel.fromJson(branch))
            .toList();

        emit(RestaurantState(
            status: RestaurantStatus.loaded, branches: branches));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }

        emit(RestaurantState(
            status: RestaurantStatus.error,
            errorMessage: data['message'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(RestaurantState(
          status: RestaurantStatus.error, errorMessage: e.toString()));
    });
  }
}
