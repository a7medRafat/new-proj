import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/reservation_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'reservations_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class ReservationCubit extends Cubit<ReservationsStates> {
  ReservationCubit(this.reservation) : super(ReservationsInitState());

  final _api = DioHelper.instance;
  final logger = Logger();
  static ReservationCubit get(context) => BlocProvider.of(context);

  ReservationModel reservation;

  Future<void> getReservationDetails(int? reservationId) async {
    emit(GetReservationDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getReservations}/$reservationId/details',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        reservation = ReservationModel.fromJson(data['data']);

        emit(GetReservationDetailsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(GetReservationDetailsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetReservationDetailsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetReservationDetailsErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetReservationDetailsErrorState(data['errors']));
      } else {
        if (data['message'] != null) {
          emit(GetReservationDetailsErrorState('${data['message']}'));
        } else {
          emit(GetReservationDetailsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetReservationDetailsErrorState(e.toString()));
    });
  }

  Future<void> cancelReservation(int cancelReason, int? reservationId) async {
    emit(CancelReservationLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.cancelReservation,
      query: {'id': reservationId, 'cancel_reason': cancelReason},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(CancelReservationSuccessState(message: data['message'] ?? ""));
      } else {
        if (value.statusCode == 401) {
          UserModel.removeUserData();
        }
        emit(CancelReservationErrorState(data['errors'] ?? tr('server_error'),
            statusCode: value.statusCode));
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(CancelReservationErrorState(e.toString()));
    });
  }
}
