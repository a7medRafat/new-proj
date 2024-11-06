import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jai/core/service/dio_helper.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/models/branch_meal_category_model.dart';
import 'package:jai/models/cancel_reason_model.dart';
import 'package:jai/models/faq_model.dart';
import 'package:jai/models/general_model.dart';
import 'package:jai/models/settings_model.dart';
import 'package:jai/models/slider_model.dart';
import 'package:jai/models/user_model.dart';

import 'general_states.dart';

export 'package:flutter_bloc/flutter_bloc.dart';

class GeneralCubit extends Cubit<GeneralStates> {
  GeneralCubit() : super(GeneralInitState());

  final _api = DioHelper.instance;

  static GeneralCubit get(context) => BlocProvider.of(context);

  List<GeneralModel>? generalsData;
  List<FaqModel>? faqs;
  List<SliderModel>? sliders;
  List<CancelReasonModel>? cancelReasons;
  SettingsModel? settings;
  List<BranchMealCategoryModel>? categories;

  Future<void> getGeneralData({required String endpoint}) async {
    emit(GetDataLoadingState());
    generalsData = null;
    await _api.getData(endpoint).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        generalsData = [];

        final tmpMap = data['data'].entries.map((entry) {
          num id = num.parse(entry.key);
          String data = entry.value;
          return {'id': id, 'data': data};
        });

        for (final generalData in tmpMap) {
          generalsData?.add(GeneralModel.fromJson(generalData));
        }

        emit(GetDataSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 404) {
        emit(GetDataErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetDataErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetDataErrorState('${data['message']}'));
        } else {
          emit(GetDataErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetDataErrorState(e.toString()));
    });
  }

  Future<void> getSettings() async {
    emit(GetSettingsLoadingState());
    settings = null;
    await _api.getData(ApiNames.settings).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        settings = SettingsModel.fromJson(data['data'].first);

        emit(GetSettingsSuccessState(
          settings: settings,
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 404) {
        emit(GetSettingsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetSettingsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetSettingsErrorState('${data['message']}'));
        } else {
          emit(GetSettingsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetSettingsErrorState(e.toString()));
    });
  }

  Future<void> getFaqs() async {
    emit(GetFaqLoadingState());
    faqs = null;
    await _api.getData(ApiNames.faqs).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        faqs = [];

        for (final faq in data['data']) {
          faqs?.add(FaqModel.fromJson(faq));
        }

        emit(GetFaqSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 404) {
        emit(GetFaqErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetFaqErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetFaqErrorState('${data['message']}'));
        } else {
          emit(GetFaqErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetFaqErrorState(e.toString()));
    });
  }

  Future<void> getSliders() async {
    emit(GetSlidersLoadingState());
    sliders = null;
    await _api.getData(ApiNames.sliders).then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        sliders = data['data']
            .map<SliderModel>((branch) => SliderModel.fromJson(branch))
            .toList();
        emit(GetSlidersSuccessState(
          message: data['message'] ?? "",
        ));
      } else if (value.statusCode == 404) {
        emit(GetSlidersErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetSlidersErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetSlidersErrorState('${data['message']}'));
        } else {
          emit(GetSlidersErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetSlidersErrorState(e.toString()));
    });
  }

  Future<void> getCancelReasons(int type) async {
    emit(GetCancelReasonsLoadingState());
    final token = await UserModel.getToken;

    cancelReasons = null;
    await _api
        .getData(
      ApiNames.getCancelReasons,
      query: {'type': type},
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        cancelReasons = [];

        for (final branch in data['data']) {
          cancelReasons?.add(CancelReasonModel.fromJson(branch));
        }
        emit(GetCancelReasonsSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetCancelReasonsErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetCancelReasonsErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetCancelReasonsErrorState(data['message']));
      } else if (value.statusCode == 402) {
        emit(GetCancelReasonsErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetCancelReasonsErrorState('${data['message']}'));
        } else {
          emit(GetCancelReasonsErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetCancelReasonsErrorState(e.toString()));
    });
  }

  Future<void> getCategories() async {
    emit(GetCategoriesLoadingState());
    final token = await UserModel.getToken;

    categories = null;
    await _api
        .getData(
      ApiNames.getBranchMealCategories,
      token: token,
    )
        .then((value) async {
      final data = value.data;

      if (value.statusCode == 200 && data['status']) {
        categories = data['data']
            .map<BranchMealCategoryModel>(
                (branch) => BranchMealCategoryModel.fromJson(branch))
            .toList();

        emit(GetCategoriesSuccessState(message: data['message'] ?? ""));
      } else if (value.statusCode == 401) {
        UserModel.deleteToken();
        emit(GetCategoriesErrorState(data['message'],
            statusCode: value.statusCode));
      } else if (value.statusCode == 404) {
        emit(GetCategoriesErrorState(data['message']));
      } else if (value.statusCode == 442) {
        emit(GetCategoriesErrorState(data['message']));
      } else {
        if (data['message'] != null) {
          emit(GetCategoriesErrorState('${data['message']}'));
        } else {
          emit(GetCategoriesErrorState(tr('server_error')));
        }
      }
    }).catchError((e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      emit(GetCategoriesErrorState(e.toString()));
    });
  }
}
