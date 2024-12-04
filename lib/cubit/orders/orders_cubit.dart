import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/order_model.dart';
import 'package:jai/models/user_model.dart';
import 'package:logger/logger.dart';

import 'orders_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class OrdersCubit extends Cubit<OrdersStates> {
  OrdersCubit() : super(OrdersInitState());

  final _api = DioHelper.instance;
  var logger = Logger();
  static OrdersCubit get(context) => BlocProvider.of(context);

  List<OrderModel>? orders;
  List<OrderModel>? lastOrders = [];

  Future<void> applyOrder(
      {required String? invoiceId,
      required String? paymentId,
      required bool? skipPayment}) async {
    emit(ApplyOrderLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.applyOrder,
      body: {
        if (invoiceId != null) 'invoice_id': invoiceId,
        if (paymentId != null) 'payment_id': paymentId,
        'skip_payment': skipPayment
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(ApplyOrderSuccessState(
            message: data['message'] ?? "",
            skipPayment: skipPayment == skipPayment));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(ApplyOrderErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(ApplyOrderErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(ApplyOrderErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(ApplyOrderErrorState('${data['message']}'));
        } else {
          emit(ApplyOrderErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(ApplyOrderErrorState(e.toString()));
    });
  }

  Future<void> reorder(int id, String invoiceId, String paymentId) async {
    emit(ApplyOrderLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.reorder,
      body: {
        'id': id,
        'invoice_id': invoiceId,
        'payment_id': paymentId,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(ApplyOrderSuccessState(
            message: data['message'] ?? "", skipPayment: false));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(ApplyOrderErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(ApplyOrderErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(ApplyOrderErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(ApplyOrderErrorState('${data['message']}'));
        } else {
          emit(ApplyOrderErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(ApplyOrderErrorState(e.toString()));
    });
  }

  Future<void> getOrders({bool isLastOrders = false}) async {
    emit(GetOrdersLoadingState());
    final token = await UserModel.getToken;

    if (isLastOrders) {
      lastOrders = null;
    } else {
      orders = null;
    }

    await _api
        .getData(
      ApiNames.getOrders,
      query: {
        if (isLastOrders) 'last_orders': isLastOrders,
      },
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        if (isLastOrders) {
          lastOrders = [];

          for (final order in data['data']) {
            lastOrders?.add(OrderModel.fromJson(order));
          }
        } else {
          orders = [];

          for (final order in data['data']) {
            orders?.add(OrderModel.fromJson(order));
          }
        }

        emit(GetOrdersSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.removeUserData();
        emit(
            GetOrdersErrorState(data['message'], statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetOrdersErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetOrdersErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetOrdersErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetOrdersErrorState('${data['message']}'));
        } else {
          emit(GetOrdersErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      logger.e('error:$e message :$s');
      emit(GetOrdersErrorState(e.toString()));
    });
  }
}
