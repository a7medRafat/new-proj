import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/order_model.dart';
import 'package:jai/models/user_model.dart';

import 'orders_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class OrderCubit extends Cubit<OrdersStates> {
  OrderCubit(this.order) : super(OrdersInitState());

  final _api = DioHelper.instance;

  static OrderCubit get(context) => BlocProvider.of(context);

  OrderModel order;

  Future<void> getOrderDetails() async {
    emit(GetOrderDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getOrders}/${order.id}/details',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        order = OrderModel.fromJson(data['data']);

        emit(GetOrderDetailsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetOrderDetailsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetOrderDetailsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetOrderDetailsErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetOrderDetailsErrorState(data['errors']));
      } else {
        if (data['message'] != null) {
          emit(GetOrderDetailsErrorState('${data['message']}'));
        } else {
          emit(GetOrderDetailsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetOrderDetailsErrorState(e.toString()));
    });
  }

  Future<void> cancelOrder(int cancelReason) async {
    emit(CancelOrderLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.cancelOrder,
      query: {'id': order.id, 'cancel_reason': cancelReason},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(CancelOrderSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(CancelOrderErrorState(data['errors'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(CancelOrderErrorState(data['errors']));
      } else if (value.statusCode == 442) {
        emit(CancelOrderErrorState(data['errors']));
      } else if (value.statusCode == 402) {
        emit(CancelOrderErrorState(data['errors']));
      } else {
        if (data['errors'] != null) {
          emit(CancelOrderErrorState('${data['errors']}'));
        } else {
          emit(CancelOrderErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(CancelOrderErrorState(e.toString()));
    });
  }

  Future<void> confirmArrival() async {
    emit(ConfirmArrivalLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      ApiNames.clientArrived,
      query: {'id': order.id},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(ConfirmArrivalSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(ConfirmArrivalErrorState(data['errors'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(ConfirmArrivalErrorState(data['errors']));
      } else if (value.statusCode == 442) {
        emit(ConfirmArrivalErrorState(data['errors']));
      } else if (value.statusCode == 402) {
        emit(ConfirmArrivalErrorState(data['errors']));
      } else {
        if (data['errors'] != null) {
          emit(ConfirmArrivalErrorState('${data['errors']}'));
        } else {
          emit(ConfirmArrivalErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(ConfirmArrivalErrorState(e.toString()));
    });
  }
}
