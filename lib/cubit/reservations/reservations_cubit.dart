import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/reservation_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:quiver/strings.dart';

import 'reservations_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class ReservationsCubit extends Cubit<ReservationsStates> {
  ReservationsCubit() : super(ReservationsInitState());

  final _api = DioHelper.instance;

  static ReservationsCubit get(context) => BlocProvider.of(context);

  List<ReservationModel>? reservations;

  Future<void> addReservation({
    String? name,
    String? phone,
    String? membersCount,
    String? date,
    int? tablePosition,
    int? shift,
    int? branchId,
    String? timeFrom,
    String? note,
    String? invoiceId,
    String? paymentId,
  }) async {
    emit(AddReservationLoadingState());
    final token = await UserModel.getToken;
    if (phone?.startsWith('0') ?? false) {
      phone = phone?.replaceFirst('0', '');
    }
    await _api
        .postData(
      ApiNames.addReservation,
      body: {
        'name': name,
        'phone': '966$phone',
        'members_count': membersCount,
        'date': date,
        'table_position': tablePosition,
        'shift': shift,
        'branch_id': branchId,
        'time_from': timeFrom,
        'note': note,
        if (isNotBlank(invoiceId) && isNotBlank(paymentId)) ...{
          'invoice_id': invoiceId,
          'payment_id': paymentId,
        },
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(AddReservationSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(AddReservationErrorState(data['errors'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(AddReservationErrorState(data['errors']));
      } else if (value.statusCode == 442) {
        emit(AddReservationErrorState(data['errors']));
      } else {
        if (data['errors'] != null) {
          emit(AddReservationErrorState('${data['errors']}'));
        } else {
          emit(AddReservationErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(AddReservationErrorState(e.toString()));
    });
  }

  Future<void> getReservations() async {
    emit(GetReservationsLoadingState());
    final token = await UserModel.getToken;

    reservations = null;
    await _api
        .getData(
      ApiNames.getReservations,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        reservations = [];

        for (final order in data['data']) {
          reservations?.add(ReservationModel.fromJson(order));
        }

        emit(GetReservationsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetReservationsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetReservationsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetReservationsErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetReservationsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetReservationsErrorState('${data['message']}'));
        } else {
          emit(GetReservationsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetReservationsErrorState(e.toString()));
    });
  }
}
