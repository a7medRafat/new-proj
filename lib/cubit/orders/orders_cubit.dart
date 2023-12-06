import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/order_model.dart';
import 'package:jai/models/user_model.dart';

import 'orders_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class OrdersCubit extends Cubit<OrdersStates> {
  OrdersCubit() : super(OrdersInitState());

  final _api = DioHelper.instance;

  static OrdersCubit get(context) => BlocProvider.of(context);

  List<OrderModel>? orders;
  OrderModel? order;

  Future<void> applyOrder() async {
    emit(ApplyOrderLoadingState());
    final token = await UserModel.getToken;

    await _api
        .postData(
      ApiNames.applyOrder,
      body: {},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        emit(ApplyOrderSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        emit(ApplyOrderErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(ApplyOrderErrorState(data['message']['errors'][0]));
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
      print(e);
      print(s);
      emit(ApplyOrderErrorState(e.toString()));
    });
  }

  Future<void> getOrders() async {
    emit(GetOrdersLoadingState());
    final token = await UserModel.getToken;

    orders = null;
    await _api
        .getData(
      ApiNames.getOrders,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        orders = [];

        for (final order in data['data']) {
          orders?.add(OrderModel.fromJson(order));
        }

        emit(GetOrdersSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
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
      print(e);
      print(s);
      emit(GetOrdersErrorState(e.toString()));
    });
  }

  Future<void> getOrderDetails(int id) async {
    emit(GetOrderDetailsLoadingState());
    final token = await UserModel.getToken;

    await _api
        .getData(
      '${ApiNames.getOrders}/$id/details',
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        order = OrderModel.fromJson(data['data']);

        emit(GetOrderDetailsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        emit(GetOrderDetailsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetOrderDetailsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetOrderDetailsErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetOrderDetailsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetOrderDetailsErrorState('${data['message']}'));
        } else {
          emit(GetOrderDetailsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      print(e);
      print(s);
      emit(GetOrderDetailsErrorState(e.toString()));
    });
  }
}
