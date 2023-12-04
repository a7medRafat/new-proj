import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/user_model.dart';

import 'orders_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class OrdersCubit extends Cubit<OrdersStates> {
  OrdersCubit() : super(CartInitState());

  final _api = DioHelper.instance;

  static OrdersCubit get(context) => BlocProvider.of(context);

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
}
